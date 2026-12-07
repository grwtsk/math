/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredComplement
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredGramRounding
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredHatHierarchy
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredPhaseLocation
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredSobolevTransfer

/-! # Finite certificates and exact criteria for the centered zeta source
A signed lower approximation may approach zero from below. The vanishing slack
in `riemannHypothesis_iff_transfer` keeps those boundary cases. A negative
upper enclosure has the opposite implication. See Martone, §§3–4 and 9–12.
-/
noncomputable section
open Filter Set MeasureTheory
open scoped Topology ContDiff
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open WeilNegativeWitness WeilQuadraticForm.SourcePrimeCorrelation WeilQuadraticForm.TransferRemainder
open GRWTSK.MeasureAndIntegration.FourierDerivativeDecay

/-- A lower certificate on cofinal windows returns to the original RH statement. -/
theorem riemannHypothesis_of_exhausting_windows
    (h : ∀ j : ℕ, ∃ A : ℕ, j ≤ A ∧ WindowPositive A) : _root_.RiemannHypothesis :=
  riemannHypothesis_of_positive (positive_of_exhausting_windows h)

/-- A certified signed upper endpoint below zero contradicts RH. -/
theorem not_riemannHypothesis_of_negative_upper {f : ℝ → ℂ} (hf : Admissible f) (M : ℕ)
    (hneg : truncated f M + epsilon M * energy (deriv f) < 0) : ¬ _root_.RiemannHypothesis := by
  intro hRH
  have h := (form_sub_truncated (hf.1.of_le (by simp)) hf.2 M).2
  linarith [positive_of_riemannHypothesis hRH f hf.1 hf.2]

/-- Exact arithmetic criterion with arbitrarily small slack at finite transfer stages. -/
theorem riemannHypothesis_iff_transfer : _root_.RiemannHypothesis ↔
    ∀ (f : ℝ → ℂ), Admissible f → ∀ δ : ℝ, 0 < δ → ∃ M : ℕ, -δ < truncated f M := by
  constructor
  · intro hRH f hf δ hδ
    have hlim : Tendsto (truncated f) atTop (𝓝 (form f)) :=
      ((slice_hasSum (hf.1.of_le (by simp)) hf.2).tendsto_sum_nat).const_add (signedPart f)
    have hlt : -δ < form f := lt_of_lt_of_le (neg_lt_zero.mpr hδ)
      (positive_of_riemannHypothesis hRH f hf.1 hf.2)
    exact (hlim.eventually_const_lt hlt).exists
  · intro h
    apply riemannHypothesis_of_positive
    intro f hf hc
    by_contra! hneg
    obtain ⟨M, hM⟩ := h f ⟨hf, hc⟩ (-form f) (neg_pos.mpr hneg)
    have hle := (form_sub_truncated (hf.of_le (by simp)) hc M).1
    linarith

/-- Native all-height error for the same unconditionally signed zero sum. The head
uses strict height, so a zero on the boundary is charged to the remainder. -/
theorem height_error {f : ℝ → ℂ} (hf : Admissible f) {A : ℝ} (hA : 0 ≤ A)
    (hs : tsupport f ⊆ Icc (-A) A) (J : ℕ) (H : ℝ) (hJ : (2 : ℝ) ^ J ≤ 1 + H) :
    let χ := (1 : DirichletCharacter ℂ 1)
    ‖(form f : ℂ) - ∑ ρ ∈ heightWindow χ DirichletCharacter.isPrimitive_one_level_one H,
      (zeroMultiplicity χ ρ : ℂ) * reflectTerm f ρ.val‖ ≤
      16 * Real.exp A * sourceCountConstant χ * derivativeL1Cost f 1 ^ 2 *
        ((J : ℝ) + 2) * (1 / 2 : ℝ) ^ J := by
  intro χ
  have hpair (s : ℂ) : (∫ r : ℝ, correlation f r * Complex.exp ((s - 1 / 2) * (r : ℂ))) =
      reflectTerm f s := correlation_contour_weight_eq_centered_mellin_pair f A
        (hf.1.continuous.integrable_of_hasCompactSupport hf.2) (supported_of_tsupport hs) s
  have h := primitive_heightWindow_error_le_first_order χ DirichletCharacter.isPrimitive_one_level_one
    f A hA hf hs J H hJ
  have hsum := primitive_hasSum_contour_weight_source_bound χ DirichletCharacter.isPrimitive_one_level_one
    f A hA hf hs
  dsimp only at h hsum
  simp_rw [hpair] at h hsum
  rw [hsum.unique (form_hasSum f hf)] at h
  exact h

end GRWTSK.NumberTheory.WeilCenteredArithmetic
