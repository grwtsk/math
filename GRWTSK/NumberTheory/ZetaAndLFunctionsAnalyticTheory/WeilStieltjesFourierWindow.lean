/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesWindowDefect
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilSchurCutoffGrowth
import Mathlib.Analysis.Distribution.SchwartzSpace.Fourier

/-!
# Physical window loss for the Weil gamma approximation

The Fourier transform uses cycles per unit. The argument of the arithmetic
multiplier is the squared angular frequency.
-/

open MeasureTheory FourierTransform
open scoped SchwartzMap FourierTransform

namespace GRWTSK.WeilStieltjesWindowDefect
noncomputable section
private theorem windowL1sq (f : 𝓢(ℝ, ℂ)) {L : ℝ} (hL : 0 < L)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0) :
    (∫ x : ℝ, ‖f x‖)^2 ≤ L * (∫ x : ℝ, ‖f x‖^2) := by
  let S := Set.Icc (-L/2) (L/2)
  let H := ∫ x : ℝ, ‖f x‖
  have h1 : (∫ x in S, ‖f x‖) = H := setIntegral_eq_integral_of_forall_compl_eq_zero
    (fun x hx => by simp [hs x hx])
  have h2 : (∫ x in S, ‖f x‖^2) = ∫ x : ℝ, ‖f x‖^2 :=
    setIntegral_eq_integral_of_forall_compl_eq_zero (fun x hx => by simp [hs x hx])
  have hv : volume.real S = L := by
    dsimp [S]
    rw [Real.volume_real_Icc_of_le (by linarith)]
    ring
  have hdiff : (∫ x in S, (L * ‖f x‖ - H)^2) =
      L^2 * (∫ x : ℝ, ‖f x‖^2) - (2*L*H)*H + L*H^2 := by
    have he (x : ℝ) : (L * ‖f x‖ - H)^2 =
        (L^2 * ‖f x‖^2 - (2*L*H)*‖f x‖) + H^2 := by ring
    simp_rw [he]
    have hA : IntegrableOn (fun x : ℝ => L^2*‖f x‖^2) S :=
      (continuous_const.mul (f.continuous.norm.pow 2)).continuousOn.integrableOn_Icc
    have hB : IntegrableOn (fun x : ℝ => (2*L*H)*‖f x‖) S :=
      (continuous_const.mul f.continuous.norm).continuousOn.integrableOn_Icc
    have hC : IntegrableOn (fun _ : ℝ => H^2) S := continuousOn_const.integrableOn_Icc
    have hAB : IntegrableOn (fun x : ℝ => L^2*‖f x‖^2 - (2*L*H)*‖f x‖) S := hA.sub hB
    rw [integral_add hAB hC, integral_sub hA hB, integral_const_mul,
      integral_const_mul, h1, h2, setIntegral_const, hv, smul_eq_mul]
  have hnn : 0 ≤ ∫ x in S, (L * ‖f x‖ - H)^2 := integral_nonneg fun _ => sq_nonneg _
  rw [hdiff] at hnn
  apply (le_of_mul_le_mul_left (a := L) _ hL)
  change L * H^2 ≤ _
  nlinarith

