/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.PolynomialRootHeight
import GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial
import GRWTSK.Combinatorics.ExternalPortFibers
import GRWTSK.Combinatorics.PositiveHeightTraversal

/-!
# Polynomial forests with external typed ports and positive traversal

Each forest retains its own vertices, nonzero polynomial labels, fulcrum, proposed
parent map, and natural rank. The actual parent map keeps only proposals with a
one-step rank increase and a strict increase of the maximum actual root radius.
Unique parents and finite root ancestry are proved. Distinct forest tags have no
intrinsic transitions.

The network adds an edge only from actual external bridge data and a strict
root-height increase. Its quiver retains the port witnesses, allowing different
channels between the same states. Exponential score weights are positive, while
the proved height condition excludes every nonempty closed path. The zero
polynomial remains in the preceding full polynomial type; it is excluded from
these root-height forest labels because its algebraic zero set is all of C.
Constants are allowed, with the explicit empty-root height zero.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork

open Polynomial Quiver
open GRWTSK.Combinatorics

/-- F1. Separate forest data, without any intrinsic map between distinct forests. -/
structure ForestData (I : Type) (V : I → Type) where
  polynomial : ∀ i, V i → ℂ[X]
  nonzero : ∀ i v, polynomial i v ≠ 0
  fulcrum : I → ℂ
  proposedParent : ∀ i, V i → Option (V i)
  rank : ∀ i, V i → ℕ

variable {I : Type} {V : I → Type}

/-- F2. A vertex keeps its forest tag and its original local identity. -/
abbrev State (V : I → Type) := ExternalPortFibers.State V

/-- F3. The actual polynomial retained at a tagged vertex. -/
def polynomial (F : ForestData I V) (s : State V) : ℂ[X] := F.polynomial s.1 s.2

/-- F4. The user-selected root-height potential, measured from the local fulcrum. -/
def height (F : ForestData I V) (s : State V) : ℝ :=
  PolynomialRootHeight.height (F.fulcrum s.1) (polynomial F s)

/-- F5. Every network height is nonnegative. -/
theorem height_nonneg (F : ForestData I V) (s : State V) : 0 ≤ height F s :=
  PolynomialRootHeight.height_nonneg _ _

/-- F6. Keep a proposed parent only if both rank and actual root height advance. -/
def parent (F : ForestData I V) (i : I) (v : V i) : Option (V i) := by
  classical
  exact match F.proposedParent i v with
    | none => none
    | some u => if F.rank i u + 1 = F.rank i v ∧
        height F ⟨i, u⟩ < height F ⟨i, v⟩ then some u else none

/-- F7. The parent test retains precisely the declared proposal and both explicit conditions. -/
theorem parent_eq_some_iff (F : ForestData I V) (i : I) (u v : V i) :
    parent F i v = some u ↔ F.proposedParent i v = some u ∧
      F.rank i u + 1 = F.rank i v ∧ height F ⟨i, u⟩ < height F ⟨i, v⟩ := by
  classical
  cases hp : F.proposedParent i v with
  | none => simp [parent, hp]
  | some w =>
    simp only [parent, hp]
    by_cases hw : F.rank i w + 1 = F.rank i v ∧ height F ⟨i, w⟩ < height F ⟨i, v⟩
    · rw [ite_eq_left hw]
      simp only [Option.some.injEq]
      constructor
      · intro h
        subst u
        exact ⟨rfl, hw⟩
      · exact fun h => h.1
    · rw [ite_eq_right hw]
      constructor
      · intro h
        cases h
      · rintro ⟨h, hr, hh⟩
        have hwu : w = u := Option.some.inj h
        subst u
        exact False.elim (hw ⟨hr, hh⟩)

/-- F8. Every retained parent has the required natural-rank decrease on backward traversal. -/
theorem parent_rank (F : ForestData I V) (i : I) (u v : V i)
    (h : parent F i v = some u) : F.rank i u + 1 = F.rank i v :=
  ((parent_eq_some_iff F i u v).mp h).2.1

/-- F9. Every retained forward parent edge strictly raises the actual root height. -/
theorem parent_height (F : ForestData I V) (i : I) (u v : V i)
    (h : parent F i v = some u) : height F ⟨i, u⟩ < height F ⟨i, v⟩ :=
  ((parent_eq_some_iff F i u v).mp h).2.2

