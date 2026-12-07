/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Algebra.Order.Floor.Semifield
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic

/-! # Integer cells for the large-prime ramp

The numerator is affine between successive integer breakpoints. Its value at
an integer uses the cell beginning there. At that endpoint each divisor above
the cutoff adds its own coefficient.
-/

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells

/-- Extension of the weighted numerator from the half-open cell `[k,k+1)`. -/
noncomputable def cellValue (a : ℕ → ℝ) (N k : ℕ) (x : ℝ) : ℝ :=
  ∑ m ∈ Finset.Ioc N k, a m * (1 + ((k / m : ℕ) : ℝ) - x / m)

/-- The sawtooth has value one at integers. This cell formula includes the left endpoint. -/
theorem weighted_sum_on_cell (a : ℕ → ℝ) (N k : ℕ) {x : ℝ}
    (hx : (k : ℝ) ≤ x) (hx' : x < (k : ℝ) + 1) :
    ∑ m ∈ Finset.Ioc N ⌊x⌋₊, a m * (1 - Int.fract (x / m)) = cellValue a N k x := by
  have hnonneg : 0 ≤ x := (Nat.cast_nonneg k).trans hx
  have hk : ⌊x⌋₊ = k := (Nat.floor_eq_iff hnonneg).mpr ⟨hx, hx'⟩
  rw [hk, cellValue]
  apply Finset.sum_congr rfl
  intro m _
  rw [Int.fract, ← Int.natCast_floor_eq_floor (div_nonneg hnonneg (Nat.cast_nonneg m)),
    Nat.floor_div_natCast, hk, Int.cast_natCast]
  ring

/-- Intercept and slope of the cell numerator, for arbitrary signed coefficients. -/
theorem cellValue_affine (a : ℕ → ℝ) (N k : ℕ) (x : ℝ) :
    cellValue a N k x =
      (∑ m ∈ Finset.Ioc N k, a m * (1 + ((k / m : ℕ) : ℝ))) -
      x * ∑ m ∈ Finset.Ioc N k, a m / m := by
  rw [cellValue, Finset.mul_sum, ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

/-- The actual normalized integer-minus-ordinary-prime reading on the cell. -/
theorem ordinaryPrime_on_cell (N k : ℕ) (c : ℝ) {x : ℝ}
    (hx : (k : ℝ) ≤ x) (hx' : x < (k : ℝ) + 1) :
    let S := Finset.Ioc N ⌊x⌋₊
    let W (m : ℕ) := 1 - Int.fract (x / m)
    ((∑ m ∈ S, W m) - ∑ p ∈ S with p.Prime, Real.log p * W p) / Real.sqrt x - c =
      cellValue (fun m => 1 - if m.Prime then Real.log m else 0) N k x / Real.sqrt x - c := by
  dsimp only
  rw [← weighted_sum_on_cell _ _ _ hx hx', Finset.sum_filter, ← Finset.sum_sub_distrib]
  congr 2
  apply Finset.sum_congr rfl
  intro m _
  by_cases hm : m.Prime <;> simp [hm]
  ring

/-- Difference of the right and left affine extensions at an integer breakpoint. -/
theorem cellValue_jump (a : ℕ → ℝ) {N k : ℕ} (hNk : N ≤ k) :
    cellValue a N (k + 1) (k + 1 : ℕ) - cellValue a N k (k + 1 : ℕ) =
      ∑ m ∈ Finset.Ioc N (k + 1) with m ∣ k + 1, a m := by
  have hmem : k + 1 ∉ Finset.Ioc N k := by simp
  have hnew : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
  rw [cellValue, cellValue, Finset.sum_filter, ← Finset.insert_Ioc_right_eq_Ioc_add_one hNk,
    Finset.sum_insert hmem, Finset.sum_insert hmem]
  simp only [Nat.div_self (Nat.succ_pos k), Nat.cast_one, div_self hnew,
    dvd_refl, ↓reduceIte, add_sub_cancel_right, mul_one]
  rw [add_sub_assoc, ← Finset.sum_sub_distrib, add_right_inj]
  apply Finset.sum_congr rfl
  intro m _
  by_cases hm : m ∣ k + 1
  · rw [Nat.succ_div_of_dvd hm]
    simp [hm]
    ring
  · simp [Nat.succ_div_of_not_dvd hm, hm]

end GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells
