/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Logic.Equiv.Sum
import Mathlib.Logic.Relation
import Mathlib.Data.Set.Disjoint

/-!
# External typed ports between disjoint indexed state spaces

The total state is a dependent sum of separate components. Intrinsic transitions
are declared only within one component, and every finite intrinsic path preserves
that component. External ports carry a kind and a boundary value of that kind.
An explicit wiring relation and two matching boundary fibers provide the data of
an external bridge. No canonical function between the state spaces is assumed.

This module is independent of height and weight. A consuming network may admit
only bridges whose target has strictly greater root height and may separately
assign positive weights. Equality of boundary payloads does not itself imply
either height growth or positive weight. See `ExternalPortFibers.md`.
-/

set_option autoImplicit false

universe u v w x y

namespace GRWTSK.Combinatorics.ExternalPortFibers

/-- E1. Component tags are retained in the total state type. -/
abbrev State {I : Type u} (V : I → Type v) := Σ i, V i

section Intrinsic

variable {I : Type u} {V : I → Type v}

/-- E2. Embed one component without identifying it with another component. -/
def embedForest (i : I) (v : V i) : State V := ⟨i, v⟩

/-- E3. The component embedding retains the complete state. -/
theorem embedForest_injective (i : I) : Function.Injective (embedForest (V := V) i) := by
  intro a b h
  cases h
  rfl

/-- E4. Different component tags give different total states. -/
theorem embedForest_ne_of_ne_indices {i j : I} (hij : i ≠ j) (a : V i) (b : V j) :
    embedForest i a ≠ embedForest j b := by
  intro h
  exact hij (congrArg Sigma.fst h)

/-- E5. An intrinsic transition has endpoints in one component by construction. -/
inductive InternalStep (R : ∀ i : I, V i → V i → Prop) : State V → State V → Prop
  | within {i : I} {a b : V i} : R i a b → InternalStep R ⟨i, a⟩ ⟨i, b⟩

/-- E6. Intrinsic transitions preserve the component label. -/
theorem internalStep_same_forest {R : ∀ i : I, V i → V i → Prop}
    {s t : State V} (h : InternalStep R s t) : s.1 = t.1 := by
  cases h
  rfl

/-- E7. Every finite path of intrinsic transitions preserves the component label. -/
theorem internalReach_same_forest {R : ∀ i : I, V i → V i → Prop}
    {s t : State V} (h : Relation.ReflTransGen (InternalStep R) s t) : s.1 = t.1 := by
  induction h with
  | refl => rfl
  | tail _ edge ih => exact ih.trans (internalStep_same_forest edge)

/-- E8. Distinct component labels exclude an intrinsic transition. -/
theorem no_internalStep_between_distinct_forests {R : ∀ i : I, V i → V i → Prop}
    {s t : State V} (h : s.1 ≠ t.1) : ¬InternalStep R s t :=
  fun edge => h (internalStep_same_forest edge)

/-- E9. Distinct component labels exclude every finite intrinsic path. -/
theorem no_internalReach_between_distinct_forests {R : ∀ i : I, V i → V i → Prop}
    {s t : State V} (h : s.1 ≠ t.1) : ¬Relation.ReflTransGen (InternalStep R) s t :=
  fun path => h (internalReach_same_forest path)

end Intrinsic

/-- E10. External port data, indexed by state and kind, with typed boundary observations. -/
structure Interface (S : Type u) (Kind : Type v) (Boundary : Kind → Type w) where
  OutPort : S → Kind → Type x
  InPort : S → Kind → Type x
  outValue : ∀ s k, OutPort s k → Boundary k
  inValue : ∀ s k, InPort s k → Boundary k

section Ports

variable {S : Type u} {Kind : Type v} {Boundary : Kind → Type w}
variable (N : Interface.{u, v, w, x} S Kind Boundary)

