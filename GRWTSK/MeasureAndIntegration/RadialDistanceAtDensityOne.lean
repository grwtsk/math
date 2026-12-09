/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.MeasureAndIntegration.RadialEssentialBoundary
import GRWTSK.MeasureAndIntegration.RadialFatCantorEndpoints
import Mathlib.Analysis.Calculus.FDeriv.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance

/-!
# Distance differentiation at density-one points

Section 9.4, Theorem 9.1 of `radial_differentiation_across_dimensions.pdf`.
The proof uses an actual missing ball and finite-dimensional Haar-volume
scaling, then proves the full Fréchet derivative. It does not infer
differentiability from the totalized value of `fderiv`.
-/

namespace GRWTSK.RadialDifferentiation.DistanceAtDensityOne

open Set Filter MeasureTheory MeasureTheory.Measure Metric TopologicalSpace Asymptotics
open scoped Topology ENNReal
open EssentialBoundary

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [MeasurableSpace E] [BorelSpace E] [FiniteDimensional ℝ E]
  (μ : Measure E) [IsAddHaarMeasure μ]

/-- A distance cone above the set forces a fixed positive relative hole in a nearby ball. -/
theorem ballRatio_le_of_infDist_gt {s : Set E} {x y : E} {η : ℝ}
    (hη : 0 < η) (hηle : η ≤ 1) (hyx : y ≠ x)
    (hfar : η * dist y x < infDist y s) :
    ballRatio μ s x (2 * dist y x) ≤ 1 - (η / 4) ^ Module.finrank ℝ E := by
  let ρ := dist y x
  have hρ : 0 < ρ := dist_pos.mpr hyx
  have hinnerPos : 0 < (η / 2) * ρ := by positivity
  have hinnerDist : (η / 2) * ρ < infDist y s := by
    have hprod : 0 < η * ρ := mul_pos hη hρ
    dsimp [ρ] at *
    linarith
  have hdisj : Disjoint (s ∩ closedBall x (2 * ρ)) (closedBall y ((η / 2) * ρ)) :=
    (disjoint_closedBall_of_lt_infDist hinnerDist).symm.mono_left inter_subset_left
  have hsub : closedBall y ((η / 2) * ρ) ⊆ closedBall x (2 * ρ) := by
    intro z hz
    apply mem_closedBall.mpr
    have hz' := mem_closedBall.mp hz
    have htriangle := dist_triangle z y x
    have hscale := mul_le_mul_of_nonneg_right hηle hρ.le
    dsimp [ρ] at *
    nlinarith
  have hmass := measureReal_mono (μ := μ)
    (union_subset (show s ∩ closedBall x (2 * ρ) ⊆ closedBall x (2 * ρ)
      from inter_subset_right) hsub) measure_closedBall_lt_top.ne
  rw [measureReal_union hdisj measurableSet_closedBall
    (measure_ne_top_of_subset inter_subset_right measure_closedBall_lt_top.ne)
    measure_closedBall_lt_top.ne] at hmass
  have hvolume : μ.real (closedBall y ((η / 2) * ρ)) =
      (η / 4) ^ Module.finrank ℝ E * μ.real (closedBall x (2 * ρ)) := by
    rw [Measure.addHaar_real_closedBall μ y hinnerPos.le,
      Measure.addHaar_real_closedBall μ x (by positivity)]
    have heq : (η / 2) * ρ = (η / 4) * (2 * ρ) := by ring
    rw [heq, mul_pow]
    ring
  rw [hvolume] at hmass
  have hden : 0 < μ.real (closedBall x (2 * ρ)) :=
    ENNReal.toReal_pos (measure_closedBall_pos μ x (by positivity)).ne'
      measure_closedBall_lt_top.ne
  change μ.real (s ∩ closedBall x (2 * ρ)) / μ.real (closedBall x (2 * ρ)) ≤ _
  apply (div_le_iff₀ hden).mpr
  nlinarith

omit [NormedSpace ℝ E] [BorelSpace E] [FiniteDimensional ℝ E] [IsAddHaarMeasure μ] in
/-- Density one forces the distance to the set at the basepoint to be zero. -/
theorem infDist_eq_zero_of_density_one {s : Set E} {x : E}
    (hdensity : HasBallDensity μ s x 1) : infDist x s = 0 := by
  apply le_antisymm _ infDist_nonneg
  by_contra hnot
  have hpos : 0 < infDist x s := lt_of_not_ge hnot
  have hevent : ∀ᶠ r : ℝ in 𝓝[>] (0 : ℝ), (1 / 2 : ℝ) < ballRatio μ s x r :=
    hdensity.eventually (Ioi_mem_nhds (by norm_num))
  obtain ⟨r, hratio, hr⟩ := (hevent.and (Ioo_mem_nhdsGT hpos)).exists
  have hempty : s ∩ closedBall x r = ∅ :=
    Set.disjoint_iff_inter_eq_empty.mp (disjoint_closedBall_of_lt_infDist hr.2).symm
  simp [ballRatio, hempty] at hratio
  norm_num at hratio

