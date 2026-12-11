import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (signal meter den drift : Nat) (low : 3 * signal ≤ den) (close : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError signal meter drift) (room : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius den drift) : ¬ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf meter den := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius] at *
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]