/-- In Mathlib's cycles-per-unit Fourier normalization, the band corresponding
to physical angular frequencies |t| ≤ 1/L has halfwidth 1/(2πL). -/
theorem low_band_mass (f : 𝓢(ℝ, ℂ)) {L : ℝ} (hL : 0 < L)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0) :
    (∫ ξ in Set.Icc (-(1/(2*Real.pi*L))) (1/(2*Real.pi*L)), ‖𝓕 f ξ‖^2) ≤
      (∫ x : ℝ, ‖f x‖^2) / Real.pi := by
  let a : ℝ := 1/(2*Real.pi*L)
  let N := ∫ x : ℝ, ‖f x‖^2
  have ha : 0 < a := by dsimp [a]; positivity
  have hv : volume.real (Set.Icc (-a) a) = 2*a := by
    rw [Real.volume_real_Icc_of_le (by linarith)]; ring
  have hb (ξ : ℝ) : ‖𝓕 f ξ‖^2 ≤ L * N := by
    have h := SchwartzMap.norm_fourier_apply_le_toLp_one f ξ
    rw [SchwartzMap.norm_toLp_one] at h
    exact (pow_le_pow_left₀ (norm_nonneg _) h 2).trans (windowL1sq f hL hs)
  calc
    _ ≤ ∫ _ξ in Set.Icc (-a) a, L*N := by
      exact setIntegral_mono_on (((𝓕 f).continuous.norm.pow 2).continuousOn.integrableOn_Icc)
        (continuousOn_const.integrableOn_Icc) measurableSet_Icc (fun ξ _ => hb ξ)
    _ = _ := by
      rw [setIntegral_const, hv, smul_eq_mul]
      dsimp [a, N]
      field_simp [Real.pi_ne_zero, hL.ne']

/-- Plancherel and the time support force a fixed fraction of the normalized
frequency energy outside the low band. -/
theorem high_band_mass (f : 𝓢(ℝ, ℂ)) {L : ℝ} (hL : 0 < L)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0) :
    (1 - 1 / Real.pi) * (∫ x : ℝ, ‖f x‖^2) ≤
      ∫ ξ in (Set.Icc (-(1/(2*Real.pi*L))) (1/(2*Real.pi*L)))ᶜ, ‖𝓕 f ξ‖^2 := by
  have h1 := low_band_mass f hL hs
  have h2 := integral_add_compl (μ := volume)
    (f := fun ξ : ℝ => ‖𝓕 f ξ‖^2)
    (measurableSet_Icc (a := -(1/(2*Real.pi*L))) (b := 1/(2*Real.pi*L)))
    ((𝓕 f).memLp 2 volume).norm.integrable_sq
  rw [SchwartzMap.integral_norm_sq_fourier] at h2
  calc
    _ = (∫ x : ℝ, ‖f x‖^2) - (∫ x : ℝ, ‖f x‖^2) / Real.pi := by ring
    _ ≤ _ := by linarith only [h1, h2]

/-- Conversion from the reindexed Stieltjes expression to the printed gamma
series in the variable t (angular frequency). -/
theorem gammaTail_physical (J : ℕ) (t : ℝ) :
    gammaTail J (t^2) = ∑' i, 2*t^2 / (alpha J i * ((alpha J i)^2 + t^2)) := by
  unfold gammaTail
  apply tsum_congr
  intro i
  have ha : 0 < alpha J i := by unfold alpha; positivity
  have hpos : 0 < (alpha J i)^2 + t^2 := by positivity
  unfold weight node kernel
  field_simp [ha.ne', hpos.ne']