/-- The distance divided by displacement tends uniformly to zero in every direction. -/
theorem infDist_eventually_le_mul_dist {s : Set E} {x : E}
    (hdensity : HasBallDensity μ s x 1) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ y in 𝓝[≠] x, infDist y s ≤ ε * dist y x := by
  let η := min ε 1
  have hη : 0 < η := lt_min hε zero_lt_one
  have hηone : η ≤ 1 := min_le_right _ _
  have hηε : η ≤ ε := min_le_left _ _
  have hradial : Tendsto (fun y : E ↦ 2 * dist y x) (𝓝[≠] x) (𝓝[>] (0 : ℝ)) := by
    apply tendsto_nhdsWithin_iff.mpr
    constructor
    · have hc : ContinuousAt (fun y : E ↦ 2 * dist y x) x :=
        continuousAt_const.mul (continuousAt_id.dist continuousAt_const)
      simpa only [dist_self, mul_zero] using hc.tendsto.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with y hy
      have hyx : y ≠ x := hy
      exact mul_pos (by norm_num) (dist_pos.mpr hyx)
  have hdefect : 0 < (η / 4) ^ Module.finrank ℝ E := pow_pos (by positivity) _
  have hnear : ∀ᶠ y in 𝓝[≠] x,
      1 - (η / 4) ^ Module.finrank ℝ E < ballRatio μ s x (2 * dist y x) :=
    (hdensity.comp hradial).eventually (Ioi_mem_nhds (by linarith))
  filter_upwards [hnear, self_mem_nhdsWithin] with y hy hne
  have hyx : y ≠ x := hne
  have hηbound : infDist y s ≤ η * dist y x := by
    by_contra hfar
    exact (ballRatio_le_of_infDist_gt μ hη hηone hyx (lt_of_not_ge hfar)).not_gt hy
  exact hηbound.trans (mul_le_mul_of_nonneg_right hηε dist_nonneg)

/--
The actual Fréchet derivative is zero at every density-one point, in any
finite-dimensional real normed space with an additive Haar measure.
-/
theorem hasFDerivAt_infDist_of_density_one {s : Set E} {x : E}
    (hdensity : HasBallDensity μ s x 1) :
    HasFDerivAt (fun y : E ↦ infDist y s) (0 : E →L[ℝ] ℝ) x := by
  have hzero := infDist_eq_zero_of_density_one μ hdensity
  rw [hasFDerivAt_iff_isLittleO]
  simp only [zero_apply, hzero, sub_zero]
  apply isLittleO_iff.mpr
  intro ε hε
  rw [← nhdsNE_sup_pure x, eventually_sup]
  constructor
  · filter_upwards [infDist_eventually_le_mul_dist μ hdensity hε] with y hy
    simpa only [Real.norm_eq_abs, abs_of_nonneg infDist_nonneg, ← dist_eq_norm] using hy
  · simp [hzero]

theorem fderiv_infDist_eq_zero_of_density_one {s : Set E} {x : E}
    (hdensity : HasBallDensity μ s x 1) :
    fderiv ℝ (fun y : E ↦ infDist y s) x = 0 :=
  (hasFDerivAt_infDist_of_density_one μ hdensity).fderiv

/-- The report's open-ball convention in every finite Euclidean dimension. -/
theorem euclidean_hasFDerivAt_infDist_of_openDensity_one (d : ℕ)
    {s : Set (EuclideanSpace ℝ (Fin d))} {x : EuclideanSpace ℝ (Fin d)}
    (hdensity : HasOpenBallDensity volume s x 1) :
    HasFDerivAt (fun y ↦ infDist y s) (0 : EuclideanSpace ℝ (Fin d) →L[ℝ] ℝ) x :=
  hasFDerivAt_infDist_of_density_one volume
    ((euclidean_hasBallDensity_iff_hasOpenBallDensity d s x 1).mpr hdensity)

/-- The distance to the actual positive-measure fat Cantor boundary has derivative zero a.e. on it. -/
theorem smithVolterra_distance_hasFDerivAt_ae :
    ∀ᵐ x ∂volume.restrict SmithVolterraCantor.cantorSet,
      HasFDerivAt (fun y : ℝ ↦ infDist y SmithVolterraCantor.cantorSet)
        (0 : ℝ →L[ℝ] ℝ) x := by
  filter_upwards [SmithVolterraCantor.ae_cantorSet_density_one] with x hx
  exact hasFDerivAt_infDist_of_density_one volume hx

theorem smithVolterra_distance_fderiv_zero_ae :
    ∀ᵐ x ∂volume.restrict SmithVolterraCantor.cantorSet,
      fderiv ℝ (fun y : ℝ ↦ infDist y SmithVolterraCantor.cantorSet) x = 0 := by
  filter_upwards [smithVolterra_distance_hasFDerivAt_ae] with x hx using hx.fderiv

end GRWTSK.RadialDifferentiation.DistanceAtDensityOne
