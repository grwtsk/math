import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate (payload packet : Nat → Nat) (packed : ∀ n, GRWTSK.QuantumComputation.DecisionConcepts.Between 0 (payload n) (packet n)) (quota : GRWTSK.QuantumComputation.DecisionConcepts.PolyBound packet) : GRWTSK.QuantumComputation.DecisionConcepts.PolyBound payload := by
  simp only [GRWTSK.QuantumComputation.DecisionConcepts.Between, GRWTSK.QuantumComputation.DecisionConcepts.PolyBound] at *
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]
