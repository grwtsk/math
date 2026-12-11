import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

set_option autoImplicit false

def expected : Prop := ∀ (truth reading : Nat) (calibrated : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth reading 0), truth = reading
