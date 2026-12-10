import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

def expected : Prop := ∀ (payload packet : Nat → Nat) (packed : ∀ n, GRWTSK.QuantumComputation.DecisionConcepts.Between 0 (payload n) (packet n)) (quota : GRWTSK.QuantumComputation.DecisionConcepts.PolyBound packet), GRWTSK.QuantumComputation.DecisionConcepts.PolyBound payload
