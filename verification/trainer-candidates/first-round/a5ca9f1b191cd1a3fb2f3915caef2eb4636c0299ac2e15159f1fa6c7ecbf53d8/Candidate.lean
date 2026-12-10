import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate (votes ballots : Nat) (counted : GRWTSK.QuantumComputation.DecisionConcepts.Majority votes ballots) : votes ≤ ballots := by
  simp only [GRWTSK.QuantumComputation.DecisionConcepts.Majority] at *
  omega
