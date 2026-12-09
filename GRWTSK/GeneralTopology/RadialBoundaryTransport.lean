/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.GeneralTopology.RadialMandelbrotBoundary
import Mathlib.Topology.Homeomorph.Lemmas
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.Map

/-!
# Exact recovery and analysis on an encoded boundary copy

The mathematical consumer is the report's Sections 2.5, 8.4, and 11.
The concrete universal boundary contains an actual homeomorphic copy of each
separable metric space. Recovery is defined continuously on that copy. This
does not assert a retraction from the whole ambient Hilbert space.

Observable transport and operator conjugation preserve all source values and
iterations exactly. Measures are transported by an actual pushforward and
their integrals obey the change-of-variables identity. These operations do not
identify a transported derivative with an ambient radial derivative.
-/

noncomputable section

namespace GRWTSK.Topology.RadialBoundaryTransport

open Set MeasureTheory
open GRWTSK.Topology.RadialMandelbrotBoundary

abbrev UniversalBoundary := frontier (axialMandelbrot (H := BoundaryHilbert))

/-- Recovery on the actual encoded copy is continuous and exact. -/
theorem exists_homeomorphic_boundary_copy (X : Type*) [MetricSpace X]
    [TopologicalSpace.SeparableSpace X] :
    ∃ C : Set UniversalBoundary, Nonempty (X ≃ₜ C) := by
  obtain ⟨f, hf⟩ := exists_embedding_to_axialMandelbrot_frontier X
  exact ⟨range f, ⟨hf.toHomeomorph⟩⟩

section Observables

variable {X Y V : Type*} [TopologicalSpace X] [TopologicalSpace Y]

def encodeObservable (h : X ≃ₜ Y) (f : X → V) : Y → V := f ∘ h.symm

def recoverObservable (h : X ≃ₜ Y) (g : Y → V) : X → V := g ∘ h

@[simp] theorem encodeObservable_apply (h : X ≃ₜ Y) (f : X → V) (x : X) :
    encodeObservable h f (h x) = f x := by simp [encodeObservable]

@[simp] theorem recover_encodeObservable (h : X ≃ₜ Y) (f : X → V) :
    recoverObservable h (encodeObservable h f) = f := by
  funext x
  simp [recoverObservable]

@[simp] theorem encode_recoverObservable (h : X ≃ₜ Y) (g : Y → V) :
    encodeObservable h (recoverObservable h g) = g := by
  funext y
  simp [encodeObservable, recoverObservable]

def transportOperator (h : X ≃ₜ Y) (T : (X → V) → (X → V)) :
    (Y → V) → (Y → V) :=
  fun g => encodeObservable h (T (recoverObservable h g))

@[simp] theorem transportOperator_encode (h : X ≃ₜ Y) (T : (X → V) → (X → V))
    (f : X → V) :
    transportOperator h T (encodeObservable h f) = encodeObservable h (T f) := by
  simp [transportOperator]

theorem transportOperator_apply (h : X ≃ₜ Y) (T : (X → V) → (X → V))
    (f : X → V) (x : X) :
    transportOperator h T (encodeObservable h f) (h x) = T f x := by simp

theorem transportOperator_comp (h : X ≃ₜ Y) (T S : (X → V) → (X → V)) :
    transportOperator h (T ∘ S) = transportOperator h T ∘ transportOperator h S := by
  funext g
  simp [transportOperator]

theorem transportOperator_iterate (h : X ≃ₜ Y) (T : (X → V) → (X → V))
    (f : X → V) (n : ℕ) :
    (transportOperator h T)^[n] (encodeObservable h f) = encodeObservable h (T^[n] f) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [Function.iterate_succ_apply', ih, transportOperator_encode,
        Function.iterate_succ_apply']

theorem continuous_encodeObservable [TopologicalSpace V] (h : X ≃ₜ Y)
    {f : X → V} (hf : Continuous f) : Continuous (encodeObservable h f) :=
  hf.comp h.symm.continuous

/-- A proper operator domain is transported through the actual recovery map. -/
def transportDomain (h : X ≃ₜ Y) (D : Set (X → V)) : Set (Y → V) :=
  {g | recoverObservable h g ∈ D}

@[simp] theorem encode_mem_transportDomain (h : X ≃ₜ Y) (D : Set (X → V))
    (f : X → V) : encodeObservable h f ∈ transportDomain h D ↔ f ∈ D := by
  simp [transportDomain]

/-- Transport an operator defined only on its specified domain. -/
def transportPartialOperator (h : X ≃ₜ Y) (D : Set (X → V)) (T : D → (X → V)) :
    transportDomain h D → (Y → V) :=
  fun g => encodeObservable h (T ⟨recoverObservable h g.1, g.2⟩)

theorem transportPartialOperator_encode (h : X ≃ₜ Y) (D : Set (X → V))
    (T : D → (X → V)) (f : D) :
    transportPartialOperator h D T
      ⟨encodeObservable h f.1, (encode_mem_transportDomain h D f.1).mpr f.2⟩ =
        encodeObservable h (T f) := by
  unfold transportPartialOperator
  congr 2
  apply Subtype.ext
  exact recover_encodeObservable h f.1

theorem transportPartialOperator_apply (h : X ≃ₜ Y) (D : Set (X → V))
    (T : D → (X → V)) (f : D) (x : X) :
    transportPartialOperator h D T
      ⟨encodeObservable h f.1, (encode_mem_transportDomain h D f.1).mpr f.2⟩ (h x) =
        T f x := by
  rw [transportPartialOperator_encode, encodeObservable_apply]

end Observables

section Measure

variable {X Y V : Type*} [TopologicalSpace X] [TopologicalSpace Y]
variable [MeasurableSpace X] [BorelSpace X] [MeasurableSpace Y] [BorelSpace Y]

def transportMeasure (h : X ≃ₜ Y) (μ : Measure X) : Measure Y := Measure.map h μ

theorem transportMeasure_apply (h : X ≃ₜ Y) (μ : Measure X) (s : Set Y)
    (hs : MeasurableSet s) :
    transportMeasure h μ s = μ (h ⁻¹' s) :=
  Measure.map_apply h.measurable hs

/-- Integrability itself is preserved, before using an integral identity. -/
theorem integrable_encodeObservable_iff [NormedAddCommGroup V]
    (h : X ≃ₜ Y) (μ : Measure X) (f : X → V) :
    Integrable (encodeObservable h f) (transportMeasure h μ) ↔ Integrable f μ := by
  rw [transportMeasure, h.measurableEmbedding.integrable_map_iff]
  simp only [Function.comp_def, encodeObservable_apply]

/-- The original integral is retained by the actual pushed-forward measure. -/
theorem integral_encodeObservable [NormedAddCommGroup V] [NormedSpace ℝ V]
    (h : X ≃ₜ Y) (μ : Measure X) (f : X → V) :
    (∫ y, encodeObservable h f y ∂transportMeasure h μ) = ∫ x, f x ∂μ := by
  rw [transportMeasure, h.measurableEmbedding.integral_map]
  simp only [encodeObservable_apply]

end Measure

end GRWTSK.Topology.RadialBoundaryTransport
