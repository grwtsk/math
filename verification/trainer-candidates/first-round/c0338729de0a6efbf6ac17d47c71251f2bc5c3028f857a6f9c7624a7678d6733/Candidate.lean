import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate {α β : Type} (encode : α → β) (f g : β → Bool) (same : GRWTSK.QuantumComputation.DecisionConcepts.Agree f g) : GRWTSK.QuantumComputation.DecisionConcepts.Agree (fun x => f (encode x)) (fun x => g (encode x)) := by
  simp only [GRWTSK.QuantumComputation.DecisionConcepts.Agree] at *
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]