/-- F10. A vertex has at most one retained parent. -/
theorem parent_unique (F : ForestData I V) (i : I) (u w v : V i)
    (hu : parent F i v = some u) (hw : parent F i v = some w) : u = w :=
  Option.some.inj (hu.symm.trans hw)

/-- F11. No vertex is its own retained parent. -/
theorem parent_not_self (F : ForestData I V) (i : I) (v : V i) :
    parent F i v ≠ some v := by
  intro h
  have hr := parent_rank F i v v h
  omega

/-- F12. Every vertex has a finite ancestry beginning at a parentless root. -/
theorem exists_root_ancestor (F : ForestData I V) (i : I) (v : V i) :
    ∃ r : V i, parent F i r = none ∧
      Relation.ReflTransGen (fun a b => parent F i b = some a) r v := by
  have aux : ∀ n : ℕ, ∀ w : V i, F.rank i w = n →
      ∃ r : V i, parent F i r = none ∧
        Relation.ReflTransGen (fun a b => parent F i b = some a) r w := by
    intro n
    induction n using Nat.strong_induction_on with
    | h n ih =>
      intro w hn
      cases hp : parent F i w with
      | none => exact ⟨w, hp, Relation.ReflTransGen.refl⟩
      | some u =>
        have hr := parent_rank F i u w hp
        have hlt : F.rank i u < n := by omega
        obtain ⟨r, hroot, hpath⟩ := ih (F.rank i u) hlt u rfl
        exact ⟨r, hroot, hpath.tail hp⟩
  exact aux (F.rank i v) v rfl

/-- F13. The internal relation embeds only the selected parent edges of each forest. -/
def Internal (F : ForestData I V) : State V → State V → Prop :=
  ExternalPortFibers.InternalStep (fun i u v => parent F i v = some u)

/-- F14. Intrinsic steps preserve forest identity. -/
theorem internal_same_forest (F : ForestData I V) {s t : State V}
    (h : Internal F s t) : s.1 = t.1 :=
  ExternalPortFibers.internalStep_same_forest h

/-- F15. Intrinsic steps raise the actual polynomial root-height potential. -/
theorem internal_height (F : ForestData I V) {s t : State V}
    (h : Internal F s t) : height F s < height F t := by
  cases h with
  | within hp => exact parent_height F _ _ _ hp

/-- F16. No finite intrinsic path transforms a state into a different forest. -/
theorem no_intrinsic_crossing (F : ForestData I V) {s t : State V} (h : s.1 ≠ t.1) :
    ¬Relation.ReflTransGen (Internal F) s t :=
  ExternalPortFibers.no_internalReach_between_distinct_forests h

/-- F17. Retain each vertex polynomial in the earlier complete typed-loop representation. -/
def vertexData (F : ForestData I V) (s : State V) : PrimeLoopPolynomial.DecomposedData :=
  (PrimeLoopPolynomial.decomposedEquiv (F.fulcrum s.1)).symm (polynomial F s)

/-- F18. The vertex's typed root-loop inventory reconstructs its actual polynomial. -/
theorem vertexData_decode (F : ForestData I V) (s : State V) :
    PrimeLoopPolynomial.decomposedEquiv (F.fulcrum s.1) (vertexData F s) = polynomial F s :=
  PrimeLoopPolynomial.decomposed_decode_encode _ _

variable {Kind : Type} {Boundary : Kind → Type}

/-- F19. Internal forest edges or witnessed external bridges with strict height advance. -/
inductive Edge (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) : State V → State V → Type
  | internal {s t} : Internal F s t → Edge F N W s t
  | external {s t} : ExternalPortFibers.BridgeData N W s t →
      height F s < height F t → Edge F N W s t

/-- F20. The network quiver retains individual external bridge witnesses. -/
@[instance_reducible]
def networkQuiver (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) : Quiver (State V) where
  Hom := Edge F N W

/-- F21. Finite permitted network paths use precisely the admitted edge type. -/
abbrev Route (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) (s t : State V) :=
  @Quiver.Path (State V) (networkQuiver F N W) s t

