/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.MeasureAndIntegration.RadialFatCantorStages
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Measure.Continuity
import Mathlib.MeasureTheory.Measure.Real
import Mathlib.Topology.GDelta.Basic

/-!
# A concrete Smith--Volterra interval construction

This realizes the stage lengths of Sections 9.2--9.3 of
`radial_differentiation_across_dimensions.pdf` by recursively splitting each
closed interval into two equal closed subintervals separated by the prescribed
central gap. The interval family and limiting set are concrete definitions.
Closedness, strict component separation, empty interior, and Lebesgue measure
one half are proved here. Exact endpoint densities are proved in the companion
`RadialFatCantorEndpoints` module.
-/

namespace GRWTSK.RadialDifferentiation.SmithVolterraCantor

noncomputable section

open Set Filter MeasureTheory Metric TopologicalSpace
open scoped Topology BigOperators ENNReal
open FatCantorStages

def rightOffset (n : ℕ) : ℝ := componentLength n - componentLength (n + 1)

theorem componentLength_succ_lt (n : ℕ) : componentLength (n + 1) < componentLength n := by
  have hs := componentLength_split n
  have hp := componentLength_pos (n + 1)
  have hg : 0 < gapLength n := by unfold gapLength; positivity
  linarith

theorem rightOffset_pos (n : ℕ) : 0 < rightOffset n :=
  sub_pos.mpr (componentLength_succ_lt n)

theorem rightOffset_lt_length (n : ℕ) : rightOffset n < componentLength n := by
  unfold rightOffset
  linarith [componentLength_pos (n + 1)]

theorem child_length_lt_rightOffset (n : ℕ) : componentLength (n + 1) < rightOffset n := by
  have hs := componentLength_split n
  have hg : 0 < gapLength n := by unfold gapLength; positivity
  unfold rightOffset
  linarith

/-- The actual central gap has the prescribed length `4⁻⁽ⁿ⁺¹⁾`. -/
theorem centralGap_length (n : ℕ) :
    rightOffset n - componentLength (n + 1) = gapLength n := by
  have hs := componentLength_split n
  unfold rightOffset
  linarith

/-- The actual left endpoints of all retained intervals at depth `n`. -/
def leftEndpoints : ℕ → Finset ℝ
  | 0 => {0}
  | n + 1 => by
      classical
      exact leftEndpoints n ∪ (leftEndpoints n).image (fun a ↦ a + rightOffset n)

/-- The finite union of retained intervals after `n` deletions. -/
def stage (n : ℕ) : Set ℝ :=
  ⋃ a ∈ leftEndpoints n, Icc a (a + componentLength n)

/-- The concrete Smith--Volterra--Cantor set. -/
def cantorSet : Set ℝ := ⋂ n, stage n

@[simp] theorem stage_zero : stage 0 = Icc 0 1 := by
  simp [stage, leftEndpoints]

theorem mem_stage_iff {n : ℕ} {x : ℝ} :
    x ∈ stage n ↔ ∃ a ∈ leftEndpoints n, a ≤ x ∧ x ≤ a + componentLength n := by
  simp only [stage, mem_iUnion, mem_Icc, exists_prop]

theorem isClosed_stage (n : ℕ) : IsClosed (stage n) :=
  isClosed_biUnion_finset (fun _ _ ↦ isClosed_Icc)

theorem isClosed_cantorSet : IsClosed cantorSet :=
  isClosed_iInter isClosed_stage

/-- Closed retained components are separated by a strictly positive gap. -/
theorem leftEndpoints_separated (n : ℕ) :
    ∀ a ∈ leftEndpoints n, ∀ b ∈ leftEndpoints n,
      a < b → a + componentLength n < b := by
  classical
  induction n with
  | zero =>
      intro a ha b hb hab
      simp only [leftEndpoints, Finset.mem_singleton] at ha hb
      subst a
      subst b
      exact (lt_irrefl _ hab).elim
  | succ n ih =>
      intro a ha b hb hab
      have hl := componentLength_pos (n + 1)
      have hd := rightOffset_pos n
      have hdl := rightOffset_lt_length n
      have hld := child_length_lt_rightOffset n
      have heq : rightOffset n + componentLength (n + 1) = componentLength n := by
        simp [rightOffset]
      rcases Finset.mem_union.mp ha with ha | ha <;>
        rcases Finset.mem_union.mp hb with hb | hb
      · have h := ih a ha b hb hab
        linarith
      · rcases Finset.mem_image.mp hb with ⟨b, hb', rfl⟩
        rcases lt_trichotomy a b with h | h | h
        · have hsep := ih a ha b hb' h
          linarith
        · subst a
          linarith
        · have hsep := ih b hb' a ha h
          linarith
      · rcases Finset.mem_image.mp ha with ⟨a, ha', rfl⟩
        have hab' : a < b := by linarith
        have hsep := ih a ha' b hb hab'
        linarith
      · rcases Finset.mem_image.mp ha with ⟨a, ha', rfl⟩
        rcases Finset.mem_image.mp hb with ⟨b, hb', rfl⟩
        have hab' : a < b := by linarith
        have hsep := ih a ha' b hb' hab'
        linarith

