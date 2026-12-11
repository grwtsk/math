import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (truth first second e f : Nat) (one : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth first e) (two : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError first second f) : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth second (e + f) := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.WithinError] at *
  omega
