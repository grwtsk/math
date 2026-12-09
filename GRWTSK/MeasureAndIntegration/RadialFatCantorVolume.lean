/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.MeasureAndIntegration.RadialFatCantorRadialization
import GRWTSK.MeasureAndIntegration.RadialDistanceAtDensityOne
import Mathlib.MeasureTheory.Constructions.HaarToSphere

/-!
# Polar volume and the density-one pole of the radial fat Cantor set

Section 9.5 of `radial_differentiation_across_dimensions.pdf`. The volume
arguments use actual finite-dimensional Haar polar integration. They are not
assertions about a nonexistent infinite-dimensional Lebesgue volume.

The pole has density one and the distance function has zero Fréchet derivative
there and at almost every topological-boundary point. The density-one-half
claim for positive-radius deleted-gap endpoint spheres is not formalized here;
it requires a separate local measure transport argument near those spheres.
-/

namespace GRWTSK.RadialDifferentiation.FatCantorVolume

open Set Filter MeasureTheory MeasureTheory.Measure Metric TopologicalSpace
open scoped Topology ENNReal
open FatCantorRadialization EssentialBoundary

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Nontrivial E]
  [MeasurableSpace E] [BorelSpace E] [FiniteDimensional ℝ E]
  (μ : Measure E) [IsAddHaarMeasure μ]

/-- Polar integration for a measurable set of strictly positive radii. -/
theorem volume_real_radialize_of_positive {S : Set ℝ} (hS : MeasurableSet S)
    (hpositive : S ⊆ Ioi 0) :
    μ.real (radialize (E := E) S) =
      (Module.finrank ℝ E : ℝ) * μ.real (ball 0 1) *
        ∫ t in S, t ^ (Module.finrank ℝ E - 1) := by
  have hpre : (radialize (E := E) S).indicator (fun _ : E ↦ (1 : ℝ)) =
      (fun x : E ↦ S.indicator (fun _ : ℝ ↦ (1 : ℝ)) ‖x‖) := by
    funext x
    by_cases hx : ‖x‖ ∈ S <;> simp [radialize, hx]
  have hweight : (fun t : ℝ ↦ t ^ (Module.finrank ℝ E - 1) •
      S.indicator (fun _ : ℝ ↦ (1 : ℝ)) t) =
      S.indicator (fun t : ℝ ↦ t ^ (Module.finrank ℝ E - 1)) := by
    funext t
    by_cases ht : t ∈ S <;> simp [ht]
  have hmeasure : MeasurableSet (radialize (E := E) S) := hS.preimage measurable_norm
  calc
    μ.real (radialize (E := E) S) =
        ∫ x, (radialize (E := E) S).indicator (fun _ : E ↦ (1 : ℝ)) x ∂μ := by
      rw [integral_indicator_const 1 hmeasure]
      simp
    _ = ∫ x, S.indicator (fun _ : ℝ ↦ (1 : ℝ)) ‖x‖ ∂μ := by rw [hpre]
    _ = _ := by
      rw [integral_fun_norm_addHaar μ, hweight, setIntegral_indicator hS,
        inter_eq_self_of_subset_right hpositive]
      simp only [smul_eq_mul, nsmul_eq_mul]
      ring

