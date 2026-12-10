import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate (lo value hi : Nat) (inside : GRWTSK.QuantumComputation.DecisionConcepts.Between lo value hi) : lo ≤ value := by
  exact inside.1
