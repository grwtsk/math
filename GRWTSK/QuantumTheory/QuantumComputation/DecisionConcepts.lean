/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/

/-!
# Elementary relations for resource bounds and decisions

The exercises using these definitions share only this module. In particular no
exercise imports its solution. The resource bound compares natural-valued
measurements by input length. A concrete machine supplies those measurements.
-/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.DecisionConcepts

/-- One coefficient and one degree work at all input lengths. -/
def PolyBound (cost : Nat → Nat) : Prop :=
  ∃ a k : Nat, ∀ n, cost n ≤ a * (n + 2) ^ k

/-- The allowed interval includes both endpoints. -/
def Between (lo value hi : Nat) : Prop := lo ≤ value ∧ value ≤ hi

/-- Both boolean decisions coincide on every input. -/
def Agree {α : Type} (first second : α → Bool) : Prop :=
  ∀ x, first x = second x

/-- More than half the counted votes are yes, with a physically possible tally. -/
def Majority (yes total : Nat) : Prop := yes ≤ total ∧ total < 2 * yes

end GRWTSK.QuantumComputation.DecisionConcepts