/-- The report's polar volume formula for the concrete radial Smith–Volterra set. -/
theorem volume_real_fatRadialSet :
    μ.real (fatRadialSet : Set E) =
      (Module.finrank ℝ E : ℝ) * μ.real (ball (0 : E) 1) *
        ∫ t in SmithVolterraCantor.cantorSet, t ^ (Module.finrank ℝ E - 1) := by
  have hpre : (fatRadialSet : Set E).indicator (fun _ : E ↦ (1 : ℝ)) =
      (fun x : E ↦ SmithVolterraCantor.cantorSet.indicator
        (fun _ : ℝ ↦ (1 : ℝ)) ‖x‖) := by
    funext x
    by_cases hx : ‖x‖ ∈ SmithVolterraCantor.cantorSet <;> simp [fatRadialSet, radialize, hx]
  have hweight : (fun t : ℝ ↦ t ^ (Module.finrank ℝ E - 1) •
      SmithVolterraCantor.cantorSet.indicator (fun _ : ℝ ↦ (1 : ℝ)) t) =
      SmithVolterraCantor.cantorSet.indicator
        (fun t : ℝ ↦ t ^ (Module.finrank ℝ E - 1)) := by
    funext t
    by_cases ht : t ∈ SmithVolterraCantor.cantorSet <;> simp [ht]
  have hset : Ioi (0 : ℝ) ∩ SmithVolterraCantor.cantorSet =ᵐ[volume]
      SmithVolterraCantor.cantorSet := by
    have hne : ∀ᵐ t : ℝ ∂volume, t ≠ 0 := by simp [ae_iff]
    filter_upwards [hne] with t ht
    apply propext
    constructor
    · exact fun h ↦ h.2
    · intro h
      exact ⟨lt_of_le_of_ne (SmithVolterraCantor.cantorSet_subset_unitInterval h).1 ht.symm, h⟩
  calc
    μ.real (fatRadialSet : Set E) =
        ∫ x, (fatRadialSet : Set E).indicator (fun _ : E ↦ (1 : ℝ)) x ∂μ := by
      rw [integral_indicator_const 1 isClosed_fatRadialSet.measurableSet]
      simp
    _ = _ := by
      rw [hpre, integral_fun_norm_addHaar μ, hweight,
        setIntegral_indicator SmithVolterraCantor.isClosed_cantorSet.measurableSet,
        setIntegral_congr_set hset]
      simp only [smul_eq_mul, nsmul_eq_mul]
      ring

def missingRadii (r : ℝ) : Set ℝ := Ioo 0 r \ SmithVolterraCantor.cantorSet

theorem measurableSet_missingRadii (r : ℝ) : MeasurableSet (missingRadii r) :=
  measurableSet_Ioo.diff SmithVolterraCantor.isClosed_cantorSet.measurableSet

theorem missingRadii_subset_Icc (r : ℝ) : missingRadii r ⊆ Icc 0 r := by
  rintro t ⟨⟨ht0, htr⟩, _⟩
  exact ⟨ht0.le, htr.le⟩

/-- The actual one-dimensional missing length near the pole has a quadratic bound. -/
theorem missingRadii_real_le {r : ℝ} (hr : 0 < r) (hrone : r ≤ 1) :
    volume.real (missingRadii r) ≤ 8 * r ^ 2 := by
  have herror := SmithVolterraCantor.right_density_error_of_leftEndpoint
    (SmithVolterraCantor.zero_mem_leftEndpoints 0) hr
    (by simpa only [FatCantorStages.componentLength_zero] using hrone)
  rw [SmithVolterraCantor.interval_ratio_error_eq_missing
    SmithVolterraCantor.isClosed_cantorSet.measurableSet hr
    (by simpa only [zero_add, sub_zero] using Real.volume_real_Icc_of_le hr.le)] at herror
  have hmissing : volume.real (Icc 0 r \ SmithVolterraCantor.cantorSet) ≤ 8 * r ^ 2 := by
    have h := (div_le_iff₀ hr).mp herror
    simpa only [zero_add] using (show volume.real (Icc 0 (0 + r) \
      SmithVolterraCantor.cantorSet) ≤ 8 * r ^ 2 by nlinarith)
  have hsub : missingRadii r ⊆ Icc 0 r \ SmithVolterraCantor.cantorSet := by
    rintro t ⟨ht, htc⟩
    exact ⟨⟨ht.1.le, ht.2.le⟩, htc⟩
  exact (measureReal_mono (μ := (volume : Measure ℝ)) hsub
    (measure_ne_top_of_subset sdiff_subset (by simp))).trans hmissing

omit [NormedSpace ℝ E] [Nontrivial E] [MeasurableSpace E] [BorelSpace E]
  [FiniteDimensional ℝ E] in
