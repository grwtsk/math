/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredCriterion
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses.WeilCriterion

/-! # The centered Riemann Weil form on the atlas test space

The atlas takes its first argument conjugate-linearly. Symmetrizing the
two reflected Mellin evaluations gives a Hermitian summand even off the
critical line. Its diagonal sums to the signed arithmetic formula.
Polarization gives absolute summability for every pair of tests.
-/

noncomputable section
open MeasureTheory Complex
open scoped ContDiff ComplexConjugate
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open GRWTSK.RiemannHypothesis WeilNegativeWitness

private def smoothTests : Submodule ℂ (ℝ → ℂ) where
  carrier := { f | Admissible f }
  zero_mem' := ⟨contDiff_const, HasCompactSupport.zero⟩
  add_mem' hf hg := ⟨hf.1.add hg.1, hf.2.add hg.2⟩
  smul_mem' c _ hf := ⟨hf.1.const_smul c, hf.2.comp_left (g := (c * ·)) (mul_zero c)⟩

/-- All complex smooth compactly supported tests in the centered additive coordinate. -/
def testSpace : WeilTestSpace (ℝ → ℂ) where
  carrier := smoothTests
  nontrivial := by
    let b : ContDiffBump (0 : ℝ) := ⟨1, 2, by norm_num, by norm_num⟩
    let f : ℝ → ℂ := fun t => (b t : ℂ)
    have hf : Admissible f := ⟨Complex.ofRealCLM.contDiff.comp b.contDiff,
      b.hasCompactSupport.comp_left Complex.ofReal_zero⟩
    have hb0 : b 0 = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
    have hzero : f 0 = 1 := by simp [f, hb0]
    refine ⟨⟨f, hf⟩, fun he => ?_⟩
    have hval := congrArg (fun g : smoothTests => g.val 0) he
    change f 0 = 0 at hval
    exact one_ne_zero (hzero.symm.trans hval)
  sourceId := "riemann-zeta-function-v1"
  revision := "weil_positivity.pdf@sha256:0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981"
  normalizationId := "riemann-zeta-full-weil-form-centered-v1"
  transformConvention := "F(s) = integral f(x) exp((s-1/2)x) dx"
  involutionConvention := "f*(x) = conj(f(-x)); zero reflection is s -> 1-conj(s)"
  topologyProfile := "smooth compactly supported tests on the additive real line"
  invalidationKey := "complex compact smooth tests; Lebesgue measure; zeta zero multiplicities"

private abbrev Test := testSpace.Vector

private theorem weighted_integrable (f : Test) (s : ℂ) :
    Integrable (fun x : ℝ => f.val x * Complex.exp ((s - 1 / 2) * (x : ℂ))) := by
  have hf : Admissible f.val := f.property
  have h : Continuous (fun x : ℝ => f.val x * Complex.exp ((s - 1 / 2) * (x : ℂ))) :=
    hf.1.continuous.mul (by fun_prop)
  exact h.integrable_of_hasCompactSupport hf.2.mul_right

/-- Complex-linear evaluation of the centered Mellin transform at any spectral parameter. -/
def centeredEvaluation (s : ℂ) : testSpace.Vector →ₗ[ℂ] ℂ where
  toFun f := transform f.val s
  map_add' f g := by
    change (∫ x : ℝ, (f.val x + g.val x) * _) = _
    simp only [add_mul]
    exact integral_add (weighted_integrable f s) (weighted_integrable g s)
  map_smul' c f := by
    change (∫ x : ℝ, (c * f.val x) * _) = c * _
    simp_rw [mul_assoc]
    exact integral_const_mul _ _

-- The symmetrization preserves the real diagonal summed by the explicit formula.
private def term (f g : Test) (ρ : ZetaZero) : ℂ :=
  (zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℂ) / 2 *
    (conj (centeredEvaluation (1 - conj ρ.val) f) * centeredEvaluation ρ.val g +
     conj (centeredEvaluation ρ.val f) * centeredEvaluation (1 - conj ρ.val) g)

