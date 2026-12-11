/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesFourierWindow
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeDefectFloor
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeCutoffGrowth

/-!
# Supported Fourier loss for the constructed multi-node gamma compression

The actual separated-block polynomial norm estimate and Gaussian product
remainder imply a pointwise floor. Time support forces a fixed fraction of
Fourier mass to pay that floor. The density is measurable and integrable,
with these properties derived for the actual gamma compression.

The finite positive-moment certificate remains explicit. The final cutoff
theorem also exposes the same-test signed-energy identity and the external
prolate upper estimate. It does not infer the arithmetic sign.

The support/Plancherel argument is the direct multi-node continuation of
`WeilStieltjesFourierWindow` at repository source pin
`954d1291f53fff12a0a4d505a2795f793193d74e`.
-/

namespace GRWTSK.WeilMultiNodeFourierWindow

open MeasureTheory FourierTransform
open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open GRWTSK.WeilStieltjesMultiNode.Gaussian
open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesGaussianBridge
open GRWTSK.WeilMultiNodeConstants
open GRWTSK.WeilMultiNodeDefectFloor
open scoped SchwartzMap FourierTransform

noncomputable section

/-- The actual gamma compression loss is dominated by the derivative multiplier. -/
theorem gamma_defect_upper {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) : gammaTail J x-compression J m x ≤ 2*mass J*x := by
  have hs := summable_target (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) (summable_weight hJ) hx
  have hb := hs.tsum_le_tsum
    (fun i => mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
      (by have := weight_pos J i; positivity : 0 ≤ 2*weight J i))
    (((summable_weight hJ).mul_left 2).mul_right x)
  rw [tsum_mul_right, tsum_mul_left] at hb
  change gammaTail J x ≤ 2*mass J*x at hb
  have hc := compression_nonneg hJ m hx
  linarith

/-- Compression defect density in Mathlib's cycles-per-unit Fourier convention.
The multiplier argument is squared angular frequency. -/
def defectDensity (f : 𝓢(ℝ, ℂ)) (J m : ℕ) (ξ : ℝ) : ℝ :=
  (gammaTail J ((2*Real.pi*ξ)^2)-compression J m ((2*Real.pi*ξ)^2))*‖𝓕 f ξ‖^2

theorem defectDensity_nonneg (f : 𝓢(ℝ, ℂ)) {J : ℕ} (hJ : 1 ≤ J)
    (m : ℕ) (ξ : ℝ) : 0 ≤ defectDensity f J m ξ := by
  unfold defectDensity
  exact mul_nonneg (sub_nonneg.mpr (compression_le_gammaTail hJ m (sq_nonneg _)))
    (sq_nonneg _)

/-- A positive moment certificate supplies a finite rational expression at
every nonnegative frequency; measurability follows without an inverse-matrix
regularity hypothesis. -/
theorem defectDensity_measurable (f : 𝓢(ℝ, ℂ)) {J m : ℕ}
    (hJ : 1 ≤ J) (hm : 0 < m) (W v : Fin m → ℝ)
    (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k) :
    Measurable (defectDensity f J m) := by
  have he : defectDensity f J m = fun ξ =>
      (gammaTail J ((2*Real.pi*ξ)^2)-rule W v ((2*Real.pi*ξ)^2))*‖𝓕 f ξ‖^2 := by
    funext ξ
    unfold defectDensity
    rw [compression_eq_rule hJ hm W v hW hv hinj hmatch (sq_nonneg _)]
  rw [he]
  unfold gammaTail rule kernel
  fun_prop

private theorem weighted_square_bound {d a n b : ℝ} (hd : d ≤ a) (hn : 0 ≤ n)
    (hb : n ≤ b) (ha : 0 ≤ a) : d*n^2 ≤ a*n*b := by
  calc
    _ ≤ a*n^2 := mul_le_mul_of_nonneg_right hd (sq_nonneg n)
    _ = a*n*n := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left hb (mul_nonneg ha hn)

set_option maxHeartbeats 1500000 in
/-- The supported Fourier defect is an actual finite integral on Schwartz
tests; its integrable majorant comes from the gamma derivative bound. -/
theorem defectDensity_integrable (f : 𝓢(ℝ, ℂ)) {J m : ℕ}
    (hJ : 1 ≤ J) (hm : 0 < m) (W v : Fin m → ℝ)
    (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k) :
    Integrable (defectDensity f J m) := by
  let K : ℝ := 2*mass J*(2*Real.pi)^2*‖f.toLp 1‖
  have hg := ((𝓕 f).integrable_pow_mul volume 2).const_mul K
  apply hg.mono'
  · exact (defectDensity_measurable f hJ hm W v hW hv hinj hmatch).aestronglyMeasurable
  · filter_upwards with ξ
    rw [Real.norm_eq_abs, abs_of_nonneg (defectDensity_nonneg f hJ m ξ)]
    unfold defectDensity
    have hA : 0 ≤ 2*mass J*(2*Real.pi*ξ)^2 :=
      mul_nonneg (mul_nonneg (by norm_num) (mass_pos hJ).le) (sq_nonneg _)
    apply (weighted_square_bound (gamma_defect_upper hJ m (sq_nonneg (2*Real.pi*ξ)))
      (norm_nonneg (𝓕 f ξ)) (SchwartzMap.norm_fourier_apply_le_toLp_one f ξ) hA).trans_eq
    change 2*mass J*(2*Real.pi*ξ)^2*‖𝓕 f ξ‖*‖f.toLp 1‖ =
      (2*mass J*(2*Real.pi)^2*‖f.toLp 1‖)*(‖ξ‖^2*‖𝓕 f ξ‖)
    rw [Real.norm_eq_abs, sq_abs]
    ring

