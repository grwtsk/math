/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredHermitian
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilPositiveGeneratorForest
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses.WeilPositiveLimit
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! # The actual zeta divisor as a finite Gram family
The samples are linear evaluations on the atlas test space, weighted by the
square root of the analytic multiplicity. The stages exist before RH. Their
convergence to the full arithmetic diagonal is equivalent to RH.
-/
noncomputable section
open Filter
open scoped Topology
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open GRWTSK.RiemannHypothesis WeilNegativeWitness

private abbrev χ := (1 : DirichletCharacter ℂ 1)
private abbrev primitiveOne : χ.IsPrimitive := DirichletCharacter.isPrimitive_one_level_one

/-- Complex coordinate space of the genuine zeros of strict height below n. -/
abbrev HeightFeatures (n : ℕ) := EuclideanSpace ℂ ↥(heightWindow χ primitiveOne n)

/-- The finite Gram construction retains both signs of the ordinates and their multiplicities. -/
def spectralGram : PositiveGramFamily testSpace HeightFeatures where
  map n := (EuclideanSpace.equiv _ ℂ).symm.toLinearEquiv.toLinearMap.comp <|
    LinearMap.pi (fun ρ : ↥(heightWindow χ primitiveOne n) =>
      ((Real.sqrt (zeroMultiplicity χ ρ.val) : ℝ) : ℂ) • centeredEvaluation ρ.val.val)
  sourceBinding := testSpace.binding
  source_binding_eq := rfl
  stageId n := s!"centered-zeta-absolute-height-lt-{n}"
  constructionProfile := "Mellin evaluations on the actual finite zero divisor"
  invalidationKey := testSpace.invalidationKey

private theorem spectralGram_diagonal (f : testSpace.Vector) (n : ℕ) :
    spectralGram.diagonal n f = ∑ ρ ∈ heightWindow χ primitiveOne n,
      (zeroMultiplicity χ ρ : ℝ) * Complex.normSq (transform f.val ρ.val) := by
  classical
  have hnorm : spectralGram.diagonal n f = ‖spectralGram.map n f‖ ^ 2 :=
    (norm_sq_eq_re_inner (𝕜 := ℂ) (spectralGram.map n f)).symm
  rw [hnorm, EuclideanSpace.norm_sq_eq, ← (heightWindow χ primitiveOne n).sum_coe_sort]
  apply Finset.sum_congr rfl
  intro ρ _
  change ‖((Real.sqrt (zeroMultiplicity χ ρ.val) : ℝ) : ℂ) * transform f.val ρ.val.val‖ ^ 2 = _
  rw [norm_mul, mul_pow, Complex.norm_real, Real.norm_of_nonneg (Real.sqrt_nonneg _),
    Real.sq_sqrt (Nat.cast_nonneg _), Complex.normSq_eq_norm_sq]

/-- An independent proposed Gram family must converge to this very same diagonal.
For the actual spectral evaluations the convergence assertion is itself equivalent to RH. -/
theorem spectralGram_limit_iff_riemannHypothesis :
    (∀ f : testSpace.Vector, Tendsto (fun n => spectralGram.diagonal n f) atTop
      (𝓝 (hermitianForm.diagonal f))) ↔ _root_.RiemannHypothesis := by
  constructor
  · intro h
    exact atlasCriterion.proof.mp (fun f => ge_of_tendsto (h f)
      (Eventually.of_forall fun n => spectralGram.diagonal_nonnegative n f))
  · intro h f
    simp_rw [spectralGram_diagonal, hermitianForm_diagonal]
    exact (form_hasSum_squares h f.property).comp
      ((tendsto_heightWindow_atTop χ primitiveOne).comp tendsto_natCast_atTop_atTop)

/-- The real part of the full Hermitian pairing supplies the target for the
existing positive-limit and positive-generator forest APIs. -/
def realPairing (f g : testSpace.Vector) : ℝ := (hermitianForm.toFun f g).re

def gramCriterion : WeilCriterionForZeta testSpace.Vector realPairing where
  positivity_iff_rh := atlasCriterion.proof
  sourceId := testSpace.sourceId
  normalizationId := testSpace.normalizationId
  testSpaceId := "complex-smooth-compact-additive-real-line"

/-- Forest stages return to RH once their kernel represents this fixed source. -/
theorem riemannHypothesis_of_centered_forest {K : ℝ → ℝ → ℂ}
    (hs : PositiveGeneratorForest.SourceRealization testSpace.Vector realPairing K)
    (hc : PositiveGeneratorForest.ForestConjecture K) : _root_.RiemannHypothesis :=
  PositiveGeneratorForest.riemannHypothesis_of_forestConjecture hs gramCriterion hc

end GRWTSK.NumberTheory.WeilCenteredArithmetic
