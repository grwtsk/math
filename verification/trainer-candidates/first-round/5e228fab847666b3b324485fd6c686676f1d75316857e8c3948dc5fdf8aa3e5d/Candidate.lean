import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate (support turnout : Nat) (result : GRWTSK.QuantumComputation.DecisionConcepts.Majority support turnout) : turnout ≠ 2 * support := by
  simp only [GRWTSK.QuantumComputation.DecisionConcepts.Majority] at *
  omega
