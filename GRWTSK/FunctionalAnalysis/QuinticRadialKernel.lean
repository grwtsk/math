/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Tactic

/-!
# The exact centered quintic radial kernel

This is the actual normalized fourth difference of the truncated quintic.
The support and sharp approximation estimates are algebraic, so no fifth
derivative at a moving divisor threshold is assumed. All mesh parameters
remain explicit, and the sharp constant is attained at the center.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.Analysis.QuinticRadialKernel

def positiveFifth (x : ℝ) : ℝ := (max x 0) ^ 5

def unitResponse (x : ℝ) : ℝ :=
  (positiveFifth (x - 2) - 4 * positiveFifth (x - 1) +
    6 * positiveFifth x - 4 * positiveFifth (x + 1) +
    positiveFifth (x + 2)) / 120

def response (h x : ℝ) : ℝ :=
  (positiveFifth (x - 2 * h) - 4 * positiveFifth (x - h) +
    6 * positiveFifth x - 4 * positiveFifth (x + h) +
    positiveFifth (x + 2 * h)) / (120 * h ^ 4)

theorem positiveFifth_neg (x : ℝ) :
    positiveFifth (-x) = positiveFifth x - x ^ 5 := by
  by_cases hx : 0 ≤ x
  · simp [positiveFifth, max_eq_left hx, max_eq_right (neg_nonpos.mpr hx)]
  · have hx' : x ≤ 0 := le_of_not_ge hx
    rw [positiveFifth, positiveFifth, max_eq_right hx',
      max_eq_left (neg_nonneg.mpr hx')]
    ring

theorem max_mul_nonneg (h x : ℝ) (hh : 0 ≤ h) :
    max (h * x) 0 = h * max x 0 := by
  by_cases hx : 0 ≤ x
  · rw [max_eq_left hx, max_eq_left (mul_nonneg hh hx)]
  · have hx' : x ≤ 0 := le_of_not_ge hx
    rw [max_eq_right hx', max_eq_right (mul_nonpos_of_nonneg_of_nonpos hh hx')]
    ring

theorem positiveFifth_mul (h x : ℝ) (hh : 0 ≤ h) :
    positiveFifth (h * x) = h ^ 5 * positiveFifth x := by
  simp only [positiveFifth, max_mul_nonneg h x hh, mul_pow]

theorem unitResponse_reflection (x : ℝ) :
    unitResponse x - unitResponse (-x) = x := by
  unfold unitResponse
  rw [show -x - 2 = -(x + 2) by ring,
    show -x - 1 = -(x + 1) by ring,
    show -x + 1 = -(x - 1) by ring,
    show -x + 2 = -(x - 2) by ring]
  simp only [positiveFifth_neg]
  ring

theorem unitResponse_zero (x : ℝ) (hx : x ≤ -2) :
    unitResponse x = 0 := by
  have h0 : x ≤ 0 := by linarith
  have h1 : x - 2 ≤ 0 := by linarith
  have h2 : x - 1 ≤ 0 := by linarith
  have h3 : x + 1 ≤ 0 := by linarith
  have h4 : x + 2 ≤ 0 := by linarith
  simp [unitResponse, positiveFifth, max_eq_right h0, max_eq_right h1,
    max_eq_right h2, max_eq_right h3, max_eq_right h4]

theorem unitResponse_eq_self (x : ℝ) (hx : 2 ≤ x) :
    unitResponse x = x := by
  have hz := unitResponse_zero (-x) (by linarith)
  have hr := unitResponse_reflection x
  linarith

theorem unitResponse_center : unitResponse 0 = 7 / 30 := by
  norm_num [unitResponse, positiveFifth]

theorem unitError_first_interval (x : ℝ) (hx : 0 ≤ x) (hx1 : x ≤ 1) :
    unitResponse x - x =
      (3 * x ^ 5 - 10 * x ^ 4 + 40 * x ^ 2 - 60 * x + 28) / 120 := by
  have h1 : x - 2 ≤ 0 := by linarith
  have h2 : x - 1 ≤ 0 := by linarith
  have h3 : 0 ≤ x + 1 := by linarith
  have h4 : 0 ≤ x + 2 := by linarith
  simp only [unitResponse, positiveFifth, max_eq_right h1, max_eq_right h2,
    max_eq_left hx, max_eq_left h3, max_eq_left h4]
  ring

theorem unitError_second_interval (x : ℝ) (hx : 1 ≤ x) (hx2 : x ≤ 2) :
    unitResponse x - x = (2 - x) ^ 5 / 120 := by
  have h0 : 0 ≤ x := by linarith
  have h1 : x - 2 ≤ 0 := by linarith
  have h2 : 0 ≤ x - 1 := by linarith
  have h3 : 0 ≤ x + 1 := by linarith
  have h4 : 0 ≤ x + 2 := by linarith
  simp only [unitResponse, positiveFifth, max_eq_right h1, max_eq_left h2,
    max_eq_left h0, max_eq_left h3, max_eq_left h4]
  ring

/-- Positive Bernstein coefficients certify the lower error bound. -/
theorem error_polynomial_bernstein (x : ℝ) :
    3 * x ^ 5 - 10 * x ^ 4 + 40 * x ^ 2 - 60 * x + 28 =
      28 * (1 - x) ^ 5 + 80 * x * (1 - x) ^ 4 +
      80 * x ^ 2 * (1 - x) ^ 3 + 40 * x ^ 3 * (1 - x) ^ 2 +
      10 * x ^ 4 * (1 - x) + x ^ 5 := by ring

/-- Positive Bernstein coefficients certify the sharp upper error bound. -/
theorem gap_polynomial_bernstein (x : ℝ) :
    28 - (3 * x ^ 5 - 10 * x ^ 4 + 40 * x ^ 2 - 60 * x + 28) =
      60 * x * (1 - x) ^ 4 + 200 * x ^ 2 * (1 - x) ^ 3 +
      240 * x ^ 3 * (1 - x) ^ 2 + 130 * x ^ 4 * (1 - x) +
      27 * x ^ 5 := by ring

theorem unitError_nonneg_bound (x : ℝ) (hx : 0 ≤ x) :
    0 ≤ unitResponse x - x ∧ unitResponse x - x ≤ 7 / 30 := by
  by_cases hx1 : x ≤ 1
  · rw [unitError_first_interval x hx hx1]
    have hb : 0 ≤ 1 - x := by linarith
    have hlo : 0 ≤ 3 * x ^ 5 - 10 * x ^ 4 + 40 * x ^ 2 - 60 * x + 28 := by
      rw [error_polynomial_bernstein]
      positivity
    have hhi : 0 ≤ 28 - (3 * x ^ 5 - 10 * x ^ 4 + 40 * x ^ 2 - 60 * x + 28) := by
      rw [gap_polynomial_bernstein]
      positivity
    constructor <;> linarith
  · by_cases hx2 : x ≤ 2
    · rw [unitError_second_interval x (le_of_not_ge hx1) hx2]
      have ht0 : 0 ≤ 2 - x := by linarith
      have ht1 : 2 - x ≤ 1 := by linarith
      have hp : (2 - x) ^ 5 ≤ (1 : ℝ) ^ 5 := pow_le_pow_left₀ ht0 ht1 5
      constructor
      · positivity
      · norm_num at hp
        linarith
    · rw [unitResponse_eq_self x (le_of_not_ge hx2)]
      norm_num

theorem unitError_even (x : ℝ) :
    unitResponse (-x) - max (-x) 0 = unitResponse x - max x 0 := by
  have hr := unitResponse_reflection x
  by_cases hx : 0 ≤ x
  · rw [max_eq_left hx, max_eq_right (neg_nonpos.mpr hx)]
    linarith
  · have hx' : x ≤ 0 := le_of_not_ge hx
    rw [max_eq_right hx', max_eq_left (neg_nonneg.mpr hx')]
    linarith

