import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (ticks unit : Nat) : GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf (2 * ticks) (2 * unit) ↔ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf ticks unit := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf] at *
  omega
