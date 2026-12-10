import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

def expected : Prop := ∀ (lo value hi : Nat) (inside : GRWTSK.QuantumComputation.DecisionConcepts.Between lo value hi), lo ≤ value
