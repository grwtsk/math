import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionClasses

set_option autoImplicit false

theorem candidate : GRWTSK.QuantumComputation.UniformDecisionClasses.PEqualsBQP := by
  intros
  solve_by_elim (maxDepth := 4) [Eq.trans, Nat.le_trans]
