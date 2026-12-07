/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilGammaPhysicalReturn
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilPrimitiveCompactOddSpectralReturn
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses.RiemannZeroSymmetry

/-!
# Centered arithmetic positivity and Mathlib's Riemann hypothesis

Use the native conductor-one explicit formula and its original zero multiplicities.
The converse uses an actual smooth compact odd negative witness at an off-line
zero. Neither implication takes an assertion of global RH as an axiom.
-/

noncomputable section
open Set MeasureTheory
open scoped ContDiff ComplexConjugate
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open WeilNegativeWitness WeilQuadraticForm.SourcePrimeCorrelation
open GRWTSK.MeasureAndIntegration.FourierDerivativeDecay

abbrev ZetaZero := CriticalStripZero (1 : DirichletCharacter ℂ 1)

/-- The reflected Mellin argument is fixed exactly on the critical line. -/
def reflectTerm (f : ℝ → ℂ) (s : ℂ) : ℂ := transform f s * conj (transform f (1 - conj s))

private theorem pole_pair (f : ℝ → ℂ) :
    reflectTerm f 0 + reflectTerm f 1 = (pole f : ℂ) := by
  simp only [reflectTerm, map_zero, sub_zero, map_one, sub_self, pole]
  apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im] <;> ring

/-- Absolute (unordered) sum of the actual zero terms to the full signed form. -/
theorem form_hasSum (f : ℝ → ℂ) (hf : Admissible f) :
    HasSum (fun ρ : ZetaZero => (zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℂ) *
      reflectTerm f ρ.val) (form f : ℂ) := by
  obtain ⟨A, hA, hball⟩ := hf.2.isCompact.isBounded.subset_closedBall_lt 0 (0 : ℝ)
  have hs : tsupport f ⊆ Icc (-A) A := by
    simpa only [Real.closedBall_eq_Icc, zero_sub, zero_add] using hball
  have hpair (s : ℂ) : (∫ r : ℝ, correlation f r * Complex.exp ((s - 1 / 2) * (r : ℂ))) =
      reflectTerm f s := correlation_contour_weight_eq_centered_mellin_pair f A
        (hf.1.continuous.integrable_of_hasCompactSupport hf.2) (supported_of_tsupport hs) s
  have h := zeta_hasSum_physical_arithmetic f A hA.le hf hs
  dsimp only at h
  simp_rw [hpair] at h
  rw [add_assoc, pole_pair, ← Complex.ofReal_add, ← form_eq_window hs] at h
  exact h

/-- RH turns the reflected sum into the positive spectral Gram expansion. -/
theorem form_hasSum_squares (hRH : _root_.RiemannHypothesis) {f : ℝ → ℂ}
    (hf : Admissible f) : HasSum (fun ρ : ZetaZero =>
      (zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℝ) *
        Complex.normSq (transform f ρ.val)) (form f) := by
  have h := Complex.hasSum_re (form_hasSum f hf)
  rw [Complex.ofReal_re] at h
  apply h.congr_fun
  intro ρ
  have hz : riemannZeta ρ.val = 0 := by simpa only [DirichletCharacter.LFunction_modOne_eq] using ρ.property.1
  have hre := hRH ρ.val hz (by
    rintro ⟨n, hn⟩
    have hneg := congrArg Complex.re hn
    simp at hneg
    linarith [ρ.property.2.1, Nat.cast_nonneg (α := ℝ) n]) (CriticalStripZero.ne_one ρ)
  have heq : 1 - conj ρ.val = ρ.val := by
    apply Complex.ext
    · simp
      linarith
    · simp
  simp only [reflectTerm, heq, Complex.mul_conj, ← Complex.ofReal_natCast, ← Complex.ofReal_mul,
    Complex.ofReal_re]

/-- Every finite spectral head on the true divisor is a lower bound under RH. -/
theorem spectral_head_le_form (hRH : _root_.RiemannHypothesis) {f : ℝ → ℂ}
    (hf : Admissible f) (S : Finset ZetaZero) :
    ∑ ρ ∈ S, (zeroMultiplicity (1 : DirichletCharacter ℂ 1) ρ : ℝ) *
      Complex.normSq (transform f ρ.val) ≤ form f := by
  have h := form_hasSum_squares hRH hf
  rw [← h.tsum_eq]
  exact h.summable.sum_le_tsum S fun ρ _ =>
    mul_nonneg (Nat.cast_nonneg _) (Complex.normSq_nonneg _)

theorem positive_of_riemannHypothesis (hRH : _root_.RiemannHypothesis) : Positive := by
  intro f hf hc
  simpa only [Finset.sum_empty] using spectral_head_le_form hRH ⟨hf, hc⟩ ∅

/-- A single off-line nontrivial zero supplies a negative real odd compact test. -/
theorem riemannHypothesis_of_positive (hpos : Positive) : _root_.RiemannHypothesis := by
  intro s hz ht hp
  have hstrip := GRWTSK.RiemannHypothesis.NontrivialZetaZero.mem_critical_strip
    (s := s) ⟨hz, ht, hp⟩
  let χ : DirichletCharacter ℂ 1 := 1
  let ρ : CriticalStripZero χ := ⟨s, by simpa only [DirichletCharacter.LFunction_modOne_eq] using hz, hstrip⟩
  have hprim : χ.IsPrimitive := DirichletCharacter.isPrimitive_one_level_one
  obtain ⟨D, L, hD, hL, hn⟩ := exists_heightCount_bound χ hprim
  by_contra hoff
  obtain ⟨A, g, _, _, hg, hs, v, hv, hneg⟩ :=
    exists_negative_primitive_correlation_of_heightCount χ hprim hD hL hn ρ hoff
  let f := GRWTSK.ComplexAnalysis.CompactOddFourierFilter.realTest g
  have hpair (s : ℂ) : (∫ r : ℝ, correlation f r * Complex.exp ((s - 1 / 2) * (r : ℂ))) =
      reflectTerm f s := correlation_contour_weight_eq_centered_mellin_pair f A
        (hg.1.continuous.integrable_of_hasCompactSupport hg.2) (supported_of_tsupport hs) s
  change HasSum (fun z : ZetaZero => (zeroMultiplicity χ z : ℂ) *
    ∫ r : ℝ, correlation f r * Complex.exp ((z.val - 1 / 2) * (r : ℂ))) v at hv
  simp_rw [hpair] at hv
  rw [hv.unique (form_hasSum f hg), Complex.ofReal_re] at hneg
  exact (not_lt_of_ge (hpos f hg.1 hg.2)) hneg

/-- The source is fixed before either positivity direction is used. -/
theorem positive_iff_riemannHypothesis : Positive ↔ _root_.RiemannHypothesis :=
  ⟨riemannHypothesis_of_positive, positive_of_riemannHypothesis⟩

end GRWTSK.NumberTheory.WeilCenteredArithmetic
