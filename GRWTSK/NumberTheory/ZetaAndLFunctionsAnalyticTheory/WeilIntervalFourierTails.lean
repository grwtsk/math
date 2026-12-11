/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaForms

/-!
# Fourier-tail coercivity of the actual interval gamma stages

The cutoff and frequency band are both constructed from the actual scalar
plateaus. Integrating the resulting bound gives uniform control of all high
Fourier frequencies on every physical L² vector. Physical support and the
compactness of its low-frequency cutoff enter the separate compactness step.
-/

noncomputable section

open MeasureTheory Filter FourierTransform Set
open scoped Topology FourierTransform ComplexInnerProductSpace

namespace GRWTSK.NumberTheory.WeilIntervalFourierTails

open WeilIntervalSupport (PhysicalL2)
open WeilIntervalGammaForms
open GRWTSK.WeilStieltjesRefinement

/-- Any prescribed frequency penalty is attained by a sufficiently late
actual stage outside one finite band, uniformly at every later stage. -/
theorem exists_tail_coercivity (D : ℝ) :
    ∃ N : ℕ, ∃ T : ℝ, 0 < T ∧
      ∀ n : ℕ, N ≤ n → ∀ ξ : ℝ, T ≤ |ξ| → D ≤ stageSymbol n ξ := by
  have hp : Tendsto (fun N : ℕ => lowerPlateau (N + 1)) atTop atTop :=
    lowerPlateau_tendsto_atTop.comp
      (tendsto_atTop_mono (fun J : ℕ => Nat.le_succ J) tendsto_id)
  obtain ⟨N, hN⟩ := ((tendsto_atTop.mp hp) (D + 1)).exists
  have hgap : D < lowerPlateau (N + 1) := by linarith
  obtain ⟨X, hX⟩ := eventually_atTop.mp
    ((lowerGamma_tendsto_plateau (N + 1)).eventually_const_lt hgap)
  refine ⟨N, max 1 X, lt_of_lt_of_le zero_lt_one (le_max_left _ _), ?_⟩
  intro n hn ξ hξ
  have h1 : 1 ≤ |ξ| := (le_max_left 1 X).trans hξ
  have hpi : 1 ≤ 2 * Real.pi := by linarith [Real.two_le_pi]
  have hpisq : 1 ≤ (2 * Real.pi) ^ 2 := by nlinarith
  have habssq : |ξ| ≤ ξ ^ 2 := by nlinarith [sq_abs ξ, sq_nonneg (|ξ| - 1)]
  have hscale : ξ ^ 2 ≤ angularSquare ξ := by
    have h := mul_le_mul_of_nonneg_right hpisq (sq_nonneg ξ)
    unfold angularSquare
    nlinarith [h]
  have hx : X ≤ angularSquare ξ :=
    (le_max_right 1 X).trans (hξ.trans (habssq.trans hscale))
  have hlow : D < stageSymbol N ξ := hX (angularSquare ξ) hx
  exact hlow.le.trans (stageSymbol_monotone ξ hn)

/-- Actual Fourier L² mass outside a symmetric cycles-per-unit band. -/
def highBandMass (T : ℝ) (f : PhysicalL2) : ℝ :=
  ∫ ξ in (Icc (-T) T)ᶜ, ‖(𝓕 f) ξ‖ ^ 2

theorem highBandMass_nonneg (T : ℝ) (f : PhysicalL2) : 0 ≤ highBandMass T f :=
  integral_nonneg fun _ => sq_nonneg _

/-- A pointwise gamma penalty integrates to a bound for the complete high-frequency tail. -/
theorem highBandMass_le_stage {D T : ℝ} {n : ℕ}
    (hfloor : ∀ ξ : ℝ, T ≤ |ξ| → D ≤ stageSymbol n ξ) (f : PhysicalL2) :
    D * highBandMass T f ≤ stageForm n f := by
  have hdensity : Integrable (fun ξ : ℝ => ‖(𝓕 f) ξ‖ ^ 2) :=
    (Lp.memLp (𝓕 f)).norm.integrable_sq
  calc
    D * highBandMass T f =
        ∫ ξ in (Icc (-T) T)ᶜ, D * ‖(𝓕 f) ξ‖ ^ 2 := by
      unfold highBandMass
      rw [integral_const_mul]
    _ ≤ ∫ ξ in (Icc (-T) T)ᶜ, stageSymbol n ξ * ‖(𝓕 f) ξ‖ ^ 2 := by
      apply setIntegral_mono_on (hdensity.const_mul D).integrableOn
        (stage_integrable n f).integrableOn measurableSet_Icc.compl
      intro ξ hξ
      have habs : T < |ξ| := lt_of_not_ge fun h => hξ (abs_le.mp h)
      exact mul_le_mul_of_nonneg_right (hfloor ξ habs.le) (sq_nonneg _)
    _ ≤ stageForm n f := by
      rw [stageForm_eq_integral]
      exact setIntegral_le_integral (stage_integrable n f)
        (Eventually.of_forall fun ξ => mul_nonneg (stageSymbol_nonneg n ξ) (sq_nonneg _))

/-- Uniform high-frequency control at every sufficiently late actual gamma stage. -/
theorem exists_highBandMass_bound (D : ℝ) :
    ∃ N : ℕ, ∃ T : ℝ, 0 < T ∧
      ∀ n : ℕ, N ≤ n → ∀ f : PhysicalL2, D * highBandMass T f ≤ stageForm n f := by
  obtain ⟨N, T, hT, hfloor⟩ := exists_tail_coercivity D
  exact ⟨N, T, hT, fun n hn f => highBandMass_le_stage (hfloor n hn) f⟩

/-- Charging the norm of the fixed signed perturbation recovers the actual
nonnegative gamma energy on the same physical vector. -/
theorem stageForm_le_signedStage_add (B : PhysicalL2 →L[ℂ] PhysicalL2)
    (n : ℕ) (f : PhysicalL2) :
    stageForm n f ≤ signedStage B n f + ‖B‖ * ‖f‖ ^ 2 := by
  have hn : ‖inner ℂ f (B f)‖ ≤ ‖B‖ * ‖f‖ ^ 2 := by
    calc
      ‖inner ℂ f (B f)‖ ≤ ‖f‖ * ‖B f‖ := norm_inner_le_norm _ _
      _ ≤ ‖f‖ * (‖B‖ * ‖f‖) :=
        mul_le_mul_of_nonneg_left (B.le_opNorm f) (norm_nonneg f)
      _ = ‖B‖ * ‖f‖ ^ 2 := by ring
  have hr := Complex.abs_re_le_norm (inner ℂ f (B f))
  have hl := neg_abs_le (inner ℂ f (B f)).re
  unfold signedStage
  linarith

/-- The actual signed stages satisfy the Fourier-tail estimate used by the
compact-approximation theorem. Compactness of the supported low-band map is
a separate operator fact and is not assumed or asserted in this declaration. -/
theorem exists_signed_highBandMass_bound (B : PhysicalL2 →L[ℂ] PhysicalL2) (D : ℝ) :
    ∃ N : ℕ, ∃ T : ℝ, 0 < T ∧
      ∀ n : ℕ, N ≤ n → ∀ f : PhysicalL2,
        D * highBandMass T f ≤ signedStage B n f + ‖B‖ * ‖f‖ ^ 2 := by
  obtain ⟨N, T, hT, hbound⟩ := exists_highBandMass_bound D
  exact ⟨N, T, hT, fun n hn f => (hbound n hn f).trans (stageForm_le_signedStage_add B n f)⟩

end GRWTSK.NumberTheory.WeilIntervalFourierTails
