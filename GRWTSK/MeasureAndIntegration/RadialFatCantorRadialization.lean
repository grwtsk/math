/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.MeasureAndIntegration.RadialFatCantorEndpoints
import Mathlib.Analysis.Normed.Module.RCLike.Real
import Mathlib.Topology.MetricSpace.HausdorffDistance

/-!
# Radialization of the concrete fat Cantor set

Section 9.5 of `radial_differentiation_across_dimensions.pdf`. The topological
and exact-distance results here hold in every nontrivial real normed space,
including infinite-dimensional spaces. Finite-dimensional volume and density
claims require separate measure arguments; they do not follow from closedness
or from the exact distance formula.
-/

namespace GRWTSK.RadialDifferentiation.FatCantorRadialization

open Set Filter Metric TopologicalSpace
open scoped Topology

variable {E : Type*} [NormedAddCommGroup E]

def radialize (C : Set ℝ) : Set E := {x | ‖x‖ ∈ C}

theorem isClosed_radialize {C : Set ℝ} (hC : IsClosed C) :
    IsClosed (radialize (E := E) C) := hC.preimage continuous_norm

section Nontrivial

variable [NormedSpace ℝ E] [Nontrivial E]

/-- A unit radial direction exists at every point, including the origin. -/
theorem exists_unit_radialDirection (x : E) : ∃ u : E, ‖u‖ = 1 ∧ ‖x‖ • u = x := by
  by_cases hx : x = 0
  · obtain ⟨u, hu⟩ := exists_norm_eq E (by norm_num : (0 : ℝ) ≤ 1)
    exact ⟨u, hu, by simp [hx]⟩
  · refine ⟨‖x‖⁻¹ • x, ?_, ?_⟩
    · rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg x)),
        inv_mul_cancel₀ (norm_ne_zero_iff.mpr hx)]
    · rw [smul_smul, mul_inv_cancel₀ (norm_ne_zero_iff.mpr hx), one_smul]

omit [Nontrivial E] in
theorem dist_smul_radialDirection {x u : E} (hu : ‖u‖ = 1) (hx : ‖x‖ • u = x) (t : ℝ) :
    dist x (t • u) = dist ‖x‖ t := by
  calc
    dist x (t • u) = dist (‖x‖ • u) (t • u) := by rw [hx]
    _ = dist ‖x‖ t := by
      rw [dist_eq_norm, ← sub_smul, norm_smul, hu, mul_one, Real.norm_eq_abs, Real.dist_eq]

/-- Empty radial interior is proved using a genuine interval of reachable positive radii. -/
theorem interior_radialize_empty {C : Set ℝ} (hC : interior C = ∅) :
    interior (radialize (E := E) C) = ∅ := by
  apply eq_empty_iff_forall_notMem.mpr
  intro x hx
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hx)
  obtain ⟨u, hu, hxu⟩ := exists_unit_radialDirection x
  have hsub : Ioo (‖x‖ + ε / 4) (‖x‖ + 3 * ε / 4) ⊆ C := by
    intro t ht
    have htpos : 0 ≤ t := by linarith [norm_nonneg x, ht.1]
    have hpoint : t • u ∈ ball x ε := by
      rw [mem_ball, dist_comm, dist_smul_radialDirection hu hxu, Real.dist_eq, abs_lt]
      constructor <;> linarith [ht.1, ht.2]
    have hmem := hball hpoint
    change ‖t • u‖ ∈ C at hmem
    rw [norm_smul_of_nonneg htpos, hu, mul_one] at hmem
    exact hmem
  have hmid : ‖x‖ + ε / 2 ∈ interior C := by
    apply mem_interior_iff_mem_nhds.mpr
    exact mem_of_superset (isOpen_Ioo.mem_nhds ⟨by linarith, by linarith⟩) hsub
  rw [hC] at hmid
  exact hmid

theorem isNowhereDense_radialize {C : Set ℝ} (hclosed : IsClosed C)
    (hnowhere : IsNowhereDense C) : IsNowhereDense (radialize (E := E) C) :=
  (isClosed_radialize hclosed).isNowhereDense_iff.mpr
    (interior_radialize_empty (hclosed.isNowhereDense_iff.mp hnowhere))

theorem frontier_radialize {C : Set ℝ} (hclosed : IsClosed C) (hinterior : interior C = ∅) :
    frontier (radialize (E := E) C) = radialize C := by
  rw [(isClosed_radialize hclosed).frontier_eq, interior_radialize_empty hinterior, sdiff_empty]

