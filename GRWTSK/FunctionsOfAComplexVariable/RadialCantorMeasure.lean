/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionsOfAComplexVariable.RadialHerglotz
import Mathlib.Topology.Instances.CantorSet
import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Probability.ProductMeasure
import Mathlib.Probability.Distributions.Bernoulli
import Mathlib.MeasureTheory.Measure.Support

/-!
# A concrete Cantor probability measure for radial boundary zeros

The ternary coding, fair Bernoulli measure, and circle-arc pushforward are
explicit. Prefix cylinders give the quantitative lower cap-mass estimate
needed by the actual Herglotz integral.
-/

noncomputable section

open Set Metric MeasureTheory Filter
open scoped Topology ENNReal NNReal

namespace GRWTSK.Radial.CantorMeasure

abbrev CantorCode := ℕ → Bool

/-- Standard ternary digits zero and two. -/
def ternaryPoint (b : CantorCode) : ℝ :=
  Real.ofDigits (fun n => cond (b n) (2 : Fin 3) 0)

theorem ternaryPoint_mem_cantorSet (b : CantorCode) : ternaryPoint b ∈ cantorSet :=
  ofDigits_bool_to_fin_three_mem_cantorSet b

theorem ternaryPoint_mem_unitInterval (b : CantorCode) : ternaryPoint b ∈ Icc (0 : ℝ) 1 :=
  cantorSet_subset_unitInterval (ternaryPoint_mem_cantorSet b)

theorem continuous_ternaryPoint : Continuous ternaryPoint := by
  exact Real.continuous_ofDigits.comp (by fun_prop)

theorem injective_ternaryPoint : Function.Injective ternaryPoint := by
  intro b t h
  apply cantorSetEquivNatToBool.symm.injective
  exact Subtype.ext h

/-- The short unit-circle arc used for the pushforward. -/
def circleArc (x : ℝ) : ℂ := Complex.exp ((x : ℂ) * Complex.I)

theorem continuous_circleArc : Continuous circleArc := by unfold circleArc; fun_prop

@[simp] theorem norm_circleArc (x : ℝ) : ‖circleArc x‖ = 1 := by
  simp [circleArc, Complex.norm_exp]

theorem circleArc_dist_le {x y : ℝ} (hxy : |x - y| ≤ 1) :
    dist (circleArc x) (circleArc y) ≤ 2 * |x - y| := by
  have hn : ‖((x - y : ℝ) : ℂ) * Complex.I‖ = |x - y| := by
    simp only [norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs]
  have h := Complex.norm_exp_sub_one_le (hn ▸ hxy)
  have heq : circleArc x - circleArc y =
      circleArc y * (Complex.exp (((x - y : ℝ) : ℂ) * Complex.I) - 1) := by
    simp only [circleArc, mul_sub, mul_one]
    rw [← Complex.exp_add]
    congr 2
    push_cast
    ring
  rw [dist_eq_norm, heq, norm_mul, norm_circleArc, one_mul]
  simpa only [hn] using h

theorem circleArc_injOn : InjOn circleArc (Icc (0 : ℝ) 1) := by
  intro x hx y hy h
  have heq := Complex.exp_inj_of_neg_pi_lt_of_le_pi
    (x := (x : ℂ) * Complex.I) (y := (y : ℂ) * Complex.I)
    (by simp; linarith [Real.pi_pos, hx.1]) (by simp; linarith [Real.pi_gt_three, hx.2])
    (by simp; linarith [Real.pi_pos, hy.1]) (by simp; linarith [Real.pi_gt_three, hy.2]) h
  simpa using congrArg Complex.im heq

/-- The actual standard Cantor set mapped into a short unit-circle arc. -/
def circlePoint (b : CantorCode) : ℂ := circleArc (ternaryPoint b)

theorem continuous_circlePoint : Continuous circlePoint :=
  continuous_circleArc.comp continuous_ternaryPoint

theorem injective_circlePoint : Function.Injective circlePoint := by
  intro b t h
  exact injective_ternaryPoint (circleArc_injOn (ternaryPoint_mem_unitInterval b)
    (ternaryPoint_mem_unitInterval t) h)

theorem isEmbedding_circlePoint : Topology.IsEmbedding circlePoint :=
  (continuous_circlePoint.isClosedEmbedding injective_circlePoint).isEmbedding

@[simp] theorem norm_circlePoint (b : CantorCode) : ‖circlePoint b‖ = 1 := norm_circleArc _

def cantorArc : Set ℂ := range circlePoint

