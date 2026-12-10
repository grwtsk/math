/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.LinearAlgebra.TensorProduct.Map
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Module

/-!
# Two-copy readout for two nearby reflection planes

Two disjoint two-dimensional planes have orthogonal projections whose
difference has rank four. If that difference has rank at most two, projecting
the known plane onto the orthogonal complement of the other plane therefore
has rank at most one. Applying this projection to each factor annihilates the
antisymmetrized tensor of any two vectors in the known plane. An identity
operation fixes this tensor. Normalizing a nonzero tensor scales both outcomes.
-/

namespace GRWTSK.QuantumComputation.EndpointSinglet

open Module TensorProduct
open scoped TensorProduct InnerProductSpace

section Tensor

variable {K V W : Type*} [Field K] [AddCommGroup V] [Module K V]
  [AddCommGroup W] [Module K W]

/-- The unnormalized antisymmetrization of an ordered pair. -/
def singlet (x y : V) : V ⊗[K] V := x ⊗ₜ[K] y - y ⊗ₜ[K] x

/-- Applying the same linear map to the two copies maps both factors. -/
theorem map_singlet (f : V →ₗ[K] W) (x y : V) :
    TensorProduct.map f f (singlet x y) = singlet (f x) (f y) := by
  simp [singlet]

/-- A rank-at-most-one output has no nonzero antisymmetric two-copy component. -/
theorem map_singlet_eq_zero [FiniteDimensional K W] (f : V →ₗ[K] W)
    (hr : finrank K f.range ≤ 1) (x y : V) :
    TensorProduct.map f f (singlet x y) = 0 := by
  obtain ⟨w, hw⟩ := finrank_le_one_iff.mp hr
  obtain ⟨a, ha⟩ := hw (f.rangeRestrict x)
  obtain ⟨b, hb⟩ := hw (f.rangeRestrict y)
  have hx : a • (w : W) = f x := congrArg Subtype.val ha
  have hy : b • (w : W) = f y := congrArg Subtype.val hb
  rw [map_singlet, singlet, ← hx, ← hy, smul_tmul_smul, smul_tmul_smul, mul_comm a b, sub_self]

theorem identity_fixes_singlet (x y : V) :
    TensorProduct.map (LinearMap.id : V →ₗ[K] V) LinearMap.id (singlet x y) = singlet x y := by
  rw [map_singlet]
  rfl

end Tensor

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℂ V] [FiniteDimensional ℂ V]

/-- For disjoint planes, the kernel of the difference consists precisely of
the vectors perpendicular to both planes. -/
theorem kernel_of_disjoint_projections (S E : Submodule ℂ V) (hd : Disjoint S E) :
    LinearMap.ker (S.starProjection.toLinearMap - E.starProjection.toLinearMap) = (S ⊔ E)ᗮ := by
  ext x
  change S.starProjection x - E.starProjection x = 0 ↔ _
  rw [sub_eq_zero]
  constructor
  · intro heq
    have hs : S.starProjection x = 0 := Submodule.disjoint_def.mp hd _
      (S.starProjection_apply_mem x) (heq ▸ E.starProjection_apply_mem x)
    have hxs := S.starProjection_apply_eq_zero_iff.mp hs
    have hxe := E.starProjection_apply_eq_zero_iff.mp (heq ▸ hs)
    intro y hy
    obtain ⟨s, hsm, e, hem, rfl⟩ := Submodule.mem_sup.mp hy
    rw [inner_add_left, hxs s hsm, hxe e hem, add_zero]
  · intro hx
    have hs := S.starProjection_apply_eq_zero_iff.mpr
      (Submodule.orthogonal_le (show S ≤ S ⊔ E from le_sup_left) hx)
    have he := E.starProjection_apply_eq_zero_iff.mpr
      (Submodule.orthogonal_le (show E ≤ S ⊔ E from le_sup_right) hx)
    exact hs.trans he.symm