/-- E11. The outgoing ports at one state with an exact specified boundary value. -/
def OutFiber (s : S) (k : Kind) (b : Boundary k) :=
  {o : N.OutPort s k // N.outValue s k o = b}

/-- E12. The incoming ports at one state with an exact specified boundary value. -/
def InFiber (s : S) (k : Kind) (b : Boundary k) :=
  {i : N.InPort s k // N.inValue s k i = b}

/-- E13. Outgoing fiber membership retains the actual boundary equality. -/
theorem outFiber_value (s : S) (k : Kind) (b : Boundary k) (o : OutFiber N s k b) :
    N.outValue s k o.1 = b := o.2

/-- E14. Incoming fiber membership retains the actual boundary equality. -/
theorem inFiber_value (s : S) (k : Kind) (b : Boundary k) (i : InFiber N s k b) :
    N.inValue s k i.1 = b := i.2

/-- E15. All outgoing fibers together reconstruct exactly the outgoing port type. -/
def outFiberEquiv (s : S) (k : Kind) :
    (Σ b : Boundary k, OutFiber N s k b) ≃ N.OutPort s k :=
  Equiv.sigmaFiberEquiv (N.outValue s k)

/-- E16. All incoming fibers together reconstruct exactly the incoming port type. -/
def inFiberEquiv (s : S) (k : Kind) :
    (Σ b : Boundary k, InFiber N s k b) ≃ N.InPort s k :=
  Equiv.sigmaFiberEquiv (N.inValue s k)

/-- E17. Distinct outgoing boundary labels have disjoint port fibers. -/
theorem outFiber_disjoint (s : S) (k : Kind) (b b' : Boundary k) (h : b ≠ b') :
    Disjoint {o : N.OutPort s k | N.outValue s k o = b}
      {o : N.OutPort s k | N.outValue s k o = b'} := by
  apply Set.disjoint_left.2
  intro o ho ho'
  exact h (ho.symm.trans ho')

/-- E18. Distinct incoming boundary labels have disjoint port fibers. -/
theorem inFiber_disjoint (s : S) (k : Kind) (b b' : Boundary k) (h : b ≠ b') :
    Disjoint {i : N.InPort s k | N.inValue s k i = b}
      {i : N.InPort s k | N.inValue s k i = b'} := by
  apply Set.disjoint_left.2
  intro i hi hi'
  exact h (hi.symm.trans hi')

/-- E19. An outgoing endpoint retains both its source state and external port. -/
abbrev OutEndpoint (k : Kind) := Σ s : S, N.OutPort s k

/-- E20. An incoming endpoint retains both its target state and external port. -/
abbrev InEndpoint (k : Kind) := Σ s : S, N.InPort s k

/-- E21. The observed boundary value of a full outgoing endpoint. -/
def outBoundary (k : Kind) (e : OutEndpoint N k) : Boundary k :=
  N.outValue e.1 k e.2

/-- E22. The observed boundary value of a full incoming endpoint. -/
def inBoundary (k : Kind) (e : InEndpoint N k) : Boundary k :=
  N.inValue e.1 k e.2

/-- E23. Global outgoing fibers retain the attached states as well as their ports. -/
def GlobalOutFiber (k : Kind) (b : Boundary k) :=
  {e : OutEndpoint N k // outBoundary N k e = b}

/-- E24. Global incoming fibers retain the attached states as well as their ports. -/
def GlobalInFiber (k : Kind) (b : Boundary k) :=
  {e : InEndpoint N k // inBoundary N k e = b}

/-- E25. Global outgoing fibers partition and reconstruct every outgoing endpoint. -/
def globalOutFiberEquiv (k : Kind) :
    (Σ b : Boundary k, GlobalOutFiber N k b) ≃ OutEndpoint N k :=
  Equiv.sigmaFiberEquiv (outBoundary N k)

/-- E26. Global incoming fibers partition and reconstruct every incoming endpoint. -/
def globalInFiberEquiv (k : Kind) :
    (Σ b : Boundary k, GlobalInFiber N k b) ≃ InEndpoint N k :=
  Equiv.sigmaFiberEquiv (inBoundary N k)

/-- E27. The enabled external channels are supplied as a relation, not inferred from the states. -/
abbrev Wiring := ∀ (s t : S) (k : Kind), N.OutPort s k → N.InPort t k → Prop

/-- E28. An external bridge retains a kind, common boundary, both actual ports, and wiring witness. -/
structure BridgeData (W : Wiring N) (s t : S) where
  kind : Kind
  boundary : Boundary kind
  outgoing : OutFiber N s kind boundary
  incoming : InFiber N t kind boundary
  wired : W s t kind outgoing.1 incoming.1

/-- E29. A permitted external transition is the existence of the full bridge data. -/
def Bridge (W : Wiring N) (s t : S) : Prop := Nonempty (BridgeData N W s t)

/-- E30. Exact port and payload witnesses construct an external bridge. -/
def bridgeDataOfPorts (W : Wiring N) (s t : S) (k : Kind)
    (o : N.OutPort s k) (i : N.InPort t k) (hw : W s t k o i)
    (hb : N.outValue s k o = N.inValue t k i) : BridgeData N W s t where
  kind := k
  boundary := N.outValue s k o
  outgoing := ⟨o, rfl⟩
  incoming := ⟨i, hb.symm⟩
  wired := hw

/-- E31. Every actual bridge has exactly matching typed boundary observations. -/
theorem bridgeData_values_match (W : Wiring N) (s t : S) (d : BridgeData N W s t) :
    N.outValue s d.kind d.outgoing.1 = N.inValue t d.kind d.incoming.1 :=
  d.outgoing.2.trans d.incoming.2.symm

/-- E32. The bridge relation exposes its precise existence and compatibility requirements. -/
theorem bridge_iff (W : Wiring N) (s t : S) :
    Bridge N W s t ↔ ∃ (k : Kind) (o : N.OutPort s k) (i : N.InPort t k),
      W s t k o i ∧ N.outValue s k o = N.inValue t k i := by
  constructor
  · rintro ⟨d⟩
    exact ⟨d.kind, d.outgoing.1, d.incoming.1, d.wired, bridgeData_values_match N W s t d⟩
  · rintro ⟨k, o, i, hw, hb⟩
    exact ⟨bridgeDataOfPorts N W s t k o i hw hb⟩

/-- E33. No external bridge exists where every proposed wire is disabled. -/
theorem no_bridge_of_no_wire (W : Wiring N) (s t : S)
    (h : ∀ (k : Kind) (o : N.OutPort s k) (i : N.InPort t k), ¬W s t k o i) :
    ¬Bridge N W s t := by
  rintro ⟨d⟩
  exact h d.kind d.outgoing.1 d.incoming.1 d.wired

/-- E34. Empty external wiring supplies no external state transitions. -/
theorem no_bridge_empty (s t : S) : ¬Bridge N (fun _ _ _ _ _ => False) s t :=
  no_bridge_of_no_wire N _ s t (fun _ _ _ h => h)

/-- E35. Wiring can be restricted while preserving the same typed port and boundary data. -/
theorem bridge_mono {W W' : Wiring N}
    (h : ∀ (s t : S) (k : Kind) (o : N.OutPort s k) (i : N.InPort t k),
      W s t k o i → W' s t k o i) {s t : S} : Bridge N W s t → Bridge N W' s t := by
  rintro ⟨d⟩
  exact ⟨{ d with wired := h s t d.kind d.outgoing.1 d.incoming.1 d.wired }⟩

end Ports

section Combined

variable {I : Type u} {V : I → Type v} {Kind : Type w} {Boundary : Kind → Type x}
variable (R : ∀ i : I, V i → V i → Prop)
variable (N : Interface.{max u v, w, x, y} (State V) Kind Boundary) (W : Wiring N)

/-- E36. A network step is an intrinsic step or a witnessed external bridge. -/
def Step (s t : State V) : Prop := InternalStep R s t ∨ Bridge N W s t

/-- E37. Crossing between distinct components requires an actual external bridge. -/
theorem step_cross_forest_requires_bridge {s t : State V}
    (htag : s.1 ≠ t.1) (h : Step R N W s t) : Bridge N W s t :=
  h.resolve_left (no_internalStep_between_distinct_forests htag)

/-- E38. With empty wiring, the combined relation is exactly the intrinsic relation. -/
theorem step_empty_iff_internal (s t : State V) :
    Step R N (fun _ _ _ _ _ => False) s t ↔ InternalStep R s t := by
  exact or_iff_left (no_bridge_empty N s t)

/-- E39. Empty wiring excludes every cross-component network step. -/
theorem no_step_empty_between_distinct_forests {s t : State V} (htag : s.1 ≠ t.1) :
    ¬Step R N (fun _ _ _ _ _ => False) s t := by
  rw [step_empty_iff_internal]
  exact no_internalStep_between_distinct_forests htag

/-- E40. Empty wiring also excludes every finite cross-component network path. -/
theorem no_reach_empty_between_distinct_forests {s t : State V} (htag : s.1 ≠ t.1) :
    ¬Relation.ReflTransGen (Step R N (fun _ _ _ _ _ => False)) s t := by
  intro h
  apply no_internalReach_between_distinct_forests (R := R) htag
  exact Relation.ReflTransGen.mono
    (fun a b edge => (step_empty_iff_internal R N a b).mp edge) s t h

end Combined

end GRWTSK.Combinatorics.ExternalPortFibers