private theorem term_sum_self (f : Test) :
    HasSum (term f f) (form f.val : ℂ) := by
  have h := form_hasSum f.val f.property
  have hh := (h.add (Complex.hasSum_conj'.mpr h)).mul_left (1 / 2 : ℂ)
  convert hh using 1
  · funext ρ
    simp only [term, centeredEvaluation, LinearMap.coe_mk, AddHom.coe_mk, reflectTerm,
      map_mul, map_natCast, Complex.conj_conj]
    ring
  · simp only [Complex.conj_ofReal]
    ring

private theorem term_add_right (f g h : Test) (ρ : ZetaZero) :
    term f (g + h) ρ = term f g ρ + term f h ρ := by
  simp only [term, map_add]
  ring

private theorem term_smul_right (f g : Test) (c : ℂ) (ρ : ZetaZero) :
    term f (c • g) ρ = c * term f g ρ := by
  simp only [term, map_smul, smul_eq_mul]
  ring

private theorem term_swap (f g : Test) (ρ : ZetaZero) :
    term g f ρ = conj (term f g ρ) := by
  simp only [term, map_mul, map_add, map_div₀, map_natCast, map_ofNat, Complex.conj_conj]
  ring

private theorem term_add_left (f g h : Test) (ρ : ZetaZero) :
    term (f + g) h ρ = term f h ρ + term g h ρ := by
  simp only [term, map_add]
  ring

private theorem term_smul_left (f g : Test) (c : ℂ) (ρ : ZetaZero) :
    term (c • f) g ρ = conj c * term f g ρ := by
  simp only [term, map_smul, smul_eq_mul, map_mul]
  ring

private def variation (f g : Test) (c : ℂ) : ℂ :=
  (form (f + c • g).val : ℂ) - form f.val - form g.val

private theorem term_hasSum (f g : Test) :
    HasSum (term f g) ((1 / 2 : ℂ) * (variation f g 1 - I * variation f g I)) := by
  have h (c : ℂ) := ((term_sum_self (f + c • g)).sub (term_sum_self f)).sub (term_sum_self g)
  have hs := ((h 1).sub ((h I).mul_left I)).mul_left (1 / 2 : ℂ)
  refine hs.congr_fun fun ρ => ?_
  symm
  simp only [term_add_right, term_add_left, term_smul_right,
    term_smul_left, map_one, one_mul, Complex.conj_I]
  linear_combination (norm := ring_nf) (-term f g ρ + term g f ρ + I * term g g ρ) / 2 *
    Complex.I_sq

/-- The atlas pairing, conjugate-linear in the first test. The form uses
every actual zeta zero with its analytic multiplicity. -/
def hermitianForm : WeilHermitianForm testSpace where
  toFun f g := ∑' ρ, term f g ρ
  map_add_left f g h := by
    simp only [term_add_left]
    exact (term_hasSum f h).summable.tsum_add (term_hasSum g h).summable
  map_smul_left c f g := by simp only [term_smul_left, tsum_mul_left]; rfl
  map_add_right f g h := by
    simp only [term_add_right]
    exact (term_hasSum f g).summable.tsum_add (term_hasSum f h).summable
  map_smul_right c f g := by simp only [term_smul_right, tsum_mul_left]
  hermitian f g := by
    change _ = conj (∑' ρ, term f g ρ)
    rw [Complex.conj_tsum]
    exact tsum_congr (term_swap f g)
  diagonal_im_zero f := by rw [(term_sum_self f).tsum_eq, Complex.ofReal_im]
  formId := "riemann-zeta-full-weil-form-centered-v1"
  sourceRevision := testSpace.revision
  normalizationId := testSpace.normalizationId
  invalidationKey := testSpace.invalidationKey

/-- Evaluation on the diagonal recovers all four signed arithmetic terms. -/
theorem hermitianForm_diagonal (f : testSpace.Vector) :
    hermitianForm.diagonal f = form f.val := by
  exact congrArg Complex.re (term_sum_self f).tsum_eq

/-- Recover every mixed evaluation directly from four signed arithmetic
diagonals, with the atlas's conjugate-linear-first convention. -/
theorem hermitianForm_apply (f g : testSpace.Vector) :
    hermitianForm.toFun f g = (1 / 2 : ℂ) *
      (((form (f + g).val : ℂ) - form f.val - form g.val) -
       I * ((form (f + I • g).val : ℂ) - form f.val - form g.val)) := by
  change (∑' ρ, term f g ρ) = _
  simpa only [variation, one_smul] using (term_hasSum f g).tsum_eq

/-- The atlas's all-test positivity is exactly Mathlib's RH. -/
def atlasCriterion : WeilPositivityIffRH hermitianForm where
  source := {
    binding := testSpace.binding
    theoremId := "GRWTSK.NumberTheory.WeilCenteredArithmetic.positive_iff_riemannHypothesis"
    theoremRevision := testSpace.revision
    assumptionsProfile := "smooth compact complex tests; unconditional equivalence"
    invalidationKey := testSpace.invalidationKey
    -- The record does not attest to a fresh replay of the entire dependency closure.
    replayDisposition := .unproved }
  source_binding_eq := rfl
  proof := by
    rw [← positive_iff_riemannHypothesis]
    constructor
    · intro h f hf hc
      exact (hermitianForm_diagonal ⟨f, hf, hc⟩) ▸ h ⟨f, hf, hc⟩
    · intro h f
      rw [hermitianForm_diagonal]
      exact h f.val f.property.1 f.property.2

end GRWTSK.NumberTheory.WeilCenteredArithmetic
