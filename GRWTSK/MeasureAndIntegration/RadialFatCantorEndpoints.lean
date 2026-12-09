/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.MeasureAndIntegration.RadialSmithVolterraCantor
import GRWTSK.MeasureAndIntegration.RadialEssentialBoundary

/-!
# Exact component masses and endpoint densities for the concrete fat Cantor set

This proves the concrete claims of Sections 9.2--9.3 of
`radial_differentiation_across_dimensions.pdf`: exact retained and missing mass
inside every component; a retained-side density error bounded by `8r`; density
one half at every deleted-gap endpoint and at zero and one; density of the
deleted-gap endpoints in the full set; nullity of the essential boundary; and
density one at almost every point of the positive-measure topological boundary.
Both open- and closed-ball density conventions are related by a proved theorem.
The general density-one distance derivative and higher-dimensional radial
fat-Cantor sets belong to separate analytic claims, not to these theorems.
-/

namespace GRWTSK.RadialDifferentiation.SmithVolterraCantor

noncomputable section

open Set Filter MeasureTheory Metric TopologicalSpace
open scoped Topology BigOperators ENNReal
open FatCantorStages EssentialBoundary

def descendantEndpoints (n : ℕ) (a : ℝ) : ℕ → Finset ℝ
  | 0 => {a}
  | k + 1 => by
      classical
      exact descendantEndpoints n a k ∪
        (descendantEndpoints n a k).image (fun b ↦ b + rightOffset (n + k))

def descendantStage (n : ℕ) (a : ℝ) (k : ℕ) : Set ℝ :=
  ⋃ b ∈ descendantEndpoints n a k, Icc b (b + componentLength (n + k))

def descendantCantor (n : ℕ) (a : ℝ) : Set ℝ := ⋂ k, descendantStage n a k

@[simp] theorem descendantStage_zero (n : ℕ) (a : ℝ) :
    descendantStage n a 0 = Icc a (a + componentLength n) := by
  simp [descendantStage, descendantEndpoints]

theorem mem_descendantStage_iff {n k : ℕ} {a x : ℝ} :
    x ∈ descendantStage n a k ↔ ∃ b ∈ descendantEndpoints n a k,
      b ≤ x ∧ x ≤ b + componentLength (n + k) := by
  simp only [descendantStage, mem_iUnion, mem_Icc, exists_prop]

