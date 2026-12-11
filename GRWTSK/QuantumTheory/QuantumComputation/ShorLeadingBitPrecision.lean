/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.OrderCollisionCounting
import Mathlib.Algebra.BigOperators.Intervals

/-! Half-register probability for symmetric Fourier laws, endpoint arithmetic
on odd order fibers, and a precision bound sufficient for reciprocal rounding. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.ShorLeadingBitPrecision

open Finset
open GRWTSK.QuantumTheory.QuantumComputation.OrderCollisionCounting (collisions)

/-- For any normalized, even law on a cyclic window of size 2H, the signed
leading-bit mean is the difference of the zero and Nyquist probabilities. -/
theorem signed_leading_bit (mass : ℕ → ℝ) (H : ℕ) (hH : 0 < H)
    (hsym : ∀ j, 0 < j → j < 2*H → mass (2*H-j) = mass j)
    (hnorm : ∑ j ∈ range (2*H), mass j = 1) :
    2 * ∑ j ∈ range H, mass j - 1 = mass 0 - mass H := by
  obtain ⟨h, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : H ≠ 0)
  have interior : (∑ j ∈ range h, mass (h+1+(j+1))) =
      ∑ j ∈ range h, mass (j+1) := by
    rw [← sum_range_reflect (fun j => mass (j+1)) h]
    apply sum_congr rfl
    intro j hj
    have hj' := mem_range.mp hj
    change mass (h+1+(j+1)) = mass (h-1-j+1)
    have h := hsym (h-1-j+1) (by omega) (by omega)
    convert h using 2
    omega
  rw [show 2*(h+1)=(h+1)+(h+1) by omega, sum_range_add,
    sum_range_succ' mass h, sum_range_succ' (fun j => mass (h+1+j)) h] at hnorm
  simp only [Nat.add_zero] at hnorm
  rw [interior] at hnorm
  rw [sum_range_succ' mass h]
  linarith

/-- Fiber counts at the Nyquist bin and the distance to an even order multiple. -/
def oddFibers (r k s : ℕ) : ℕ := (r-s)*(k % 2) + s*((k+1) % 2)

def evenMultipleDistance (r k s : ℕ) : ℕ := if k % 2 = 0 then s else r-s

theorem oddFibers_eq_distance (r k s : ℕ) :
    oddFibers r k s = evenMultipleDistance r k s := by
  unfold oddFibers evenMultipleDistance
  split
  next h => simp [h, show (k+1) % 2 = 1 by omega]
  next h => simp [show k % 2 = 1 by omega, show (k+1) % 2 = 0 by omega]

/-- The signed endpoint numerator is (Q² - distance²)/r, in subtraction-free form. -/
theorem endpoint_count (r k s : ℕ) (hs : s ≤ r) :
    r * collisions r k s + (evenMultipleDistance r k s)^2 =
      (r*k+s)^2 + r * oddFibers r k s := by
  obtain ⟨v, rfl⟩ := Nat.exists_eq_add_of_le hs
  rw [oddFibers_eq_distance]
  simp only [collisions, evenMultipleDistance, Nat.add_sub_cancel_left]
  split <;> ring

/-- A reciprocal observed within the scaled error 1/4 has a unique nearest order. -/
theorem reciprocal_rounding (u w : ℝ) (hu : 1 ≤ u)
    (herr : |u^2*w-u| ≤ 1/4) : |1/w-u| < 1/2 := by
  have hu' : 0 < u := by linarith
  have hl := (abs_le.mp herr).1
  have hlarge : 3/4 ≤ u*w := by
    by_contra! h
    have hm := mul_lt_mul_of_pos_left h hu'
    nlinarith
  have hpos : 0 < u*w := by linarith
  have hw : 0 < w := pos_of_mul_pos_right hpos hu'.le
  have habs : |u-u^2*w| ≤ 1/4 := by simpa only [abs_sub_comm u] using herr
  calc
    |1/w-u| = |u-u^2*w|/(u*w) := by
      conv_rhs => rw [← abs_of_pos hpos, ← abs_div]
      congr 1
      field_simp
    _ ≤ (1/4)/(u*w) := by gcongr
    _ < 1/2 := (div_lt_iff₀ hpos).2 (by linarith)

end GRWTSK.QuantumComputation.ShorLeadingBitPrecision