/-- Time support converts the proved pointwise polynomial floor into a norm
floor for the actual gamma compression loss. -/
theorem window_defect_floor (f : 𝓢(ℝ, ℂ)) {J m : ℕ}
    (hJ : 1 ≤ J) (hm : 0 < m) (W v : Fin m → ℝ)
    (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r) (hvU : ∀ r, v r ≤ 4/25)
    (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {L : ℝ} (hL : 1 ≤ L)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0) :
    windowConstant m/(L*(J : ℝ))^(4*m+2)*(∫ x : ℝ, ‖f x‖^2) ≤
      ∫ ξ : ℝ, defectDensity f J m ξ := by
  have hLp : 0 < L := by linarith
  have hJp : 0 < (J : ℝ) := by exact_mod_cast (show 0 < J from hJ)
  let a : ℝ := 1/(2*Real.pi*L)
  let S := Set.Icc (-a) a
  let c : ℝ := 2*(25/29 : ℝ)^(2*m+1)*normConstant m/(L*(J : ℝ))^(4*m+2)
  have hc : 0 ≤ c := by
    dsimp [c]
    have := normConstant_pos m
    positivity
  have hflat : ∀ ξ ∈ Sᶜ,
      c ≤ gammaTail J ((2*Real.pi*ξ)^2)-compression J m ((2*Real.pi*ξ)^2) := by
    intro ξ hξ
    apply window_frequency_floor hJ hm W v hW hv hvU hinj hmatch hL
    have hξ' : ¬ (-a ≤ ξ ∧ ξ ≤ a) := hξ
    have hp : 0 < 2*Real.pi := by positivity
    have hae : 2*Real.pi*a = L⁻¹ := by dsimp [a]; field_simp [hLp.ne', Real.pi_ne_zero]
    by_cases hd : ξ < -a
    · have h' := mul_lt_mul_of_pos_left hd hp
      have hh : L⁻¹ ≤ -(2*Real.pi*ξ) := by linarith
      simpa only [even_two.neg_pow] using pow_le_pow_left₀ (by positivity : 0 ≤ L⁻¹) hh 2
    · have hh : a ≤ ξ := by
        by_contra! h
        exact hξ' ⟨le_of_not_gt hd, h.le⟩
      have hh' : L⁻¹ ≤ 2*Real.pi*ξ := by
        rw [← hae]
        exact mul_le_mul_of_nonneg_left hh hp.le
      exact pow_le_pow_left₀ (by positivity) hh' 2
  have hD := defectDensity_integrable f hJ hm W v hW hv hinj hmatch
  have hcomp : ∫ ξ in Sᶜ, defectDensity f J m ξ ≤ ∫ ξ, defectDensity f J m ξ := by
    have he := integral_add_compl (s := S) measurableSet_Icc hD
    linarith [show 0 ≤ ∫ ξ in S, defectDensity f J m ξ from
      integral_nonneg (defectDensity_nonneg f hJ m)]
  calc
    _ = c*((1-1/Real.pi)*(∫ x : ℝ, ‖f x‖^2)) := by
      dsimp [c, windowConstant]
      ring
    _ ≤ c*(∫ ξ in Sᶜ, ‖𝓕 f ξ‖^2) :=
      mul_le_mul_of_nonneg_left (high_band_mass f hLp hs) hc
    _ = ∫ ξ in Sᶜ, c*‖𝓕 f ξ‖^2 := (integral_const_mul _ _).symm
    _ ≤ ∫ ξ in Sᶜ, defectDensity f J m ξ := by
      apply setIntegral_mono_on (((𝓕 f).memLp 2 volume).norm.integrable_sq.const_mul c).integrableOn
        hD.integrableOn measurableSet_Icc.compl
      exact fun ξ hξ => mul_le_mul_of_nonneg_right (hflat ξ hξ) (sq_nonneg _)
    _ ≤ _ := hcomp

/-- The multi-node cutoff consequence on the same supported normalized trial
column. Its supported defect is proved above; only the signed-energy identity,
nonnegativity of the lower trial energy and the prolate upper estimate remain
as problem-specific inputs. -/
theorem trial_log_cutoff (f : 𝓢(ℝ, ℂ)) {J m : ℕ}
    (hJ : 1 ≤ J) (hm : 0 < m) (W v : Fin m → ℝ)
    (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r) (hvU : ∀ r, v r ≤ 4/25)
    (hinj : Function.Injective v)
    (hmatch : ∀ k < 2*m, moment (weight J) (node J) k = moment W v k)
    {L K exactEnergy lowerEnergy : ℝ} (hL : 1 ≤ L) (hK : 0 < K)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0)
    (hunit : (∫ x : ℝ, ‖f x‖^2) = 1)
    (hid : exactEnergy-lowerEnergy = ∫ ξ : ℝ, defectDensity f J m ξ)
    (hlower : 0 ≤ lowerEnergy)
    (htrial : exactEnergy ≤ K*L^3*Real.exp (9*L/2-4*Real.pi*Real.exp L)) :
    (4*Real.pi*Real.exp L-9*L/2-(4*(m : ℝ)+5)*Real.log L+
      Real.log (windowConstant m)-Real.log K)/(4*(m : ℝ)+2) ≤ Real.log (J : ℝ) := by
  apply GRWTSK.NumberTheory.WeilMultiNodeCutoffGrowth.multinode_log_cutoff
    (by linarith : 0 < L) (by exact_mod_cast (show 0 < J from hJ))
    (windowConstant_pos m) hK hlower _ htrial
  rw [hid]
  simpa [GRWTSK.NumberTheory.WeilMultiNodeCutoffGrowth.defectExponent, hunit] using
    window_defect_floor f hJ hm W v hW hv hvU hinj hmatch hL hs

end

end GRWTSK.WeilMultiNodeFourierWindow
