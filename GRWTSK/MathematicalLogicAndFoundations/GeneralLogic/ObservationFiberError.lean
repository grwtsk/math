/-
Copyright (c) 2026 grwtsk contributors. MIT.
Local attribution: grwtsk contributors.
-/
import GRWTSK.MathematicalLogicAndFoundations.GeneralLogic.FactorizationFiberCompleteness
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Quantitative error forced by an observation fiber

The conversation's term "interstitium" was an interpretive image, not an
additional mathematical type. This module formalizes the precise observation
claim: two identical observations with separated real targets force an error of
at least half the separation in any estimator using those observations.

The exact recovery equivalence is reused from `FactorizationFiberCompleteness`,
including its restriction to the observed range. No computability, continuity,
uniform arithmetic cancellation, or transcendence follows from that equivalence.

Primary proof: the real triangle inequality. Source/provenance and validation
scope are in `ObservationFiberError.md`.
-/

set_option autoImplicit false

namespace GRWTSK.MathematicalLogicAndFoundations.GeneralLogic.ObservationFiberError

open GRWTSK.FoundationsLogicAndTypeTheory.MathematicalLogic.InformationLoss

universe u v

variable {X : Type u} {Y : Type v}

/-- A pointwise bound on the variation of a real target inside each observed
fiber. It is a property of the actual target and the actual observation. -/
def FiberBound (observe : X → Y) (target : X → ℝ) (δ : ℝ) : Prop :=
  ∀ x y, observe x = observe y → |target x - target y| ≤ δ

/-- A proposed estimator has this uniform pointwise accuracy on the source.
The definition does not assert the existence or computability of an estimator. -/
def UniformError (observe : X → Y) (target : X → ℝ)
    (estimate : Y → ℝ) (ε : ℝ) : Prop :=
  ∀ x, |estimate (observe x) - target x| ≤ ε

/-- Equal observations force the same estimate, so target separation is at
most the sum of the two errors. Source: the real triangle inequality, applied
to the conversation's question about recovery from incomplete observations. -/
theorem separation_le_error_sum (observe : X → Y) (target : X → ℝ)
    (estimate : Y → ℝ) (x y : X) (hsame : observe x = observe y) :
    |target x - target y| ≤
      |estimate (observe x) - target x| + |estimate (observe y) - target y| := by
  calc
    |target x - target y| ≤
        |target x - estimate (observe x)| + |estimate (observe x) - target y| :=
      abs_sub_le (target x) (estimate (observe x)) (target y)
    _ = |estimate (observe x) - target x| + |estimate (observe y) - target y| := by
      rw [abs_sub_comm (target x) (estimate (observe x)), hsame]

/-- Any estimator incurs at least half the separation at one of an
indistinguishable pair. Source: a derived quantitative recovery bound;
proof uses the triangle inequality and both defining inequalities for `max`. -/
theorem half_separation_le_max_error (observe : X → Y) (target : X → ℝ)
    (estimate : Y → ℝ) (x y : X) (hsame : observe x = observe y) :
    |target x - target y| / 2 ≤
      max |estimate (observe x) - target x| |estimate (observe y) - target y| := by
  have h := separation_le_error_sum observe target estimate x y hsame
  have hx := le_max_left |estimate (observe x) - target x|
    |estimate (observe y) - target y|
  have hy := le_max_right |estimate (observe x) - target x|
    |estimate (observe y) - target y|
  linarith

/-- Uniform estimator error bounds the target variation on every fiber.
Source: add the two pointwise errors; no existence claim is substituted. -/
theorem fiberBound_of_uniformError (observe : X → Y) (target : X → ℝ)
    (estimate : Y → ℝ) (ε : ℝ)
    (herror : UniformError observe target estimate ε) :
    FiberBound observe target (2 * ε) := by
  intro x y hsame
  have h := separation_le_error_sum observe target estimate x y hsame
  have hx := herror x
  have hy := herror y
  linarith

/-- A separated collision rules out the stated accuracy for every estimator
using only the observation. Source: contrapositive of the preceding bound. -/
theorem no_uniform_error_of_gap (observe : X → Y) (target : X → ℝ)
    (x y : X) (ε : ℝ) (hsame : observe x = observe y)
    (hgap : 2 * ε < |target x - target y|) :
    ¬ ∃ estimate : Y → ℝ, UniformError observe target estimate ε := by
  rintro ⟨estimate, herror⟩
  exact (not_lt_of_ge
    (fiberBound_of_uniformError observe target estimate ε herror x y hsame)) hgap

/-- Zero fiber variation is exactly recoverability on the observed range.
Source: the existing exact factorization theorem, plus `|a-b|=0 iff a=b`.
This gives existence of a mathematical decoder, not an efficient algorithm. -/
theorem fiberBound_zero_iff_recovery (observe : X → Y) (target : X → ℝ) :
    FiberBound observe target 0 ↔
      FactorsThrough (observedProfile observe) target := by
  rw [factorsThrough_observedProfile_iff]
  constructor
  · intro h x y hsame
    have hz : |target x - target y| = 0 :=
      le_antisymm (h x y hsame) (abs_nonneg _)
    exact sub_eq_zero.mp (abs_eq_zero.mp hz)
  · intro h x y hsame
    rw [h x y hsame]
    simp

/-- A constant observation of the targets 0 and 2 cannot achieve error below
1. Source: an exact finite witness for the factor one-half in the main bound. -/
theorem constant_observation_error_at_least_one (a : ℝ) :
    1 ≤ max |a - 0| |a - 2| := by
  have h := half_separation_le_max_error
    (fun _ : Bool => ()) (fun b : Bool => if b then (2 : ℝ) else 0)
    (fun _ : Unit => a) false true rfl
  norm_num at h ⊢
  exact h

end GRWTSK.MathematicalLogicAndFoundations.GeneralLogic.ObservationFiberError
