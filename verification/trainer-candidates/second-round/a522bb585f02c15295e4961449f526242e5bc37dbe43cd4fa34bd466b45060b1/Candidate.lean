import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (signal meter den drift : Nat) (high : 2 * den ≤ 3 * signal) (close : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError signal meter drift) (room : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius den drift) : GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf meter den := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius] at *
  constructor <;> first | assumption | omega
