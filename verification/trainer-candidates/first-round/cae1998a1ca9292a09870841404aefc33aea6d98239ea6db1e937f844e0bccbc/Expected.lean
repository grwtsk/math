import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

def expected : Prop := ∀ (cost envelope : Nat → Nat) (small : ∀ n, cost n ≤ envelope n) (budget : GRWTSK.QuantumComputation.DecisionConcepts.PolyBound envelope), GRWTSK.QuantumComputation.DecisionConcepts.PolyBound cost