theorem stage_succ_subset (n : ℕ) : stage (n + 1) ⊆ stage n := by
  classical
  intro x hx
  rcases mem_stage_iff.mp hx with ⟨a, ha, hax, hxa⟩
  rcases Finset.mem_union.mp ha with ha | ha
  · apply mem_stage_iff.mpr
    exact ⟨a, ha, hax, hxa.trans (by linarith [componentLength_succ_lt n])⟩
  · rcases Finset.mem_image.mp ha with ⟨a, ha', rfl⟩
    apply mem_stage_iff.mpr
    refine ⟨a, ha', ?_, ?_⟩
    · linarith [rightOffset_pos n]
    · dsimp [rightOffset] at hxa
      linarith

theorem stage_antitone : Antitone stage := antitone_nat_of_succ_le stage_succ_subset

theorem cantorSet_subset_stage (n : ℕ) : cantorSet ⊆ stage n := iInter_subset _ n

theorem cantorSet_subset_unitInterval : cantorSet ⊆ Icc 0 1 := by
  simpa only [stage_zero] using cantorSet_subset_stage 0

theorem zero_mem_leftEndpoints (n : ℕ) : (0 : ℝ) ∈ leftEndpoints n := by
  classical
  induction n with
  | zero => simp [leftEndpoints]
  | succ n ih => exact Finset.mem_union.mpr (Or.inl ih)

theorem zero_mem_cantorSet : (0 : ℝ) ∈ cantorSet := by
  apply mem_iInter.mpr
  intro n
  apply mem_stage_iff.mpr
  exact ⟨0, zero_mem_leftEndpoints n, le_rfl, by linarith [componentLength_pos n]⟩

theorem rightmost_mem_leftEndpoints (n : ℕ) : 1 - componentLength n ∈ leftEndpoints n := by
  classical
  induction n with
  | zero => simp [leftEndpoints]
  | succ n ih =>
      apply Finset.mem_union.mpr
      right
      apply Finset.mem_image.mpr
      exact ⟨1 - componentLength n, ih, by simp [rightOffset]⟩

theorem one_mem_cantorSet : (1 : ℝ) ∈ cantorSet := by
  apply mem_iInter.mpr
  intro n
  apply mem_stage_iff.mpr
  exact ⟨1 - componentLength n, rightmost_mem_leftEndpoints n,
    by linarith [componentLength_pos n], by linarith⟩

theorem component_midpoint_notMem_next_stage {n : ℕ} {a : ℝ}
    (ha : a ∈ leftEndpoints n) :
    a + componentLength n / 2 ∉ stage (n + 1) := by
  classical
  intro hm
  rcases mem_stage_iff.mp hm with ⟨b, hb, hbmid, hmidb⟩
  have hlen := componentLength_pos n
  have hchild := componentLength_pos (n + 1)
  have hgap : 0 < gapLength n := by unfold gapLength; positivity
  have hsplit := componentLength_split n
  rcases Finset.mem_union.mp hb with hb | hb
  · rcases lt_trichotomy a b with h | h | h
    · have hsep := leftEndpoints_separated n a ha b hb h
      linarith
    · subst b
      linarith
    · have hsep := leftEndpoints_separated n b hb a ha h
      linarith
  · rcases Finset.mem_image.mp hb with ⟨b, hb', rfl⟩
    dsimp [rightOffset] at hbmid hmidb
    rcases lt_trichotomy a b with h | h | h
    · have hsep := leftEndpoints_separated n a ha b hb' h
      linarith
    · subst b
      linarith
    · have hsep := leftEndpoints_separated n b hb' a ha h
      linarith

/-- Every neighborhood of a retained point contains a later deleted midpoint. -/
theorem interior_cantorSet_empty : interior cantorSet = ∅ := by
  apply eq_empty_iff_forall_notMem.mpr
  intro x hx
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hx)
  obtain ⟨n, hn⟩ := (componentLength_tendsto_zero.eventually (Iio_mem_nhds hε)).exists
  rcases mem_stage_iff.mp (cantorSet_subset_stage n (interior_subset hx)) with
    ⟨a, ha, hax, hxa⟩
  have hm : a + componentLength n / 2 ∈ ball x ε := by
    rw [mem_ball, Real.dist_eq, abs_lt]
    constructor <;> linarith [componentLength_pos n]
  exact component_midpoint_notMem_next_stage ha
    (cantorSet_subset_stage (n + 1) (hball hm))

