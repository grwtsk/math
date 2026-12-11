import GRWTSK.QuantumTheory.QuantumComputation.ThresholdDeciders

set_option autoImplicit false

theorem candidate : GRWTSK.QuantumComputation.UniformDecisionClasses.ThresholdDeciders := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]
