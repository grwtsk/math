/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionGap

/-! The open deterministic decision obligation in the uniform circuit model. -/
namespace GRWTSK.QuantumComputation.UniformDecisionClasses

/-- A single deterministic polynomial-time decider per uniform family, across
all input lengths of that family. No implementation is stipulated. -/
def ThresholdDeciders : Prop :=
  ∀ F : Nat → Program, Uniform F → TotalGap F → ThresholdLanguage F ∈ P

theorem thresholdDeciders_iff_inclusion : ThresholdDeciders ↔ BQP ⊆ P :=
  inclusion_iff_threshold_deciders.symm

end GRWTSK.QuantumComputation.UniformDecisionClasses
