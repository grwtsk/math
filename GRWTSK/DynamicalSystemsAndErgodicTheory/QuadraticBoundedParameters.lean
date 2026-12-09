/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticArithmetic
import GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticBoundaryCertificate

/-!
# The two parabolic boundary parameters

The proof uses a rational triangular petal invariant under the fourth iterate,
certified by exact polynomial identities in `QuadraticBoundaryCertificate`.
This supplies boundedness of the two non-real boundary parameters in the
four-integer classification. The radius 43 is deliberately nonoptimal; the
critical escape theorem subsequently improves it to radius 2.
-/
namespace GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticBoundedParameters

open FourIntegerQuadraticArithmetic QuadraticBoundaryCertificate

private noncomputable def shiftedOrbit (n : ℕ) : ℂ :=
  complexOrbit ((1 / 4 : ℂ) + Complex.I / 2) n - Complex.I / 2

private theorem shiftedOrbit_succ (n : ℕ) :
    shiftedOrbit (n+1) = step (shiftedOrbit n) := by
  unfold shiftedOrbit step
  rw [complexOrbit]
  apply Complex.ext <;>
    norm_num [pow_two, Complex.mul_re, Complex.mul_im] <;> ring

private theorem shiftedOrbit_four (n : ℕ) :
    shiftedOrbit (n+4) = fourth (shiftedOrbit n) := by
  change shiftedOrbit ((((n+1)+1)+1)+1) = _
  simp only [shiftedOrbit_succ, fourth]

private theorem shiftedOrbit_petal (n : ℕ) : Petal (shiftedOrbit (4*n)) := by
  induction n with
  | zero => norm_num [shiftedOrbit, complexOrbit, Petal]
  | succ n ih =>
    rw [Nat.mul_succ, shiftedOrbit_four]
    exact fourth_petal ih

private theorem step_norm_le {u : ℂ} {r : ℝ} (hr : 0 ≤ r) (hu : ‖u‖ ≤ r) :
    ‖step u‖ ≤ r^2+r := by
  calc
    ‖step u‖ ≤ ‖u^2‖ + ‖Complex.I*u‖ := norm_add_le _ _
    _ = ‖u‖^2+‖u‖ := by simp [norm_pow]
    _ ≤ r^2+r := by nlinarith [norm_nonneg u]

private theorem shiftedOrbit_norm_le (n : ℕ) : ‖shiftedOrbit n‖ ≤ 42 := by
  let k := 4*(n/4)
  have h0 : ‖shiftedOrbit k‖ ≤ 1 := norm_le_one_of_petal (shiftedOrbit_petal (n/4))
  have h1 : ‖shiftedOrbit (k+1)‖ ≤ 2 := by
    rw [shiftedOrbit_succ]
    have h := step_norm_le (by norm_num : (0 : ℝ) ≤ 1) h0
    norm_num at h
    exact h
  have h2 : ‖shiftedOrbit (k+2)‖ ≤ 6 := by
    change ‖shiftedOrbit ((k+1)+1)‖ ≤ 6
    rw [shiftedOrbit_succ]
    have h := step_norm_le (by norm_num : (0 : ℝ) ≤ 2) h1
    norm_num at h
    exact h
  have h3 : ‖shiftedOrbit (k+3)‖ ≤ 42 := by
    change ‖shiftedOrbit (((k+1)+1)+1)‖ ≤ 42
    rw [shiftedOrbit_succ]
    have h := step_norm_le (by norm_num : (0 : ℝ) ≤ 6) h2
    norm_num at h
    exact h
  have hm : n%4 < 4 := Nat.mod_lt n (by decide)
  have hn : n = k + n%4 := by dsimp [k]; omega
  have hc : n%4 = 0 ∨ n%4 = 1 ∨ n%4 = 2 ∨ n%4 = 3 := by omega
  rw [hn]
  rcases hc with h|h|h|h
  · simp only [h, Nat.add_zero]
    linarith
  · simpa only [h] using (le_trans h1 (by norm_num : (2 : ℝ) ≤ 42))
  · simpa only [h] using (le_trans h2 (by norm_num : (6 : ℝ) ≤ 42))
  · simpa only [h] using h3

/-- Bounded critical orbit at the upper multiplier-`I` boundary parameter. -/
theorem upper_boundary_bounded (n : ℕ) :
    ‖complexOrbit ((1/4 : ℂ) + Complex.I/2) n‖ ≤ 43 := by
  have heq : complexOrbit ((1/4 : ℂ) + Complex.I/2) n =
      shiftedOrbit n + Complex.I/2 := by simp [shiftedOrbit]
  rw [heq]
  have h := norm_add_le (shiftedOrbit n) (Complex.I/2)
  have hb := shiftedOrbit_norm_le n
  norm_num [norm_div] at h
  linarith

private theorem conjugate_orbit (κ : ℂ) (n : ℕ) :
    star (complexOrbit κ n) = complexOrbit (star κ) n := by
  induction n with
  | zero => simp [complexOrbit]
  | succ n ih => simp only [complexOrbit, star_add, star_pow, ih]

/-- The conjugate boundary parameter has the same critical-orbit bound. -/
theorem lower_boundary_bounded (n : ℕ) :
    ‖complexOrbit ((1/4 : ℂ) - Complex.I/2) n‖ ≤ 43 := by
  have hp : star ((1/4 : ℂ) + Complex.I/2) = (1/4 : ℂ) - Complex.I/2 := by
    apply Complex.ext <;> norm_num
  have h := upper_boundary_bounded n
  rw [← hp, ← conjugate_orbit]
  simpa using h

end GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticBoundedParameters
