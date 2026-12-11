import GRWTSK.QuantumTheory.QuantumComputation.DecisionConcepts

set_option autoImplicit false

theorem candidate (cost envelope : Nat → Nat) (small : ∀ n, cost n ≤ envelope n) (budget : GRWTSK.QuantumComputation.DecisionConcepts.PolyBound envelope) : GRWTSK.QuantumComputation.DecisionConcepts.PolyBound cost := by
  simp only [GRWTSK.QuantumComputation.DecisionConcepts.PolyBound] at *
  rcases budget with ⟨witness0, witness1, witness2⟩
  refine ⟨witness0, witness1, ?_⟩
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]
