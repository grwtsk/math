/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaForms
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Projection.Basic

/-!
# Actual bounded gamma stage operators on centered complex L² windows

The multiplier is conjugated by the genuine L² Fourier isometry and compressed
to the supported physical subspace. Its quadratic form is the literal integral
from `WeilIntervalGammaForms`. A fixed bounded signed map is added before
compression. No finite coefficient surrogate or spectral sign is used.
-/

noncomputable section

open MeasureTheory
open scoped ComplexInnerProductSpace

namespace GRWTSK.NumberTheory.WeilIntervalStageOperator

open WeilIntervalSupport WeilIntervalGammaForms

local instance (L : ℝ) : CompleteSpace ↥(window L) := by
  change CompleteSpace ↥(supportedSubmodule (Set.Icc (-L / 2) (L / 2)))
  infer_instance

/-- The genuine complex L² Fourier isometry, as a continuous linear map. -/
def fourierMap : PhysicalL2 →L[ℂ] PhysicalL2 :=
  (Lp.fourierTransformₗᵢ ℝ ℂ).toContinuousLinearEquiv.toContinuousLinearMap

/-- The bounded gamma operator on the full physical real line. -/
def gammaOperator (J : ℕ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  fourierMap.adjoint ∘L multiplier J ∘L fourierMap

/-- The actual bounded stage operator on the supported complex interval. -/
def stageOperator (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ) :
    ↥(window L) →L[ℂ] ↥(window L) :=
  (window L).orthogonalProjectionOnto ∘L (gammaOperator J + B) ∘L (window L).subtypeL

/-- Reality of the actual multiplier gives symmetry on frequency L². -/
theorem multiplier_isSymmetric (J : ℕ) : (multiplier J).IsSymmetric := by
  intro f g
  change inner ℂ (multiplier J f) g = inner ℂ f (multiplier J g)
  rw [L2.inner_def, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [multiplier_apply_ae J f, multiplier_apply_ae J g] with ξ hf hg
  rw [hf, hg]
  simp only [RCLike.inner_apply, map_mul, Complex.conj_ofReal]
  ring

/-- Fourier conjugation preserves the symmetry of the actual gamma operator. -/
theorem gammaOperator_isSymmetric (J : ℕ) : (gammaOperator J).IsSymmetric := by
  intro f g
  change inner ℂ (fourierMap.adjoint (multiplier J (fourierMap f))) g =
    inner ℂ f (fourierMap.adjoint (multiplier J (fourierMap g)))
  rw [ContinuousLinearMap.adjoint_inner_left, ContinuousLinearMap.adjoint_inner_right]
  exact multiplier_isSymmetric J (fourierMap f) (fourierMap g)

/-- Physical projection preserves symmetry, with the entire signed map retained. -/
theorem stageOperator_isSymmetric (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (hB : B.IsSymmetric) (J : ℕ) : (stageOperator L B J).IsSymmetric := by
  intro f g
  change inner ℂ ((window L).orthogonalProjectionOnto
      (gammaOperator J (f : PhysicalL2) + B (f : PhysicalL2))) g =
    inner ℂ f ((window L).orthogonalProjectionOnto
      (gammaOperator J (g : PhysicalL2) + B (g : PhysicalL2)))
  simp only [(window L).inner_orthogonalProjectionOnto_eq_of_mem_right,
    (window L).inner_orthogonalProjectionOnto_eq_of_mem_left,
    inner_add_left, inner_add_right]
  exact congrArg₂ (· + ·) (gammaOperator_isSymmetric J (f : PhysicalL2) (g : PhysicalL2))
    (hB (f : PhysicalL2) (g : PhysicalL2))

/-- The bounded stage operator realizes the exact physical gamma integral plus
the unchanged bounded signed form on every interval L² vector. -/
theorem stageOperator_quadratic (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (J : ℕ) (f : ↥(window L)) :
    (inner ℂ f (stageOperator L B J f)).re = signedStage B J (f : PhysicalL2) := by
  simp only [stageOperator, ContinuousLinearMap.comp_apply, Submodule.subtypeL_apply,
    (window L).inner_orthogonalProjectionOnto_eq_of_mem_left,
    add_apply, inner_add_right, Complex.add_re,
    gammaOperator, ContinuousLinearMap.adjoint_inner_right]
  rfl

/-- The source gamma positivity gives a common lower bound for every actual
bounded stage operator; no positivity of the signed arithmetic form is asserted. -/
theorem stageOperator_lower (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (J : ℕ) (f : ↥(window L)) :
    -‖B‖ * ‖f‖ ^ 2 ≤ (inner ℂ f (stageOperator L B J f)).re := by
  rw [stageOperator_quadratic]
  exact signedStage_lower B J (f : PhysicalL2)

/-- The quadratic forms of the actual bounded stage operators increase. -/
theorem stageOperator_quadratic_monotone (L : ℝ) (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (f : ↥(window L)) : Monotone (fun J => (inner ℂ f (stageOperator L B J f)).re) := by
  simpa only [stageOperator_quadratic] using signedStage_monotone B (f : PhysicalL2)

end GRWTSK.NumberTheory.WeilIntervalStageOperator
