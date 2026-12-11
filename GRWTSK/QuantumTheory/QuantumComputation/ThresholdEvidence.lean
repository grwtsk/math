/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/

/-! Integer inequalities for approximate threshold decisions. -/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.ThresholdEvidence

/-- Compare the numerator to half of the scale using exact integer arithmetic. -/
def AboveHalf (mark scale : Nat) : Prop := scale < 2 * mark

/-- The measured count may err on either side by at most the stated radius. -/
def WithinError (truth reading radius : Nat) : Prop :=
  truth ≤ reading + radius ∧ reading ≤ truth + radius

/-- The error is strictly smaller than the distance between a third and a half. -/
def SafeRadius (scale radius : Nat) : Prop := 6 * radius < scale

end GRWTSK.QuantumComputation.ThresholdEvidence