theorem radialize_missingRadii (r : ℝ) :
    radialize (E := E) (missingRadii r) = ball 0 r \ fatRadialSet := by
  ext x
  change (0 < ‖x‖ ∧ ‖x‖ < r) ∧ ‖x‖ ∉ SmithVolterraCantor.cantorSet ↔
    x ∈ ball 0 r ∧ x ∉ fatRadialSet
  rw [mem_ball_zero_iff]
  constructor
  · rintro ⟨⟨_, hxr⟩, hxc⟩
    exact ⟨hxr, hxc⟩
  · rintro ⟨hxr, hxc⟩
    refine ⟨⟨?_, hxr⟩, hxc⟩
    apply lt_of_le_of_ne (norm_nonneg x)
    intro hzero
    apply hxc
    change ‖x‖ ∈ SmithVolterraCantor.cantorSet
    rw [← hzero]
    exact SmithVolterraCantor.zero_mem_cantorSet

theorem missingRadial_volume_formula (r : ℝ) :
    μ.real (ball (0 : E) r \ fatRadialSet) =
      (Module.finrank ℝ E : ℝ) * μ.real (ball 0 1) *
        ∫ t in missingRadii r, t ^ (Module.finrank ℝ E - 1) := by
  rw [← radialize_missingRadii]
  exact volume_real_radialize_of_positive μ (measurableSet_missingRadii r)
    (fun _ ht ↦ ht.1.1)

omit [Nontrivial E] [MeasurableSpace E] [BorelSpace E] [FiniteDimensional ℝ E] in
/-- The polar weight is bounded by its endpoint value on the missing radii. -/
theorem missingRadii_weighted_integral_le {r : ℝ} (hr : 0 < r) (hrone : r ≤ 1) :
    ∫ t in missingRadii r, t ^ (Module.finrank ℝ E - 1) ≤
      r ^ (Module.finrank ℝ E - 1) * (8 * r ^ 2) := by
  have hfinite : volume (missingRadii r) ≠ ∞ :=
    measure_ne_top_of_subset (missingRadii_subset_Icc r) (by simp)
  have hint : IntegrableOn (fun t : ℝ ↦ t ^ (Module.finrank ℝ E - 1))
      (missingRadii r) :=
    ((continuous_id.pow _).integrableOn_Icc).mono_set (missingRadii_subset_Icc r)
  have hbound := setIntegral_mono_on hint
    (integrableOn_const (C := r ^ (Module.finrank ℝ E - 1)) hfinite)
    (measurableSet_missingRadii r)
    (fun t ht ↦ pow_le_pow_left₀ ht.1.1.le ht.1.2.le (Module.finrank ℝ E - 1))
  rw [setIntegral_const, smul_eq_mul] at hbound
  exact hbound.trans (by
    rw [mul_comm]
    exact mul_le_mul_of_nonneg_left (missingRadii_real_le hr hrone)
      (pow_nonneg hr.le _))

