import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (truth reading : Nat) (calibrated : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth reading 0) : truth = reading := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.WithinError] at *
  omega
