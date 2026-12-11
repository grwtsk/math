import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

def expected : Prop := ∀ (votes ballots : Nat) (counted : GRWTSK.QuantumComputation.DecisionConcepts.Majority votes ballots), votes ≤ ballots
