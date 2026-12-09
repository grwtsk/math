import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic

/-!
# Herglotz kernel differentiation and positivity

Authors: grwtsk contributors

Direct formalization of the kernel calculations in Section 7.1 of
`radial_differentiation_across_dimensions.pdf` (7 December 2026).
The integral and its derivative are constructed for an actual finite measure
supported almost everywhere on the unit circle. Boundary divergence retains
the quantitative local mass hypothesis explicitly.
-/

namespace GRWTSK.Radial.Herglotz

noncomputable section

open MeasureTheory Filter Set Metric
open scoped Topology

def herglotzKernel (ξ z : ℂ) : ℂ := (ξ + z) / (ξ - z)

theorem herglotzKernel_hasDerivAt (ξ z : ℂ) (hne : ξ - z ≠ 0) :
    HasDerivAt (herglotzKernel ξ) (2 * ξ / (ξ - z) ^ 2) z := by
  have hd := ((hasDerivAt_const z ξ).add (hasDerivAt_id z)).div
    ((hasDerivAt_const z ξ).sub (hasDerivAt_id z)) hne
  convert! hd using 1
  dsimp [herglotzKernel]
  ring

theorem herglotzKernel_real (ξ z : ℂ) :
    (herglotzKernel ξ z).re =
      (Complex.normSq ξ - Complex.normSq z) / Complex.normSq (ξ - z) := by
  simp only [herglotzKernel, Complex.div_re, Complex.add_re, Complex.add_im,
    Complex.sub_re, Complex.sub_im, Complex.normSq_apply]
  ring

theorem herglotzKernel_real_pos (ξ z : ℂ) (hξ : ‖ξ‖ = 1) (hz : ‖z‖ < 1) :
    0 < (herglotzKernel ξ z).re := by
  have hne : ξ - z ≠ 0 := by
    intro h
    have heq := sub_eq_zero.mp h
    rw [← heq, hξ] at hz
    exact lt_irrefl _ hz
  rw [herglotzKernel_real, ← Complex.sq_norm, ← Complex.sq_norm,
    ← Complex.sq_norm, hξ]
  apply div_pos
  · nlinarith [norm_nonneg z]
  · exact sq_pos_of_pos (norm_pos_iff.mpr hne)

theorem herglotzKernel_norm_le (ξ z : ℂ) (hξ : ‖ξ‖ = 1) (hz : ‖z‖ < 1) :
    ‖herglotzKernel ξ z‖ ≤ (1 + ‖z‖) / (1 - ‖z‖) := by
  rw [herglotzKernel, norm_div]
  apply div_le_div₀ (by positivity)
  · simpa only [hξ] using norm_add_le ξ z
  · linarith
  · simpa only [hξ] using norm_sub_norm_le ξ z

theorem herglotzKernel_derivative_norm_le (ξ z : ℂ) (hξ : ‖ξ‖ = 1)
    {R : ℝ} (hz : ‖z‖ ≤ R) (hR : R < 1) :
    ‖2 * ξ / (ξ - z) ^ 2‖ ≤ 2 / (1 - R) ^ 2 := by
  have hlow : 1 - R ≤ ‖ξ - z‖ := by
    have h := norm_sub_norm_le ξ z
    rw [hξ] at h
    linarith
  have hpos : 0 < 1 - R := by linarith
  rw [norm_div, norm_mul, norm_pow, hξ]
  have htwo : ‖(2 : ℂ)‖ = 2 := by norm_num
  rw [htwo, mul_one]
  apply div_le_div₀ (by norm_num) le_rfl (sq_pos_of_pos hpos)
  nlinarith [norm_nonneg (ξ - z)]

/-- The actual Bochner Herglotz integral, with the integral's totalized
convention. Theorems below supply finite-measure, support and domain assumptions
before asserting integrability or analyticity. -/
def herglotzIntegral (μ : Measure ℂ) (z : ℂ) : ℂ :=
  ∫ ξ, herglotzKernel ξ z ∂μ

theorem integrable_herglotzKernel (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1) (z : ℂ) (hz : ‖z‖ < 1) :
    Integrable (fun ξ => herglotzKernel ξ z) μ := by
  apply Integrable.of_bound (C := (1 + ‖z‖) / (1 - ‖z‖))
  · apply Measurable.aestronglyMeasurable
    unfold herglotzKernel
    fun_prop
  · exact hcircle.mono fun ξ hξ => herglotzKernel_norm_le ξ z hξ hz