/-- A genuine relative-volume estimate at the pole, valid in every positive finite dimension. -/
theorem missingRadial_relative_volume_le {r : ℝ} (hr : 0 < r) (hrone : r ≤ 1) :
    μ.real (ball (0 : E) r \ fatRadialSet) / μ.real (ball (0 : E) r) ≤
      8 * (Module.finrank ℝ E : ℝ) * r := by
  have hden : 0 < μ.real (ball (0 : E) r) :=
    ENNReal.toReal_pos (measure_ball_pos μ 0 hr).ne' measure_ball_lt_top.ne
  have hdim : 0 < Module.finrank ℝ E := Module.finrank_pos
  have hpow : r ^ Module.finrank ℝ E = r ^ (Module.finrank ℝ E - 1) * r := by
    rw [← pow_succ]
    congr 1
    omega
  have hvol : μ.real (ball (0 : E) r) =
      r ^ Module.finrank ℝ E * μ.real (ball (0 : E) 1) := by
    rw [← Measure.addHaar_real_closedBall_eq_addHaar_real_ball μ 0 r,
      Measure.addHaar_real_closedBall μ 0 hr.le]
  apply (div_le_iff₀ hden).mpr
  rw [missingRadial_volume_formula μ]
  calc
    (Module.finrank ℝ E : ℝ) * μ.real (ball (0 : E) 1) *
        ∫ t in missingRadii r, t ^ (Module.finrank ℝ E - 1) ≤
      (Module.finrank ℝ E : ℝ) * μ.real (ball (0 : E) 1) *
        (r ^ (Module.finrank ℝ E - 1) * (8 * r ^ 2)) :=
      mul_le_mul_of_nonneg_left (missingRadii_weighted_integral_le (E := E) hr hrone)
        (by positivity)
    _ = (8 * (Module.finrank ℝ E : ℝ) * r) * μ.real (ball (0 : E) r) := by
      rw [hvol, hpow]
      ring

/-- The radial set occupies all but a proportion at most `8 * dim * r` of a small ball. -/
theorem pole_density_error_le {r : ℝ} (hr : 0 < r) (hrone : r ≤ 1) :
    |openBallRatio μ (fatRadialSet : Set E) 0 r - 1| ≤
      8 * (Module.finrank ℝ E : ℝ) * r := by
  have hden : 0 < μ.real (ball (0 : E) r) :=
    ENNReal.toReal_pos (measure_ball_pos μ 0 hr).ne' measure_ball_lt_top.ne
  have hsum := measureReal_inter_add_sdiff (μ := μ) (s := ball (0 : E) r)
    isClosed_fatRadialSet.measurableSet measure_ball_lt_top.ne
  rw [inter_comm] at hsum
  have heq : openBallRatio μ (fatRadialSet : Set E) 0 r - 1 =
      -(μ.real (ball (0 : E) r \ fatRadialSet) / μ.real (ball (0 : E) r)) := by
    unfold openBallRatio
    field_simp
    linarith
  rw [heq, abs_neg, abs_of_nonneg (by positivity)]
  exact missingRadial_relative_volume_le μ hr hrone

/-- The origin is a density-one point of the actual radial fat Cantor set. -/
theorem pole_hasOpenBallDensity_one :
    HasOpenBallDensity μ (fatRadialSet : Set E) 0 1 := by
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  apply squeeze_zero' (Eventually.of_forall (fun _ ↦ norm_nonneg _))
  · filter_upwards [Ioo_mem_nhdsGT (show (0 : ℝ) < 1 by norm_num)] with r hr
    simpa only [Real.norm_eq_abs] using pole_density_error_le μ hr.1 hr.2.le
  · change Tendsto (fun r : ℝ ↦ 8 * (Module.finrank ℝ E : ℝ) * r)
      (𝓝[>] (0 : ℝ)) (𝓝 0)
    simpa only [mul_zero, id_eq] using
      (tendsto_id'.2 nhdsWithin_le_nhds :
        Tendsto (fun r : ℝ ↦ r) (𝓝[>] (0 : ℝ)) (𝓝 0)).const_mul
          (8 * (Module.finrank ℝ E : ℝ))

omit [Nontrivial E] in
/-- Open- and closed-ball density conventions agree for finite-dimensional Haar measure. -/
theorem hasBallDensity_iff_hasOpenBallDensity (s : Set E) (x : E) (t : ℝ) :
    HasBallDensity μ s x t ↔ HasOpenBallDensity μ s x t := by
  apply tendsto_congr'
  filter_upwards [self_mem_nhdsWithin] with r hr
  apply ballRatio_eq_openBallRatio_of_ae
  rw [ae_eq_set]
  constructor
  · rw [closedBall_sdiff_ball]
    exact Measure.addHaar_sphere_of_ne_zero μ x (ne_of_gt hr)
  · rw [Set.sdiff_eq_empty.mpr ball_subset_closedBall, measure_empty]