theorem unitError_bound (x : ℝ) :
    0 ≤ unitResponse x - max x 0 ∧ unitResponse x - max x 0 ≤ 7 / 30 := by
  by_cases hx : 0 ≤ x
  · rw [max_eq_left hx]
    exact unitError_nonneg_bound x hx
  · have hn : 0 ≤ -x := by linarith
    rw [← unitError_even x, max_eq_left hn]
    exact unitError_nonneg_bound (-x) hn

theorem response_scaled (h x : ℝ) (hh : 0 < h) :
    response h (h * x) = h * unitResponse x := by
  unfold response unitResponse
  rw [show h * x - 2 * h = h * (x - 2) by ring,
    show h * x - h = h * (x - 1) by ring,
    show h * x + h = h * (x + 1) by ring,
    show h * x + 2 * h = h * (x + 2) by ring]
  simp only [positiveFifth_mul h _ hh.le]
  field_simp

theorem response_eq_scaled (h x : ℝ) (hh : 0 < h) :
    response h x = h * unitResponse (x / h) := by
  have he : h * (x / h) = x := by field_simp
  simpa only [he] using response_scaled h (x / h) hh

theorem response_zero (h x : ℝ) (hh : 0 < h) (hx : x ≤ -2 * h) :
    response h x = 0 := by
  rw [response_eq_scaled h x hh,
    unitResponse_zero (x / h) ((div_le_iff₀ hh).mpr hx), mul_zero]

