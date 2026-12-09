/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Analysis.Calculus.IteratedDeriv.Lemmas
import Mathlib.Tactic.Linarith

/-!
# Complete jets, the zero-dimensional seed, and smooth reconstruction

The mathematical consumer is Sections 3.1 and 3.5 of the report
*Radial differentiation across dimensions* (7 December 2026).
The actual smooth function `expNegInvGlue` has every derivative zero at zero,
yet is strictly positive arbitrarily nearby. Thus knowing a complete jet at
one point does not reconstruct an arbitrary smooth field. The last theorem
separately treats every positive-order derivative on a zero-dimensional
(subsingleton) source space.
-/

noncomputable section

namespace GRWTSK.RealFunctions.RadialFlatJets

open Polynomial
open scoped ContDiff

/-- Explicit polynomial recurrence for all derivatives of the flat profile. -/
def flatJetPolynomial : ℕ → Polynomial ℝ
  | 0 => 1
  | n + 1 => X ^ 2 * (flatJetPolynomial n - (flatJetPolynomial n).derivative)

theorem flatProfile_contDiff {n : ℕ∞} : ContDiff ℝ n expNegInvGlue :=
  expNegInvGlue.contDiff

/-- This recurrence describes actual iterated derivatives, not formal symbols. -/
theorem iteratedDeriv_flatProfile (n : ℕ) :
    iteratedDeriv n expNegInvGlue =
      fun x => (flatJetPolynomial n).eval x⁻¹ * expNegInvGlue x := by
  induction n with
  | zero => simp [flatJetPolynomial]
  | succ n ih =>
    rw [iteratedDeriv_succ, ih]
    funext x
    exact (expNegInvGlue.hasDerivAt_polynomial_eval_inv_mul (flatJetPolynomial n) x).deriv

theorem iteratedDeriv_flatProfile_zero (n : ℕ) :
    iteratedDeriv n expNegInvGlue 0 = 0 := by
  rw [iteratedDeriv_flatProfile]
  simp

/-- Every multilinear component of the complete one-dimensional Fréchet jet
vanishes, including order zero. -/
theorem iteratedFDeriv_flatProfile_zero (n : ℕ) :
    iteratedFDeriv ℝ n expNegInvGlue 0 = 0 := by
  apply ContinuousMultilinearMap.ext
  intro v
  simp [iteratedFDeriv_apply_eq_iteratedDeriv_mul_prod, iteratedDeriv_flatProfile_zero]

theorem flatProfile_pos {x : ℝ} (hx : 0 < x) : 0 < expNegInvGlue x :=
  expNegInvGlue.pos_of_pos hx

theorem flatProfile_nonzero_arbitrarily_near {ε : ℝ} (hε : 0 < ε) :
    ∃ x : ℝ, 0 < x ∧ x < ε ∧ expNegInvGlue x ≠ 0 := by
  refine ⟨ε / 2, by linarith, by linarith, ?_⟩
  exact ne_of_gt (flatProfile_pos (by linarith))

theorem flatProfile_not_analyticAt_zero : ¬ AnalyticAt ℝ expNegInvGlue 0 :=
  expNegInvGlue.not_analyticAt_zero

/-- A concrete pair of smooth functions with equal complete jets at the origin
and different values arbitrarily close to the origin. -/
theorem complete_jets_do_not_reconstruct_smooth_functions :
    (∀ n : ℕ, iteratedDeriv n expNegInvGlue 0 =
      iteratedDeriv n (fun _ : ℝ => (0 : ℝ)) 0) ∧
    (∀ ε : ℝ, 0 < ε → ∃ x : ℝ, 0 < x ∧ x < ε ∧
      expNegInvGlue x ≠ (fun _ : ℝ => (0 : ℝ)) x) := by
  constructor
  · intro n
    simp [iteratedDeriv_flatProfile_zero]
  · intro ε hε
    exact flatProfile_nonzero_arbitrarily_near hε

/-- Every observable on the intrinsic zero-dimensional seed is constant and
has every smoothness order, including analytic regularity. -/
theorem contDiff_subsingleton_source
    {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Subsingleton E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] (f : E → F) (n : WithTop ℕ∞) :
    ContDiff ℝ n f := by
  have heq : f = fun _ : E => f 0 := by
    funext x
    exact congrArg f (Subsingleton.elim x 0)
  rw [heq]
  exact contDiff_const

/-- At the intrinsic zero-dimensional seed every positive-order multilinear
derivative is the zero map, since every direction is zero. -/
theorem iteratedFDeriv_subsingleton_source
    {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Subsingleton E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] (f : E → F) (x : E) (n : ℕ) :
    iteratedFDeriv ℝ (n + 1) f x = 0 := by
  ext v
  exact (iteratedFDeriv ℝ (n + 1) f x).map_coord_zero
    (i := (0 : Fin (n + 1))) (Subsingleton.elim _ _)

end GRWTSK.RealFunctions.RadialFlatJets
