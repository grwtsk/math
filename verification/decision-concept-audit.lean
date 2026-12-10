import GRWTSK.QuantumTheory.QuantumComputation.DecisionConceptLemmas

open GRWTSK.QuantumComputation.DecisionConcepts

-- Check the inclusive boundary, one-outside case and strict majority rule.
example : Between 2 5 5 := by
  unfold Between
  decide
example : ¬ Between 2 6 5 := by
  unfold Between
  decide
example : Majority 4 7 := by
  unfold Majority
  decide
example : ¬ Majority 4 8 := by
  unfold Majority
  decide

#print axioms GRWTSK.QuantumComputation.DecisionConcepts.polyBound_of_le
#print axioms GRWTSK.QuantumComputation.DecisionConcepts.interval_endpoints
#print axioms GRWTSK.QuantumComputation.DecisionConcepts.interval_lower
#print axioms GRWTSK.QuantumComputation.DecisionConcepts.agreement_chain
