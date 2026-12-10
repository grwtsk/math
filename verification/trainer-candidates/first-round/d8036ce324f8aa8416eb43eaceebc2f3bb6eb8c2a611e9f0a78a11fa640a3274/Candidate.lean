import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate {α : Type} (first middle last : α → Bool) (left : GRWTSK.QuantumComputation.DecisionConcepts.Agree first middle) (right : GRWTSK.QuantumComputation.DecisionConcepts.Agree middle last) : GRWTSK.QuantumComputation.DecisionConcepts.Agree first last := by
  simp only [GRWTSK.QuantumComputation.DecisionConcepts.Agree] at *
  omega