theorem descendantEndpoints_subset {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) (k : ℕ) :
    descendantEndpoints n a k ⊆ leftEndpoints (n + k) := by
  classical
  induction k with
  | zero => simpa [descendantEndpoints] using ha
  | succ k ih =>
      intro b hb
      change b ∈ leftEndpoints ((n + k) + 1)
      rcases Finset.mem_union.mp hb with hb | hb
      · exact Finset.mem_union.mpr (Or.inl (ih hb))
      · rcases Finset.mem_image.mp hb with ⟨b, hb', rfl⟩
        exact Finset.mem_union.mpr (Or.inr (Finset.mem_image.mpr ⟨b, ih hb', rfl⟩))

theorem descendantStage_subset {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) (k : ℕ) :
    descendantStage n a k ⊆ stage (n + k) := by
  intro x hx
  rcases mem_descendantStage_iff.mp hx with ⟨b, hb, hbx, hxb⟩
  exact mem_stage_iff.mpr ⟨b, descendantEndpoints_subset ha k hb, hbx, hxb⟩

theorem descendantStage_succ_subset (n k : ℕ) (a : ℝ) :
    descendantStage n a (k + 1) ⊆ descendantStage n a k := by
  classical
  intro x hx
  rcases mem_descendantStage_iff.mp hx with ⟨b, hb, hbx, hxb⟩
  change x ≤ b + componentLength ((n + k) + 1) at hxb
  rcases Finset.mem_union.mp hb with hb | hb
  · exact mem_descendantStage_iff.mpr ⟨b, hb, hbx,
      hxb.trans (by linarith [componentLength_succ_lt (n + k)])⟩
  · rcases Finset.mem_image.mp hb with ⟨b, hb', rfl⟩
    apply mem_descendantStage_iff.mpr
    refine ⟨b, hb', ?_, ?_⟩
    · linarith [rightOffset_pos (n + k)]
    · dsimp [rightOffset] at hxb
      linarith

theorem descendantStage_antitone (n : ℕ) (a : ℝ) : Antitone (descendantStage n a) :=
  antitone_nat_of_succ_le (fun k ↦ descendantStage_succ_subset n k a)

theorem descendantCantor_subset_root (n : ℕ) (a : ℝ) :
    descendantCantor n a ⊆ Icc a (a + componentLength n) := by
  simpa only [descendantCantor, descendantStage_zero] using
    (iInter_subset (descendantStage n a) 0)

theorem descendantCantor_subset_cantorSet {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    descendantCantor n a ⊆ cantorSet := by
  intro x hx
  apply mem_iInter.mpr
  intro m
  exact stage_antitone (by omega : m ≤ n + m)
    (descendantStage_subset ha m (mem_iInter.mp hx m))

theorem isClosed_descendantStage (n k : ℕ) (a : ℝ) : IsClosed (descendantStage n a k) :=
  isClosed_biUnion_finset (fun _ _ ↦ isClosed_Icc)

theorem descendantEndpoints_disjoint_rightImage {n : ℕ} {a : ℝ}
    (ha : a ∈ leftEndpoints n) (k : ℕ) :
    Disjoint (descendantEndpoints n a k)
      ((descendantEndpoints n a k).image (fun b ↦ b + rightOffset (n + k))) := by
  classical
  apply Finset.disjoint_left.mpr
  intro x hx hximage
  rcases Finset.mem_image.mp hximage with ⟨b, hb, rfl⟩
  have hsep := leftEndpoints_separated (n + k) b (descendantEndpoints_subset ha k hb)
    (b + rightOffset (n + k)) (descendantEndpoints_subset ha k hx)
    (by linarith [rightOffset_pos (n + k)])
  linarith [rightOffset_lt_length (n + k)]

theorem card_descendantEndpoints {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) (k : ℕ) :
    (descendantEndpoints n a k).card = 2 ^ k := by
  classical
  induction k with
  | zero => simp [descendantEndpoints]
  | succ k ih =>
      rw [descendantEndpoints,
        Finset.card_union_of_disjoint (descendantEndpoints_disjoint_rightImage ha k),
        Finset.card_image_of_injective _ (fun _ _ h ↦ add_right_cancel h), ih, pow_succ]
      omega

theorem descendantComponents_pairwiseDisjoint {n : ℕ} {a : ℝ}
    (ha : a ∈ leftEndpoints n) (k : ℕ) :
    Set.PairwiseDisjoint (descendantEndpoints n a k : Set ℝ)
      (fun b ↦ Icc b (b + componentLength (n + k))) := by
  intro b hb c hc hbc
  exact components_pairwiseDisjoint (n + k)
    (descendantEndpoints_subset ha k hb) (descendantEndpoints_subset ha k hc) hbc

theorem volume_real_descendantStage {n : ℕ} {a : ℝ}
    (ha : a ∈ leftEndpoints n) (k : ℕ) :
    volume.real (descendantStage n a k) = (2 : ℝ) ^ k * componentLength (n + k) := by
  classical
  calc
    volume.real (descendantStage n a k) = ∑ b ∈ descendantEndpoints n a k,
        volume.real (Icc b (b + componentLength (n + k))) :=
      measureReal_biUnion_finset (descendantComponents_pairwiseDisjoint ha k)
        (fun _ _ ↦ measurableSet_Icc) (fun _ _ ↦ by simp)
    _ = ∑ _b ∈ descendantEndpoints n a k, componentLength (n + k) := by
      apply Finset.sum_congr rfl
      intro b hb
      rw [Real.volume_real_Icc_of_le (by linarith [componentLength_pos (n + k)])]
      ring
    _ = (2 : ℝ) ^ k * componentLength (n + k) := by
      simp [card_descendantEndpoints ha, nsmul_eq_mul]

theorem descendantTotal_eq (n k : ℕ) :
    (2 : ℝ) ^ k * componentLength (n + k) =
      allocatedRetainedMass n + allocatedMissingMass n * (1 / 2 : ℝ) ^ k := by
  calc
    (2 : ℝ) ^ k * componentLength (n + k) =
        (1 / 2 : ℝ) * (1 / 2 : ℝ) ^ n * ((2 : ℝ) * (1 / 2 : ℝ)) ^ k +
        (1 / 2 : ℝ) * (1 / 4 : ℝ) ^ n * ((2 : ℝ) * (1 / 4 : ℝ)) ^ k := by
      simp only [componentLength, pow_add, mul_pow]
      ring
    _ = _ := by norm_num [allocatedRetainedMass, allocatedMissingMass]

theorem volume_descendantCantor_ne_top (n : ℕ) (a : ℝ) :
    volume (descendantCantor n a) ≠ ∞ := by
  apply ne_of_lt
  exact (measure_mono (descendantCantor_subset_root n a)).trans_lt (by simp)

theorem volume_real_descendantCantor {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    volume.real (descendantCantor n a) = allocatedRetainedMass n := by
  have hsets := tendsto_measure_iInter_atTop
    (μ := (volume : Measure ℝ))
    (fun k ↦ (isClosed_descendantStage n k a).measurableSet.nullMeasurableSet)
    (descendantStage_antitone n a) (by refine ⟨0, ?_⟩; simp)
  have hreal := (ENNReal.tendsto_toReal (volume_descendantCantor_ne_top n a)).comp hsets
  have hp := tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 / 2 : ℝ) < 1)
  have hnum : Tendsto (fun k ↦ volume.real (descendantStage n a k)) atTop
      (𝓝 (allocatedRetainedMass n)) := by
    simp_rw [volume_real_descendantStage ha, descendantTotal_eq]
    simpa only [mul_zero, add_zero] using
      (hp.const_mul (allocatedMissingMass n)).const_add (allocatedRetainedMass n)
  exact tendsto_nhds_unique hreal hnum

/-- The actual future missing measure inside every retained component has the report's bound. -/
theorem component_missing_mass_le {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    volume.real (Icc a (a + componentLength n) \ cantorSet) ≤ allocatedMissingMass n := by
  have hsub : descendantCantor n a ⊆ Icc a (a + componentLength n) ∩ cantorSet := by
    intro x hx
    exact ⟨descendantCantor_subset_root n a hx, descendantCantor_subset_cantorSet ha hx⟩
  have hlower := measureReal_mono (μ := (volume : Measure ℝ)) hsub
    (measure_ne_top_of_subset inter_subset_left (by simp))
  rw [volume_real_descendantCantor ha] at hlower
  have hsum := measureReal_inter_add_sdiff (μ := (volume : Measure ℝ))
    (s := Icc a (a + componentLength n)) isClosed_cantorSet.measurableSet (by simp)
  rw [Real.volume_real_Icc_of_le (by linarith [componentLength_pos n])] at hsum
  have heq := componentLength_eq_allocations n
  linarith

/-- Every concrete stage component retains exactly the mass asserted in the report. -/
theorem component_retained_mass_eq {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    volume.real (cantorSet ∩ Icc a (a + componentLength n)) = allocatedRetainedMass n := by
  classical
  have hlower : ∀ b ∈ leftEndpoints n, allocatedRetainedMass n ≤
      volume.real (cantorSet ∩ Icc b (b + componentLength n)) := by
    intro b hb
    have hm := component_missing_mass_le hb
    have hs := measureReal_inter_add_sdiff (μ := (volume : Measure ℝ))
      (s := Icc b (b + componentLength n)) isClosed_cantorSet.measurableSet (by simp)
    rw [inter_comm, Real.volume_real_Icc_of_le (by linarith [componentLength_pos n])] at hs
    have heq := componentLength_eq_allocations n
    linarith
  have hunion : cantorSet = ⋃ b ∈ leftEndpoints n,
      cantorSet ∩ Icc b (b + componentLength n) := by
    ext x
    simp only [mem_iUnion, mem_inter_iff, mem_Icc, exists_prop]
    constructor
    · intro hx
      rcases mem_stage_iff.mp (cantorSet_subset_stage n hx) with ⟨b, hb, hbx, hxb⟩
      exact ⟨b, hb, hx, hbx, hxb⟩
    · rintro ⟨b, hb, hx, _⟩
      exact hx
  have hd : Set.PairwiseDisjoint (leftEndpoints n : Set ℝ)
      (fun b ↦ cantorSet ∩ Icc b (b + componentLength n)) := by
    intro b hb c hc hbc
    exact (components_pairwiseDisjoint n hb hc hbc).mono inter_subset_right inter_subset_right
  have hsumMass : (∑ b ∈ leftEndpoints n,
      volume.real (cantorSet ∩ Icc b (b + componentLength n))) = (1 / 2 : ℝ) := by
    rw [← measureReal_biUnion_finset hd
      (fun _ _ ↦ isClosed_cantorSet.measurableSet.inter measurableSet_Icc)
      (fun _ _ ↦ measure_ne_top_of_subset inter_subset_right (by simp)),
      ← hunion, volume_real_cantorSet]
  have hsumAllocated : (∑ _b ∈ leftEndpoints n, allocatedRetainedMass n) = (1 / 2 : ℝ) := by
    simp only [Finset.sum_const, nsmul_eq_mul, card_leftEndpoints, Nat.cast_pow, Nat.cast_ofNat]
    calc
      (2 : ℝ) ^ n * allocatedRetainedMass n = (1 / 2 : ℝ) *
          ((2 : ℝ) * (1 / 2 : ℝ)) ^ n := by
        simp only [allocatedRetainedMass, mul_pow]
        ring
      _ = _ := by norm_num
  exact ((Finset.sum_eq_sum_iff_of_le hlower).mp
    (hsumAllocated.trans hsumMass.symm) a ha).symm

theorem component_missing_mass_eq {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    volume.real (Icc a (a + componentLength n) \ cantorSet) = allocatedMissingMass n := by
  have hs := measureReal_inter_add_sdiff (μ := (volume : Measure ℝ))
    (s := Icc a (a + componentLength n)) isClosed_cantorSet.measurableSet (by simp)
  rw [inter_comm, component_retained_mass_eq ha,
    Real.volume_real_Icc_of_le (by linarith [componentLength_pos n])] at hs
  have heq := componentLength_eq_allocations n
  linarith

theorem leftEndpoints_monotone : Monotone leftEndpoints := by
  classical
  apply monotone_nat_of_le_succ
  intro n a ha
  exact Finset.mem_union.mpr (Or.inl ha)

/-- The right endpoint of a component remains a right endpoint at every finer stage. -/
theorem rightEndpoint_persistent {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) (k : ℕ) :
    a + componentLength n - componentLength (n + k) ∈ leftEndpoints (n + k) := by
  classical
  induction k with
  | zero => simpa using ha
  | succ k ih =>
      change a + componentLength n - componentLength ((n + k) + 1) ∈
        leftEndpoints ((n + k) + 1)
      apply Finset.mem_union.mpr
      right
      apply Finset.mem_image.mpr
      exact ⟨a + componentLength n - componentLength (n + k), ih,
        by simp [rightOffset]⟩

/-- Each small positive radius lies between two consecutive retained lengths. -/
theorem exists_bracketing_stage (n : ℕ) {r : ℝ} (hr : 0 < r)
    (hrtop : r ≤ componentLength n) :
    ∃ m, n ≤ m ∧ componentLength (m + 1) ≤ r ∧ r ≤ componentLength m := by
  classical
  have hex : ∃ k : ℕ, componentLength (n + k + 1) ≤ r := by
    obtain ⟨m, hsmall, hlarge⟩ :=
      ((componentLength_tendsto_zero.eventually (Iio_mem_nhds hr)).and
        (eventually_ge_atTop (n + 1))).exists
    refine ⟨m - (n + 1), ?_⟩
    have hidx : n + (m - (n + 1)) + 1 = m := by omega
    simpa only [hidx] using hsmall.le
  let k := Nat.find hex
  refine ⟨n + k, by omega, Nat.find_spec hex, ?_⟩
  by_cases hk : k = 0
  · simpa only [hk, Nat.add_zero] using hrtop
  · have hprev : ¬ componentLength (n + (k - 1) + 1) ≤ r :=
      Nat.find_min hex (show k - 1 < k by omega)
    have hidx : n + (k - 1) + 1 = n + k := by omega
    rw [hidx] at hprev
    exact (lt_of_not_ge hprev).le

/-- The stage estimate implies a linear-in-radius density error bound. -/
theorem missing_fraction_le_linear (n : ℕ) {r : ℝ}
    (hr : componentLength (n + 1) ≤ r) : allocatedMissingMass n / r ≤ 8 * r := by
  have hrpos : 0 < r := (componentLength_pos (n + 1)).trans_le hr
  have hq : (1 / 2 : ℝ) ^ n ≤ 4 * r := by
    dsimp [componentLength] at hr
    simp only [pow_succ] at hr
    nlinarith [pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 4) n]
  apply (div_le_iff₀ hrpos).mpr
  rw [allocatedMissingMass, quarter_pow_eq_half_pow_sq]
  have hprod := mul_nonneg (sub_nonneg.mpr hq)
    (show 0 ≤ 4 * r + (1 / 2 : ℝ) ^ n by positivity)
  nlinarith

theorem interval_ratio_error_eq_missing {s : Set ℝ} (hs : MeasurableSet s)
    {a b r : ℝ} (hr : 0 < r) (hvol : volume.real (Icc a b) = r) :
    |volume.real (s ∩ Icc a b) / r - 1| = volume.real (Icc a b \ s) / r := by
  have hsum := measureReal_inter_add_sdiff (μ := (volume : Measure ℝ))
    (s := Icc a b) hs (by simp)
  rw [inter_comm, hvol] at hsum
  have heq : volume.real (s ∩ Icc a b) / r - 1 =
      -(volume.real (Icc a b \ s) / r) := by
    field_simp
    linarith
  rw [heq, abs_neg, abs_of_nonneg (by positivity)]

/-- Quantitative retained-side density at every left endpoint of every stage component. -/
theorem right_density_error_of_leftEndpoint {n : ℕ} {a : ℝ}
    (ha : a ∈ leftEndpoints n) {r : ℝ} (hr : 0 < r) (hrtop : r ≤ componentLength n) :
    |volume.real (cantorSet ∩ Icc a (a + r)) / r - 1| ≤ 8 * r := by
  obtain ⟨m, hnm, hlow, hhigh⟩ := exists_bracketing_stage n hr hrtop
  have ham : a ∈ leftEndpoints m := leftEndpoints_monotone hnm ha
  have hsub : Icc a (a + r) \ cantorSet ⊆
      Icc a (a + componentLength m) \ cantorSet := by
    rintro x ⟨⟨hax, hxa⟩, hxc⟩
    exact ⟨⟨hax, by linarith⟩, hxc⟩
  have hmissing : volume.real (Icc a (a + r) \ cantorSet) ≤ allocatedMissingMass m :=
    (measureReal_mono (μ := (volume : Measure ℝ)) hsub
      (measure_ne_top_of_subset sdiff_subset (by simp))).trans (component_missing_mass_le ham)
  rw [interval_ratio_error_eq_missing isClosed_cantorSet.measurableSet hr
    (by rw [Real.volume_real_Icc_of_le (by linarith)]; ring)]
  exact (div_le_div_of_nonneg_right hmissing hr.le).trans (missing_fraction_le_linear m hlow)

theorem right_density_one_of_leftEndpoint {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    Tendsto (fun r : ℝ ↦ volume.real (cantorSet ∩ Icc a (a + r)) / r)
      (𝓝[>] (0 : ℝ)) (𝓝 1) := by
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  apply squeeze_zero' (Eventually.of_forall (fun _ ↦ norm_nonneg _))
  · filter_upwards [Ioo_mem_nhdsGT (componentLength_pos n)] with r hr
    simpa only [Real.norm_eq_abs] using right_density_error_of_leftEndpoint ha hr.1 hr.2.le
  · change Tendsto (fun r : ℝ ↦ 8 * r) (𝓝[>] (0 : ℝ)) (𝓝 0)
    simpa only [mul_zero, id_eq] using
      (tendsto_id'.2 nhdsWithin_le_nhds : Tendsto (fun r : ℝ ↦ r) (𝓝[>] (0 : ℝ)) (𝓝 0)).const_mul 8

theorem left_density_error_of_rightEndpoint {n : ℕ} {a : ℝ}
    (ha : a ∈ leftEndpoints n) {r : ℝ} (hr : 0 < r) (hrtop : r ≤ componentLength n) :
    |volume.real (cantorSet ∩ Icc (a + componentLength n - r) (a + componentLength n)) /
      r - 1| ≤ 8 * r := by
  obtain ⟨m, hnm, hlow, hhigh⟩ := exists_bracketing_stage n hr hrtop
  have ham : a + componentLength n - componentLength m ∈ leftEndpoints m := by
    simpa only [Nat.add_sub_of_le hnm] using rightEndpoint_persistent ha (m - n)
  have hsub : Icc (a + componentLength n - r) (a + componentLength n) \ cantorSet ⊆
      Icc (a + componentLength n - componentLength m)
        ((a + componentLength n - componentLength m) + componentLength m) \ cantorSet := by
    rintro x ⟨⟨hax, hxa⟩, hxc⟩
    exact ⟨⟨by linarith, by linarith⟩, hxc⟩
  have hmissing : volume.real (Icc (a + componentLength n - r)
      (a + componentLength n) \ cantorSet) ≤ allocatedMissingMass m :=
    (measureReal_mono (μ := (volume : Measure ℝ)) hsub
      (measure_ne_top_of_subset sdiff_subset (by simp))).trans (component_missing_mass_le ham)
  rw [interval_ratio_error_eq_missing isClosed_cantorSet.measurableSet hr
    (by rw [Real.volume_real_Icc_of_le (by linarith)]; ring)]
  exact (div_le_div_of_nonneg_right hmissing hr.le).trans (missing_fraction_le_linear m hlow)

theorem left_density_one_of_rightEndpoint {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    Tendsto (fun r : ℝ ↦ volume.real (cantorSet ∩
      Icc (a + componentLength n - r) (a + componentLength n)) / r)
      (𝓝[>] (0 : ℝ)) (𝓝 1) := by
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  apply squeeze_zero' (Eventually.of_forall (fun _ ↦ norm_nonneg _))
  · filter_upwards [Ioo_mem_nhdsGT (componentLength_pos n)] with r hr
    simpa only [Real.norm_eq_abs] using left_density_error_of_rightEndpoint ha hr.1 hr.2.le
  · change Tendsto (fun r : ℝ ↦ 8 * r) (𝓝[>] (0 : ℝ)) (𝓝 0)
    simpa only [mul_zero, id_eq] using
      (tendsto_id'.2 nhdsWithin_le_nhds : Tendsto (fun r : ℝ ↦ r) (𝓝[>] (0 : ℝ)) (𝓝 0)).const_mul 8

theorem leftEndpoint_mem_cantorSet {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) : a ∈ cantorSet := by
  apply mem_iInter.mpr
  intro m
  rcases le_total n m with hnm | hmn
  · apply mem_stage_iff.mpr
    exact ⟨a, leftEndpoints_monotone hnm ha, le_rfl, by linarith [componentLength_pos m]⟩
  · apply stage_antitone hmn
    exact mem_stage_iff.mpr ⟨a, ha, le_rfl, by linarith [componentLength_pos n]⟩

theorem rightEndpoint_mem_cantorSet {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    a + componentLength n ∈ cantorSet := by
  apply mem_iInter.mpr
  intro m
  rcases le_total n m with hnm | hmn
  · have ham : a + componentLength n - componentLength m ∈ leftEndpoints m := by
      simpa only [Nat.add_sub_of_le hnm] using rightEndpoint_persistent ha (m - n)
    exact mem_stage_iff.mpr ⟨_, ham, by linarith [componentLength_pos m], by linarith⟩
  · apply stage_antitone hmn
    exact mem_stage_iff.mpr ⟨a, ha, by linarith [componentLength_pos n], le_rfl⟩

theorem centralGap_disjoint_cantorSet {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    Disjoint cantorSet (Ioo (a + componentLength (n + 1)) (a + rightOffset n)) := by
  classical
  apply Set.disjoint_left.mpr
  intro x hx hgap
  rcases mem_stage_iff.mp (cantorSet_subset_stage (n + 1) hx) with ⟨b, hb, hbx, hxb⟩
  have hl := componentLength_pos (n + 1)
  have hlen := componentLength_pos n
  have hlt := componentLength_succ_lt n
  have hd := rightOffset_pos n
  have hdl := rightOffset_lt_length n
  rcases Finset.mem_union.mp hb with hb | hb
  · rcases lt_trichotomy a b with h | h | h
    · have hs := leftEndpoints_separated n a ha b hb h
      linarith [hgap.2]
    · subst b
      linarith [hgap.1]
    · have hs := leftEndpoints_separated n b hb a ha h
      linarith [hgap.1]
  · rcases Finset.mem_image.mp hb with ⟨b, hb', rfl⟩
    rcases lt_trichotomy a b with h | h | h
    · have hs := leftEndpoints_separated n a ha b hb' h
      linarith [hgap.2]
    · subst b
      linarith [hgap.2]
    · have hs := leftEndpoints_separated n b hb' a ha h
      dsimp [rightOffset] at hxb
      linarith [hgap.1]

/-- Every deleted gap's left endpoint has symmetric density exactly one half. -/
theorem leftGapEndpoint_density_half {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    HasBallDensity volume cantorSet (a + componentLength (n + 1)) (1 / 2) := by
  classical
  have ha' : a ∈ leftEndpoints (n + 1) := Finset.mem_union.mpr (Or.inl ha)
  apply endpoint_density_half_of_right_gap
    (sub_pos.mpr (child_length_lt_rightOffset n))
  · convert centralGap_disjoint_cantorSet ha using 1
    congr 1
    ring
  · exact left_density_one_of_rightEndpoint ha'

/-- Every deleted gap's right endpoint has symmetric density exactly one half. -/
theorem rightGapEndpoint_density_half {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    HasBallDensity volume cantorSet (a + rightOffset n) (1 / 2) := by
  classical
  have ha' : a + rightOffset n ∈ leftEndpoints (n + 1) :=
    Finset.mem_union.mpr (Or.inr (Finset.mem_image.mpr ⟨a, ha, rfl⟩))
  apply endpoint_density_half_of_left_gap
    (sub_pos.mpr (child_length_lt_rightOffset n))
  · convert centralGap_disjoint_cantorSet ha using 1
    congr 1
    ring
  · exact right_density_one_of_leftEndpoint ha'

theorem zero_density_half : HasBallDensity volume cantorSet 0 (1 / 2) := by
  apply endpoint_density_half_of_left_gap (δ := 1) (by norm_num)
  · apply Set.disjoint_left.mpr
    intro x hx hgap
    have hnonneg := (cantorSet_subset_unitInterval hx).1
    linarith [hgap.2]
  · exact right_density_one_of_leftEndpoint (zero_mem_leftEndpoints 0)

theorem one_density_half : HasBallDensity volume cantorSet 1 (1 / 2) := by
  apply endpoint_density_half_of_right_gap (δ := 1) (by norm_num)
  · apply Set.disjoint_left.mpr
    intro x hx hgap
    have hle := (cantorSet_subset_unitInterval hx).2
    linarith [hgap.1]
  · simpa only [componentLength_zero, zero_add] using
      left_density_one_of_rightEndpoint (zero_mem_leftEndpoints 0)

theorem mem_essentialBoundary_of_density_half {x : ℝ}
    (hx : HasBallDensity volume cantorSet x (1 / 2)) :
    x ∈ essentialBoundary volume cantorSet := by
  rintro (hzero | hone)
  · have h : (1 / 2 : ℝ) = 0 := tendsto_nhds_unique hx hzero
    norm_num at h
  · have h : (1 / 2 : ℝ) = 1 := tendsto_nhds_unique hx hone
    norm_num at h

def deletedGapEndpoints : Set ℝ :=
  {x | ∃ n a, a ∈ leftEndpoints n ∧
    (x = a + componentLength (n + 1) ∨ x = a + rightOffset n)}

theorem deletedGapEndpoints_subset_cantorSet : deletedGapEndpoints ⊆ cantorSet := by
  classical
  rintro x ⟨n, a, ha, hx | hx⟩
  · subst x
    exact rightEndpoint_mem_cantorSet (n := n + 1) (Finset.mem_union.mpr (Or.inl ha))
  · subst x
    exact leftEndpoint_mem_cantorSet (n := n + 1)
      (Finset.mem_union.mpr (Or.inr (Finset.mem_image.mpr ⟨a, ha, rfl⟩)))

theorem deletedGapEndpoints_subset_essentialBoundary :
    deletedGapEndpoints ⊆ essentialBoundary volume cantorSet := by
  rintro x ⟨n, a, ha, hx | hx⟩
  · subst x
    exact mem_essentialBoundary_of_density_half (leftGapEndpoint_density_half ha)
  · subst x
    exact mem_essentialBoundary_of_density_half (rightGapEndpoint_density_half ha)

/-- Deleted-gap endpoints are dense in the concrete fat Cantor set. -/
theorem closure_deletedGapEndpoints : closure deletedGapEndpoints = cantorSet := by
  apply Subset.antisymm
    (closure_minimal deletedGapEndpoints_subset_cantorSet isClosed_cantorSet)
  intro x hx
  apply Metric.mem_closure_iff.mpr
  intro ε hε
  obtain ⟨n, hn⟩ := (componentLength_tendsto_zero.eventually (Iio_mem_nhds hε)).exists
  rcases mem_stage_iff.mp (cantorSet_subset_stage n hx) with ⟨a, ha, hax, hxa⟩
  refine ⟨a + componentLength (n + 1), ⟨n, a, ha, Or.inl rfl⟩, ?_⟩
  rw [Real.dist_eq, abs_lt]
  constructor <;> linarith [componentLength_pos (n + 1), componentLength_succ_lt n]

/-- On the real line the closed-ball density equals the report's open-ball density. -/
theorem real_hasBallDensity_iff_hasOpenBallDensity (s : Set ℝ) (x t : ℝ) :
    HasBallDensity volume s x t ↔ HasOpenBallDensity volume s x t := by
  apply tendsto_congr'
  filter_upwards [self_mem_nhdsWithin] with r hr
  apply ballRatio_eq_openBallRatio_of_ae
  rw [ae_eq_set]
  constructor
  · rw [closedBall_sdiff_ball]
    exact Measure.addHaar_sphere_of_ne_zero volume x (ne_of_gt hr)
  · rw [Set.sdiff_eq_empty.mpr ball_subset_closedBall, measure_empty]

theorem essentialBoundary_eq_openEssentialBoundary :
    essentialBoundary volume cantorSet = openEssentialBoundary volume cantorSet := by
  ext x
  simp only [essentialBoundary, openEssentialBoundary, mem_ofPred_eq,
    real_hasBallDensity_iff_hasOpenBallDensity]

theorem leftGapEndpoint_open_density_half {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    HasOpenBallDensity volume cantorSet (a + componentLength (n + 1)) (1 / 2) :=
  (real_hasBallDensity_iff_hasOpenBallDensity _ _ _).mp (leftGapEndpoint_density_half ha)

theorem rightGapEndpoint_open_density_half {n : ℕ} {a : ℝ} (ha : a ∈ leftEndpoints n) :
    HasOpenBallDensity volume cantorSet (a + rightOffset n) (1 / 2) :=
  (real_hasBallDensity_iff_hasOpenBallDensity _ _ _).mp (rightGapEndpoint_density_half ha)

theorem zero_open_density_half : HasOpenBallDensity volume cantorSet 0 (1 / 2) :=
  (real_hasBallDensity_iff_hasOpenBallDensity _ _ _).mp zero_density_half

theorem one_open_density_half : HasOpenBallDensity volume cantorSet 1 (1 / 2) :=
  (real_hasBallDensity_iff_hasOpenBallDensity _ _ _).mp one_density_half

theorem measure_essentialBoundary_cantorSet : volume (essentialBoundary volume cantorSet) = 0 :=
  measure_essentialBoundary_eq_zero volume isClosed_cantorSet.measurableSet

theorem ae_cantorSet_density_one :
    ∀ᵐ x ∂volume.restrict cantorSet, HasBallDensity volume cantorSet x 1 :=
  ae_restrict_density_one volume isClosed_cantorSet.measurableSet

theorem measure_openEssentialBoundary_cantorSet :
    volume (openEssentialBoundary volume cantorSet) = 0 := by
  rw [← essentialBoundary_eq_openEssentialBoundary]
  exact measure_essentialBoundary_cantorSet

theorem ae_cantorSet_open_density_one :
    ∀ᵐ x ∂volume.restrict cantorSet, HasOpenBallDensity volume cantorSet x 1 := by
  filter_upwards [ae_cantorSet_density_one] with x hx
  exact (real_hasBallDensity_iff_hasOpenBallDensity _ _ _).mp hx

end

end GRWTSK.RadialDifferentiation.SmithVolterraCantor
