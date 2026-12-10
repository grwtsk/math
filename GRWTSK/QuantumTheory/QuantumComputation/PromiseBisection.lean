/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.ScalarInterval

/-! # Three adaptive threshold queries for a bounded probability

At a rational threshold `t`, either answer is admissible within distance `1/16`
of the unknown probability. Each answer retains the corresponding half of the
interval together with a margin of `1/16`. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.PromiseBisection

open ScalarInterval

/-- The decision procedure is constrained only on thresholds in the unit interval. -/
def ThresholdAnswers (D : ℚ → Bool) (p : ℝ) : Prop :=
  ∀ t : ℚ, 0 ≤ t → t ≤ 1 →
    (D t = true → (t : ℝ) - 1 / 16 ≤ p) ∧ (D t = false → p ≤ (t : ℝ) + 1 / 16)

def midpoint (I : RationalInterval) : ℚ := (I.lower + I.upper) / 2

def refine (D : ℚ → Bool) (I : RationalInterval) : RationalInterval :=
  let t := midpoint I
  if D t then ⟨t - 1 / 16, I.upper⟩ else ⟨I.lower, t + 1 / 16⟩

/-- Each refinement calls `D` once, at the midpoint of the current interval. -/
def estimateThree (D : ℚ → Bool) : ℚ :=
  midpoint (refine D (refine D (refine D ⟨0, 1⟩)))

private structure Bounds (I : RationalInterval) (p : ℝ) (w : ℚ) : Prop where
  lower : 0 ≤ I.lower
  upper : I.upper ≤ 1
  contains : Contains I p
  width : I.upper - I.lower = w

private theorem refine_bounds {D : ℚ → Bool} {p : ℝ} (hD : ThresholdAnswers D p)
    {I : RationalInterval} {w : ℚ} (h : Bounds I p w) (hw : 1 / 8 ≤ w) :
    Bounds (refine D I) p (w / 2 + 1 / 16) := by
  obtain ⟨hl, hu, ⟨hpl, hpu⟩, hwidth⟩ := h
  have left : I.lower ≤ midpoint I - 1 / 16 := by unfold midpoint; linarith
  have right : midpoint I + 1 / 16 ≤ I.upper := by unfold midpoint; linarith
  obtain ⟨hyes, hno⟩ := hD (midpoint I) (by linarith) (by linarith)
  cases hanswer : D (midpoint I) with
  | false =>
    simp only [refine, hanswer, Bool.false_eq_true, ↓reduceIte]
    refine ⟨hl, right.trans hu, ⟨hpl, ?_⟩, ?_⟩
    · simpa using hno hanswer
    · dsimp [midpoint]; linarith
  | true =>
    simp only [refine, hanswer, ↓reduceIte]
    refine ⟨hl.trans left, hu, ⟨?_, hpu⟩, ?_⟩
    · simpa using hyes hanswer
    · dsimp [midpoint]; linarith

private theorem Bounds.midpoint_error {I : RationalInterval} {p : ℝ} {w : ℚ}
    (h : Bounds I p w) : |(midpoint I : ℝ) - p| ≤ (w : ℝ) / 2 := by
  obtain ⟨hl, hu⟩ := h.contains
  have hwidth := congrArg (fun r : ℚ => (r : ℝ)) h.width
  push_cast at hwidth
  unfold midpoint
  push_cast
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- The three successive widths are `9/16`, `11/32`, and `15/64`. The final
midpoint is within half the last width, including for arbitrary off-promise answers. -/
theorem estimateThree_error {D : ℚ → Bool} {p : ℝ} (hD : ThresholdAnswers D p)
    (hp₀ : 0 ≤ p) (hp₁ : p ≤ 1) : |(estimateThree D : ℝ) - p| ≤ 15 / 128 := by
  have h₀ : Bounds ⟨0, 1⟩ p 1 := ⟨le_rfl, le_rfl, by simpa [Contains] using And.intro hp₀ hp₁, by norm_num⟩
  have h₁ := refine_bounds hD h₀ (by norm_num)
  have h₂ := refine_bounds hD h₁ (by norm_num)
  have h₃ := refine_bounds hD h₂ (by norm_num)
  have h := h₃.midpoint_error
  norm_num at h
  exact h

end GRWTSK.QuantumComputation.PromiseBisection