theorem response_eq_self (h x : ℝ) (hh : 0 < h) (hx : 2 * h ≤ x) :
    response h x = x := by
  rw [response_eq_scaled h x hh,
    unitResponse_eq_self (x / h) ((le_div_iff₀ hh).mpr hx)]
  field_simp

theorem response_error_bound (h x : ℝ) (hh : 0 < h) :
    0 ≤ response h x - max x 0 ∧ response h x - max x 0 ≤ 7 * h / 30 := by
  have he : h * (x / h) = x := by field_simp
  have hm : max x 0 = h * max (x / h) 0 := by
    simpa only [he] using max_mul_nonneg h (x / h) hh.le
  rw [response_eq_scaled h x hh, hm, ← mul_sub]
  have hu := unitError_bound (x / h)
  constructor
  · exact mul_nonneg hh.le hu.1
  · have hp := mul_le_mul_of_nonneg_left hu.2 hh.le
    linarith

theorem response_nonneg (h x : ℝ) (hh : 0 < h) : 0 ≤ response h x := by
  have he := (response_error_bound h x hh).1
  have hm : 0 ≤ max x 0 := le_max_right _ _
  linarith

theorem response_center (h : ℝ) (hh : 0 < h) : response h 0 = 7 * h / 30 := by
  rw [response_eq_scaled h 0 hh, zero_div, unitResponse_center]
  ring

theorem response_error_outside (h x : ℝ) (hh : 0 < h)
    (hx : x ≤ -2 * h ∨ 2 * h ≤ x) :
    response h x - max x 0 = 0 := by
  rcases hx with hx | hx
  · rw [response_zero h x hh hx, max_eq_right (by linarith : x ≤ 0)]
    ring
  · rw [response_eq_self h x hh hx, max_eq_left (by linarith : 0 ≤ x)]
    ring

section FiniteSignedWeights

open scoped BigOperators
variable {ι : Type*}

/-- Only the actual transition band contributes to the error. -/
theorem sum_error_eq_band (s : Finset ι) (a x : ι → ℝ) (h : ℝ) (hh : 0 < h) :
    (∑ i ∈ s, a i * (response h (x i) - max (x i) 0)) =
      ∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h),
        a i * (response h (x i) - max (x i) 0) := by
  classical
  symm
  apply Finset.sum_subset (Finset.filter_subset _ _) 
  intro i hi hnot
  have hn : ¬ (-2 * h < x i ∧ x i < 2 * h) := by
    simpa only [Finset.mem_filter, hi, true_and] using hnot
  have hout : x i ≤ -2 * h ∨ 2 * h ≤ x i := by
    by_cases hleft : x i ≤ -2 * h
    · exact Or.inl hleft
    · exact Or.inr (le_of_not_gt (fun hright => hn ⟨lt_of_not_ge hleft, hright⟩))
  rw [response_error_outside h (x i) hh hout, mul_zero]

/-- Arbitrary real signs and arbitrary finite masks are retained. The gain
here is solely the quantified local kernel error, not sign cancellation. -/
theorem abs_sum_error_le_band (s : Finset ι) (a x : ι → ℝ)
    (h : ℝ) (hh : 0 < h) :
    |∑ i ∈ s, a i * (response h (x i) - max (x i) 0)| ≤
      (7 * h / 30) *
        ∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h), |a i| := by
  rw [sum_error_eq_band s a x h hh]
  calc
    |∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h),
        a i * (response h (x i) - max (x i) 0)| ≤
        ∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h),
          |a i * (response h (x i) - max (x i) 0)| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h),
        |a i| * (7 * h / 30) := by
      apply Finset.sum_le_sum
      intro i hi
      rw [abs_mul, abs_of_nonneg (response_error_bound h (x i) hh).1]
      exact mul_le_mul_of_nonneg_left (response_error_bound h (x i) hh).2
        (abs_nonneg _)
    _ = (7 * h / 30) *
        ∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h), |a i| := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i hi
      ring

theorem weighted_response_approximation (s : Finset ι) (a x : ι → ℝ)
    (h : ℝ) (hh : 0 < h) :
    |(∑ i ∈ s, a i * response h (x i)) - (∑ i ∈ s, a i * max (x i) 0)| ≤
      (7 * h / 30) *
        ∑ i ∈ s.filter (fun i => -2 * h < x i ∧ x i < 2 * h), |a i| := by
  simp_rw [← Finset.sum_sub_distrib, ← mul_sub]
  exact abs_sum_error_le_band s a x h hh

end FiniteSignedWeights

end GRWTSK.Analysis.QuinticRadialKernel
