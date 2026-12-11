/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesRefinement
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalSupport
import GRWTSK.FunctionalAnalysis.MonotoneFormFloor
import Mathlib.Analysis.Fourier.LpSpace
import Mathlib.MeasureTheory.Function.Holder
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-!
# The actual bounded gamma forms on physical complex L²

Mathlib's L² Fourier transform uses cycles per unit. The scalar multiplier
therefore receives `(2 * pi * frequency)^2`, the squared angular frequency.
Each bounded stage uses cutoff `J + 1` of the actual one-node family.

The bounded multiplication map realizes the literal gamma integral as a
continuous quadratic form. Monotonicity and dominated convergence concern
that integral on the actual Fourier L² class. The exact form is interpreted
only on `FiniteGammaEnergy`; Lean's total integral outside that domain is
not asserted to be the unbounded form.
-/

noncomputable section

open MeasureTheory Filter FourierTransform
open scoped Topology FourierTransform ComplexInnerProductSpace ENNReal

namespace GRWTSK.NumberTheory.WeilIntervalGammaForms

open WeilIntervalSupport (PhysicalL2)
open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesRefinement
open GRWTSK.WeilMomentBandTransfer (gammaHead)

/-- Convert cycles per unit to squared angular frequency. -/
def angularSquare (ξ : ℝ) : ℝ := (2 * Real.pi * ξ) ^ 2

/-- The actual bounded lower gamma multiplier at positive cutoff `J + 1`. -/
def stageSymbol (J : ℕ) (ξ : ℝ) : ℝ := lowerGamma (J + 1) (angularSquare ξ)

/-- The complete nonnegative gamma correction, without the shared contact term. -/
def exactSymbol (ξ : ℝ) : ℝ := fullGamma (angularSquare ξ)

private theorem angularSquare_nonneg (ξ : ℝ) : 0 ≤ angularSquare ξ := sq_nonneg _

private theorem continuous_kernel_angular {u : ℝ} (hu : 0 ≤ u) :
    Continuous (fun ξ : ℝ => kernel (angularSquare ξ) u) := by
  unfold kernel angularSquare
  exact ((continuous_const.mul continuous_id).pow 2).div
    (continuous_const.add (((continuous_const.mul continuous_id).pow 2).mul_const u))
    (fun ξ => ne_of_gt (by positivity))

/-- Every bounded gamma stage is a continuous scalar multiplier. -/
theorem continuous_stageSymbol (J : ℕ) : Continuous (stageSymbol J) := by
  unfold stageSymbol lowerGamma gammaHead compressedTail
  apply Continuous.add
  · apply continuous_finsetSum
    intro i _
    exact continuous_const.mul (continuous_kernel_angular (node_pos 0 i).le)
  · exact continuous_const.mul
      (continuous_kernel_angular (mean_bounds (J := J + 1) (by omega)).1)

/-- The bounded stages are nonnegative on every Fourier frequency. -/
theorem stageSymbol_nonneg (J : ℕ) (ξ : ℝ) : 0 ≤ stageSymbol J ξ := by
  have hh : 0 ≤ gammaHead (J + 1) (angularSquare ξ) := by
    apply Finset.sum_nonneg
    intro i _
    exact mul_nonneg (by have := weight_pos 0 i; positivity)
      (kernel_nonneg (angularSquare_nonneg ξ) (node_pos 0 i).le)
  exact hh.trans (lowerGamma_sandwich (J := J + 1) (by omega)
    (angularSquare_nonneg ξ)).1

private theorem lowerGamma_frequency_mono {J : ℕ} (hJ : 1 ≤ J)
    {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) : lowerGamma J x ≤ lowerGamma J y := by
  unfold lowerGamma gammaHead compressedTail
  apply add_le_add
  · apply Finset.sum_le_sum
    intro i _
    exact mul_le_mul_of_nonneg_left (kernel_mono hx hxy (node_pos 0 i).le)
      (by have := weight_pos 0 i; positivity)
  · exact mul_le_mul_of_nonneg_left (kernel_mono hx hxy (mean_bounds hJ).1)
      (by have := mass_pos hJ; positivity)

