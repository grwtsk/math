import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate (support turnout : Nat) (result : GRWTSK.QuantumComputation.DecisionConcepts.Majority support turnout) : turnout ≠ 2 * support := by
  exact result.2
