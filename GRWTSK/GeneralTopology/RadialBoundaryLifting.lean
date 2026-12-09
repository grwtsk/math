/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Topology.Constructions.SumProd
import Mathlib.Topology.MetricSpace.PiNat
import Mathlib.Topology.Separation.Hausdorff
import Mathlib.Algebra.Group.Prod

/-!
# Recoverable topological boundary lifts

This file formalizes the topological part of Sections 2.1--2.3 and 2.5 of
`radial_differentiation_across_dimensions.pdf`. It proves results about arbitrary
topological carriers, independently of a Mandelbrot-set definition. Theorems with
`of_boundary_host` in their name are conditional transfer theorems: their boundary
host is an explicit premise, not a proved Mandelbrot or Hilbert-sphere instance.

A continuous left inverse gives an embedding and exact recovery. A fixed boundary
point puts a product pin in the product frontier. Neither statement asserts that
an ambient radial vector field is preserved: the last section records the
different centers algebraically.
-/

namespace GRWTSK.RadialDifferentiation.BoundaryLifting

open Set Topology TopologicalSpace

/-- A continuous encoding together with continuous, exact recovery. -/
structure SplitContinuousMap (X Y : Type*) [TopologicalSpace X] [TopologicalSpace Y] where
  encode : X → Y
  recover : Y → X
  continuous_encode : Continuous encode
  continuous_recover : Continuous recover
  recover_encode : Function.LeftInverse recover encode

namespace SplitContinuousMap

variable {X Y Z : Type*} [TopologicalSpace X] [TopologicalSpace Y] [TopologicalSpace Z]

/-- Exact recovery is an actual left inverse, including outside any chosen carrier. -/
@[simp] theorem recover_apply_encode (L : SplitContinuousMap X Y) (x : X) :
    L.recover (L.encode x) = x := L.recover_encode x

theorem injective (L : SplitContinuousMap X Y) : Function.Injective L.encode :=
  L.recover_encode.injective

/-- The topology on a lifted state is exactly the original source topology. -/
theorem isEmbedding (L : SplitContinuousMap X Y) : IsEmbedding L.encode :=
  L.recover_encode.isEmbedding L.continuous_recover L.continuous_encode

/-- Split continuous lifts compose without losing source information. -/
def comp (L : SplitContinuousMap Y Z) (K : SplitContinuousMap X Y) :
    SplitContinuousMap X Z where
  encode := L.encode ∘ K.encode
  recover := K.recover ∘ L.recover
  continuous_encode := L.continuous_encode.comp K.continuous_encode
  continuous_recover := K.continuous_recover.comp L.continuous_recover
  recover_encode x := by simp

/-- Pinning a fixed extra coordinate is a split continuous lift. -/
def pin (b : Y) : SplitContinuousMap X (X × Y) where
  encode x := (x, b)
  recover := Prod.fst
  continuous_encode := continuous_id.prodMk continuous_const
  continuous_recover := continuous_fst
  recover_encode _ := rfl

/-- Apply a split encoding only to the second coordinate of a product. -/
def prodRight (L : SplitContinuousMap Y Z) : SplitContinuousMap (X × Y) (X × Z) where
  encode p := (p.1, L.encode p.2)
  recover p := (p.1, L.recover p.2)
  continuous_encode := continuous_fst.prodMk (L.continuous_encode.comp continuous_snd)
  continuous_recover := continuous_fst.prodMk (L.continuous_recover.comp continuous_snd)
  recover_encode p := by simp

end SplitContinuousMap

section Frontier

variable {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]

/-- A frontier coordinate pins the product point to the ambient product frontier. -/
theorem pin_mem_frontier_product {s : Set X} {t : Set Y} {x : X} {b : Y}
    (hx : x ∈ closure s) (hb : b ∈ frontier t) :
    (x, b) ∈ frontier (s ×ˢ t) := by
  rw [frontier_prod_eq]
  exact Or.inl ⟨hx, hb⟩

theorem pin_mem_frontier_product_of_mem {s : Set X} {t : Set Y} {x : X} {b : Y}
    (hx : x ∈ s) (hb : b ∈ frontier t) :
    (x, b) ∈ frontier (s ×ˢ t) :=
  pin_mem_frontier_product (subset_closure hx) hb

/-- The pinning map is an embedding whose carrier image lies in the new boundary. -/
theorem pin_boundary_carrier {s : Set X} {t : Set Y} {b : Y} (hb : b ∈ frontier t) :
    IsEmbedding (fun x : X ↦ (x, b)) ∧
      MapsTo (fun x : X ↦ (x, b)) s (frontier (s ×ˢ t)) := by
  exact ⟨(SplitContinuousMap.pin b).isEmbedding,
    fun _ hx ↦ pin_mem_frontier_product_of_mem hx hb⟩

/-- Any supplied boundary section lifts the interval factor while retaining recovery. -/
theorem prodRight_boundary_carrier {A B C : Type*}
    [TopologicalSpace A] [TopologicalSpace B] [TopologicalSpace C]
    (L : SplitContinuousMap B C) {s : Set A} {t : Set C}
    (hL : ∀ b, L.encode b ∈ frontier t) :
    IsEmbedding (L.prodRight (X := A)).encode ∧
      MapsTo (L.prodRight (X := A)).encode (s ×ˢ (univ : Set B))
        (frontier (s ×ˢ t)) := by
  refine ⟨(L.prodRight (X := A)).isEmbedding, ?_⟩
  rintro ⟨a, b⟩ ⟨ha, _⟩
  exact pin_mem_frontier_product_of_mem ha (hL b)

/-- The intrinsic boundary of the zero-dimensional seed's whole space is empty. -/
@[simp] theorem zero_dimensional_seed_frontier :
    frontier (univ : Set PUnit) = ∅ := by simp

end Frontier

section UniversalityTransfer

open unitInterval

variable {X Y : Type*} [MetricSpace X] [SeparableSpace X] [TopologicalSpace Y]

/--
Every separable metric space embeds into any supplied boundary host of the Hilbert
cube. This is a conditional host-transfer theorem; no particular Mandelbrot
boundary embedding is assumed to have been proved here.
-/
theorem exists_embedding_of_boundary_host {s : Set Y} (host : (ℕ → I) → Y)
    (hhost : IsEmbedding host) (hfrontier : ∀ q, host q ∈ frontier s) :
    ∃ f : X → Y, IsEmbedding f ∧ ∀ x, f x ∈ frontier s := by
  obtain ⟨f, hf⟩ := Metric.PiNatEmbed.exists_embedding_to_hilbert_cube (X := X)
  exact ⟨host ∘ f, hhost.comp hf, fun x ↦ hfrontier (f x)⟩

end UniversalityTransfer

section RadialCenters

variable {X Y : Type*} [AddCommGroup X] [AddCommGroup Y]

/-- An affine pin is centered at `(0,b)`, giving the transported displacement `(x,0)`. -/
theorem pinned_displacement (x : X) (b : Y) :
    (x, b) - (0, b) = (x, (0 : Y)) := by simp

omit [AddCommGroup X] in
/-- A nonzero pinned coordinate obstructs equality with the origin-centered ambient radius. -/
theorem pinned_displacement_ne_ambient (x : X) {b : Y} (hb : b ≠ 0) :
    (x, (0 : Y)) ≠ (x, b) := by
  intro h
  exact hb (Prod.mk.inj h).2.symm

end RadialCenters

end GRWTSK.RadialDifferentiation.BoundaryLifting
