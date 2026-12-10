/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Scalar and combinatorial identities for the rank-two endpoint determinant.
The spectral reduction and construction of the uniform circuits are described
in `EndpointDeterminant.md`. -/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.EndpointDeterminant

/-- Product of the two midpoint eigenvalues, including a repeated eigenvalue. -/
theorem midpoint_product {K : Type*} [Field K] [CharZero K] {z w p : K}
    (prod : z * w = 1) (trace : z + w = 4 * (1 - p)^2 - 2) :
    ((1 + z) / 2) * ((1 + w) / 2) = (1 - p)^2 := by
  linear_combination prod / 4 + trace / 4

/-- Exact chord-distance identity behind the near-identity determinant bound. -/
theorem unit_midpoint_norm (z : ℂ) (hz : ‖z‖ = 1) :
    ‖(1 + z) / 2‖^2 = 1 - ‖1 - z‖^2 / 4 := by
  have para := parallelogram_law_with_norm ℂ (1 : ℂ) z
  rw [norm_one, hz] at para
  rw [norm_div]
  norm_num only [Complex.norm_ofNat]
  linarith

/-- At the 1/4 endpoint promise each unit eigenvalue contributes squared
midpoint modulus at least 63/64. There are at most two exceptional factors. -/
theorem unit_midpoint_lower (z : ℂ) (hz : ‖z‖ = 1) (near : ‖1 - z‖ ≤ 1/4) :
    (63:ℝ)/64 ≤ ‖(1 + z) / 2‖^2 := by
  rw [unit_midpoint_norm z hz]
  nlinarith [mul_nonneg (sub_nonneg.mpr near)
    (show 0 ≤ 1/4 + ‖1-z‖ by positivity)]

/-- The product over the two exceptional phases is bounded below by 63/64.
An absent eigenvalue may be replaced by 1. -/
theorem unit_pair_lower (z w : ℂ) (hz : ‖z‖ = 1) (hw : ‖w‖ = 1)
    (nz : ‖1-z‖ ≤ 1/4) (nw : ‖1-w‖ ≤ 1/4) :
    (63:ℝ)/64 ≤ ‖((1+z)/2) * ((1+w)/2)‖ := by
  have pair := mul_le_mul (unit_midpoint_lower z hz nz) (unit_midpoint_lower w hw nw)
    (show (0:ℝ) ≤ 63/64 by norm_num) (sq_nonneg _)
  rw [norm_mul]
  by_contra! small
  have gap := mul_self_lt_mul_self (mul_nonneg (norm_nonneg _) (norm_nonneg _)) small
  nlinarith

/-- Count of k-subsets containing the first exceptional eigenvalue but
excluding the second, in dimension n+2 and degree j+1. -/
theorem one_of_pair_weight (n j : ℕ) :
    (n + 2) * (n + 1) * n.choose j =
      (n + 2).choose (j + 1) * (j + 1) * (n + 1 - j) := calc
  _ = (n + 2) * (n.choose j * (n + 1)) := by ring
  _ = (n + 2) * (n + 1).choose j * (n + 1 - j) := by
    rw [Nat.choose_mul_succ_eq]; ring
  _ = _ := by rw [Nat.add_one_mul_choose_eq (n + 1) j]

/-- The change in the exterior trace comes from subsets containing exactly
one of the exceptional pair. The double-inclusion contribution is unchanged. -/
theorem exterior_correction {K : Type*} [Field K] {z w p : K}
    (prod : z * w = 1) (trace : z + w = 4 * (1 - p)^2 - 2)
    (neither one both : K) :
    neither + one * (z + w) + both * (z * w) =
      neither + 2 * one + both - 4 * (1 - (1 - p)^2) * one := by
  rw [prod, trace]
  ring

/-- Trace with the known dimension removed. -/
def traceDefect (p : ℚ) : ℚ := -4 + 4 * (1 - p)^2

/-- Two queries recover a linear function of the unknown count. This
cleared-denominator identity applies before reducing at any odd modulus. -/
theorem shifted_trace_difference {D s : ℚ} (hD : D ≠ 0) :
    D^2 * (traceDefect ((s + 2)/D) - traceDefect ((s + 1)/D)) =
      4 * (2*s + 3 - 2*D) := by
  unfold traceDefect
  field_simp
  ring

/-- The cleared finite difference determines the residue of the count even
over a composite ring as soon as eight is invertible. -/
theorem recover_cleared {R : Type*} [CommRing R] (s D delta inv8 : R)
    (inv : inv8 * 8 = 1) (diff : delta = 4 * (2*s + 3 - 2*D)) :
    inv8 * (delta - 12 + 8 * D) = s := by
  calc
    _ = (inv8 * 8) * s := by rw [diff]; ring
    _ = s := by rw [inv, one_mul]

end GRWTSK.QuantumComputation.EndpointDeterminant
