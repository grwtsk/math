/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Analysis.InnerProductSpace.Basic

/-! # Overlap bounds for approximating a unit vector by flat branches

The support and bias estimates for a single branch enter as hypotheses.
All finite dictionary bounds use the absolute mass of the signed coefficients.
-/

namespace GRWTSK.QuantumComputation.FlatBranchObstruction

open scoped BigOperators RealInnerProductSpace

/-- The support and inverse-support bounds together control squared overlap. -/
theorem overlap_sq_le_bias {overlap a b : ℝ} (ha : 0 < a)
    (hsupport : |overlap| ≤ a) (hbias : |overlap| ≤ b / a) :
    overlap ^ 2 ≤ b := by
  calc
    overlap ^ 2 = |overlap| * |overlap| := by rw [← sq, sq_abs]
    _ ≤ a * (b / a) := mul_le_mul hsupport hbias (abs_nonneg _) ha.le
    _ = b := mul_div_cancel₀ b ha.ne'

/-- Support density and an overlap estimate with Hamming error give an
additive squared-overlap penalty independent of the positive support factor. -/
theorem hamming_overlap_sq_le {x a η β ξ : ℝ} (ha : 0 < a) (hη : 0 < η)
    (hx : 0 ≤ x) (hsupport : x ≤ η * a) (hbias : x ≤ (β + 2 * ξ / η) / a) :
    x ^ 2 ≤ η * β + 2 * ξ := by
  calc
    x ^ 2 ≤ (η * a) * ((β + 2 * ξ / η) / a) := by
      rw [sq]
      exact mul_le_mul hsupport hbias hx (mul_nonneg hη.le ha.le)
    _ = η * β + 2 * ξ := by
      rw [mul_assoc, mul_div_cancel₀ _ ha.ne', mul_add, mul_div_cancel₀ _ hη.ne']

variable {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- An absolute overlap bound for each atom extends to a signed combination
with the sum of the absolute coefficients as the multiplier. -/
theorem inner_combination_le (s : Finset ι) (v : H) (atoms : ι → H)
    (coeff : ι → ℝ) {δ : ℝ} (h : ∀ i ∈ s, |⟪v, atoms i⟫| ≤ δ) :
    |⟪v, ∑ i ∈ s, coeff i • atoms i⟫| ≤ (∑ i ∈ s, |coeff i|) * δ := by
  simp_rw [inner_sum, real_inner_smul_right]
  calc
    _ ≤ ∑ i ∈ s, |coeff i * ⟪v, atoms i⟫| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ s, |coeff i| * δ := by
      apply Finset.sum_le_sum
      intro i hi
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_left (h i hi) (abs_nonneg _)
    _ = _ := (Finset.sum_mul ..).symm

/-- The error in norm is at least the missing overlap with the unit target.
No orthogonality, independence, or normalization of the atoms is required. -/
theorem norm_error_lower (s : Finset ι) (v : H) (atoms : ι → H)
    (coeff : ι → ℝ) {δ : ℝ} (hv : ‖v‖ = 1)
    (h : ∀ i ∈ s, |⟪v, atoms i⟫| ≤ δ) :
    1 - (∑ i ∈ s, |coeff i|) * δ ≤ ‖v - ∑ i ∈ s, coeff i • atoms i‖ := by
  let w := ∑ i ∈ s, coeff i • atoms i
  have hbudget : ⟪v, w⟫ ≤ (∑ i ∈ s, |coeff i|) * δ :=
    (le_abs_self _).trans (inner_combination_le s v atoms coeff h)
  calc
    _ ≤ 1 - ⟪v, w⟫ := sub_le_sub_left hbudget _
    _ = ⟪v, v - w⟫ := by rw [inner_sub_right, real_inner_self_eq_norm_sq, hv, one_pow]
    _ ≤ ‖v - w‖ := by
      simpa only [hv, one_mul] using
        (le_abs_self _).trans (abs_real_inner_le_norm v (v - w))

end GRWTSK.QuantumComputation.FlatBranchObstruction
