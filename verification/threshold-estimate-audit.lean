import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEstimateMachine

open GRWTSK.QuantumComputation.UniformDecisionClasses

-- Inspect the exact open proposition independently of any estimation contract.
example : ThresholdDeciders =
    (∀ F : Nat → Program, Uniform F → TotalGap F → ThresholdLanguage F ∈ P) := rfl

-- The excluded equality radius allows a high-endpoint reading at exactly half.
example : Calibrated (2 / 3) 3 6 1 := by norm_num [Calibrated]
example : ¬ GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius 6 1 := by
  unfold GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius
  decide
example : ¬ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf 3 6 := by
  unfold GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf
  decide

#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.thresholdDeciders_iff_inclusion
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.calibrated_grid
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.calibrated_threshold
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.four_bit_estimate_exists
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.four_bit_high
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.four_bit_threshold
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.threshold_in_P_of_estimate
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.thresholdDeciders_of_estimators
