import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

def expected : Prop := ∀ (mark scale : Nat) (low : 3 * mark ≤ scale), ¬ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf mark scale
