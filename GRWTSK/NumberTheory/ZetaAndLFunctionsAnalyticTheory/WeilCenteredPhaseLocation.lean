/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

/-! # Errors from locating the critical-line phases
Martone, §11.2. Both integrals use the original test. Source multiplicities
and exhaustion of any purported divisor head must be supplied separately.
-/
noncomputable section
open MeasureTheory Complex
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic

private def phase (t x : ℝ) : ℂ := Complex.exp (I * ((t * x : ℝ) : ℂ))

private theorem transform_line (f : ℝ → ℂ) (t : ℝ) :
    transform f (1/2 + I * (t : ℂ)) = ∫ x, f x * phase t x := by
  unfold transform phase
  congr 1
  funext x
  push_cast
  ring_nf

private theorem phase_difference (s t x : ℝ) :
    ‖phase s x - phase t x‖ ≤ |s-t| * |x| := by
  have he : phase s x = phase t x * phase (s-t) x := by
    unfold phase
    rw [← Complex.exp_add]
    congr 1
    push_cast
    ring
  rw [he, ← mul_sub_one, norm_mul]
  unfold phase
  rw [Complex.norm_exp_I_mul_ofReal, one_mul, ← abs_mul]
  exact Real.norm_exp_I_mul_ofReal_sub_one_le

/-- Moving a centered Fourier evaluation by a known interval radius costs
that radius times the first absolute moment of the original test. -/
theorem transform_location_error {f : ℝ → ℂ} (hf : Continuous f) (hc : HasCompactSupport f)
    (s t : ℝ) : ‖transform f (1/2 + I * (s : ℂ)) - transform f (1/2 + I * (t : ℂ))‖ ≤
    |s-t| * ∫ x : ℝ, |x| * ‖f x‖ := by
  have hi (u : ℝ) : Integrable (fun x => f x * phase u x) :=
    (hf.mul (by unfold phase; fun_prop)).integrable_of_hasCompactSupport hc.mul_right
  have hm : Integrable (fun x : ℝ => |x| * ‖f x‖) :=
    (continuous_abs.mul hf.norm).integrable_of_hasCompactSupport hc.norm.mul_left
  rw [transform_line, transform_line, ← integral_sub (hi s) (hi t), ← integral_const_mul]
  refine (norm_integral_le_integral_norm _).trans (integral_mono ((hi s).sub (hi t)).norm
    (hm.const_mul _) ?_)
  intro x
  change ‖f x * phase s x - f x * phase t x‖ ≤ _
  rw [← mul_sub, norm_mul]
  simpa only [mul_left_comm, mul_comm, mul_assoc] using
    mul_le_mul_of_nonneg_left (phase_difference s t x) (norm_nonneg (f x))

private theorem transform_line_norm_le {f : ℝ → ℂ} (t : ℝ) :
    ‖transform f (1/2 + I * (t : ℂ))‖ ≤ ∫ x, ‖f x‖ := by
  rw [transform_line]
  simpa only [norm_mul, phase, Complex.norm_exp_I_mul_ofReal, mul_one] using
    norm_integral_le_integral_norm (fun x => f x * phase t x)

/-- Location cost for an entire finite head with the stated multiplicities.
It holds for any supplied radii enclosing the true real ordinates. -/
theorem finite_height_location_error {ι : Type*} (S : Finset ι) (m : ι → ℕ)
    (s t δ : ι → ℝ) (hencl : ∀ j ∈ S, |s j - t j| ≤ δ j)
    {f : ℝ → ℂ} (hf : Continuous f) (hc : HasCompactSupport f) :
    |(∑ j ∈ S, (m j : ℝ) * ‖transform f (1/2 + I * (s j : ℂ))‖ ^ 2) -
     (∑ j ∈ S, (m j : ℝ) * ‖transform f (1/2 + I * (t j : ℂ))‖ ^ 2)| ≤
    (∑ j ∈ S, (m j : ℝ) * δ j) * (2 * (∫ x, ‖f x‖) * ∫ x : ℝ, |x| * ‖f x‖) := by
  let L := ∫ x, ‖f x‖
  let W := ∫ x : ℝ, |x| * ‖f x‖
  have hL : 0 ≤ L := integral_nonneg (fun x => norm_nonneg _)
  have hW : 0 ≤ W := integral_nonneg (fun x => mul_nonneg (abs_nonneg _) (norm_nonneg _))
  rw [← Finset.sum_sub_distrib, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum ?_)
  intro j hj
  let a := transform f (1/2 + I * (s j : ℂ))
  let b := transform f (1/2 + I * (t j : ℂ))
  have hd : |‖a‖ - ‖b‖| ≤ δ j * W :=
    (abs_norm_sub_norm_le a b).trans ((transform_location_error hf hc _ _).trans
      (mul_le_mul_of_nonneg_right (hencl j hj) hW))
  have hh : ‖a‖ + ‖b‖ ≤ 2 * L := by
    linarith [transform_line_norm_le (f := f) (s j), transform_line_norm_le (f := f) (t j)]
  change |(m j : ℝ) * ‖a‖^2 - (m j : ℝ) * ‖b‖^2| ≤ (m j : ℝ) * δ j * (2 * L * W)
  rw [← mul_sub, sq_sub_sq, abs_mul, abs_of_nonneg (Nat.cast_nonneg _), abs_mul,
    abs_of_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))]
  calc
    _ ≤ (m j : ℝ) * (δ j * W * (2 * L)) := by
      apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
      simpa only [mul_comm] using mul_le_mul hd hh (add_nonneg (norm_nonneg _) (norm_nonneg _))
        (hd.trans' (abs_nonneg _))
    _ = _ := by ring

end GRWTSK.NumberTheory.WeilCenteredArithmetic