/-- The rank constraint forces two planes to have a common nonzero vector. -/
theorem planes_meet (S E : Submodule ℂ V) (hS : finrank ℂ S = 2) (hE : finrank ℂ E = 2)
    (hr : finrank ℂ (S.starProjection.toLinearMap - E.starProjection.toLinearMap).range ≤ 2) :
    S ⊓ E ≠ ⊥ := by
  intro hempty
  have hd : Disjoint S E := disjoint_iff.mpr hempty
  have hsum := Submodule.finrank_sup_add_finrank_inf_eq S E
  rw [hempty, finrank_bot, hS, hE] at hsum
  have hn := (S.starProjection.toLinearMap - E.starProjection.toLinearMap).finrank_range_add_finrank_ker
  rw [kernel_of_disjoint_projections S E hd] at hn
  have ho := (S ⊔ E).finrank_add_finrank_orthogonal
  omega

/-- Projecting off the unknown minus plane on both copies kills the singlet
from the known minus plane when their orthogonal projections differ by rank at most two. -/
theorem reject_common_plane_singlet (S E : Submodule ℂ V) (hS : finrank ℂ S = 2)
    (hE : finrank ℂ E = 2)
    (hr : finrank ℂ (S.starProjection.toLinearMap - E.starProjection.toLinearMap).range ≤ 2)
    (x y : E) :
    let pass := (LinearMap.id : V →ₗ[ℂ] V) - S.starProjection.toLinearMap
    TensorProduct.map pass pass (singlet (x : V) (y : V)) = 0 := by
  dsimp only
  let pass := (LinearMap.id : V →ₗ[ℂ] V) - S.starProjection.toLinearMap
  let f := pass.comp E.subtype
  obtain ⟨v, hv, hv0⟩ := (S ⊓ E).ne_bot_iff.mp (planes_meet S E hS hE hr)
  have hn : f.ker ≠ ⊥ := by
    apply f.ker.ne_bot_iff.mpr
    refine ⟨⟨v, hv.2⟩, ?_, fun h => hv0 (congrArg Subtype.val h)⟩
    change v - S.starProjection v = 0
    exact sub_eq_zero.mpr (S.starProjection_eq_self_iff.mpr hv.1).symm
  have hk := Submodule.one_le_finrank_iff.mpr hn
  have hall := f.finrank_range_add_finrank_ker
  have hrank : finrank ℂ f.range ≤ 1 := by omega
  exact (map_singlet pass x.val y.val).trans
    ((map_singlet f x y).symm.trans (map_singlet_eq_zero f hrank x y))

/-- Reflection having `S` as its minus eigenspace. -/
noncomputable def minusReflection (S : Submodule ℂ V) : V →ₗ[ℂ] V :=
  LinearMap.id - (2 : ℂ) • S.starProjection.toLinearMap

/-- The plus outcome in a controlled reflection test acts as `(I+F)/2`.
The rank bound here compares the actual reflections. -/
theorem reject_reflection_singlet (S E : Submodule ℂ V) (hS : finrank ℂ S = 2)
    (hE : finrank ℂ E = 2)
    (hr : finrank ℂ (minusReflection S - minusReflection E).range ≤ 2) (x y : E) :
    let plus := (1 / 2 : ℂ) • (LinearMap.id + minusReflection S)
    TensorProduct.map plus plus (singlet (x : V) (y : V)) = 0 := by
  have diff : minusReflection S - minusReflection E =
      (-2 : ℂ) • (S.starProjection.toLinearMap - E.starProjection.toLinearMap) := by
    unfold minusReflection
    module
  have hp : (1 / 2 : ℂ) • (LinearMap.id + minusReflection S) =
      LinearMap.id - S.starProjection.toLinearMap := by
    unfold minusReflection
    module
  rw [diff, LinearMap.range_smul _ _ (by norm_num)] at hr
  dsimp only
  rw [hp]
  exact reject_common_plane_singlet S E hS hE hr x y

end GRWTSK.QuantumComputation.EndpointSinglet
