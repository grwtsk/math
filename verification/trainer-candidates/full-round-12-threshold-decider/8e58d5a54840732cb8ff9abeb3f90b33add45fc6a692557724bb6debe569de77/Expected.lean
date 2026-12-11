import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

def expected : Prop := ∀ (ticks unit : Nat), GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf (2 * ticks) (2 * unit) ↔ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf ticks unit
