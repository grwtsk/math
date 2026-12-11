import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

def expected : Prop := ∀ (scale coarse fine : Nat) (safe : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius scale coarse) (smaller : fine ≤ coarse), GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius scale fine