theorem pole_hasBallDensity_one : HasBallDensity μ (fatRadialSet : Set E) 0 1 :=
  (hasBallDensity_iff_hasOpenBallDensity μ fatRadialSet 0 1).mpr
    (pole_hasOpenBallDensity_one μ)

/-- The pole is simultaneously on the topological boundary and of full measure density. -/
theorem pole_mem_frontier_and_density_one :
    (0 : E) ∈ frontier fatRadialSet ∧ HasOpenBallDensity μ (fatRadialSet : Set E) 0 1 := by
  rw [frontier_fatRadialSet]
  exact ⟨zero_mem_fatRadialSet, pole_hasOpenBallDensity_one μ⟩

/-- Positive radial volume follows from the proved density-one pole. -/
theorem measure_fatRadialSet_pos : 0 < μ (fatRadialSet : Set E) := by
  have hevent : ∀ᶠ r : ℝ in 𝓝[>] (0 : ℝ),
      (1 / 2 : ℝ) < openBallRatio μ (fatRadialSet : Set E) 0 r :=
    (pole_hasOpenBallDensity_one μ).eventually (Ioi_mem_nhds (by norm_num))
  obtain ⟨r, hratio, hr⟩ := (hevent.and (Ioo_mem_nhdsGT (show (0 : ℝ) < 1 by norm_num))).exists
  have hden : 0 < μ.real (ball (0 : E) r) :=
    ENNReal.toReal_pos (measure_ball_pos μ 0 hr.1).ne' measure_ball_lt_top.ne
  have hinter : 0 < μ.real ((fatRadialSet : Set E) ∩ ball 0 r) := by
    have hratio' : 0 < openBallRatio μ (fatRadialSet : Set E) 0 r := by linarith
    exact (div_pos_iff_of_pos_right hden).mp hratio'
  exact (ENNReal.toReal_pos_iff.mp hinter).1.trans_le (measure_mono inter_subset_left)

omit [Nontrivial E] [BorelSpace E] in
theorem measure_fatRadialSet_lt_top : μ (fatRadialSet : Set E) < ∞ :=
  lt_of_le_of_lt (measure_mono fatRadialSet_subset_unitClosedBall) measure_closedBall_lt_top

/-- Almost every boundary point has full density, although the set has empty interior. -/
theorem ae_frontier_density_one :
    ∀ᵐ x ∂μ.restrict (frontier (fatRadialSet : Set E)),
      HasBallDensity μ (fatRadialSet : Set E) x 1 := by
  rw [frontier_fatRadialSet]
  exact ae_restrict_density_one μ isClosed_fatRadialSet.measurableSet

omit [Nontrivial E] in
theorem measure_essentialBoundary_fatRadialSet_eq_zero :
    μ (essentialBoundary μ (fatRadialSet : Set E)) = 0 :=
  measure_essentialBoundary_eq_zero μ isClosed_fatRadialSet.measurableSet

include μ in
/-- The distance function has a true zero Fréchet derivative at the pole. -/
theorem pole_distance_hasFDerivAt_zero :
    HasFDerivAt (fun x : E ↦ infDist x fatRadialSet) (0 : E →L[ℝ] ℝ) 0 :=
  DistanceAtDensityOne.hasFDerivAt_infDist_of_density_one μ (pole_hasBallDensity_one μ)

/-- The distance has a true zero Fréchet derivative at almost every boundary point. -/
theorem ae_frontier_distance_hasFDerivAt_zero :
    ∀ᵐ x ∂μ.restrict (frontier (fatRadialSet : Set E)),
      HasFDerivAt (fun y : E ↦ infDist y fatRadialSet) (0 : E →L[ℝ] ℝ) x := by
  filter_upwards [ae_frontier_density_one μ] with x hx
  exact DistanceAtDensityOne.hasFDerivAt_infDist_of_density_one μ hx

end GRWTSK.RadialDifferentiation.FatCantorVolume