/-- F22. Every admitted network edge strictly increases the actual root height. -/
theorem edge_height (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) {s t : State V} (e : Edge F N W s t) :
    height F s < height F t := by
  cases e with
  | internal h => exact internal_height F h
  | external _ h => exact h

/-- F23. An edge crossing forest tags carries actual external bridge data. -/
theorem cross_forest_requires_bridge (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) {s t : State V}
    (htag : s.1 ≠ t.1) (e : Edge F N W s t) :
    Nonempty (ExternalPortFibers.BridgeData N W s t) := by
  cases e with
  | internal h => exact False.elim (htag (internal_same_forest F h))
  | external d _ => exact ⟨d⟩

/-- F24. Equal or decreasing root height excludes every network edge. -/
theorem no_edge_of_height_le (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) {s t : State V}
    (h : height F t ≤ height F s) : IsEmpty (Edge F N W s t) :=
  ⟨fun e => (not_lt_of_ge h) (edge_height F N W e)⟩

/-- F25. Every actual route of positive length strictly raises its endpoint height. -/
theorem route_height (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) {s t : State V}
    (p : Route F N W s t)
    (hp : 0 < @Quiver.Path.length (State V) (networkQuiver F N W) s t p) :
    height F s < height F t :=
  @PositiveHeightTraversal.height_lt_of_length_pos (State V) (networkQuiver F N W)
    (height F) (fun _ _ e => edge_height F N W e) s t p hp

/-- F26. Every closed route in this admitted network has length zero. -/
theorem closed_route_length_zero (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) {s : State V} (p : Route F N W s s) :
    @Quiver.Path.length (State V) (networkQuiver F N W) s s p = 0 :=
  @PositiveHeightTraversal.closedPath_length_zero (State V) (networkQuiver F N W)
    (height F) (fun _ _ e => edge_height F N W e) s p

/-- F27. Positive route weights are constructed from real scores on the retained edges. -/
def routeWeight (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N)
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ) {s t : State V}
    (p : Route F N W s t) : ℝ :=
  @PositiveHeightTraversal.pathWeight (State V) (networkQuiver F N W) score s t p

/-- F28. Every finite permitted traversal has strictly positive weight. -/
theorem routeWeight_pos (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N)
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ) {s t : State V}
    (p : Route F N W s t) : 0 < routeWeight F N W score p :=
  @PositiveHeightTraversal.pathWeight_pos (State V) (networkQuiver F N W) score s t p

/-- F29. The two user-required strict positivity properties hold together on nonempty routes. -/
theorem positive_traversal (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N)
    (score : ∀ ⦃s t⦄, Edge F N W s t → ℝ) {s t : State V}
    (p : Route F N W s t)
    (hp : 0 < @Quiver.Path.length (State V) (networkQuiver F N W) s t p) :
    0 < routeWeight F N W score p ∧ height F s < height F t :=
  ⟨routeWeight_pos F N W score p, route_height F N W p hp⟩

/-- F30. A uniform positive height increment gives a quantitative route-length bound. -/
theorem route_length_bound (F : ForestData I V)
    (N : ExternalPortFibers.Interface (State V) Kind Boundary)
    (W : ExternalPortFibers.Wiring N) (δ : ℝ) (hδ : 0 < δ)
    (hgap : ∀ ⦃s t⦄, Edge F N W s t → δ ≤ height F t - height F s)
    {s t : State V} (p : Route F N W s t) :
    (@Quiver.Path.length (State V) (networkQuiver F N W) s t p : ℝ) ≤
      (height F t - height F s) / δ :=
  @PositiveHeightTraversal.length_le_height_gap (State V) (networkQuiver F N W)
    (height F) δ hδ hgap s t p

/-- F31. Two singleton forests retain the distinct labels `X - 1` and `X - 2`. -/
def exampleForests : ForestData Bool (fun _ => Unit) where
  polynomial := fun i _ => X - C (if i then 2 else 1)
  nonzero := fun _ _ => (monic_X_sub_C _).ne_zero
  fulcrum := fun _ => 0
  proposedParent := fun _ _ => none
  rank := fun _ _ => 0

