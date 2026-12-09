/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.Normed.Group.FunctionSeries
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Topology.MetricSpace.PiNat
import Mathlib.Tactic.Linarith

/-!+# A universal sphere in a real Hilbert space

An explicit weighted Hilbert cube embeds into a spherical cap of
`ℝ × lp (fun _ : ℕ => ℝ) 2`. The sphere is specified by its squared Hilbert
energy, since Lean's ordinary product norm is the maximum norm.

The final theorem composes this construction with Mathlib's Hilbert-cube
embedding of every separable metric space. See the adjacent provenance record.
-/

noncomputable section

open scoped Topology ENNReal
open Topology TopologicalSpace

namespace GRWTSK.Topology.RadialHilbertSphere

abbrev RealL2 := lp (fun _ : ℕ => ℝ) 2

abbrev HilbertCube := ℕ → unitInterval

/-- Positive summable coordinate weights. -/
def cubeWeight (n : ℕ) : ℝ := (1 / 2) ^ (n + 3)

theorem cubeWeight_pos (n : ℕ) : 0 < cubeWeight n := by
  exact pow_pos (by norm_num) _

theorem hasSum_cubeWeight : HasSum cubeWeight (1 / 4) := by
  have h : HasSum (fun n : ℕ => (1 / 2 : ℝ) ^ n) 2 := by
    convert hasSum_geometric_of_norm_lt_one (ξ := (1 / 2 : ℝ)) (by norm_num) using 1
    norm_num
  convert h.mul_left (1 / 8 : ℝ) using 1
  · funext n
    simp [cubeWeight, pow_add]
    ring
  · norm_num

/-- The `n`th weighted coordinate as a vector of `ℓ²`. -/
def cubeTerm (n : ℕ) (q : HilbertCube) : RealL2 :=
  lp.single 2 n (cubeWeight n * (q n : ℝ))

theorem norm_cubeTerm_le (n : ℕ) (q : HilbertCube) :
    ‖cubeTerm n q‖ ≤ cubeWeight n := by
  rw [cubeTerm, lp.norm_single (by norm_num : (0 : ℝ≥0∞) < 2)]
  rw [Real.norm_eq_abs, abs_of_nonneg (mul_nonneg (cubeWeight_pos n).le (q n).property.1)]
  exact mul_le_of_le_one_right (cubeWeight_pos n).le (q n).property.2

theorem summable_cubeTerm (q : HilbertCube) : Summable (fun n => cubeTerm n q) :=
  hasSum_cubeWeight.summable.of_norm_bounded (fun n => norm_cubeTerm_le n q)

theorem continuous_cubeTerm (n : ℕ) : Continuous (cubeTerm n) := by
  change Continuous (fun q : HilbertCube =>
    lp.singleContinuousLinearMap ℝ (fun _ : ℕ => ℝ) 2 n
      (cubeWeight n * (q n : ℝ)))
  exact (lp.singleContinuousLinearMap ℝ (fun _ : ℕ => ℝ) 2 n).continuous.comp
    (continuous_const.mul (continuous_subtype_val.comp (continuous_apply n)))

/-- The weighted-cube vector. -/
def cubeVector (q : HilbertCube) : RealL2 := ∑' n, cubeTerm n q

theorem continuous_cubeVector : Continuous cubeVector :=
  continuous_tsum continuous_cubeTerm hasSum_cubeWeight.summable norm_cubeTerm_le

theorem norm_cubeVector_le (q : HilbertCube) : ‖cubeVector q‖ ≤ 1 / 4 :=
  tsum_of_norm_bounded hasSum_cubeWeight (fun n => norm_cubeTerm_le n q)

@[simp] theorem cubeVector_apply (q : HilbertCube) (n : ℕ) :
    cubeVector q n = cubeWeight n * (q n : ℝ) := by
  have h := (lp.evalCLM ℝ (fun _ : ℕ => ℝ) 2 n).map_tsum (summable_cubeTerm q)
  change cubeVector q n = ∑' i, cubeTerm i q n at h
  rw [h]
  rw [tsum_eq_single n]
  · exact lp.single_apply_self 2 n _
  · intro i hi
    exact lp.single_apply_ne 2 i _ (Ne.symm hi)

theorem injective_cubeVector : Function.Injective cubeVector := by
  intro q r h
  funext n
  apply Subtype.ext
  have hn := congrArg (fun z : RealL2 => z n) h
  simp only [cubeVector_apply] at hn
  exact mul_left_cancel₀ (cubeWeight_pos n).ne' hn

theorem isEmbedding_cubeVector : IsEmbedding cubeVector :=
  (continuous_cubeVector.isClosedEmbedding injective_cubeVector).isEmbedding

/-- The unit sphere for the Hilbert sum energy, independently of the product norm. -/
def energySphere : Set (ℝ × RealL2) := {p | p.1 ^ 2 + ‖p.2‖ ^ 2 = 1}

/-- A positive spherical cap containing the weighted Hilbert cube. -/
def cubeCap (q : HilbertCube) : ℝ × RealL2 :=
  (Real.sqrt (1 - ‖cubeVector q‖ ^ 2), cubeVector q)

theorem continuous_cubeCap : Continuous cubeCap := by
  exact (Real.continuous_sqrt.comp
    (continuous_const.sub (continuous_cubeVector.norm.pow 2))).prodMk continuous_cubeVector

theorem cubeCap_mem_energySphere (q : HilbertCube) : cubeCap q ∈ energySphere := by
  have hnorm := norm_cubeVector_le q
  have hnonneg := norm_nonneg (cubeVector q)
  have hrad : 0 ≤ 1 - ‖cubeVector q‖ ^ 2 := by nlinarith
  change (Real.sqrt (1 - ‖cubeVector q‖ ^ 2)) ^ 2 + ‖cubeVector q‖ ^ 2 = 1
  rw [Real.sq_sqrt hrad]
  ring

theorem injective_cubeCap : Function.Injective cubeCap := by
  intro q r h
  exact injective_cubeVector (congrArg Prod.snd h)

theorem isEmbedding_cubeCap : IsEmbedding cubeCap :=
  (continuous_cubeCap.isClosedEmbedding injective_cubeCap).isEmbedding

/-- The same cap map, with its sphere membership included in the codomain. -/
def cubeSphereEmbedding (q : HilbertCube) : energySphere :=
  ⟨cubeCap q, cubeCap_mem_energySphere q⟩

theorem continuous_cubeSphereEmbedding : Continuous cubeSphereEmbedding :=
  continuous_cubeCap.subtype_mk _

theorem injective_cubeSphereEmbedding : Function.Injective cubeSphereEmbedding := by
  intro q r h
  exact injective_cubeCap (congrArg Subtype.val h)

theorem isEmbedding_cubeSphereEmbedding : IsEmbedding cubeSphereEmbedding :=
  (continuous_cubeSphereEmbedding.isClosedEmbedding injective_cubeSphereEmbedding).isEmbedding

/-- Every separable metric space embeds into an actual infinite-dimensional
Hilbert-energy sphere. This is a topological existence statement. -/
theorem exists_embedding_to_energySphere (X : Type*) [MetricSpace X] [SeparableSpace X] :
    ∃ F : X → energySphere, IsEmbedding F := by
  obtain ⟨f, hf⟩ := Metric.PiNatEmbed.exists_embedding_to_hilbert_cube (X := X)
  exact ⟨cubeSphereEmbedding ∘ f, isEmbedding_cubeSphereEmbedding.comp hf⟩

end GRWTSK.Topology.RadialHilbertSphere
