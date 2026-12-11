import GRWTSK.QuantumTheory.QuantumComputation.ThresholdDeciders

set_option autoImplicit false

theorem candidate : GRWTSK.QuantumComputation.UniformDecisionClasses.ThresholdDeciders := by
  constructor <;> first | assumption | omega
