import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (scale coarse fine : Nat) (safe : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius scale coarse) (smaller : fine ≤ coarse) : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius scale fine := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius] at *
  omega
