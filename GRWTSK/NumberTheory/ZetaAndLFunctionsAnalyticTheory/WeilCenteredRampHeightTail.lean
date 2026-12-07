/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic

/-! # Positive ramp mass from a finite-height envelope

A finite verified set of ordinates contributes a constant to the pointwise
envelope for the normalized ramp. The two exponentials account for the
unverified zero tail and the decaying term in the explicit formula.
-/

open MeasureTheory Set

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.RampHeightTail

/-- Exact oriented integral of the three terms in the pointwise envelope. -/
theorem integral_heightEnvelope (a b A B C : ℝ) :
    (∫ t in a..b, A + B * Real.exp (t / 2) + C * Real.exp (-t / 2)) =
      A * (b - a) + 2 * B * (Real.exp (b / 2) - Real.exp (a / 2)) +
        2 * C * (Real.exp (-a / 2) - Real.exp (-b / 2)) := by
  have h₁ : IntervalIntegrable (fun t : ℝ => B * Real.exp (t / 2)) volume a b :=
    (by fun_prop : Continuous _).intervalIntegrable _ _
  have h₂ : IntervalIntegrable (fun t : ℝ => C * Real.exp (-t / 2)) volume a b :=
    (by fun_prop : Continuous _).intervalIntegrable _ _
  have hgrow := intervalIntegral.integral_comp_div (a := a) (b := b) Real.exp
    (show (2 : ℝ) ≠ 0 by norm_num)
  have hdecay := intervalIntegral.integral_comp_div (a := a) (b := b) Real.exp
    (show (-2 : ℝ) ≠ 0 by norm_num)
  simp only [integral_exp, smul_eq_mul, div_neg, ← neg_div] at hgrow hdecay
  rw [intervalIntegral.integral_add (intervalIntegrable_const.add h₁) h₂,
    intervalIntegral.integral_add intervalIntegrable_const h₁, intervalIntegral.integral_const,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, hgrow, hdecay,
    smul_eq_mul]
  ring

/-- An almost-everywhere finite-height bound gives an upper bound on the positive
mass of an integrable ramp throughout the window `[v, 3v/2]`. -/
theorem integral_posPart_le_of_heightEnvelope {R : ℝ → ℝ} {v A B C : ℝ}
    (hv : 0 ≤ v) (hA : 0 ≤ A) (hB : 0 ≤ B) (hC : 0 ≤ C)
    (hR : IntervalIntegrable R volume v (3 * v / 2))
    (h : ∀ᵐ t ∂volume.restrict (Icc v (3 * v / 2)),
      R t ≤ A + B * Real.exp (t / 2) + C * Real.exp (-t / 2)) :
    (∫ t in v..(3 * v / 2), max (R t) 0) ≤
      A * (v / 2) + 2 * B * (Real.exp (3 * v / 4) - Real.exp (v / 2)) +
        2 * C * (Real.exp (-v / 2) - Real.exp (-(3 * v) / 4)) := by
  have hbound : IntervalIntegrable
      (fun t : ℝ => A + B * Real.exp (t / 2) + C * Real.exp (-t / 2)) volume v (3 * v / 2) :=
    (by fun_prop : Continuous _).intervalIntegrable _ _
  have hpos : IntervalIntegrable (fun t => max (R t) 0) volume v (3 * v / 2) :=
    ⟨hR.1.pos_part, hR.2.pos_part⟩
  calc
    _ ≤ ∫ t in v..(3 * v / 2), A + B * Real.exp (t / 2) + C * Real.exp (-t / 2) := by
      apply intervalIntegral.integral_mono_ae_restrict (by linarith) hpos hbound
      filter_upwards [h] with t ht
      exact max_le ht (by positivity)
    _ = _ := by rw [integral_heightEnvelope]; ring_nf

end GRWTSK.NumberTheory.WeilCenteredArithmetic.RampHeightTail
