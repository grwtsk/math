import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

def expected : Prop := ∀ {α β : Type} (encode : α → β) (f g : β → Bool) (same : GRWTSK.QuantumComputation.DecisionConcepts.Agree f g), GRWTSK.QuantumComputation.DecisionConcepts.Agree (fun x => f (encode x)) (fun x => g (encode x))
