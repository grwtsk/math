import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

def expected : Prop := ∀ {α : Type} (first middle last : α → Bool) (left : GRWTSK.QuantumComputation.DecisionConcepts.Agree first middle) (right : GRWTSK.QuantumComputation.DecisionConcepts.Agree middle last), GRWTSK.QuantumComputation.DecisionConcepts.Agree first last
