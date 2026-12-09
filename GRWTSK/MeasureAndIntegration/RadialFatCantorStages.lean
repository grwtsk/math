/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Exact Smith--Volterra stage arithmetic

Sections 9.2--9.3 of `radial_differentiation_across_dimensions.pdf` remove a
central gap of length `4⁻ⁿ` from each of `2ⁿ⁻¹` intervals at stage `n ≥ 1`.
Here `gapLength n` and `removedAtStage n` describe report stage `n + 1`, while
`componentLength n` describes the retained intervals after `n` stages.

The formulas, split recurrence, finite and infinite removed sums, limiting
retained total, shrinking component lengths, and endpoint error bound below
are actual proved real identities and limits. Their concrete interval realization,
disjointness, and Lebesgue measure are proved in `RadialSmithVolterraCantor`;
exact per-component masses and endpoint densities are proved in
`RadialFatCantorEndpoints`. In this file `retainedTotal` is a numerical total,
identified with the actual stage measure by the companion realization theorem.
-/

namespace GRWTSK.RadialDifferentiation.FatCantorStages

noncomputable section

open Filter
open scoped Topology BigOperators

/-- Length removed from one retained interval at report stage `n+1`. -/
def gapLength (n : ℕ) : ℝ := (1 / 4 : ℝ) ^ (n + 1)

/-- Common retained interval length after `n` stages. -/
def componentLength (n : ℕ) : ℝ :=
  (1 / 2 : ℝ) * (1 / 2 : ℝ) ^ n + (1 / 2 : ℝ) * (1 / 4 : ℝ) ^ n

/-- Total length of the `2ⁿ` gaps removed at report stage `n+1`. -/
def removedAtStage (n : ℕ) : ℝ := (2 : ℝ) ^ n * gapLength n

/-- The numerical length of `2ⁿ` equal retained components. -/
def retainedTotal (n : ℕ) : ℝ := (2 : ℝ) ^ n * componentLength n

/-- Limiting retained mass allocated to a single depth-`n` component. -/
def allocatedRetainedMass (n : ℕ) : ℝ := (1 / 2 : ℝ) * (1 / 2 : ℝ) ^ n

/-- Future removed mass allocated to a single depth-`n` component. -/
def allocatedMissingMass (n : ℕ) : ℝ := (1 / 2 : ℝ) * (1 / 4 : ℝ) ^ n

@[simp] theorem componentLength_zero : componentLength 0 = 1 := by
  norm_num [componentLength]

theorem componentLength_pos (n : ℕ) : 0 < componentLength n := by
  unfold componentLength
  positivity

/-- The two new intervals and the central gap have exactly the old interval's length. -/
theorem componentLength_split (n : ℕ) :
    2 * componentLength (n + 1) + gapLength n = componentLength n := by
  simp only [componentLength, gapLength, pow_succ]
  ring

theorem componentLength_eq_allocations (n : ℕ) :
    componentLength n = allocatedRetainedMass n + allocatedMissingMass n := rfl

theorem removedAtStage_eq (n : ℕ) :
    removedAtStage n = (1 / 4 : ℝ) * (1 / 2 : ℝ) ^ n := by
  unfold removedAtStage gapLength
  rw [pow_succ, ← mul_assoc, ← mul_pow]
  norm_num
  ring

theorem retainedTotal_eq (n : ℕ) :
    retainedTotal n = (1 / 2 : ℝ) + (1 / 2 : ℝ) * (1 / 2 : ℝ) ^ n := by
  calc
    retainedTotal n =
        (1 / 2 : ℝ) * ((2 : ℝ) * (1 / 2 : ℝ)) ^ n +
        (1 / 2 : ℝ) * ((2 : ℝ) * (1 / 4 : ℝ)) ^ n := by
      simp only [retainedTotal, componentLength, mul_pow]
      ring
    _ = _ := by norm_num

theorem finite_removed_sum (N : ℕ) :
    ∑ n ∈ Finset.range N, removedAtStage n =
      (1 / 2 : ℝ) - (1 / 2 : ℝ) * (1 / 2 : ℝ) ^ N := by
  induction N with
  | zero => norm_num
  | succ N ih =>
      rw [Finset.sum_range_succ, ih, removedAtStage_eq, pow_succ]
      ring