/-- The exact scalar plateau bounds the entire bounded multiplier. -/
theorem stageSymbol_le_plateau (J : ℕ) (ξ : ℝ) :
    stageSymbol J ξ ≤ lowerPlateau (J + 1) := by
  apply ge_of_tendsto (lowerGamma_tendsto_plateau (J + 1))
  exact (eventually_ge_atTop (angularSquare ξ)).mono fun y hy =>
    lowerGamma_frequency_mono (by omega) (angularSquare_nonneg ξ) hy

/-- The bounded stages retain their pointwise order below the exact multiplier. -/
theorem stageSymbol_le_exact (J : ℕ) (ξ : ℝ) : stageSymbol J ξ ≤ exactSymbol ξ :=
  (lowerGamma_sandwich (J := J + 1) (by omega) (angularSquare_nonneg ξ)).2

/-- The actual Fourier multipliers increase with the cutoff. -/
theorem stageSymbol_monotone (ξ : ℝ) : Monotone (fun J : ℕ => stageSymbol J ξ) := by
  intro J K hJK
  exact lowerGamma_monotone (angularSquare_nonneg ξ) (Nat.add_le_add_right hJK 1)

/-- The exact Fourier multiplier is the pointwise limit of the bounded stages. -/
theorem stageSymbol_tendsto (ξ : ℝ) :
    Tendsto (fun J : ℕ => stageSymbol J ξ) atTop (𝓝 (exactSymbol ξ)) :=
  (lowerGamma_tendsto (angularSquare_nonneg ξ)).comp
    (tendsto_atTop_mono (fun J : ℕ => Nat.le_succ J) tendsto_id)

private theorem symbol_memLp_top (J : ℕ) :
    MemLp (fun ξ : ℝ => (stageSymbol J ξ : ℂ)) ∞ volume := by
  apply memLp_top_of_bound
    (Complex.continuous_ofReal.comp (continuous_stageSymbol J)).aestronglyMeasurable
    (lowerPlateau (J + 1))
  exact Eventually.of_forall fun ξ => by
    simpa only [Function.comp_def, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (stageSymbol_nonneg J ξ)]
      using stageSymbol_le_plateau J ξ

/-- The bounded multiplier as its actual L∞ equivalence class. -/
def symbolLp (J : ℕ) : Lp ℂ ∞ (volume : Measure ℝ) :=
  (symbol_memLp_top J).toLp (fun ξ : ℝ => (stageSymbol J ξ : ℂ))

