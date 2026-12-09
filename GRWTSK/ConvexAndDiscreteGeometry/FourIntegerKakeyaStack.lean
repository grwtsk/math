/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Nat.Pairing
import Mathlib.MeasureTheory.Measure.Prod

/-!
# A compact dyadic stack of four-integer Kakeya ellipses

The height interval at level `j` is `[2⁻ʲ⁻¹, 2⁻ʲ]`, written using natural powers
of `1/2`. The closure is controlled by finite initial stacks and a shrinking
ambient cylinder. This proves the sharp uniform upper bound `25π/4` without
assuming that the closure preserves the measure of the unclosed union.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack

open MeasureTheory Filter
open scoped Topology BigOperators
open FourIntegerKakeya

def height (n : ℕ) : ℝ := (1 / 2) ^ n

theorem height_nonneg (n : ℕ) : 0 ≤ height n := by
  unfold height
  positivity

theorem height_antitone : Antitone height := by
  intro m n hmn
  exact pow_le_pow_of_le_one (by norm_num) (by norm_num) hmn

theorem height_le_one (n : ℕ) : height n ≤ 1 := by
  simpa [height] using height_antitone (Nat.zero_le n)

theorem height_step (n : ℕ) : height (n + 1) = height n / 2 := by
  simp [height, pow_succ, div_eq_mul_inv]

theorem height_width (n : ℕ) : height n - height (n + 1) = height (n + 1) := by
  rw [height_step]
  ring

theorem sum_heights (N : ℕ) : ∑ n ∈ Finset.range N, height (n + 1) = 1 - height N := by
  induction N with
  | zero => simp [height]
  | succ N ih =>
    rw [Finset.sum_range_succ, ih, height_step]
    ring

def slab (labels : ℕ → Label) (n : ℕ) : Set (ℂ × ℝ) :=
  region (labels n) ×ˢ Set.Icc (height (n + 1)) (height n)

def stack (labels : ℕ → Label) : Set (ℂ × ℝ) := closure (⋃ n : ℕ, slab labels n)

def head (labels : ℕ → Label) (N : ℕ) : Set (ℂ × ℝ) :=
  ⋃ n ∈ Finset.range N, slab labels n

def tail (N : ℕ) : Set (ℂ × ℝ) :=
  Metric.closedBall (0 : ℂ) 4 ×ˢ Set.Icc 0 (height N)

theorem isCompact_slab (labels : ℕ → Label) (n : ℕ) : IsCompact (slab labels n) := by
  exact (isCompact_region (labels n)).prod isCompact_Icc

theorem isClosed_head (labels : ℕ → Label) (N : ℕ) : IsClosed (head labels N) := by
  exact isClosed_biUnion_finset (fun n _ => (isCompact_slab labels n).isClosed)

theorem isCompact_tail (N : ℕ) : IsCompact (tail N) := by
  exact (isCompact_closedBall (0 : ℂ) 4).prod isCompact_Icc

/-- Every sufficiently high-index slab lies in the shrinking common cylinder. -/
theorem slab_subset_tail (labels : ℕ → Label) {n N : ℕ} (hN : N ≤ n) :
    slab labels n ⊆ tail N := by
  rintro ⟨z, t⟩ ⟨hz, ht⟩
  refine ⟨region_subset_common_disk (labels n) hz, ?_⟩
  exact ⟨(height_nonneg (n + 1)).trans ht.1, ht.2.trans (height_antitone hN)⟩

/-- Crucial closure-safe enclosure: the finite head and the ambient tail are
closed, so they also contain the closure of the complete stack. -/
theorem stack_subset_head_union_tail (labels : ℕ → Label) (N : ℕ) :
    stack labels ⊆ head labels N ∪ tail N := by
  apply closure_minimal
  · apply Set.iUnion_subset
    intro n
    by_cases hn : n < N
    · intro p hp
      left
      simp only [head, Set.mem_iUnion]
      exact ⟨n, Finset.mem_range.mpr hn, hp⟩
    · exact Set.subset_union_of_subset_right (slab_subset_tail labels (Nat.le_of_not_gt hn)) _
  · exact (isClosed_head labels N).union (isCompact_tail N).isClosed

theorem stack_subset_common_cylinder (labels : ℕ → Label) : stack labels ⊆ tail 0 := by
  simpa [head] using stack_subset_head_union_tail labels 0

theorem isCompact_stack (labels : ℕ → Label) : IsCompact (stack labels) := by
  exact (isCompact_tail 0).of_isClosed_subset isClosed_closure
    (stack_subset_common_cylinder labels)

