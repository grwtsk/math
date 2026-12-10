/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.UniformDecisionClasses

/-! The deterministic decision problem left by total bounded-error quantum families. -/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.UniformDecisionClasses

/-- For this length-uniform family, every input is on one side of the error gap. -/
def TotalGap (F : Nat → Program) : Prop :=
  ∀ x : MachineIntervalContract.Bits,
    (2 / 3 : ℝ) ≤ acceptance (F x.length) x ∨ acceptance (F x.length) x ≤ (1 / 3 : ℝ)

/-- Majority threshold for the true probability. No procedure for computing
the real number is passed to a finite machine. -/
def ThresholdLanguage (F : Nat → Program) : Language := fun x =>
  (1 / 2 : ℝ) < acceptance (F x.length) x

theorem threshold_in_BQP (F : Nat → Program) (uniform : Uniform F) (gap : TotalGap F) :
    ThresholdLanguage F ∈ BQP := by
  refine ⟨F, uniform, ?_⟩
  intro x
  change ((1 / 2 : ℝ) < _ → _) ∧ (¬ (1 / 2 : ℝ) < _ → _)
  rcases gap x with high | low <;> constructor <;> intro h <;> linarith

/-- The hard containment holds exactly when every gapped uniform family has
a deterministic polynomial-time decider for the middle threshold. -/
theorem inclusion_iff_threshold_deciders :
    BQP ⊆ P ↔ ∀ F : Nat → Program, Uniform F → TotalGap F → ThresholdLanguage F ∈ P := by
  constructor
  · intro inclusion F uniform gap
    exact inclusion (threshold_in_BQP F uniform gap)
  · intro simulation L membership
    obtain ⟨F, uniform, separates⟩ := membership
    have gap : TotalGap F := by
      intro x
      by_cases hx : L x
      · exact Or.inl ((separates x).1 hx)
      · exact Or.inr ((separates x).2 hx)
    have identifies : L = ThresholdLanguage F := by
      funext x
      apply propext
      change L x ↔ (1 / 2 : ℝ) < acceptance (F x.length) x
      constructor
      · intro hx
        have := (separates x).1 hx
        linarith
      · intro above
        by_contra hx
        have := (separates x).2 hx
        linarith
    rw [identifies]
    exact simulation F uniform gap

end GRWTSK.QuantumComputation.UniformDecisionClasses
