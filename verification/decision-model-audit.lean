import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionGap

open GRWTSK.QuantumComputation.UniformDecisionClasses

-- Pin the form of the question, including direction and quantifier scope.
example : PEqualsBQP = (P = BQP) := rfl
example : (BQP ⊆ P) = (∀ ⦃L : Language⦄, L ∈ BQP → L ∈ P) := rfl

#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.P
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.BQP
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.PEqualsBQP

#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.threshold_in_BQP
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.inclusion_iff_threshold_deciders
