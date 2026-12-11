import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (mark scale : Nat) (low : 3 * mark ≤ scale) : ¬ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf mark scale := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf] at *
  omega