/-- Every finite stage has exact conservation of initial length one. -/
theorem stage_conservation (N : ℕ) :
    retainedTotal N + ∑ n ∈ Finset.range N, removedAtStage n = 1 := by
  rw [retainedTotal_eq, finite_removed_sum]
  ring

/-- The total removed numerical length is exactly one half. -/
theorem removedAtStage_hasSum : HasSum removedAtStage (1 / 2 : ℝ) := by
  have h := (hasSum_geometric_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 / 2 : ℝ) < 1)).mul_left (1 / 4 : ℝ)
  simpa only [← removedAtStage_eq, show (1 / 4 : ℝ) * (1 - 1 / 2)⁻¹ = 1 / 2 by norm_num]
    using h

theorem removedAtStage_tsum : ∑' n, removedAtStage n = (1 / 2 : ℝ) :=
  removedAtStage_hasSum.tsum_eq

theorem retainedTotal_tendsto_half : Tendsto retainedTotal atTop (𝓝 (1 / 2 : ℝ)) := by
  change Tendsto (fun n ↦ retainedTotal n) atTop (𝓝 (1 / 2 : ℝ))
  simp_rw [retainedTotal_eq]
  have hp := tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 / 2 : ℝ) < 1)
  simpa only [mul_zero, add_zero] using (hp.const_mul (1 / 2 : ℝ)).const_add (1 / 2 : ℝ)

/-- The retained component lengths shrink to zero; a geometric realization can use this for empty interior. -/
theorem componentLength_tendsto_zero : Tendsto componentLength atTop (𝓝 (0 : ℝ)) := by
  change Tendsto (fun n ↦ componentLength n) atTop (𝓝 (0 : ℝ))
  have hhalf := tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 / 2 : ℝ) < 1)
  have hquarter := tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 4)
    (by norm_num : (1 / 4 : ℝ) < 1)
  simpa only [componentLength, mul_zero, add_zero]
    using (hhalf.const_mul (1 / 2 : ℝ)).add (hquarter.const_mul (1 / 2 : ℝ))

theorem quarter_pow_eq_half_pow_sq (n : ℕ) :
    (1 / 4 : ℝ) ^ n = ((1 / 2 : ℝ) ^ n) ^ 2 := by
  calc
    (1 / 4 : ℝ) ^ n = ((1 / 2 : ℝ) ^ 2) ^ n := by norm_num
    _ = ((1 / 2 : ℝ) ^ n) ^ 2 := by rw [← pow_mul, ← pow_mul, Nat.mul_comm]

/-- The precise one-sided missing-fraction estimate used at gap endpoints. -/
theorem endpoint_error_bound (n : ℕ) :
    allocatedMissingMass n / componentLength (n + 1) ≤ 2 * (1 / 2 : ℝ) ^ n := by
  have hlow : (1 / 4 : ℝ) * (1 / 2 : ℝ) ^ n ≤ componentLength (n + 1) := by
    simp only [componentLength, pow_succ]
    nlinarith [pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 4) n]
  apply (div_le_iff₀ (componentLength_pos (n + 1))).mpr
  calc
    allocatedMissingMass n =
        (2 * (1 / 2 : ℝ) ^ n) * ((1 / 4 : ℝ) * (1 / 2 : ℝ) ^ n) := by
      rw [allocatedMissingMass, quarter_pow_eq_half_pow_sq]
      ring
    _ ≤ (2 * (1 / 2 : ℝ) ^ n) * componentLength (n + 1) :=
      mul_le_mul_of_nonneg_left hlow (by positivity)

/-- The numerical upper bound for the retained-side density defect vanishes. -/
theorem endpoint_error_tendsto_zero :
    Tendsto (fun n ↦ allocatedMissingMass n / componentLength (n + 1)) atTop (𝓝 (0 : ℝ)) := by
  apply squeeze_zero (fun n ↦ div_nonneg (by unfold allocatedMissingMass; positivity)
    (componentLength_pos (n + 1)).le) endpoint_error_bound
  have hp := tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
    (by norm_num : (1 / 2 : ℝ) < 1)
  simpa only [mul_zero] using hp.const_mul 2

end

end GRWTSK.RadialDifferentiation.FatCantorStages