theorem cantorArc_eq_image : cantorArc = circleArc '' cantorSet := by
  ext z
  constructor
  · rintro ⟨b, rfl⟩
    exact ⟨ternaryPoint b, ternaryPoint_mem_cantorSet b, rfl⟩
  · rintro ⟨x, hx, rfl⟩
    let b := cantorSetHomeomorphNatToBool ⟨x, hx⟩
    have hb : ternaryPoint b = x := by
      exact congrArg Subtype.val (cantorSetHomeomorphNatToBool.symm_apply_apply ⟨x, hx⟩)
    exact ⟨b, by change circleArc (ternaryPoint b) = circleArc x; rw [hb]⟩

theorem isCompact_cantorArc : IsCompact cantorArc := by
  rw [cantorArc_eq_image]
  exact isCompact_cantorSet.image continuous_circleArc

theorem isClosed_cantorArc : IsClosed cantorArc := isCompact_cantorArc.isClosed

theorem norm_eq_one_of_mem_cantorArc {z : ℂ} (hz : z ∈ cantorArc) : ‖z‖ = 1 := by
  rcases hz with ⟨b, rfl⟩
  exact norm_circlePoint b

/-- All codes sharing the first `n` digits of `b`. -/
def prefixCylinder (b : CantorCode) (n : ℕ) : Set CantorCode :=
  Set.pi (Finset.range n) (fun i => {b i})

theorem circlePoint_dist_le_of_mem_prefix {b t : CantorCode} {n : ℕ}
    (ht : t ∈ prefixCylinder b n) :
    dist (circlePoint t) (circlePoint b) ≤ 2 * (1 / 3 : ℝ) ^ n := by
  have hcode : ∀ i < n, t i = b i := by
    intro i hi
    exact ht i (Finset.mem_range.mpr hi)
  have hter : |ternaryPoint t - ternaryPoint b| ≤ (1 / 3 : ℝ) ^ n := by
    simpa only [ternaryPoint, one_div, inv_pow, Nat.cast_ofNat] using
      Real.abs_ofDigits_sub_ofDigits_le (fun i hi => congrArg (fun c => cond c (2 : Fin 3) 0) (hcode i hi))
  have hu : |ternaryPoint t - ternaryPoint b| ≤ 1 := by
    exact (abs_sub_le_iff.mpr ⟨by linarith [(ternaryPoint_mem_unitInterval t).2,
      (ternaryPoint_mem_unitInterval b).1], by linarith [(ternaryPoint_mem_unitInterval b).2,
      (ternaryPoint_mem_unitInterval t).1]⟩)
  exact (circleArc_dist_le hu).trans (mul_le_mul_of_nonneg_left hter (by norm_num))

/-- The standard Cantor exponent. -/
def cantorExponent : ℝ := Real.log 2 / Real.log 3

theorem cantorExponent_pos : 0 < cantorExponent := by
  exact div_pos (Real.log_pos (by norm_num)) (Real.log_pos (by norm_num))

theorem cantorExponent_lt_one : cantorExponent < 1 := by
  rw [cantorExponent, div_lt_one (Real.log_pos (by norm_num))]
  exact Real.log_lt_log (by norm_num) (by norm_num)

theorem ternary_rpow_cantorExponent : (1 / 3 : ℝ) ^ cantorExponent = 1 / 2 := by
  rw [Real.rpow_def_of_pos (by norm_num), cantorExponent]
  have hlog : Real.log 3 ≠ 0 := (Real.log_pos (by norm_num : (1 : ℝ) < 3)).ne'
  rw [one_div, Real.log_inv]
  have he : -Real.log 3 * (Real.log 2 / Real.log 3) = -Real.log 2 := by field_simp
  rw [he, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  norm_num

theorem ternary_pow_rpow_cantorExponent (n : ℕ) :
    ((1 / 3 : ℝ) ^ n) ^ cantorExponent = (1 / 2 : ℝ) ^ n := by
  rw [← Real.rpow_pow_comm (by norm_num : (0 : ℝ) ≤ 1 / 3), ternary_rpow_cantorExponent]

/-- The fair coin distribution used independently in each ternary digit. -/
def fairCoin : Measure Bool :=
  ProbabilityTheory.bernoulliMeasure true false ⟨1 / 2, by constructor <;> norm_num⟩

instance isProbabilityMeasure_fairCoin : IsProbabilityMeasure fairCoin := by
  unfold fairCoin
  infer_instance

@[simp] theorem fairCoin_singleton (b : Bool) : fairCoin {b} = (1 / 2 : ℝ≥0∞) := by
  classical
  cases b <;> norm_num [fairCoin, ProbabilityTheory.bernoulliMeasure_apply,
    unitInterval.toNNReal, unitInterval.symm]
  all_goals
    change ((1 / 2 : ℝ≥0) : ℝ≥0∞) = 2⁻¹
    norm_num

/-- The actual infinite product of fair coin measures. -/
def bernoulliCodes : Measure CantorCode := Measure.infinitePi (fun _ : ℕ => fairCoin)

instance isProbabilityMeasure_bernoulliCodes : IsProbabilityMeasure bernoulliCodes := by
  unfold bernoulliCodes
  infer_instance

theorem bernoulliCodes_prefixCylinder (b : CantorCode) (n : ℕ) :
    bernoulliCodes (prefixCylinder b n) = (1 / 2 : ℝ≥0∞) ^ n := by
  rw [bernoulliCodes, prefixCylinder, Measure.infinitePi_pi]
  · simp
  · intro i hi
    exact measurableSet_singleton _

theorem bernoulliCodes_real_prefixCylinder (b : CantorCode) (n : ℕ) :
    bernoulliCodes.real (prefixCylinder b n) = (1 / 2 : ℝ) ^ n := by
  simp [Measure.real, bernoulliCodes_prefixCylinder]

theorem bernoulliCodes_singleton (b : CantorCode) : bernoulliCodes {b} = 0 := by
  have hb : ∀ n : ℕ, bernoulliCodes.real {b} ≤ (1 / 2 : ℝ) ^ n := by
    intro n
    rw [← bernoulliCodes_real_prefixCylinder b n]
    refine measureReal_mono ?_ (by finiteness)
    intro t ht
    rcases ht with rfl
    intro i hi
    rfl
  have ht : Tendsto (fun n : ℕ => (1 / 2 : ℝ) ^ n) atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hz : bernoulliCodes.real {b} ≤ 0 :=
    le_of_tendsto_of_tendsto' tendsto_const_nhds ht hb
  exact (measureReal_eq_zero_iff (μ := bernoulliCodes) (s := {b}) (by finiteness)).mp
    (le_antisymm hz ENNReal.toReal_nonneg)

/-- The explicit Cantor probability measure pushed forward to the circle arc. -/
def cantorMeasure : Measure ℂ := bernoulliCodes.map circlePoint

instance isProbabilityMeasure_cantorMeasure : IsProbabilityMeasure cantorMeasure := by
  unfold cantorMeasure
  infer_instance

theorem cantorMeasure_singleton (z : ℂ) : cantorMeasure {z} = 0 := by
  rw [cantorMeasure, Measure.map_apply continuous_circlePoint.measurable (measurableSet_singleton z)]
  by_cases hz : z ∈ range circlePoint
  · rcases hz with ⟨b, rfl⟩
    have he : circlePoint ⁻¹' {circlePoint b} = {b} := by
      ext t
      exact injective_circlePoint.eq_iff
    rw [he]
    exact bernoulliCodes_singleton b
  · have he : circlePoint ⁻¹' {z} = ∅ := by
      ext b
      simp only [mem_preimage, mem_singleton_iff, mem_empty_iff_false, iff_false]
      exact fun h => hz ⟨b, h⟩
    rw [he, measure_empty]

theorem cantorMeasure_ae_mem_arc : ∀ᵐ z ∂cantorMeasure, z ∈ cantorArc := by
  change ∀ᵐ z ∂(bernoulliCodes.map circlePoint), z ∈ cantorArc
  exact (ae_map_iff (p := fun z => z ∈ cantorArc)
    continuous_circlePoint.measurable.aemeasurable isClosed_cantorArc.measurableSet).mpr
    (Filter.Eventually.of_forall (fun b => mem_range_self b))

theorem cantorMeasure_ae_norm : ∀ᵐ z ∂cantorMeasure, ‖z‖ = 1 :=
  cantorMeasure_ae_mem_arc.mono (fun _ hz => norm_eq_one_of_mem_cantorArc hz)

/-- The complete mass of a binary cylinder lies in a comparably sized circle cap. -/
theorem cantorMeasure_cylinder_mass_lower (b : CantorCode) (n : ℕ) :
    (1 / 2 : ℝ) ^ n ≤ cantorMeasure.real (closedBall (circlePoint b) (2 * (1 / 3 : ℝ) ^ n)) := by
  have hsub : prefixCylinder b n ⊆
      circlePoint ⁻¹' closedBall (circlePoint b) (2 * (1 / 3 : ℝ) ^ n) := by
    intro t ht
    exact circlePoint_dist_le_of_mem_prefix ht
  have hm := measureReal_mono (μ := bernoulliCodes) hsub
  rw [bernoulliCodes_real_prefixCylinder] at hm
  simpa only [Measure.real, cantorMeasure,
    Measure.map_apply continuous_circlePoint.measurable measurableSet_closedBall] using hm

/-- A uniform lower mass bound with the exact Cantor exponent, at every point
of the actual Cantor arc and every radius at most one. -/
theorem cantorMeasure_mass_lower {z : ℂ} (hz : z ∈ cantorArc)
    {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ ≤ 1) :
    (1 / 4 : ℝ) * δ ^ cantorExponent ≤ cantorMeasure.real (closedBall z δ) := by
  rcases hz with ⟨b, rfl⟩
  obtain ⟨n, hnlo, hnhi⟩ := exists_nat_pow_near_of_lt_one hδ hδ1
    (by norm_num : (0 : ℝ) < 1 / 3) (by norm_num : (1 / 3 : ℝ) < 1)
  have hrad : 2 * (1 / 3 : ℝ) ^ (n + 2) ≤ δ := by
    calc
      _ = (2 / 3 : ℝ) * (1 / 3 : ℝ) ^ (n + 1) := by rw [pow_succ]; ring
      _ ≤ (1 / 3 : ℝ) ^ (n + 1) :=
        mul_le_of_le_one_left (by positivity) (by norm_num)
      _ ≤ δ := hnlo.le
  have hpow : δ ^ cantorExponent ≤ (1 / 2 : ℝ) ^ n := by
    calc
      _ ≤ ((1 / 3 : ℝ) ^ n) ^ cantorExponent :=
        Real.rpow_le_rpow hδ.le hnhi cantorExponent_pos.le
      _ = _ := ternary_pow_rpow_cantorExponent n
  calc
    (1 / 4 : ℝ) * δ ^ cantorExponent ≤ (1 / 4 : ℝ) * (1 / 2 : ℝ) ^ n := by
      gcongr
    _ = (1 / 2 : ℝ) ^ (n + 2) := by rw [pow_add]; ring
    _ ≤ cantorMeasure.real (closedBall (circlePoint b) (2 * (1 / 3 : ℝ) ^ (n + 2))) :=
      cantorMeasure_cylinder_mass_lower b (n + 2)
    _ ≤ cantorMeasure.real (closedBall (circlePoint b) δ) :=
      measureReal_mono (closedBall_subset_closedBall hrad)

/-- The measure has exactly the stated Cantor arc as its topological support. -/
theorem support_cantorMeasure : cantorMeasure.support = cantorArc := by
  apply Subset.antisymm
  · exact Measure.support_subset_of_isClosed isClosed_cantorArc cantorMeasure_ae_mem_arc
  · intro z hz
    rw [Measure.mem_support_iff_forall]
    intro U hU
    obtain ⟨ε, hε, hεU⟩ := Metric.mem_nhds_iff.mp hU
    let δ : ℝ := min (ε / 2) 1
    have hδ : 0 < δ := lt_min (by positivity) (by norm_num)
    have hδ1 : δ ≤ 1 := min_le_right _ _
    have hδε : δ < ε := (min_le_left _ _).trans_lt (by linarith)
    have hm := cantorMeasure_mass_lower hz hδ hδ1
    have hpos : 0 < cantorMeasure.real (closedBall z δ) :=
      lt_of_lt_of_le (mul_pos (by norm_num) (Real.rpow_pos_of_pos hδ _)) hm
    have hpos' : 0 < cantorMeasure (closedBall z δ) :=
      (ENNReal.toReal_pos_iff.mp hpos).1
    exact hpos'.trans_le (measure_mono ((closedBall_subset_ball hδε).trans hεU))

theorem cantorMeasure_eventually_mass_lower {z : ℂ} (hz : z ∈ cantorArc) :
    ∀ᶠ δ : ℝ in 𝓝[>] 0,
      (1 / 4 : ℝ) * δ ^ cantorExponent ≤ cantorMeasure.real (closedBall z δ) := by
  have hsmall : ∀ᶠ δ : ℝ in 𝓝[>] 0, δ < 1 :=
    (eventually_lt_nhds (show (0 : ℝ) < 1 by norm_num)).filter_mono nhdsWithin_le_nhds
  filter_upwards [self_mem_nhdsWithin, hsmall] with δ hδ hδ1
  exact cantorMeasure_mass_lower hz hδ hδ1.le

/-- The actual Herglotz integral of the concrete Cantor probability diverges
radially at every point of its Cantor support. -/
theorem herglotzIntegral_real_tendsto_atTop {z : ℂ} (hz : z ∈ cantorArc) :
    Tendsto (fun δ : ℝ => (Herglotz.herglotzIntegral cantorMeasure ((1 - δ) • z)).re)
      (𝓝[>] 0) atTop := by
  exact Herglotz.herglotzIntegral_real_tendsto_atTop_of_mass_lower
    cantorMeasure cantorMeasure_ae_norm z (norm_eq_one_of_mem_cantorArc hz)
    (by norm_num : (0 : ℝ) < 1 / 4) cantorExponent_lt_one
    (cantorMeasure_eventually_mass_lower hz)

/-- A bounded nonzero analytic function has radial limit zero at every point
of this explicitly constructed Cantor support. -/
theorem singularExponential_radial_zero {z : ℂ} (hz : z ∈ cantorArc) :
    Tendsto (fun δ : ℝ => Herglotz.singularExponential cantorMeasure ((1 - δ) • z))
      (𝓝[>] 0) (𝓝 0) := by
  exact Herglotz.singularExponential_tendsto_zero_of_mass_lower
    cantorMeasure cantorMeasure_ae_norm z (norm_eq_one_of_mem_cantorArc hz)
    (by norm_num : (0 : ℝ) < 1 / 4) cantorExponent_lt_one
    (cantorMeasure_eventually_mass_lower hz)

/-- The concrete function is holomorphic throughout the open unit disk. -/
theorem singularExponential_analyticOnNhd :
    AnalyticOnNhd ℂ (Herglotz.singularExponential cantorMeasure) (ball 0 1) :=
  Herglotz.singularExponential_analyticOnNhd cantorMeasure cantorMeasure_ae_norm

theorem singularExponential_ne_zero (z : ℂ) : Herglotz.singularExponential cantorMeasure z ≠ 0 :=
  Herglotz.singularExponential_ne_zero cantorMeasure z

theorem singularExponential_norm_le_one {z : ℂ} (hz : ‖z‖ < 1) :
    ‖Herglotz.singularExponential cantorMeasure z‖ ≤ 1 :=
  Herglotz.singularExponential_norm_le_one cantorMeasure cantorMeasure_ae_norm z hz

/-- The same integral supplies a genuine analytic continuation across every
circle point outside the Cantor arc. -/
theorem singularExponential_analyticOnNhd_compl_arc :
    AnalyticOnNhd ℂ (Herglotz.singularExponential cantorMeasure) cantorArcᶜ := by
  intro z hz
  exact ((Herglotz.herglotzIntegral_analyticOnNhd_compl_support cantorMeasure
    cantorMeasure_ae_norm isClosed_cantorArc cantorMeasure_ae_mem_arc z hz).neg).cexp'

theorem singularExponential_norm_eq_one_off_arc {z : ℂ}
    (hz : ‖z‖ = 1) (hnot : z ∉ cantorArc) :
    ‖Herglotz.singularExponential cantorMeasure z‖ = 1 := by
  obtain ⟨d, hd, hball⟩ := Metric.isOpen_iff.mp isClosed_cantorArc.isOpen_compl z hnot
  apply Herglotz.singularExponential_norm_eq_one_on_circle_of_separation
    cantorMeasure cantorMeasure_ae_norm z hz hd
  filter_upwards [cantorMeasure_ae_mem_arc] with ξ hξ
  apply le_of_not_gt
  intro hlt
  exact (hball (by simpa [mem_ball, dist_eq_norm] using hlt)) hξ

theorem singularExponential_radial_limit_off_arc {z : ℂ} (hnot : z ∉ cantorArc) :
    Tendsto (fun δ : ℝ => Herglotz.singularExponential cantorMeasure ((1 - δ) • z))
      (𝓝[>] 0) (𝓝 (Herglotz.singularExponential cantorMeasure z)) := by
  have ht : Tendsto (fun δ : ℝ => (1 - δ) • z) (𝓝[>] 0) (𝓝 z) := by
    have hid : Tendsto (fun δ : ℝ => δ) (𝓝[>] 0) (𝓝 0) :=
      tendsto_id.mono_left nhdsWithin_le_nhds
    have hscale : Tendsto (fun δ : ℝ => 1 - δ) (𝓝[>] 0) (𝓝 (1 : ℝ)) := by
      simpa using (tendsto_const_nhds (x := (1 : ℝ))).sub hid
    simpa only [one_smul] using hscale.smul (tendsto_const_nhds (x := z))
  exact (singularExponential_analyticOnNhd_compl_arc z hnot).continuousAt.tendsto.comp ht

end GRWTSK.Radial.CantorMeasure