/-- Multiplication by the actual bounded gamma symbol on frequency L². -/
def multiplier (J : ℕ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  (ContinuousLinearMap.mul ℂ ℂ).holderL volume ∞ 2 2 (symbolLp J)

/-- The multiplication map uses the same pointwise symbol almost everywhere. -/
theorem multiplier_apply_ae (J : ℕ) (f : PhysicalL2) :
    multiplier J f =ᵐ[volume] fun ξ : ℝ => (stageSymbol J ξ : ℂ) * f ξ := by
  have hm := (ContinuousLinearMap.mul ℂ ℂ).coeFn_holder (r := 2) (symbolLp J) f
  have hs := (symbol_memLp_top J).coeFn_toLp
  filter_upwards [hm, hs] with ξ hm hs
  change (multiplier J f) ξ = (symbolLp J) ξ * f ξ at hm
  rw [hm]
  change (symbolLp J) ξ = (stageSymbol J ξ : ℂ) at hs
  rw [hs]

/-- The actual bounded gamma quadratic form, represented by its Fourier multiplier. -/
def stageForm (J : ℕ) (f : PhysicalL2) : ℝ :=
  (inner ℂ (𝓕 f) (multiplier J (𝓕 f))).re

/-- The quadratic form is continuous in the physical L² norm. -/
theorem continuous_stageForm (J : ℕ) : Continuous (stageForm J) := by
  unfold stageForm
  exact Complex.continuous_re.comp
    (continuous_fourier.inner ((multiplier J).continuous.comp continuous_fourier))

/-- The literal Fourier integral equals the bounded-operator quadratic form. -/
theorem stageForm_eq_integral (J : ℕ) (f : PhysicalL2) :
    stageForm J f = ∫ ξ : ℝ, stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2 := by
  unfold stageForm
  rw [L2.inner_def]
  have hr : (∫ ξ : ℝ, inner ℂ ((𝓕 f) ξ) ((multiplier J (𝓕 f)) ξ)).re =
      ∫ ξ : ℝ, (inner ℂ ((𝓕 f) ξ) ((multiplier J (𝓕 f)) ξ)).re := by
    simpa using (integral_re (𝕜 := ℂ)
      (L2.integrable_inner (𝕜 := ℂ) (𝓕 f) (multiplier J (𝓕 f)))).symm
  rw [hr]
  apply integral_congr_ae
  filter_upwards [multiplier_apply_ae J (𝓕 f)] with ξ hξ
  rw [hξ]
  change (inner ℂ ((𝓕 f) ξ) ((stageSymbol J ξ : ℂ) • (𝓕 f) ξ)).re = _
  rw [inner_smul_right, inner_self_eq_norm_sq_to_K]
  change ((stageSymbol J ξ : ℂ) * (‖(𝓕 f) ξ‖ : ℂ) ^ 2).re = _
  norm_cast

/-- Every finite-stage gamma integrand is integrable for every physical L² vector. -/
theorem stage_integrable (J : ℕ) (f : PhysicalL2) :
    Integrable (fun ξ : ℝ => stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2) := by
  apply ((Lp.memLp (𝓕 f)).norm.integrable_sq).bdd_mul
    (continuous_stageSymbol J).aestronglyMeasurable
  exact Eventually.of_forall fun ξ => by
    rw [Real.norm_eq_abs, abs_of_nonneg (stageSymbol_nonneg J ξ)]
    exact stageSymbol_le_plateau J ξ

/-- Positivity of each bounded gamma correction on actual physical L². -/
theorem stageForm_nonneg (J : ℕ) (f : PhysicalL2) : 0 ≤ stageForm J f := by
  rw [stageForm_eq_integral]
  exact integral_nonneg fun ξ => mul_nonneg (stageSymbol_nonneg J ξ) (sq_nonneg _)

/-- The actual bounded gamma form vanishes at the zero L² class. -/
theorem stageForm_zero (J : ℕ) : stageForm J 0 = 0 := by
  simp [stageForm]

/-- The actual bounded gamma forms increase, on the same physical vector. -/
theorem stageForm_monotone (f : PhysicalL2) : Monotone (fun J : ℕ => stageForm J f) := by
  intro J K hJK
  change stageForm J f ≤ stageForm K f
  rw [stageForm_eq_integral, stageForm_eq_integral]
  exact integral_mono (stage_integrable J f) (stage_integrable K f)
    (fun ξ => mul_le_mul_of_nonneg_right (stageSymbol_monotone ξ hJK) (sq_nonneg _))

/-- Domain condition for the exact gamma form. No interpretation is assigned to
the total Bochner integral outside this domain. -/
def FiniteGammaEnergy (f : PhysicalL2) : Prop :=
  Integrable (fun ξ : ℝ => exactSymbol ξ * ‖(𝓕 f) ξ‖ ^ 2)

/-- The exact gamma integral, used as the unbounded form only on `FiniteGammaEnergy`. -/
def exactForm (f : PhysicalL2) : ℝ :=
  ∫ ξ : ℝ, exactSymbol ξ * ‖(𝓕 f) ξ‖ ^ 2

/-- Every actual finite stage is below the exact form on its finite-energy domain. -/
theorem stageForm_le_exactForm (J : ℕ) {f : PhysicalL2} (hf : FiniteGammaEnergy f) :
    stageForm J f ≤ exactForm f := by
  rw [stageForm_eq_integral]
  exact integral_mono (stage_integrable J f) hf
    (fun ξ => mul_le_mul_of_nonneg_right (stageSymbol_le_exact J ξ) (sq_nonneg _))

/-- Dominated convergence for the actual gamma integral on its exact form domain. -/
theorem stageForm_tendsto {f : PhysicalL2} (hf : FiniteGammaEnergy f) :
    Tendsto (fun J : ℕ => stageForm J f) atTop (𝓝 (exactForm f)) := by
  simp_rw [stageForm_eq_integral]
  let D : ℝ → ℝ := fun ξ : ℝ => ‖(𝓕 f) ξ‖ ^ 2
  change Tendsto (fun J : ℕ => ∫ ξ : ℝ, stageSymbol J ξ * D ξ) atTop
    (𝓝 (∫ ξ : ℝ, exactSymbol ξ * D ξ))
  have hdom : Integrable (fun ξ : ℝ => exactSymbol ξ * D ξ) := hf
  refine tendsto_integral_of_dominated_convergence
    (μ := volume) (fun ξ : ℝ => exactSymbol ξ * D ξ)
    (fun J => (stage_integrable J f).aestronglyMeasurable) hdom ?_ ?_
  · intro J
    exact Eventually.of_forall fun ξ => by
      rw [Real.norm_eq_abs, abs_of_nonneg
        (mul_nonneg (stageSymbol_nonneg J ξ) (sq_nonneg _))]
      exact mul_le_mul_of_nonneg_right (stageSymbol_le_exact J ξ) (sq_nonneg _)
  · exact Eventually.of_forall fun ξ =>
      (stageSymbol_tendsto ξ).mul_const (‖(𝓕 f) ξ‖ ^ 2)

private theorem stage_lintegral_enorm_eq (J : ℕ) (f : PhysicalL2) :
    (∫⁻ ξ : ℝ, ‖stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2‖ₑ) =
      ENNReal.ofReal (stageForm J f) := by
  rw [← ofReal_integral_norm_eq_lintegral_enorm (stage_integrable J f),
    stageForm_eq_integral]
  congr 1
  apply integral_congr_ae
  exact Eventually.of_forall fun ξ => by
    change ‖stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2‖ = stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2
    rw [Real.norm_eq_abs, abs_of_nonneg
      (mul_nonneg (stageSymbol_nonneg J ξ) (sq_nonneg _))]

/-- Fatou closes the domain identification: bounded actual finite-stage energies
force integrability of the full nonnegative gamma density. -/
theorem finiteGammaEnergy_of_bounded_stages {f : PhysicalL2} {C : ℝ}
    (hbound : ∀ J : ℕ, stageForm J f ≤ C) : FiniteGammaEnergy f := by
  let D : ℝ → ℝ := fun ξ : ℝ => ‖(𝓕 f) ξ‖ ^ 2
  change Integrable (fun ξ : ℝ => exactSymbol ξ * D ξ)
  have hlim : ∀ᵐ ξ : ℝ, Tendsto (fun J : ℕ => stageSymbol J ξ * D ξ) atTop
      (𝓝 (exactSymbol ξ * D ξ)) :=
    Eventually.of_forall fun ξ => (stageSymbol_tendsto ξ).mul_const (D ξ)
  apply integrable_of_tendsto hlim (fun J => (stage_integrable J f).aestronglyMeasurable)
  have hfinite : ∀ J : ℕ, (∫⁻ ξ : ℝ, ‖stageSymbol J ξ * D ξ‖ₑ) ≤ ENNReal.ofReal C := by
    intro J
    change (∫⁻ ξ : ℝ, ‖stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2‖ₑ) ≤ _
    rw [stage_lintegral_enorm_eq]
    exact ENNReal.ofReal_le_ofReal (hbound J)
  have hev : ∀ᶠ J : ℕ in atTop,
      (∫⁻ ξ : ℝ, ‖stageSymbol J ξ * D ξ‖ₑ) ≤ ENNReal.ofReal C :=
    Eventually.of_forall hfinite
  have hle := liminf_le_of_frequently_le' hev.frequently
  exact ne_of_lt (lt_of_le_of_lt hle ENNReal.ofReal_lt_top)

open GRWTSK.FunctionalAnalysis.MonotoneFormFloor

/-- The true finite-integrability domain is exactly the bounded-head supremum domain. -/
theorem finiteGammaEnergy_iff_limitDomain (f : PhysicalL2) :
    FiniteGammaEnergy f ↔ f ∈ limitDomain stageForm := by
  constructor
  · intro hf
    exact mem_limitDomain_of_bound (fun J => stageForm_le_exactForm J hf)
  · rintro ⟨C, hC⟩
    exact finiteGammaEnergy_of_bounded_stages (fun J => hC (Set.mem_range_self J))

/-- The abstract supremum value is the literal full Fourier integral on its actual domain. -/
theorem limitValue_eq_exactForm {f : PhysicalL2} (hf : FiniteGammaEnergy f) :
    limitValue stageForm f = exactForm f := by
  apply le_antisymm
  · exact limitValue_le_of_bound (fun J => stageForm_le_exactForm J hf)
  · exact le_of_tendsto' (stageForm_tendsto hf)
      (fun J => head_le_limit ((finiteGammaEnergy_iff_limitDomain f).mp hf) J)

/-- A fixed bounded signed perturbation can carry the prime, pole and contact terms. -/
def signedStage (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ) (f : PhysicalL2) : ℝ :=
  stageForm J f + (inner ℂ f (B f)).re

/-- The exact gamma form with the same fixed bounded signed perturbation. -/
def signedExact (B : PhysicalL2 →L[ℂ] PhysicalL2) (f : PhysicalL2) : ℝ :=
  exactForm f + (inner ℂ f (B f)).re

theorem continuous_signedStage (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ) :
    Continuous (signedStage B J) :=
  (continuous_stageForm J).add (Complex.continuous_re.comp (continuous_id.inner B.continuous))

theorem signedStage_monotone (B : PhysicalL2 →L[ℂ] PhysicalL2) (f : PhysicalL2) :
    Monotone (fun J : ℕ => signedStage B J f) := by
  intro J K hJK
  change stageForm J f + _ ≤ stageForm K f + _
  exact add_le_add (stageForm_monotone f hJK) (le_refl _)

theorem signedStage_tendsto (B : PhysicalL2 →L[ℂ] PhysicalL2)
    {f : PhysicalL2} (hf : FiniteGammaEnergy f) :
    Tendsto (fun J : ℕ => signedStage B J f) atTop (𝓝 (signedExact B f)) :=
  (stageForm_tendsto hf).add_const _

/-- The same bounded signed perturbation leaves the actual gamma form domain unchanged. -/
theorem finiteGammaEnergy_iff_signed_limitDomain
    (B : PhysicalL2 →L[ℂ] PhysicalL2) (f : PhysicalL2) :
    FiniteGammaEnergy f ↔ f ∈ limitDomain (signedStage B) := by
  constructor
  · intro hf
    apply mem_limitDomain_of_bound (C := signedExact B f)
    intro J
    exact add_le_add (stageForm_le_exactForm J hf) (le_refl _)
  · rintro ⟨C, hC⟩
    apply finiteGammaEnergy_of_bounded_stages (C := C - (inner ℂ f (B f)).re)
    intro J
    have h := hC (Set.mem_range_self J)
    change stageForm J f + (inner ℂ f (B f)).re ≤ C at h
    linarith

/-- The abstract signed supremum agrees with the exact gamma integral plus
that same bounded signed perturbation. -/
theorem signed_limitValue_eq (B : PhysicalL2 →L[ℂ] PhysicalL2)
    {f : PhysicalL2} (hf : FiniteGammaEnergy f) :
    limitValue (signedStage B) f = signedExact B f := by
  apply le_antisymm
  · apply limitValue_le_of_bound
    intro J
    exact add_le_add (stageForm_le_exactForm J hf) (le_refl _)
  · exact le_of_tendsto' (signedStage_tendsto B hf)
      (fun J => head_le_limit ((finiteGammaEnergy_iff_signed_limitDomain B f).mp hf) J)

theorem signedStage_zero (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ) :
    signedStage B J 0 = 0 := by
  simp [signedStage, stageForm_zero]

/-- A common physical lower bound for the actual bounded forms with any fixed
bounded signed perturbation. The gamma correction itself is nonnegative. -/
theorem signedStage_lower (B : PhysicalL2 →L[ℂ] PhysicalL2) (J : ℕ) (f : PhysicalL2) :
    -‖B‖ * ‖f‖ ^ 2 ≤ signedStage B J f := by
  have hn : ‖inner ℂ f (B f)‖ ≤ ‖B‖ * ‖f‖ ^ 2 := by
    calc
      ‖inner ℂ f (B f)‖ ≤ ‖f‖ * ‖B f‖ := norm_inner_le_norm _ _
      _ ≤ ‖f‖ * (‖B‖ * ‖f‖) :=
        mul_le_mul_of_nonneg_left (B.le_opNorm f) (norm_nonneg f)
      _ = ‖B‖ * ‖f‖ ^ 2 := by ring
  have hr := Complex.abs_re_le_norm (inner ℂ f (B f))
  have hl := neg_abs_le (inner ℂ f (B f)).re
  have hg := stageForm_nonneg J f
  unfold signedStage
  linarith

end GRWTSK.NumberTheory.WeilIntervalGammaForms