/-- Exact distance to a radial set; no compactness, smoothness, or nearest-point choice is needed. -/
theorem infDist_radialize {C : Set ℝ} (hne : C.Nonempty)
    (hnonneg : ∀ t ∈ C, 0 ≤ t) (x : E) :
    infDist x (radialize (E := E) C) = infDist ‖x‖ C := by
  obtain ⟨u, hu, hxu⟩ := exists_unit_radialDirection x
  have hmem : ∀ t ∈ C, t • u ∈ radialize (E := E) C := by
    intro t ht
    change ‖t • u‖ ∈ C
    rw [norm_smul_of_nonneg (hnonneg t ht), hu, mul_one]
    exact ht
  have hradialNonempty : (radialize (E := E) C).Nonempty := by
    obtain ⟨t, ht⟩ := hne
    exact ⟨t • u, hmem t ht⟩
  apply le_antisymm
  · apply (le_infDist hne).mpr
    intro t ht
    exact (infDist_le_dist_of_mem (hmem t ht)).trans_eq (dist_smul_radialDirection hu hxu t)
  · apply (le_infDist hradialNonempty).mpr
    intro y hy
    calc
      infDist ‖x‖ C ≤ dist ‖x‖ ‖y‖ := infDist_le_dist_of_mem hy
      _ ≤ dist x y := by simpa only [dist_eq_norm] using dist_norm_norm_le x y

end Nontrivial

def fatRadialSet : Set E := radialize SmithVolterraCantor.cantorSet

theorem isClosed_fatRadialSet : IsClosed (fatRadialSet (E := E)) :=
  isClosed_radialize SmithVolterraCantor.isClosed_cantorSet

theorem zero_mem_fatRadialSet : (0 : E) ∈ fatRadialSet := by
  simpa only [fatRadialSet, radialize, mem_ofPred_eq, norm_zero] using
    SmithVolterraCantor.zero_mem_cantorSet

theorem fatRadialSet_subset_unitClosedBall : fatRadialSet (E := E) ⊆ closedBall 0 1 := by
  intro x hx
  rw [mem_closedBall_zero_iff]
  exact (SmithVolterraCantor.cantorSet_subset_unitInterval hx).2

theorem interior_fatRadialSet_empty [NormedSpace ℝ E] [Nontrivial E] :
    interior (fatRadialSet (E := E)) = ∅ :=
  interior_radialize_empty SmithVolterraCantor.interior_cantorSet_empty

theorem isNowhereDense_fatRadialSet [NormedSpace ℝ E] [Nontrivial E] :
    IsNowhereDense (fatRadialSet (E := E)) :=
  isNowhereDense_radialize SmithVolterraCantor.isClosed_cantorSet
    SmithVolterraCantor.isNowhereDense_cantorSet

theorem frontier_fatRadialSet [NormedSpace ℝ E] [Nontrivial E] :
    frontier (fatRadialSet (E := E)) = fatRadialSet :=
  frontier_radialize SmithVolterraCantor.isClosed_cantorSet
    SmithVolterraCantor.interior_cantorSet_empty

theorem infDist_fatRadialSet [NormedSpace ℝ E] [Nontrivial E] (x : E) :
    infDist x fatRadialSet = infDist ‖x‖ SmithVolterraCantor.cantorSet :=
  infDist_radialize ⟨0, SmithVolterraCantor.zero_mem_cantorSet⟩
    (fun _ ht ↦ (SmithVolterraCantor.cantorSet_subset_unitInterval ht).1) x

theorem isCompact_fatRadialSet [ProperSpace E] : IsCompact (fatRadialSet (E := E)) :=
  (isCompact_closedBall (0 : E) 1).of_isClosed_subset
    isClosed_fatRadialSet fatRadialSet_subset_unitClosedBall

/-- In dimension zero the radialized set is the whole one-point space, with empty intrinsic frontier. -/
theorem fatRadialSet_of_subsingleton [Subsingleton E] : fatRadialSet (E := E) = univ := by
  apply eq_univ_iff_forall.mpr
  intro x
  simpa only [Subsingleton.elim x 0] using (zero_mem_fatRadialSet (E := E))

theorem frontier_fatRadialSet_of_subsingleton [Subsingleton E] :
    frontier (fatRadialSet (E := E)) = ∅ := by simp [fatRadialSet_of_subsingleton]

end GRWTSK.RadialDifferentiation.FatCantorRadialization