/-- The one-node approximation with the physical moment masses a and b.
Here a=mass J and b=firstMoment J. -/
theorem compressedTail_physical {J : ℕ} (hJ : 1 ≤ J) (t : ℝ) :
    compressedTail J (t^2) =
      (2*(mass J)^2 / firstMoment J) * t^2 / (mass J / firstMoment J + t^2) := by
  have ha := mass_pos hJ
  have hb : 0 < firstMoment J := (summable_first hJ).tsum_pos
    (fun i => mul_nonneg (weight_pos J i).le (node_pos J i).le) 0
    (mul_pos (weight_pos J 0) (node_pos J 0))
  unfold compressedTail meanNode kernel
  have hm : 0 < mass J + t^2 * firstMoment J := by positivity
  field_simp [ha.ne', hb.ne', hm.ne']

private theorem gamma_bound {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    gammaTail J x - compressedTail J x ≤ 2 * mass J * x := by
  have hs : Summable (fun i => 2*weight J i * kernel x (node J i)) := by
    apply Summable.of_nonneg_of_le
      (fun i => mul_nonneg (by have := weight_pos J i; positivity) (kernel_nonneg hx (node_pos J i).le))
      (fun i => mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
        (by have := weight_pos J i; positivity))
      (((summable_weight hJ).mul_left 2).mul_right x)
  have hb := hs.tsum_le_tsum
      (fun i => mul_le_mul_of_nonneg_left (kernel_le_frequency hx (node_pos J i).le)
        (by have := weight_pos J i; positivity : 0 ≤ 2*weight J i))
      (((summable_weight hJ).mul_left 2).mul_right x)
  have hc : 0 ≤ compressedTail J x := mul_nonneg (by have := mass_pos hJ; positivity)
    (kernel_nonneg hx (mean_bounds hJ).1)
  rw [tsum_mul_right, tsum_mul_left] at hb
  change gammaTail J x ≤ 2*mass J*x at hb
  linarith

/-- Defect density in the cycles-per-unit frequency variable used by Mathlib. -/
def defectDensity (f : 𝓢(ℝ, ℂ)) (J : ℕ) (ξ : ℝ) : ℝ :=
  (gammaTail J ((2*Real.pi*ξ)^2) - compressedTail J ((2*Real.pi*ξ)^2)) * ‖𝓕 f ξ‖^2

private theorem density_nn (f : 𝓢(ℝ, ℂ)) {J : ℕ} (hJ : 1 ≤ J) (ξ : ℝ) :
    0 ≤ defectDensity f J ξ := by
  apply mul_nonneg _ (sq_nonneg _)
  rw [gammaTail_sub_compressed hJ (sq_nonneg _)]
  exact tsum_nonneg fun i => atomDefect_nonneg (weight_pos J i).le (node_pos J i).le (sq_nonneg _)

private theorem weighted_square_bound {d a n b : ℝ} (hd : d ≤ a) (hn : 0 ≤ n)
    (hb : n ≤ b) (ha : 0 ≤ a) : d*n^2 ≤ a*n*b := by
  calc
    _ ≤ a*n^2 := mul_le_mul_of_nonneg_right hd (sq_nonneg n)
    _ = a*n*n := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left hb (mul_nonneg ha hn)

private theorem density_measurable (f : 𝓢(ℝ, ℂ)) (J : ℕ) :
    Measurable (defectDensity f J) := by
  unfold defectDensity gammaTail compressedTail kernel
  fun_prop

set_option maxHeartbeats 1500000 in
private theorem density_integrable (f : 𝓢(ℝ, ℂ)) {J : ℕ} (hJ : 1 ≤ J) :
    Integrable (defectDensity f J) := by
  let K : ℝ := 2 * mass J * (2*Real.pi)^2 * ‖f.toLp 1‖
  have hg := ((𝓕 f).integrable_pow_mul volume 2).const_mul K
  apply hg.mono'
  · exact (density_measurable f J).aestronglyMeasurable
  · filter_upwards with ξ
    rw [Real.norm_eq_abs, abs_of_nonneg (density_nn f hJ ξ)]
    unfold defectDensity
    have hA : 0 ≤ 2 * mass J * (2*Real.pi*ξ)^2 :=
      mul_nonneg (mul_nonneg (by norm_num) (mass_pos hJ).le) (sq_nonneg _)
    apply (weighted_square_bound (gamma_bound hJ (sq_nonneg (2*Real.pi*ξ)))
      (norm_nonneg (𝓕 f ξ)) (SchwartzMap.norm_fourier_apply_le_toLp_one f ξ) hA).trans_eq
    change 2*mass J*(2*Real.pi*ξ)^2*‖𝓕 f ξ‖*‖f.toLp 1‖ =
      (2*mass J*(2*Real.pi)^2*‖f.toLp 1‖) * (‖ξ‖^2*‖𝓕 f ξ‖)
    rw [Real.norm_eq_abs, sq_abs]
    ring

/-- A support-dependent lower bound for the integrated gamma compression loss
on every compactly supported Schwartz test. -/
theorem window_defect_floor (f : 𝓢(ℝ, ℂ)) {J : ℕ} (hJ : 1 ≤ J) {L : ℝ} (hL : 1 ≤ L)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0) :
    (1 - 1/Real.pi) * (25 / (512 * 288^2)) / (L * (J:ℝ))^6 *
      (∫ x : ℝ, ‖f x‖^2) ≤ ∫ ξ : ℝ, defectDensity f J ξ := by
  have hLp : 0 < L := by linarith
  have hJp : 0 < (J:ℝ) := by exact_mod_cast (show 0 < J from hJ)
  let a : ℝ := 1/(2*Real.pi*L)
  let S := Set.Icc (-a) a
  let c : ℝ := 25 / (512 * 288^2) * (L⁻¹^2)^3 / (J:ℝ)^6
  have hc : 0 ≤ c := by dsimp [c]; positivity
  have hflat : ∀ ξ ∈ Sᶜ, c ≤ gammaTail J ((2*Real.pi*ξ)^2) - compressedTail J ((2*Real.pi*ξ)^2) := by
    intro ξ hξ
    apply separated_gamma_floor hJ (sq_nonneg _) _ _
    · have hi : 0 ≤ L⁻¹ := by positivity
      have hi' : L⁻¹ ≤ 1 := by simpa using inv_anti₀ (show (0:ℝ)<1 by norm_num) hL
      nlinarith [mul_nonneg hi (sub_nonneg.mpr hi')]
    · have hξ' : ¬ (-a ≤ ξ ∧ ξ ≤ a) := hξ
      have hp : 0 < 2 * Real.pi := by positivity
      have hae : 2*Real.pi*a = L⁻¹ := by dsimp [a]; field_simp [hLp.ne', Real.pi_ne_zero]
      by_cases hd : ξ < -a
      · have h' := mul_lt_mul_of_pos_left hd hp
        have hh : L⁻¹ ≤ -(2*Real.pi*ξ) := by linarith
        simpa only [even_two.neg_pow] using pow_le_pow_left₀ (by positivity : 0 ≤ L⁻¹) hh 2
      · have hh : a ≤ ξ := by
          by_contra! h
          exact hξ' ⟨le_of_not_gt hd, h.le⟩
        have hh' : L⁻¹ ≤ 2*Real.pi*ξ := by rw [← hae]; exact mul_le_mul_of_nonneg_left hh hp.le
        exact pow_le_pow_left₀ (by positivity) hh' 2
  have hD := density_integrable f hJ
  have hcomp : ∫ ξ in Sᶜ, defectDensity f J ξ ≤ ∫ ξ, defectDensity f J ξ := by
    have he := integral_add_compl (s := S) measurableSet_Icc hD
    linarith [show 0 ≤ ∫ ξ in S, defectDensity f J ξ from integral_nonneg (density_nn f hJ)]
  calc
    _ = c * ((1-1/Real.pi)*(∫ x:ℝ, ‖f x‖^2)) := by
      dsimp [c]
      field_simp [hLp.ne', hJp.ne', Real.pi_ne_zero]
    _ ≤ c * (∫ ξ in Sᶜ, ‖𝓕 f ξ‖^2) :=
      mul_le_mul_of_nonneg_left (high_band_mass f hLp hs) hc
    _ = ∫ ξ in Sᶜ, c * ‖𝓕 f ξ‖^2 := (integral_const_mul _ _).symm
    _ ≤ ∫ ξ in Sᶜ, defectDensity f J ξ := by
      apply setIntegral_mono_on (((𝓕 f).memLp 2 volume).norm.integrable_sq.const_mul c).integrableOn
        hD.integrableOn measurableSet_Icc.compl
      exact fun ξ hξ => mul_le_mul_of_nonneg_right (hflat ξ hξ) (sq_nonneg _)
    _ ≤ _ := hcomp
/-- On a norm-one supported trial column, only the explicit-formula
identification of the signed energy difference and the prolate upper bound
are inputs. The support-dependent defect is derived above for this column. -/
theorem trial_log_cutoff (f : 𝓢(ℝ, ℂ)) {J : ℕ} (hJ : 1 ≤ J)
    {L K exactEnergy lowerEnergy : ℝ} (hL : 1 ≤ L) (hK : 0 < K)
    (hs : ∀ x, x ∉ Set.Icc (-L/2) (L/2) → f x = 0)
    (hunit : (∫ x : ℝ, ‖f x‖^2) = 1)
    (hid : exactEnergy - lowerEnergy = ∫ ξ : ℝ, defectDensity f J ξ)
    (hnn : 0 ≤ lowerEnergy)
    (htrial : exactEnergy ≤ K * L^3 * Real.exp (9*L/2-4*Real.pi*Real.exp L)) :
    (2*Real.pi/3)*Real.exp L - 3*L/4 - 3*Real.log L/2 +
      (Real.log ((1-1/Real.pi)*(25/(512*288^2))) - Real.log K)/6 ≤ Real.log (J:ℝ) := by
  have hpos : 0 < (1-1/Real.pi)*(25/(512*288^2)) := by
    have hp : 1 < Real.pi := by linarith [Real.pi_gt_three]
    have hp' : (1:ℝ)/Real.pi < 1 := (div_lt_one Real.pi_pos).2 hp
    exact mul_pos (sub_pos.mpr hp') (by norm_num)
  apply GRWTSK.NumberTheory.WeilSchurCutoffGrowth.log_cutoff_of_trial
    (by linarith : 0<L) (by exact_mod_cast (show 0 < J from hJ)) hpos hK hnn _ htrial
  rw [hid]
  simpa [hunit] using window_defect_floor f hJ hL hs

end
end GRWTSK.WeilStieltjesWindowDefect