theorem isNowhereDense_cantorSet : IsNowhereDense cantorSet :=
  isClosed_cantorSet.isNowhereDense_iff.mpr interior_cantorSet_empty

theorem frontier_cantorSet : frontier cantorSet = cantorSet := by
  rw [isClosed_cantorSet.frontier_eq, interior_cantorSet_empty, sdiff_empty]

theorem endpoints_disjoint_rightImage (n : ℕ) :
    Disjoint (leftEndpoints n)
      ((leftEndpoints n).image (fun a ↦ a + rightOffset n)) := by
  classical
  apply Finset.disjoint_left.mpr
  intro x hx hximage
  rcases Finset.mem_image.mp hximage with ⟨a, ha, rfl⟩
  have hlt : a < a + rightOffset n := by linarith [rightOffset_pos n]
  have hsep := leftEndpoints_separated n a ha (a + rightOffset n) hx hlt
  linarith [rightOffset_lt_length n]

theorem card_leftEndpoints (n : ℕ) : (leftEndpoints n).card = 2 ^ n := by
  classical
  induction n with
  | zero => simp [leftEndpoints]
  | succ n ih =>
      rw [leftEndpoints, Finset.card_union_of_disjoint (endpoints_disjoint_rightImage n),
        Finset.card_image_of_injective _ (fun _ _ h ↦ add_right_cancel h), ih, pow_succ]
      omega

theorem components_pairwiseDisjoint (n : ℕ) :
    Set.PairwiseDisjoint (leftEndpoints n : Set ℝ)
      (fun a ↦ Icc a (a + componentLength n)) := by
  intro a ha b hb hab
  apply Set.disjoint_left.mpr
  intro x hx hy
  rcases lt_or_gt_of_ne hab with h | h
  · have hsep := leftEndpoints_separated n a ha b hb h
    linarith [hx.2, hy.1]
  · have hsep := leftEndpoints_separated n b hb a ha h
    linarith [hy.2, hx.1]

/-- The numerical total is proved to be the actual Lebesgue measure of the concrete stage. -/
theorem volume_real_stage (n : ℕ) : volume.real (stage n) = retainedTotal n := by
  classical
  calc
    volume.real (stage n) = ∑ a ∈ leftEndpoints n,
        volume.real (Icc a (a + componentLength n)) :=
      measureReal_biUnion_finset (components_pairwiseDisjoint n)
        (fun _ _ ↦ measurableSet_Icc) (fun _ _ ↦ by simp)
    _ = ∑ _a ∈ leftEndpoints n, componentLength n := by
      apply Finset.sum_congr rfl
      intro a ha
      rw [Real.volume_real_Icc_of_le (by linarith [componentLength_pos n])]
      ring
    _ = (2 : ℝ) ^ n * componentLength n := by
      simp [card_leftEndpoints, nsmul_eq_mul]
    _ = retainedTotal n := rfl

theorem volume_cantorSet_ne_top : volume cantorSet ≠ ∞ := by
  apply ne_of_lt
  exact (measure_mono cantorSet_subset_unitInterval).trans_lt (by simp)

/-- The concrete Smith--Volterra set has Lebesgue measure one half. -/
theorem volume_real_cantorSet : volume.real cantorSet = (1 / 2 : ℝ) := by
  have hsets := tendsto_measure_iInter_atTop
    (μ := (volume : Measure ℝ))
    (fun n ↦ (isClosed_stage n).measurableSet.nullMeasurableSet)
    stage_antitone (by refine ⟨0, ?_⟩; simp [stage_zero])
  have hreal := (ENNReal.tendsto_toReal volume_cantorSet_ne_top).comp hsets
  have hnum : Tendsto (fun n ↦ volume.real (stage n)) atTop (𝓝 (1 / 2 : ℝ)) := by
    simpa only [volume_real_stage] using retainedTotal_tendsto_half
  exact tendsto_nhds_unique hreal hnum

theorem volume_cantorSet : volume cantorSet = ENNReal.ofReal (1 / 2 : ℝ) := by
  rw [← ENNReal.ofReal_toReal volume_cantorSet_ne_top]
  exact congrArg ENNReal.ofReal volume_real_cantorSet

theorem volume_cantorSet_pos : 0 < volume cantorSet := by
  rw [volume_cantorSet]
  norm_num

end

end GRWTSK.RadialDifferentiation.SmithVolterraCantor