theorem volume_slab_le (labels : ℕ → Label) (n : ℕ) :
    volume (slab labels n) ≤ ENNReal.ofReal ((25 * Real.pi / 4) * height (n + 1)) := by
  change volume.prod volume (region (labels n) ×ˢ
    Set.Icc (height (n + 1)) (height n)) ≤ _
  rw [Measure.prod_prod, Real.volume_Icc, height_width]
  calc
    volume (region (labels n)) * ENNReal.ofReal (height (n + 1))
        ≤ ENNReal.ofReal (25 * Real.pi / 4) * ENNReal.ofReal (height (n + 1)) :=
      mul_le_mul' (volume_region_le (labels n)) le_rfl
    _ = _ := (ENNReal.ofReal_mul (by positivity)).symm

theorem volume_head_le (labels : ℕ → Label) (N : ℕ) :
    volume (head labels N) ≤ ENNReal.ofReal (25 * Real.pi / 4) := by
  calc
    volume (head labels N) ≤ ∑ n ∈ Finset.range N, volume (slab labels n) :=
      measure_biUnion_finset_le _ _
    _ ≤ ∑ n ∈ Finset.range N, ENNReal.ofReal ((25 * Real.pi / 4) * height (n + 1)) :=
      Finset.sum_le_sum (fun n _ => volume_slab_le labels n)
    _ = ENNReal.ofReal (∑ n ∈ Finset.range N, (25 * Real.pi / 4) * height (n + 1)) := by
      rw [ENNReal.ofReal_sum_of_nonneg]
      intro n _
      exact mul_nonneg (by positivity) (height_nonneg (n + 1))
    _ = ENNReal.ofReal ((25 * Real.pi / 4) * (1 - height N)) := by
      rw [← Finset.mul_sum, sum_heights]
    _ ≤ ENNReal.ofReal (25 * Real.pi / 4) := by
      apply ENNReal.ofReal_le_ofReal
      exact mul_le_of_le_one_right (by positivity) (by linarith [height_nonneg N])

theorem volume_tail (N : ℕ) :
    volume (tail N) = ENNReal.ofReal ((16 * Real.pi) * height N) := by
  change volume.prod volume (Metric.closedBall (0 : ℂ) 4 ×ˢ Set.Icc 0 (height N)) = _
  rw [Measure.prod_prod, Complex.volume_closedBall, Real.volume_Icc, sub_zero]
  rw [← ENNReal.ofReal_pow (by norm_num : (0 : ℝ) ≤ 4)]
  rw [← ENNReal.ofReal_coe_nnreal, NNReal.coe_real_pi,
    ← ENNReal.ofReal_mul (by positivity : (0 : ℝ) ≤ 4 ^ 2),
    ← ENNReal.ofReal_mul (by positivity : (0 : ℝ) ≤ 4 ^ 2 * Real.pi)]
  congr 1
  ring

theorem volume_stack_le_head_and_tail (labels : ℕ → Label) (N : ℕ) :
    volume (stack labels) ≤
      ENNReal.ofReal (25 * Real.pi / 4 + (16 * Real.pi) * height N) := by
  calc
    volume (stack labels) ≤ volume (head labels N ∪ tail N) :=
      measure_mono (stack_subset_head_union_tail labels N)
    _ ≤ volume (head labels N) + volume (tail N) := measure_union_le _ _
    _ ≤ ENNReal.ofReal (25 * Real.pi / 4) + ENNReal.ofReal ((16 * Real.pi) * height N) := by
      rw [volume_tail]
      exact add_le_add (volume_head_le labels N) le_rfl
    _ = _ := (ENNReal.ofReal_add (by positivity)
      (mul_nonneg (by positivity) (height_nonneg N))).symm

/-- Uniform three-dimensional volume bound for the closed stack. No injectivity
or enumeration assumption on `labels` is needed, so every enumeration of the
four-tuples is covered. -/
theorem volume_stack_le (labels : ℕ → Label) :
    volume (stack labels) ≤ ENNReal.ofReal (25 * Real.pi / 4) := by
  have ht : Tendsto height atTop (𝓝 (0 : ℝ)) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hlim : Tendsto (fun N => ENNReal.ofReal
      (25 * Real.pi / 4 + (16 * Real.pi) * height N))
      atTop (𝓝 (ENNReal.ofReal (25 * Real.pi / 4))) := by
    convert ENNReal.tendsto_ofReal
      (tendsto_const_nhds.add (tendsto_const_nhds.mul ht)) using 1; simp
  exact ge_of_tendsto hlim (Filter.Eventually.of_forall (volume_stack_le_head_and_tail labels))

/-- A concrete enumeration through three nested natural-number unpairings.
The uniform stack theorem is independent of this choice of ordering. -/
def enumerate (n : ℕ) : Label :=
  ⟨(Nat.unpair n).1, (Nat.unpair (Nat.unpair n).2).1,
    (Nat.unpair (Nat.unpair (Nat.unpair n).2).2).1,
    (Nat.unpair (Nat.unpair (Nat.unpair n).2).2).2⟩

