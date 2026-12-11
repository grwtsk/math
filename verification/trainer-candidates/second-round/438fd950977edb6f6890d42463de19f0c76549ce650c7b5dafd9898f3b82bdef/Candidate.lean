import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

theorem candidate (mark scale : Nat) (positive : 0 < scale) (high : 2 * scale ≤ 3 * mark) : GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf mark scale := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf] at *
  omega
