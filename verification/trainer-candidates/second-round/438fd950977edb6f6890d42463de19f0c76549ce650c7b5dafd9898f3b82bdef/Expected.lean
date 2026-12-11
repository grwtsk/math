import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

def expected : Prop := ∀ (mark scale : Nat) (positive : 0 < scale) (high : 2 * scale ≤ 3 * mark), GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf mark scale
