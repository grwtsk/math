import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionClasses

set_option autoImplicit false

theorem candidate : GRWTSK.QuantumComputation.UniformDecisionClasses.PEqualsBQP := by
  constructor <;> first | assumption | omega
