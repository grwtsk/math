import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionClasses

open GRWTSK.QuantumComputation.UniformDecisionClasses

-- Pin the form of the question, including direction and quantifier scope.
example : PEqualsBQP = (P = BQP) := rfl
example : (BQP ⊆ P) = (∀ ⦃L : Language⦄, L ∈ BQP → L ∈ P) := rfl

#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.P
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.BQP
#print axioms GRWTSK.QuantumComputation.UniformDecisionClasses.PEqualsBQP