def labelCode (q : Label) : ℕ := Nat.pair q.a (Nat.pair q.b (Nat.pair q.c q.d))

theorem enumerate_labelCode (q : Label) : enumerate (labelCode q) = q := by
  cases q
  simp [enumerate, labelCode]

theorem enumerate_surjective : Function.Surjective enumerate := by
  intro q
  exact ⟨labelCode q, enumerate_labelCode q⟩

/-- Every input ellipse occurs in an explicitly known slab of the canonical
stack. The witness index retains all four natural numbers. -/
theorem label_slab_subset_canonical_stack (q : Label) :
    region q ×ˢ Set.Icc (height (labelCode q + 1)) (height (labelCode q)) ⊆ stack enumerate := by
  intro p hp
  apply subset_closure
  apply Set.mem_iUnion.mpr
  refine ⟨labelCode q, ?_⟩
  simpa [slab, enumerate_labelCode] using hp

theorem isCompact_canonical_stack : IsCompact (stack enumerate) := isCompact_stack enumerate

theorem volume_canonical_stack_le :
    volume (stack enumerate) ≤ ENNReal.ofReal (25 * Real.pi / 4) := volume_stack_le enumerate

/-- A separate conditional branching estimate. The bound on the number of
covering disks and their common radius is retained explicitly; neither follows
from the volume of the dyadic stack. -/
theorem branch_disks_volume_le (n : ℕ) (centers : Finset ℂ) (r0 ρ : ℝ)
    (hr0 : 0 ≤ r0) (hρ : 0 ≤ ρ) (hcard : centers.card ≤ 2 ^ n) :
    volume (⋃ z ∈ centers, Metric.closedBall z (r0 * ρ ^ n)) ≤
      ENNReal.ofReal (Real.pi * r0 ^ 2 * (2 * ρ ^ 2) ^ n) := by
  have hr : 0 ≤ r0 * ρ ^ n := mul_nonneg hr0 (pow_nonneg hρ n)
  have hv (z : ℂ) : volume (Metric.closedBall z (r0 * ρ ^ n)) =
      ENNReal.ofReal (Real.pi * (r0 * ρ ^ n) ^ 2) := by
    rw [Complex.volume_closedBall, ← ENNReal.ofReal_pow hr]
    rw [← ENNReal.ofReal_coe_nnreal, NNReal.coe_real_pi,
      ← ENNReal.ofReal_mul (sq_nonneg (r0 * ρ ^ n))]
    congr 1
    ring
  have hcardR : (centers.card : ℝ) ≤ (2 : ℝ) ^ n := by exact_mod_cast hcard
  calc
    volume (⋃ z ∈ centers, Metric.closedBall z (r0 * ρ ^ n))
        ≤ ∑ z ∈ centers, volume (Metric.closedBall z (r0 * ρ ^ n)) :=
      measure_biUnion_finset_le _ _
    _ = ∑ _z ∈ centers, ENNReal.ofReal (Real.pi * (r0 * ρ ^ n) ^ 2) := by
      simp_rw [hv]
    _ = ENNReal.ofReal (∑ _z ∈ centers, Real.pi * (r0 * ρ ^ n) ^ 2) := by
      rw [ENNReal.ofReal_sum_of_nonneg]
      intro _ _
      positivity
    _ = ENNReal.ofReal ((centers.card : ℝ) * (Real.pi * (r0 * ρ ^ n) ^ 2)) := by
      simp
    _ ≤ ENNReal.ofReal ((2 : ℝ) ^ n * (Real.pi * (r0 * ρ ^ n) ^ 2)) := by
      exact ENNReal.ofReal_le_ofReal (mul_le_mul_of_nonneg_right hcardR (by positivity))
    _ = ENNReal.ofReal (Real.pi * r0 ^ 2 * (2 * ρ ^ 2) ^ n) := by
      congr 1
      rw [mul_pow, mul_pow, ← pow_mul, Nat.mul_comm n 2, pow_mul]
      ring

/-- The branch-cover majorant decays only under this additional contraction
hypothesis. It is not an unconditional dynamical assertion. -/
theorem branch_area_majorant_tendsto_zero (r0 ρ : ℝ) (hc : 2 * ρ ^ 2 < 1) :
    Tendsto (fun n : ℕ => Real.pi * r0 ^ 2 * (2 * ρ ^ 2) ^ n) atTop (𝓝 0) := by
  have ht : Tendsto (fun n : ℕ => (2 * ρ ^ 2) ^ n) atTop (𝓝 (0 : ℝ)) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by positivity) hc
  simpa using (tendsto_const_nhds.mul ht :
    Tendsto (fun n : ℕ => Real.pi * r0 ^ 2 * (2 * ρ ^ 2) ^ n) atTop
      (𝓝 (Real.pi * r0 ^ 2 * 0)))

end GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack
