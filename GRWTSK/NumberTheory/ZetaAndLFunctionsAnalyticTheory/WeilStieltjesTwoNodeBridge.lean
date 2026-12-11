/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesMomentMatrix
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeTwoNode

/-!
# The explicit four-moment formula for the actual gamma compression

Positive definiteness supplies both nonzero determinants. The displayed
two-dimensional predictor is proved to solve the actual gamma normal equations,
so its rational transfer is the constructed inverse compression itself.
-/

namespace GRWTSK.WeilStieltjesTwoNodeBridge

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesMultiNode.TwoNode
open Matrix
open scoped BigOperators

noncomputable section

theorem gram_det_two (J : ℕ) :
    (gram J 2).det = gramDet (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) := by
  simp [Matrix.det_fin_two, gram, gramDet, pow_two]

theorem pencil_det_two (J : ℕ) (x : ℝ) :
    (pencil J 2 x).det =
      pencilDet (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x := by
  simp [Matrix.det_fin_two, pencil, gram, shiftedGram, pencilDet, pow_two]

theorem gamma_gramDet_pos {J : ℕ} (hJ : 1 ≤ J) :
    0 < gramDet (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) := by
  rw [← gram_det_two]
  exact (gram_posDef hJ 2).det_pos

theorem gamma_pencilDet_pos {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    0 < pencilDet (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x := by
  rw [← pencil_det_two]
  exact (pencil_posDef hJ 2 hx).det_pos

def explicitCoefficients (J : ℕ) (x : ℝ) : Fin 2 → ℝ :=
  ![predictorConstant (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x,
    predictorLinear (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x]

theorem explicit_normal {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    (pencil J 2 x) *ᵥ explicitCoefficients J x = momentVector J 2 := by
  have hd := ne_of_gt (gamma_pencilDet_pos hJ hx)
  funext r
  fin_cases r
  · simpa [Matrix.mulVec, dotProduct, Fin.sum_univ_two, pencil, gram, shiftedGram,
      explicitCoefficients, momentVector] using predictor_normal_constant hd
  · simpa [Matrix.mulVec, dotProduct, Fin.sum_univ_two, pencil, gram, shiftedGram,
      explicitCoefficients, momentVector] using predictor_normal_linear hd

theorem coefficients_two {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    coefficients J 2 x = explicitCoefficients J x :=
  coefficients_eq_of_normal hJ _ hx (explicit_normal hJ hx)

/-- The four-moment rational formula is the constructed actual two-node transfer. -/
theorem compression_two_eq_tail {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    compression J 2 x =
      tail (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x := by
  rw [tail_eq_linear_predictor (ne_of_gt (gamma_gramDet_pos hJ))
    (ne_of_gt (gamma_pencilDet_pos hJ hx))]
  unfold compression
  rw [coefficients_two hJ hx]
  simp [dotProduct, Fin.sum_univ_two, momentVector, explicitCoefficients]

/-- Lower and upper order for the explicit formula require no node certificate. -/
theorem gamma_two_node_bounds {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ tail (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x ∧
    tail (gammaMoment J 0) (gammaMoment J 1) (gammaMoment J 2) (gammaMoment J 3) x ≤ gammaTail J x := by
  rw [← compression_two_eq_tail hJ hx]
  exact ⟨compression_nonneg hJ 2 hx, compression_le_gammaTail hJ 2 hx⟩

end

end GRWTSK.WeilStieltjesTwoNodeBridge
