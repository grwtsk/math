/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Rational thresholds for a real quadratic surd

An exact Clifford+T probability algorithm can represent a real value as
`(a + b √2) / k` with integer coefficients and a positive denominator.
Comparing with a rational threshold first clears the two positive denominators.
When the resulting coefficients have opposite signs, move the negative term to
the other side and square the two nonnegative magnitudes. The same-sign cases
only need a sign test. Squaring without checking signs would misclassify
`−2 + √2` as nonnegative from the magnitude of its constant term.

This is the sign split also used in Mathlib's `Zsqrtd.Nonnegg`. Here the
conclusion compares real probabilities directly, including equality at the
threshold. The lemma assumes the given coefficients represent the desired
probability. It makes no assertion about generating them or their resource cost.
-/

namespace GRWTSK.RealFunctions.QuadraticSurdThreshold

/-- Decide whether the constant and radical terms sum to a nonnegative real. -/
def nonnegative (a b : ℤ) : Bool :=
  if 0 ≤ b then decide (0 ≤ a ∨ a ^ 2 ≤ 2 * b ^ 2)
  else decide (0 ≤ a ∧ 2 * b ^ 2 ≤ a ^ 2)

private theorem real_sign (a b : ℝ) :
    (if 0 ≤ b then 0 ≤ a ∨ a ^ 2 ≤ 2 * b ^ 2
     else 0 ≤ a ∧ 2 * b ^ 2 ≤ a ^ 2) ↔ 0 ≤ a + b * Real.sqrt 2 := by
  have hs : (b * Real.sqrt 2) ^ 2 = 2 * b ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    ring
  by_cases hb : 0 ≤ b
  · rw [ite_eq_left hb]
    have ht := mul_nonneg hb (Real.sqrt_nonneg 2)
    by_cases ha : 0 ≤ a
    · simp [ha, add_nonneg ha ht]
    · have hn : 0 ≤ -a := by linarith
      have h := sq_le_sq₀ hn ht
      rw [neg_sq, hs] at h
      rw [or_iff_right ha, h]
      constructor <;> intro h <;> linarith
  · rw [ite_eq_right hb]
    have ht : b * Real.sqrt 2 ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (le_of_not_ge hb) (Real.sqrt_nonneg 2)
    by_cases ha : 0 ≤ a
    · have h := sq_le_sq₀ (neg_nonneg.mpr ht) ha
      rw [neg_sq, hs] at h
      rw [and_iff_right ha, h]
      constructor <;> intro h <;> linarith
    · simp only [ha, false_and, false_iff]
      linarith

theorem nonnegative_iff (a b : ℤ) :
    nonnegative a b = true ↔ 0 ≤ (a : ℝ) + (b : ℝ) * Real.sqrt 2 := by
  rw [← real_sign]
  unfold nonnegative
  by_cases hb : 0 ≤ b
  · have hr : (0 : ℝ) ≤ b := by exact_mod_cast hb
    simp only [ite_eq_left hb, ite_eq_left hr, decide_eq_true_eq]
    norm_cast
  · have hr : ¬ (0 : ℝ) ≤ b := by exact_mod_cast hb
    simp only [ite_eq_right hb, ite_eq_right hr, decide_eq_true_eq]
    norm_cast

/-- An arbitrary positive-denominator rational threshold, tested using integers alone. -/
theorem threshold_iff (a b k n d : ℤ) (hk : 0 < k) (hd : 0 < d) :
    (n : ℝ) / d ≤ ((a : ℝ) + (b : ℝ) * Real.sqrt 2) / k ↔
      nonnegative (d * a - n * k) (d * b) = true := by
  rw [nonnegative_iff, div_le_div_iff₀ (by exact_mod_cast hd) (by exact_mod_cast hk)]
  push_cast
  constructor <;> intro h <;> linarith only [h]

end GRWTSK.RealFunctions.QuadraticSurdThreshold