/-- F32. Every example state has a concrete incoming and outgoing port with unit payload. -/
def exampleInterface : ExternalPortFibers.Interface
    (State (fun _ : Bool => Unit)) Unit (fun _ => Unit) where
  OutPort := fun _ _ => Unit
  InPort := fun _ _ => Unit
  outValue := fun _ _ _ => ()
  inValue := fun _ _ _ => ()

/-- F33. The supplied external wiring enables only the false-to-true channel. -/
def exampleWiring : ExternalPortFibers.Wiring exampleInterface :=
  fun s t _ _ _ => s.1 = false ∧ t.1 = true

/-- F34. The example's actual maximal root distances are exactly one and two. -/
theorem example_heights :
    height exampleForests ⟨false, ()⟩ = 1 ∧ height exampleForests ⟨true, ()⟩ = 2 := by
  change PolynomialRootHeight.height 0 (X - C 1) = 1 ∧
    PolynomialRootHeight.height 0 (X - C 2) = 2
  constructor <;> rw [PolynomialRootHeight.height_linear] <;> norm_num

/-- F35. Both singleton vertices are parentless roots in their separate forests. -/
theorem example_parent_none (i : Bool) (v : Unit) :
    parent exampleForests i v = none := by
  simp [parent, exampleForests]

/-- F36. No intrinsic path connects the example's distinct forest tags. -/
theorem example_no_intrinsic_crossing :
    ¬Relation.ReflTransGen (Internal exampleForests) ⟨false, ()⟩ ⟨true, ()⟩ :=
  no_intrinsic_crossing exampleForests (by decide)

/-- F37. The forward bridge retains both actual ports, their common payload, and the wire. -/
def exampleBridge : ExternalPortFibers.BridgeData exampleInterface exampleWiring
    ⟨false, ()⟩ ⟨true, ()⟩ :=
  ExternalPortFibers.bridgeDataOfPorts exampleInterface exampleWiring
    ⟨false, ()⟩ ⟨true, ()⟩ () () () ⟨rfl, rfl⟩ rfl

/-- F38. A concrete external edge joins the forests and strictly raises root height. -/
def exampleEdge : Edge exampleForests exampleInterface exampleWiring
    ⟨false, ()⟩ ⟨true, ()⟩ :=
  .external exampleBridge (by rw [example_heights.1, example_heights.2]; norm_num)

/-- F39. The actual permitted edge supplies a nonempty cross-forest route. -/
def exampleRoute : Route exampleForests exampleInterface exampleWiring
    ⟨false, ()⟩ ⟨true, ()⟩ := by
  letI : Quiver (State (fun _ : Bool => Unit)) :=
    networkQuiver exampleForests exampleInterface exampleWiring
  exact Quiver.Path.nil.cons exampleEdge

/-- F40. The constructed route contains exactly one edge. -/
theorem exampleRoute_length :
    @Quiver.Path.length (State (fun _ : Bool => Unit))
      (networkQuiver exampleForests exampleInterface exampleWiring)
      ⟨false, ()⟩ ⟨true, ()⟩ exampleRoute = 1 := rfl

/-- F41. Zero edge scores give this nonempty route weight one and strict height increase. -/
theorem exampleRoute_positive :
    routeWeight exampleForests exampleInterface exampleWiring (fun _ => 0) exampleRoute = 1 ∧
      0 < routeWeight exampleForests exampleInterface exampleWiring
        (fun _ => 0) exampleRoute ∧
      height exampleForests ⟨false, ()⟩ < height exampleForests ⟨true, ()⟩ := by
  constructor
  · simp [routeWeight, PositiveHeightTraversal.pathWeight,
      PositiveHeightTraversal.pathScore, exampleRoute]
  · exact positive_traversal exampleForests exampleInterface exampleWiring
      (fun _ => 0) exampleRoute (by rw [exampleRoute_length]; decide)

/-- F42. The decreasing-height reverse edge is impossible. -/
theorem example_no_reverse_edge :
    IsEmpty (Edge exampleForests exampleInterface exampleWiring ⟨true, ()⟩ ⟨false, ()⟩) :=
  no_edge_of_height_le exampleForests exampleInterface exampleWiring
    (by rw [example_heights.1, example_heights.2]; norm_num)

end GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork
