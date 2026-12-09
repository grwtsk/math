/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.MeasureTheory.Covering.DensityTheorem
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Topology.GDelta.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Density-defined essential boundaries

Section 9.1 of `radial_differentiation_across_dimensions.pdf` uses density zero
and density one to define an essential boundary. This file gives explicit
closed-ball density definitions and proves the nullity theorem using Lebesgue
differentiation. Closed balls are chosen to match mathlib's differentiation basis;
in finite-dimensional Euclidean space positive-radius spheres have volume zero.

The general result has explicit uniform local doubling, local finiteness, Borel,
and countability assumptions. An explicit Euclidean equivalence also recovers
the report's open-ball convention, including in dimension zero. It is not an
assertion that arbitrary measures on
an infinite-dimensional Hilbert space differentiate with respect to metric balls.
No Smith--Volterra construction or distance-function differentiability theorem
is inferred merely from these definitions.
-/

namespace GRWTSK.RadialDifferentiation.EssentialBoundary

open Set Filter MeasureTheory Metric TopologicalSpace
open scoped Topology ENNReal

variable {X : Type*} [PseudoMetricSpace X] [MeasurableSpace X]

/-- Relative measure in a closed ball, expressed as a real number. -/
noncomputable def ballRatio (μ : Measure X) (s : Set X) (x : X) (r : ℝ) : ℝ :=
  μ.real (s ∩ closedBall x r) / μ.real (closedBall x r)

/-- A full positive-radius limit, not only a sequential density test. -/
def HasBallDensity (μ : Measure X) (s : Set X) (x : X) (t : ℝ) : Prop :=
  Tendsto (fun r : ℝ ↦ ballRatio μ s x r) (𝓝[>] (0 : ℝ)) (𝓝 t)

/-- Includes points at which the density fails to exist. -/
def essentialBoundary (μ : Measure X) (s : Set X) : Set X :=
  {x | ¬ (HasBallDensity μ s x 0 ∨ HasBallDensity μ s x 1)}

theorem ballRatio_eq_average_indicator (μ : Measure X) {s : Set X}
    (hs : MeasurableSet s) (x : X) (r : ℝ) :
    ballRatio μ s x r =
      ⨍ y in closedBall x r, s.indicator (fun _ : X ↦ (1 : ℝ)) y ∂μ := by
  rw [setAverage_eq, integral_indicator_const 1 hs, measureReal_restrict_apply hs]
  simp [ballRatio, smul_eq_mul, div_eq_mul_inv, mul_comm]

section Differentiation

variable (μ : Measure X) [IsUnifLocDoublingMeasure μ]
  [SecondCountableTopology X] [BorelSpace X] [IsLocallyFiniteMeasure μ]

/-- Lebesgue differentiation applied to an indicator supplies its actual density. -/
theorem ae_hasBallDensity_indicator {s : Set X} (hs : MeasurableSet s) :
    ∀ᵐ x ∂μ, HasBallDensity μ s x (s.indicator (fun _ : X ↦ (1 : ℝ)) x) := by
  have hloc : LocallyIntegrable (s.indicator (fun _ : X ↦ (1 : ℝ))) μ :=
    (locallyIntegrable_const 1).indicator hs
  filter_upwards [IsUnifLocDoublingMeasure.ae_tendsto_average μ hloc 1] with x hx
  have hball : ∀ᶠ r : ℝ in 𝓝[>] (0 : ℝ), x ∈ closedBall x (1 * r) := by
    filter_upwards [self_mem_nhdsWithin] with r hr
    simpa only [one_mul] using (mem_closedBall_self (x := x) (le_of_lt hr))
  have hlim := hx (fun _ : ℝ ↦ x) (fun r : ℝ ↦ r) tendsto_id hball
  simpa only [HasBallDensity, ballRatio_eq_average_indicator μ hs] using hlim

/-- For a measurable set, almost every point has density zero or density one. -/
theorem ae_density_zero_or_one {s : Set X} (hs : MeasurableSet s) :
    ∀ᵐ x ∂μ, HasBallDensity μ s x 0 ∨ HasBallDensity μ s x 1 := by
  filter_upwards [ae_hasBallDensity_indicator μ hs] with x hx
  by_cases hxs : x ∈ s
  · right
    simpa [hxs] using hx
  · left
    simpa [hxs] using hx

/-- The density-defined essential boundary is null, even if no density exists there. -/
theorem measure_essentialBoundary_eq_zero {s : Set X} (hs : MeasurableSet s) :
    μ (essentialBoundary μ s) = 0 := by
  simpa only [ae_iff, essentialBoundary] using ae_density_zero_or_one μ hs

/-- Almost every point in the set itself has density one. -/
theorem ae_restrict_density_one {s : Set X} (hs : MeasurableSet s) :
    ∀ᵐ x ∂μ.restrict s, HasBallDensity μ s x 1 := by
  rw [ae_restrict_iff' hs]
  filter_upwards [ae_hasBallDensity_indicator μ hs] with x hx hxs
  simpa [hxs] using hx

/-- Almost every point outside the set has density zero. -/
theorem ae_restrict_compl_density_zero {s : Set X} (hs : MeasurableSet s) :
    ∀ᵐ x ∂μ.restrict sᶜ, HasBallDensity μ s x 0 := by
  rw [ae_restrict_iff' hs.compl]
  filter_upwards [ae_hasBallDensity_indicator μ hs] with x hx hxs
  have hxnot : x ∉ s := hxs
  simpa [hxnot] using hx

end Differentiation

/-- The assumptions are discharged for every finite Euclidean dimension, including zero. -/
theorem euclidean_measure_essentialBoundary_eq_zero (d : ℕ)
    {s : Set (EuclideanSpace ℝ (Fin d))} (hs : MeasurableSet s) :
    volume (essentialBoundary volume s) = 0 :=
  measure_essentialBoundary_eq_zero volume hs

/-- The open-ball quotient used in the report. -/
noncomputable def openBallRatio (μ : Measure X) (s : Set X) (x : X) (r : ℝ) : ℝ :=
  μ.real (s ∩ ball x r) / μ.real (ball x r)

def HasOpenBallDensity (μ : Measure X) (s : Set X) (x : X) (t : ℝ) : Prop :=
  Tendsto (fun r : ℝ ↦ openBallRatio μ s x r) (𝓝[>] (0 : ℝ)) (𝓝 t)

def openEssentialBoundary (μ : Measure X) (s : Set X) : Set X :=
  {x | ¬ (HasOpenBallDensity μ s x 0 ∨ HasOpenBallDensity μ s x 1)}

/-- Equality modulo a null sphere preserves both the numerator and the denominator. -/
theorem ballRatio_eq_openBallRatio_of_ae (μ : Measure X) (s : Set X) (x : X) (r : ℝ)
    (hball : closedBall x r =ᵐ[μ] ball x r) :
    ballRatio μ s x r = openBallRatio μ s x r := by
  have hinter : s ∩ closedBall x r =ᵐ[μ] s ∩ ball x r := ae_eq_set_inter .rfl hball
  simp only [ballRatio, openBallRatio, measureReal_def, measure_congr hinter,
    measure_congr hball]

/-- Positive-radius Euclidean spheres are null even when the ambient dimension is zero. -/
theorem euclidean_closedBall_ae_eq_ball (d : ℕ) (x : EuclideanSpace ℝ (Fin d))
    {r : ℝ} (hr : 0 < r) : closedBall x r =ᵐ[volume] ball x r := by
  rw [ae_eq_set]
  constructor
  · rw [closedBall_sdiff_ball]
    exact Measure.addHaar_sphere_of_ne_zero volume x hr.ne'
  · rw [Set.sdiff_eq_empty.mpr ball_subset_closedBall, measure_empty]

/-- Open- and closed-ball densities agree, as full limits, in every finite Euclidean dimension. -/
theorem euclidean_hasBallDensity_iff_hasOpenBallDensity (d : ℕ)
    (s : Set (EuclideanSpace ℝ (Fin d))) (x : EuclideanSpace ℝ (Fin d)) (t : ℝ) :
    HasBallDensity volume s x t ↔ HasOpenBallDensity volume s x t := by
  apply tendsto_congr'
  filter_upwards [self_mem_nhdsWithin] with r hr
  exact ballRatio_eq_openBallRatio_of_ae volume s x r
    (euclidean_closedBall_ae_eq_ball d x hr)

/-- The two essential-boundary definitions give exactly the same Euclidean set. -/
theorem euclidean_essentialBoundary_eq_openEssentialBoundary (d : ℕ)
    (s : Set (EuclideanSpace ℝ (Fin d))) :
    essentialBoundary volume s = openEssentialBoundary volume s := by
  ext x
  simp only [essentialBoundary, openEssentialBoundary, mem_ofPred_eq,
    euclidean_hasBallDensity_iff_hasOpenBallDensity]

/-- Essential-boundary nullity with exactly the report's open-ball convention. -/
theorem euclidean_measure_openEssentialBoundary_eq_zero (d : ℕ)
    {s : Set (EuclideanSpace ℝ (Fin d))} (hs : MeasurableSet s) :
    volume (openEssentialBoundary volume s) = 0 := by
  rw [← euclidean_essentialBoundary_eq_openEssentialBoundary]
  exact euclidean_measure_essentialBoundary_eq_zero d hs

/--
A genuine fat-boundary application: any closed nowhere-dense set of positive
measure has positive-measure topological boundary, null essential boundary, and
density one at almost every point of its topological boundary. The hypotheses
must still be verified for a concrete Smith--Volterra set.
-/
theorem fat_boundary_separation_of_closed_nowhereDense (d : ℕ)
    {s : Set (EuclideanSpace ℝ (Fin d))} (hclosed : IsClosed s)
    (hnowhere : IsNowhereDense s) (hpositive : 0 < volume s) :
    frontier s = s ∧ 0 < volume (frontier s) ∧
      volume (openEssentialBoundary volume s) = 0 ∧
      ∀ᵐ x ∂volume.restrict (frontier s), HasOpenBallDensity volume s x 1 := by
  have hfrontier : frontier s = s := by
    rw [hclosed.frontier_eq, hclosed.isNowhereDense_iff.mp hnowhere, sdiff_empty]
  refine ⟨hfrontier, by simpa only [hfrontier] using hpositive,
    euclidean_measure_openEssentialBoundary_eq_zero d hclosed.measurableSet, ?_⟩
  rw [hfrontier]
  filter_upwards [ae_restrict_density_one volume hclosed.measurableSet] with x hx
  exact (euclidean_hasBallDensity_iff_hasOpenBallDensity d s x 1).mp hx

/--
A left gap and density one on the retained right side force symmetric density
one half. The one-sided density is a substantive geometric premise, to be
proved from anchored Smith--Volterra interval estimates for that application.
-/
theorem endpoint_density_half_of_left_gap {s : Set ℝ} {x δ : ℝ}
    (hδ : 0 < δ) (hgap : Disjoint s (Ioo (x - δ) x))
    (hright : Tendsto (fun r : ℝ ↦ volume.real (s ∩ Icc x (x + r)) / r)
      (𝓝[>] (0 : ℝ)) (𝓝 1)) :
    HasBallDensity volume s x (1 / 2) := by
  have hlim : Tendsto (fun r : ℝ ↦ (1 / 2 : ℝ) *
      (volume.real (s ∩ Icc x (x + r)) / r)) (𝓝[>] (0 : ℝ)) (𝓝 (1 / 2)) := by
    simpa only [mul_one] using hright.const_mul (1 / 2 : ℝ)
  apply hlim.congr'
  filter_upwards [Ioo_mem_nhdsGT hδ] with r hr
  have hset : s ∩ closedBall x r = s ∩ Icc x (x + r) := by
    rw [Real.closedBall_eq_Icc]
    ext y
    constructor
    · rintro ⟨hys, hylo, hyhi⟩
      refine ⟨hys, ?_, hyhi⟩
      by_contra hxy
      have hyx : y < x := lt_of_not_ge hxy
      exact Set.disjoint_left.mp hgap hys ⟨by linarith [hr.2], hyx⟩
    · rintro ⟨hys, hylo, hyhi⟩
      exact ⟨hys, by linarith [hr.1], hyhi⟩
  rw [ballRatio, hset, Real.volume_real_closedBall hr.1.le]
  field_simp

/-- The reflected endpoint criterion for a right gap and a retained left side. -/
theorem endpoint_density_half_of_right_gap {s : Set ℝ} {x δ : ℝ}
    (hδ : 0 < δ) (hgap : Disjoint s (Ioo x (x + δ)))
    (hleft : Tendsto (fun r : ℝ ↦ volume.real (s ∩ Icc (x - r) x) / r)
      (𝓝[>] (0 : ℝ)) (𝓝 1)) :
    HasBallDensity volume s x (1 / 2) := by
  have hlim : Tendsto (fun r : ℝ ↦ (1 / 2 : ℝ) *
      (volume.real (s ∩ Icc (x - r) x) / r)) (𝓝[>] (0 : ℝ)) (𝓝 (1 / 2)) := by
    simpa only [mul_one] using hleft.const_mul (1 / 2 : ℝ)
  apply hlim.congr'
  filter_upwards [Ioo_mem_nhdsGT hδ] with r hr
  have hset : s ∩ closedBall x r = s ∩ Icc (x - r) x := by
    rw [Real.closedBall_eq_Icc]
    ext y
    constructor
    · rintro ⟨hys, hylo, hyhi⟩
      refine ⟨hys, hylo, ?_⟩
      by_contra hyx
      have hxy : x < y := lt_of_not_ge hyx
      exact Set.disjoint_left.mp hgap hys ⟨hxy, by linarith [hr.2]⟩
    · rintro ⟨hys, hylo, hyhi⟩
      exact ⟨hys, hylo, by linarith [hr.1]⟩
  rw [ballRatio, hset, Real.volume_real_closedBall hr.1.le]
  field_simp

end GRWTSK.RadialDifferentiation.EssentialBoundary