/-- The actual derivative-under-integral theorem, with the uniform interior
dominating bound proved from the unit-circle support assumption. -/
theorem herglotzIntegral_hasDerivAt (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1) (z : ℂ) (hz : ‖z‖ < 1) :
    HasDerivAt (herglotzIntegral μ) (∫ ξ, 2 * ξ / (ξ - z) ^ 2 ∂μ) z := by
  let R : ℝ := (‖z‖ + 1) / 2
  have hzR : ‖z‖ < R := by dsimp [R]; linarith
  have hR : R < 1 := by dsimp [R]; linarith
  have hmem : ball (0 : ℂ) R ∈ 𝓝 z := isOpen_ball.mem_nhds (by simpa using hzR)
  have h := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (μ := μ) (F := fun w ξ => herglotzKernel ξ w)
    (F' := fun w ξ => 2 * ξ / (ξ - w) ^ 2)
    (bound := fun _ => 2 / (1 - R) ^ 2) hmem
  apply (h ?_ (integrable_herglotzKernel μ hcircle z hz) ?_ ?_
    (integrable_const _) ?_).2
  · exact Filter.Eventually.of_forall fun w => by
      apply Measurable.aestronglyMeasurable
      unfold herglotzKernel
      fun_prop
  · apply Measurable.aestronglyMeasurable
    fun_prop
  · filter_upwards [hcircle] with ξ hξ
    intro w hw
    apply herglotzKernel_derivative_norm_le ξ w hξ _ hR
    exact le_of_lt (by simpa using hw)
  · filter_upwards [hcircle] with ξ hξ
    intro w hw
    apply herglotzKernel_hasDerivAt
    intro heq
    have hnorm : ‖w‖ < R := by simpa using hw
    rw [← sub_eq_zero.mp heq, hξ] at hnorm
    linarith

theorem herglotzIntegral_analyticOnNhd (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1) :
    AnalyticOnNhd ℂ (herglotzIntegral μ) (ball 0 1) := by
  apply DifferentiableOn.analyticOnNhd _ isOpen_ball
  intro z hz
  exact (herglotzIntegral_hasDerivAt μ hcircle z (by simpa using hz)).differentiableAt.differentiableWithinAt

theorem herglotzIntegral_real_nonneg (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1) (z : ℂ) (hz : ‖z‖ < 1) :
    0 ≤ (herglotzIntegral μ z).re := by
  change 0 ≤ (∫ ξ, herglotzKernel ξ z ∂μ).re
  have hre : (∫ ξ, (herglotzKernel ξ z).re ∂μ) =
      (∫ ξ, herglotzKernel ξ z ∂μ).re := by
    simpa using! (integral_re (integrable_herglotzKernel μ hcircle z hz))
  rw [← hre]
  exact integral_nonneg_of_ae (hcircle.mono fun ξ hξ =>
    (herglotzKernel_real_pos ξ z hξ hz).le)

/-- A positive lower bound on the Poisson kernel on a boundary cap. -/
theorem herglotzKernel_radial_cap_lower (ξ ζ : ℂ) (hξ : ‖ξ‖ = 1) (hζ : ‖ζ‖ = 1)
    (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (hcap : ‖ζ - ξ‖ ≤ 1 - r) :
    1 / (4 * (1 - r)) ≤ (herglotzKernel ζ (r • ξ)).re := by
  have hδ : 0 < 1 - r := by linarith
  have hnorm : ‖r • ξ‖ = r := by simp [hξ, Real.norm_eq_abs, abs_of_nonneg hr0]
  have hne : ζ - r • ξ ≠ 0 := by
    intro he
    have hh := congrArg norm (sub_eq_zero.mp he)
    rw [hζ, hnorm] at hh
    linarith
  have hsplit : ζ - r • ξ = (ζ - ξ) + (1 - r : ℝ) • ξ := by
    rw [sub_smul, one_smul]
    abel
  have hup : ‖ζ - r • ξ‖ ≤ 2 * (1 - r) := by
    rw [hsplit]
    calc
      ‖ζ - ξ + (1 - r : ℝ) • ξ‖ ≤ ‖ζ - ξ‖ + ‖(1 - r : ℝ) • ξ‖ := norm_add_le _ _
      _ ≤ (1 - r) + (1 - r) := by
        have hscale : ‖(1 - r : ℝ) • ξ‖ = 1 - r := by
          rw [norm_smul, hξ, Real.norm_eq_abs, abs_of_nonneg hδ.le, mul_one]
        rw [hscale]
        exact add_le_add hcap le_rfl
      _ = _ := by ring
  rw [herglotzKernel_real, ← Complex.sq_norm, ← Complex.sq_norm,
    ← Complex.sq_norm, hζ, hnorm]
  calc
    1 / (4 * (1 - r)) = (1 - r) / (2 * (1 - r)) ^ 2 := by field_simp; ring
    _ ≤ (1 ^ 2 - r ^ 2) / ‖ζ - r • ξ‖ ^ 2 := by
      apply div_le_div₀
      · nlinarith
      · nlinarith
      · exact sq_pos_of_pos (norm_pos_iff.mpr hne)
      · nlinarith [norm_nonneg (ζ - r • ξ)]

/-- A local boundary mass lower bound turns into an actual Herglotz lower bound.
The Cantor-measure regularity estimate can be supplied independently. -/
theorem herglotzIntegral_radial_mass_lower (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ζ ∂μ, ‖ζ‖ = 1) (ξ : ℂ) (hξ : ‖ξ‖ = 1)
    (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) :
    μ.real (closedBall ξ (1 - r)) / (4 * (1 - r)) ≤
      (herglotzIntegral μ (r • ξ)).re := by
  have hz : ‖r • ξ‖ < 1 := by
    simpa [norm_smul, hξ, Real.norm_eq_abs, abs_of_nonneg hr0] using hr1
  have hfi := (integrable_herglotzKernel μ hcircle (r • ξ) hz).re
  have hn : 0 ≤ᵐ[μ] (fun ζ => (herglotzKernel ζ (r • ξ)).re) :=
    hcircle.mono fun ζ hζ => (herglotzKernel_real_pos ζ _ hζ hz).le
  have hlow : ∀ᵐ ζ ∂μ.restrict (closedBall ξ (1 - r)),
      1 / (4 * (1 - r)) ≤ (herglotzKernel ζ (r • ξ)).re := by
    filter_upwards [ae_restrict_of_ae hcircle, ae_restrict_mem measurableSet_closedBall]
      with ζ hζ hcap
    exact herglotzKernel_radial_cap_lower ξ ζ hξ hζ r hr0 hr1
      (by simpa [mem_closedBall, dist_eq_norm] using hcap)
  have hle := integral_mono_ae (integrable_const (1 / (4 * (1 - r))))
    hfi.integrableOn hlow
  have hsub := integral_mono_measure
    (μ := μ.restrict (closedBall ξ (1 - r))) (ν := μ) Measure.restrict_le_self hn hfi
  have hre : (∫ ζ, (herglotzKernel ζ (r • ξ)).re ∂μ) =
      (∫ ζ, herglotzKernel ζ (r • ξ) ∂μ).re := by
    simpa using! (integral_re (integrable_herglotzKernel μ hcircle (r • ξ) hz))
  simpa [herglotzIntegral, integral_const, Measure.real, smul_eq_mul, div_eq_mul_inv]
    using hle.trans (hsub.trans_eq hre)

/-- A lower mass exponent strictly below one forces radial blow-up.  The
parameter `δ` is the distance `1-r` from the unit circle, so `δ ↓ 0` is exactly
the usual radial approach `r ↑ 1`. -/
theorem herglotzIntegral_real_tendsto_atTop_of_mass_lower
    (μ : Measure ℂ) [IsFiniteMeasure μ] (hcircle : ∀ᵐ ζ ∂μ, ‖ζ‖ = 1)
    (ξ : ℂ) (hξ : ‖ξ‖ = 1) {K α : ℝ} (hK : 0 < K) (hα : α < 1)
    (hmass : ∀ᶠ δ : ℝ in 𝓝[>] 0, K * δ ^ α ≤ μ.real (closedBall ξ δ)) :
    Tendsto (fun δ : ℝ => (herglotzIntegral μ ((1 - δ) • ξ)).re)
      (𝓝[>] 0) atTop := by
  have hp : Tendsto (fun δ : ℝ => (K / 4) * δ ^ (α - 1)) (𝓝[>] 0) atTop :=
    (tendsto_rpow_neg_nhdsGT_zero (by linarith : α - 1 < 0)).const_mul_atTop
      (by positivity : 0 < K / 4)
  apply tendsto_atTop_mono' (𝓝[>] 0) _ hp
  have hsmall : ∀ᶠ δ : ℝ in 𝓝[>] 0, δ < 1 :=
    (eventually_lt_nhds (show (0 : ℝ) < 1 by norm_num)).filter_mono nhdsWithin_le_nhds
  filter_upwards [hmass, self_mem_nhdsWithin, hsmall] with δ hm hδ hs
  have hδpos : 0 < δ := hδ
  calc
    K / 4 * δ ^ (α - 1) = K * δ ^ α / (4 * δ) := by
      rw [Real.rpow_sub_one hδpos.ne']
      ring
    _ ≤ μ.real (closedBall ξ δ) / (4 * δ) :=
      div_le_div_of_nonneg_right hm (by positivity)
    _ ≤ (herglotzIntegral μ ((1 - δ) • ξ)).re := by
      simpa only [sub_sub_cancel] using
        herglotzIntegral_radial_mass_lower μ hcircle ξ hξ (1 - δ)
          (by linarith) (by linarith)

/-- The negative exponential of the actual integral. The subsequent theorems
prove holomorphy and a unit bound on the disk under explicit finite-measure and
unit-circle support hypotheses. -/
def singularExponential (μ : Measure ℂ) (z : ℂ) : ℂ :=
  Complex.exp (-herglotzIntegral μ z)

theorem singularExponential_ne_zero (μ : Measure ℂ) (z : ℂ) :
    singularExponential μ z ≠ 0 := Complex.exp_ne_zero _

theorem singularExponential_norm_le_one (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ζ ∂μ, ‖ζ‖ = 1) (z : ℂ) (hz : ‖z‖ < 1) :
    ‖singularExponential μ z‖ ≤ 1 := by
  rw [singularExponential, Complex.norm_exp, Complex.neg_re]
  exact Real.exp_le_one_iff.mpr (neg_nonpos.mpr (herglotzIntegral_real_nonneg μ hcircle z hz))

theorem singularExponential_analyticOnNhd (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ζ ∂μ, ‖ζ‖ = 1) :
    AnalyticOnNhd ℂ (singularExponential μ) (ball 0 1) := by
  intro z hz
  exact ((herglotzIntegral_analyticOnNhd μ hcircle z hz).neg).cexp'

/-- At each point satisfying the lower mass condition, the bounded nonzero
analytic function has radial limit zero. -/
theorem singularExponential_tendsto_zero_of_mass_lower
    (μ : Measure ℂ) [IsFiniteMeasure μ] (hcircle : ∀ᵐ ζ ∂μ, ‖ζ‖ = 1)
    (ξ : ℂ) (hξ : ‖ξ‖ = 1) {K α : ℝ} (hK : 0 < K) (hα : α < 1)
    (hmass : ∀ᶠ δ : ℝ in 𝓝[>] 0, K * δ ^ α ≤ μ.real (closedBall ξ δ)) :
    Tendsto (fun δ : ℝ => singularExponential μ ((1 - δ) • ξ))
      (𝓝[>] 0) (𝓝 0) := by
  apply tendsto_zero_iff_norm_tendsto_zero.mpr
  have hr := herglotzIntegral_real_tendsto_atTop_of_mass_lower μ hcircle ξ hξ hK hα hmass
  have he := Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp hr)
  simpa only [singularExponential, Complex.norm_exp, Complex.neg_re] using! he

/-- A quantitative gap from the measure supplies integrability even outside
the disk; the integral itself gives the continuation. -/
theorem integrable_herglotzKernel_of_separation (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1) (z : ℂ) {d : ℝ} (hd : 0 < d)
    (hgap : ∀ᵐ ξ ∂μ, d ≤ ‖ξ - z‖) :
    Integrable (fun ξ => herglotzKernel ξ z) μ := by
  apply Integrable.of_bound (C := (1 + ‖z‖) / d)
  · apply Measurable.aestronglyMeasurable
    unfold herglotzKernel
    fun_prop
  · filter_upwards [hcircle, hgap] with ξ hξ hg
    rw [herglotzKernel, norm_div]
    exact div_le_div₀ (by positivity)
      (by simpa only [hξ] using norm_add_le ξ z) hd hg

theorem herglotzIntegral_hasDerivAt_of_separation (μ : Measure ℂ) [IsFiniteMeasure μ]
    (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1) (z : ℂ) {d : ℝ} (hd : 0 < d)
    (hgap : ∀ᵐ ξ ∂μ, d ≤ ‖ξ - z‖) :
    HasDerivAt (herglotzIntegral μ) (∫ ξ, 2 * ξ / (ξ - z) ^ 2 ∂μ) z := by
  have hhalf : 0 < d / 2 := by positivity
  have hlocal : ∀ᵐ ξ ∂μ, ∀ w ∈ ball z (d / 2), d / 2 ≤ ‖ξ - w‖ := by
    filter_upwards [hgap] with ξ hξ
    intro w hw
    have hw' : ‖w - z‖ < d / 2 := by simpa [mem_ball, dist_eq_norm] using hw
    have ht := norm_add_le (ξ - w) (w - z)
    rw [sub_add_sub_cancel] at ht
    linarith
  have h := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (μ := μ) (F := fun w ξ => herglotzKernel ξ w)
    (F' := fun w ξ => 2 * ξ / (ξ - w) ^ 2)
    (bound := fun _ => 2 / (d / 2) ^ 2) (ball_mem_nhds z hhalf)
  apply (h ?_ (integrable_herglotzKernel_of_separation μ hcircle z hd hgap) ?_ ?_
    (integrable_const _) ?_).2
  · exact Filter.Eventually.of_forall fun w => by
      apply Measurable.aestronglyMeasurable
      unfold herglotzKernel
      fun_prop
  · apply Measurable.aestronglyMeasurable
    fun_prop
  · filter_upwards [hcircle, hlocal] with ξ hξ hg
    intro w hw
    rw [norm_div, norm_mul, norm_pow, hξ]
    have htwo : ‖(2 : ℂ)‖ = 2 := by norm_num
    rw [htwo, mul_one]
    apply div_le_div₀ (by norm_num) le_rfl (sq_pos_of_pos hhalf)
    nlinarith [hg w hw, norm_nonneg (ξ - w)]
  · filter_upwards [hlocal] with ξ hg
    intro w hw
    apply herglotzKernel_hasDerivAt
    exact norm_pos_iff.mp (lt_of_lt_of_le hhalf (hg w hw))

/-- A closed support gives a genuine holomorphic continuation on its whole
complement, using the same integral and no assumed extension. -/
theorem herglotzIntegral_analyticOnNhd_compl_support
    (μ : Measure ℂ) [IsFiniteMeasure μ] (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1)
    {C : Set ℂ} (hC : IsClosed C) (hsupport : ∀ᵐ ξ ∂μ, ξ ∈ C) :
    AnalyticOnNhd ℂ (herglotzIntegral μ) Cᶜ := by
  apply DifferentiableOn.analyticOnNhd _ hC.isOpen_compl
  intro z hz
  obtain ⟨d, hd, hball⟩ := Metric.isOpen_iff.mp hC.isOpen_compl z hz
  apply (herglotzIntegral_hasDerivAt_of_separation μ hcircle z hd _).differentiableAt.differentiableWithinAt
  filter_upwards [hsupport] with ξ hξ
  apply le_of_not_gt
  intro hlt
  exact (hball (by simpa [mem_ball, dist_eq_norm] using hlt)) hξ

theorem herglotzIntegral_real_eq_zero_on_circle_of_separation
    (μ : Measure ℂ) [IsFiniteMeasure μ] (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1)
    (z : ℂ) (hz : ‖z‖ = 1) {d : ℝ} (hd : 0 < d)
    (hgap : ∀ᵐ ξ ∂μ, d ≤ ‖ξ - z‖) :
    (herglotzIntegral μ z).re = 0 := by
  have hre : (∫ ξ, (herglotzKernel ξ z).re ∂μ) =
      (∫ ξ, herglotzKernel ξ z ∂μ).re := by
    simpa using! (integral_re (integrable_herglotzKernel_of_separation μ hcircle z hd hgap))
  rw [herglotzIntegral, ← hre]
  apply integral_eq_zero_of_ae
  filter_upwards [hcircle] with ξ hξ
  rw [herglotzKernel_real, ← Complex.sq_norm, ← Complex.sq_norm, hξ, hz]
  simp

theorem singularExponential_norm_eq_one_on_circle_of_separation
    (μ : Measure ℂ) [IsFiniteMeasure μ] (hcircle : ∀ᵐ ξ ∂μ, ‖ξ‖ = 1)
    (z : ℂ) (hz : ‖z‖ = 1) {d : ℝ} (hd : 0 < d)
    (hgap : ∀ᵐ ξ ∂μ, d ≤ ‖ξ - z‖) :
    ‖singularExponential μ z‖ = 1 := by
  rw [singularExponential, Complex.norm_exp, Complex.neg_re,
    herglotzIntegral_real_eq_zero_on_circle_of_separation μ hcircle z hz hd hgap,
    neg_zero, Real.exp_zero]


end

end GRWTSK.Radial.Herglotz
