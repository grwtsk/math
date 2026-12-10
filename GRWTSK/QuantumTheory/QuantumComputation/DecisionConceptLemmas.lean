/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

/-! Direct arguments for the elementary training families. -/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.DecisionConcepts

theorem polyBound_of_le (cost envelope : Nat → Nat)
    (small : ∀ n, cost n ≤ envelope n) (budget : PolyBound envelope) :
    PolyBound cost := by
  obtain ⟨a, k, cap⟩ := budget
  exact ⟨a, k, fun n => Nat.le_trans (small n) (cap n)⟩

theorem interval_endpoints (lo value hi : Nat) (inside : Between lo value hi) :
    lo ≤ hi := Nat.le_trans inside.1 inside.2

theorem interval_lower (lo value hi : Nat) (inside : Between lo value hi) :
    lo ≤ value := inside.1

theorem agreement_chain {α : Type} (first middle last : α → Bool)
    (left : Agree first middle) (right : Agree middle last) :
    Agree first last := fun x => Eq.trans (left x) (right x)

end GRWTSK.QuantumComputation.DecisionConcepts
