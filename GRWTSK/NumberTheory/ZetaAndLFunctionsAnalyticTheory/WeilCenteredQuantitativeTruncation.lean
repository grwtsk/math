/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTransferRemainder
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Sinc
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

/-! # Box smoothing for quantitative approximation of the signed Weil lower edge

Use the native transfer rates. Smoothing with a probability box of radius r
costs r in support. The pointwise estimate below is uniform even when the
derivative norm of the original test is unbounded. See the source-adjacent
argument for the physical window, matrix parameters and arithmetic consumer.
-/
noncomputable section
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.QuantitativeTruncation
open WeilQuadraticForm.TransferRemainder Finset

/-- Fourier multiplier of one complete positive shift-energy slice. -/
def symbol (j : ℕ) (t : ℝ) := 2*t^2 / (rate j * ((rate j)^2+t^2))

private theorem rate_positive (j : ℕ) : 0 < rate j := by unfold rate; positivity
private theorem symbol_nonneg (j : ℕ) (t : ℝ) : 0 ≤ symbol j t := by
  unfold symbol
  have := rate_positive j
  positivity

/-- The error is quadratic in frequency with a coefficient at most 1/M². -/
theorem tail_le {M : ℕ} (hM : 1 ≤ M) (t : ℝ) :
    (∑' j, symbol j t) - ∑ j ∈ range M, symbol j t ≤ t^2/(M : ℝ)^2 := by
  have h := ordered_remainder 0 (fun j => symbol j t) (sq_nonneg t)
    (fun j => symbol_nonneg j t) (fun j => ?_) M
  · simp only [zero_add] at h
    have hm : 1 ≤ (M : ℝ) := by exact_mod_cast hM
    have he : epsilon M ≤ 1/(M : ℝ)^2 := by
      unfold epsilon
      rw [div_le_div_iff₀ (by positivity) (by positivity)]
      nlinarith [mul_nonneg (sq_nonneg (M : ℝ)) (show (0 : ℝ) ≤ M by positivity)]
    simpa only [div_eq_inv_mul, mul_one] using h.2.trans (mul_le_mul_of_nonneg_right he (sq_nonneg t))
  · have ha := rate_positive j
    unfold symbol
    rw [div_mul_eq_mul_div, div_le_div_iff₀ (by positivity) (by positivity)]
    nlinarith [mul_nonneg (le_of_lt ha) (sq_nonneg (t^2))]

/-- At frequencies beyond the first L rates these filters already give a
frequency-independent lower bound, also valid after adding further filters. -/
theorem head_high {L M : ℕ} (hLM : L ≤ M) {t : ℝ} (ht : 2*(L : ℝ) ≤ |t|) :
    (∑ j ∈ range L, 1/rate j) ≤ ∑ j ∈ range M, symbol j t := by
  apply le_trans _ (sum_le_sum_of_subset_of_nonneg (range_mono hLM)
    (fun j _ _ => symbol_nonneg j t))
  apply sum_le_sum
  intro j hj
  have hlt : (j : ℝ) + 1 ≤ L := by exact_mod_cast Nat.succ_le_of_lt (mem_range.mp hj)
  have ha := rate_positive j
  have hle : rate j ≤ |t| := by unfold rate; linarith
  have hs := pow_le_pow_left₀ ha.le hle 2
  rw [sq_abs] at hs
  unfold symbol
  rw [div_le_div_iff₀ ha (by positivity)]
  nlinarith [mul_le_mul_of_nonneg_left hs ha.le]

private theorem box_flat (x : ℝ) : 1 - (Real.sinc x)^2 ≤ x^2/3 := by
  suffices pos : ∀ y : ℝ, 0 ≤ y → 1-(Real.sinc y)^2 ≤ y^2/3 by
    rcases le_or_gt 0 x with hx | hx
    · exact pos x hx
    · simpa only [Real.sinc_neg, neg_sq] using pos (-x) (by linarith)
  intro y hy
  rcases hy.eq_or_lt with h | h
  · simp [← h]
  have hs : 1-y^2/6 ≤ Real.sinc y := by
    rw [Real.sinc_of_ne_zero h.ne', le_div_iff₀ h]
    linarith [Real.sin_ge_sub_cube hy]
  nlinarith [sq_nonneg (Real.sinc y-1)]

private theorem box_tail (r t : ℝ) :
    (Real.sinc (r*t))^2 * (r*t)^2 ≤ 1 := by
  by_cases hz : r*t=0
  · simp [hz]
  rw [← mul_pow, Real.sinc_of_ne_zero hz, div_mul_cancel₀ _ hz]
  nlinarith [mul_nonneg (sub_nonneg.mpr (Real.sin_le_one (r*t)))
    (show 0 ≤ 1+Real.sin (r*t) by linarith [Real.neg_one_le_sin (r*t)])]

/-- The finite signed symbol dominates the smoothed full symbol up to an
explicit additive error on all frequencies. The sole bound on the signed
physical multiplier s is the one-sided lower bound -B. -/
theorem signed_box_comparison {L M : ℕ} (hM : 1 ≤ M) (hLM : L ≤ M)
    {B r T s t : ℝ} (hB : 0 ≤ B) (hr : 0 < r) (hT : 2*(L : ℝ) ≤ T)
    (hs : -B ≤ s) (hhead : B ≤ ∑ j ∈ range L, 1/rate j) :
    (Real.sinc (r*t))^2 * (s + ∑' j, symbol j t) ≤
      s + ∑ j ∈ range M, symbol j t + B*(r*T)^2/3 + 1/(r^2*(M : ℝ)^2) := by
  let z := (Real.sinc (r*t))^2
  let b := ∑ j ∈ range M, symbol j t
  have hz : 0 ≤ z := sq_nonneg _
  have hz' : z ≤ 1 := by
    simpa only [sq_abs, one_pow] using pow_le_pow_left₀ (abs_nonneg _) (Real.abs_sinc_le_one (r*t)) 2
  have hb : 0 ≤ b := sum_nonneg (fun j _ => symbol_nonneg j t)
  have hcost : -(B*(r*T)^2/3) ≤ (1-z)*(s+b) := by
    rcases le_or_gt T |t| with h | h
    · have hnon : 0 ≤ s+b := by linarith [hhead.trans (head_high hLM (hT.trans h))]
      exact le_trans (neg_nonpos.mpr (by positivity) : -(B*(r*T)^2/3) ≤ 0) (mul_nonneg (by linarith) hnon)
    · have hsq := pow_le_pow_left₀ (abs_nonneg _) h.le 2
      rw [sq_abs] at hsq
      have hl := box_flat (r*t)
      change 1-z ≤ _ at hl
      have hdiff : 1-z ≤ (r*T)^2/3 := by
        nlinarith [mul_le_mul_of_nonneg_left hsq (sq_nonneg r)]
      nlinarith [mul_nonneg (show 0 ≤ 1-z by linarith) (show 0 ≤ s+b+B by linarith),
        mul_le_mul_of_nonneg_left hdiff hB]
  have hm : 0 < (M : ℝ) := by exact_mod_cast Nat.zero_lt_of_lt hM
  have hsmall : z*(t^2/(M : ℝ)^2) ≤ 1/(r^2*(M : ℝ)^2) := by
    rw [← mul_div_assoc, div_le_div_iff₀ (by positivity) (by positivity)]
    have ht := box_tail r t
    change z*(r*t)^2 ≤ 1 at ht
    nlinarith [mul_le_mul_of_nonneg_right ht (sq_nonneg (M : ℝ))]
  change z*(_+_) ≤ s+b+_+_
  have htail := mul_le_mul_of_nonneg_left (tail_le hM t) hz
  change z*((∑' j, symbol j t)-b) ≤ _ at htail
  linarith [show (1-z)*(s+b) + z*(s+(∑' j, symbol j t)) =
    s+b + z*((∑' j, symbol j t)-b) by ring]

end GRWTSK.NumberTheory.WeilCenteredArithmetic.QuantitativeTruncation
