/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Tactic.Abel
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Stable recovery of a complex orientation

The norm on `Real.Angle = ℝ / (2πℤ)` measures the wrapped angular distance.
The main theorem gives the sharp arcsine bound for normalizing a complex
observation with an absolute error smaller than the true signal magnitude.
Source correspondence and the complete analytic argument are in the companion.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FunctionsOfAComplexVariable.AngularRecovery

/-- Unit phase of a nonzero complex number, with value zero at zero. -/
def phase (z : ℂ) : ℂ := z / (‖z‖ : ℂ)

/-- Wrapped angular distance, measured in radians in the quotient by `2π`. -/
def angularDist (z w : ℂ) : ℝ :=
  ‖(z.arg : Real.Angle) - (w.arg : Real.Angle)‖

/-- The norm of the principal argument as an angle is its absolute value. -/
theorem norm_arg_angle (z : ℂ) : ‖(z.arg : Real.Angle)‖ = |z.arg| := by
  change ‖(z.arg : AddCircle (2 * Real.pi))‖ = |z.arg|
  apply (AddCircle.norm_coe_eq_abs_iff (p := 2 * Real.pi) (by positivity)).2
  simpa [abs_of_pos Real.two_pi_pos] using Complex.abs_arg_le_pi z

/-- For nonzero inputs, the quotient-angle metric is the absolute argument
of the ratio, hence uses the wrapped difference rather than two principal values. -/
theorem angularDist_eq_abs_arg_div (z w : ℂ) (hz : z ≠ 0) (hw : w ≠ 0) :
    angularDist z w = |(z / w).arg| := by
  rw [angularDist, ← Complex.arg_div_coe_angle hz hw, norm_arg_angle]

/-- Every wrapped angular error between nonzero vectors is at most `π`. -/
theorem angularDist_le_pi (z w : ℂ) (hz : z ≠ 0) (hw : w ≠ 0) :
    angularDist z w ≤ Real.pi := by
  rw [angularDist_eq_abs_arg_div z w hz hw]
  exact Complex.abs_arg_le_pi _

/-- The quotient-angle metric is nonnegative. -/
theorem angularDist_nonneg (z w : ℂ) : 0 ≤ angularDist z w := norm_nonneg _

/-- Angular error obeys the triangle inequality on the quotient circle. -/
theorem angularDist_triangle (z w v : ℂ) :
    angularDist z v ≤ angularDist z w + angularDist w v := by
  exact norm_sub_le_norm_sub_add_norm_sub _ _ _

/-- Angular error is symmetric. -/
theorem angularDist_comm (z w : ℂ) : angularDist z w = angularDist w z :=
  norm_sub_rev _ _

/-- The product of two nonzero observations adds their angular errors at most. -/
theorem angularDist_mul_le (z₁ z₂ w₁ w₂ : ℂ)
    (hz₁ : z₁ ≠ 0) (hz₂ : z₂ ≠ 0) (hw₁ : w₁ ≠ 0) (hw₂ : w₂ ≠ 0) :
    angularDist (z₁*z₂) (w₁*w₂) ≤ angularDist z₁ w₁ + angularDist z₂ w₂ := by
  unfold angularDist
  rw [Complex.arg_mul_coe_angle hz₁ hz₂, Complex.arg_mul_coe_angle hw₁ hw₂]
  have h : (z₁.arg : Real.Angle) + z₂.arg - ((w₁.arg : Real.Angle) + w₂.arg) =
      ((z₁.arg : Real.Angle) - w₁.arg) + ((z₂.arg : Real.Angle) - w₂.arg) := by abel
  rw [h]
  exact norm_add_le _ _

/-- Complex conjugation preserves wrapped angular error. -/
theorem angularDist_conj (z w : ℂ) :
    angularDist (star z) (star w) = angularDist z w := by
  unfold angularDist
  change ‖(((starRingEnd ℂ) z).arg : Real.Angle) - ((starRingEnd ℂ) w).arg‖ = _
  rw [Complex.arg_conj_coe_angle, Complex.arg_conj_coe_angle]
  have h : -(z.arg : Real.Angle) - -(w.arg : Real.Angle) =
      -((z.arg : Real.Angle) - w.arg) := by abel
  rw [h, norm_neg]

/-- Raising two phases to the same natural power multiplies their angular
error by at most that power; wrapping can decrease it. -/
theorem angularDist_pow_le (z w : ℂ) (n : ℕ) :
    angularDist (z^n) (w^n) ≤ (n : ℝ) * angularDist z w := by
  unfold angularDist
  rw [Complex.arg_pow_coe_angle, Complex.arg_pow_coe_angle, ← nsmul_sub]
  exact norm_nsmul_le

/-- The angular error is unchanged when either vector is normalized. -/
theorem arg_phase (z : ℂ) : (phase z).arg = z.arg := by
  by_cases hz : z = 0
  · simp [phase, hz]
  · rw [phase, div_eq_mul_inv, ← Complex.ofReal_inv]
    exact Complex.arg_mul_real (inv_pos.mpr (norm_pos_iff.mpr hz)) z

/-- Normalization preserves the actual wrapped angular error. -/
theorem angularDist_phase (z w : ℂ) :
    angularDist (phase z) (phase w) = angularDist z w := by
  simp only [angularDist, arg_phase]

/-- Nonzero observations normalize to norm one. -/
theorem norm_phase (z : ℂ) (hz : z ≠ 0) : ‖phase z‖ = 1 := by
  simp [phase, Complex.norm_real, norm_ne_zero_iff.mpr hz]

/-- A unit vector is already normalized. -/
theorem phase_of_norm_one (z : ℂ) (hz : ‖z‖ = 1) : phase z = z := by
  simp [phase, hz]

/-- Normalization respects complex products. -/
theorem phase_mul (z w : ℂ) : phase (z*w) = phase z * phase w := by
  unfold phase
  rw [norm_mul, Complex.ofReal_mul, div_mul_div_comm]

/-- Normalization respects complex conjugation. -/
theorem phase_conj (z : ℂ) : phase (star z) = star (phase z) := by
  simp [phase]

/-- Normalization respects natural powers, including the zeroth power. -/
theorem phase_pow (z : ℂ) (n : ℕ) : phase (z^n) = (phase z)^n := by
  induction n with
  | zero => simp [phase]
  | succ n ih => rw [pow_succ, phase_mul, ih, pow_succ]

/-- An exact algebraic perpendicular-distance estimate for an arbitrary
nonzero complex vector and the positive real point one. -/
theorem abs_im_div_norm_le_norm_sub_one (z : ℂ) (hz : z ≠ 0) :
    |z.im / ‖z‖| ≤ ‖z - 1‖ := by
  have hn : 0 < ‖z‖ := norm_pos_iff.mpr hz
  have hsq : ‖z‖ ^ 2 = z.re ^ 2 + z.im ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring
  have hsq1 : ‖z - 1‖ ^ 2 = (z.re - 1) ^ 2 + z.im ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    simp only [Complex.sub_re, Complex.one_re, Complex.sub_im, Complex.one_im, sub_zero]
    ring
  have hident : ‖z‖ ^ 2 * ‖z - 1‖ ^ 2 - z.im ^ 2 =
      (‖z‖ ^ 2 - z.re) ^ 2 := by
    rw [hsq, hsq1]
    ring
  have hbound : z.im ^ 2 ≤ (‖z‖ * ‖z - 1‖) ^ 2 := by
    nlinarith [sq_nonneg (‖z‖ ^ 2 - z.re)]
  have habs : |z.im| ≤ ‖z‖ * ‖z - 1‖ := by
    nlinarith [sq_abs z.im, abs_nonneg z.im,
      mul_nonneg (norm_nonneg z) (norm_nonneg (z-1))]
  rw [abs_div, abs_of_pos hn, div_le_iff₀ hn]
  simpa [mul_comm] using habs

/-- Taking absolute values commutes with the odd increasing inverse sine. -/
theorem abs_arcsin (x : ℝ) : |Real.arcsin x| = Real.arcsin |x| := by
  by_cases hx : 0 ≤ x
  · rw [abs_of_nonneg hx, abs_of_nonneg (Real.arcsin_nonneg.mpr hx)]
  · have hx' : x ≤ 0 := le_of_lt (lt_of_not_ge hx)
    rw [abs_of_nonpos hx', Real.arcsin_neg,
      abs_of_nonpos (Real.arcsin_nonpos.mpr hx')]

/-- The sharp angular estimate on the disk centered at one. -/
theorem abs_arg_le_arcsin_of_norm_sub_one_le (z : ℂ) (δ : ℝ)
    (hδ : δ < 1) (herror : ‖z - 1‖ ≤ δ) :
    |z.arg| ≤ Real.arcsin δ := by
  have hre : 0 < z.re := by
    have h := Complex.abs_re_le_norm (z-1)
    simp only [Complex.sub_re, Complex.one_re] at h
    have habs := (abs_le.mp (h.trans herror)).1
    linarith
  have hz : z ≠ 0 := by
    intro hz
    simp [hz] at hre
  rw [Complex.arg_of_re_nonneg hre.le, abs_arcsin]
  exact Real.arcsin_le_arcsin ((abs_im_div_norm_le_norm_sub_one z hz).trans herror)

/-- A perturbation strictly smaller than the true signal cannot annihilate it. -/
theorem ne_zero_of_norm_sub_le (z w : ℂ) (ε : ℝ)
    (hsmall : ε < ‖w‖) (herror : ‖z-w‖ ≤ ε) : z ≠ 0 := by
  intro hz
  subst z
  simpa using (herror.trans_lt hsmall)

/-- Sharp wrapped-angle perturbation bound in signal coordinates. -/
theorem angularDist_le_arcsin_of_norm_sub_le (z w : ℂ) (ε : ℝ)
    (hε : 0 ≤ ε) (hsmall : ε < ‖w‖) (herror : ‖z-w‖ ≤ ε) :
    angularDist z w ≤ Real.arcsin (ε / ‖w‖) := by
  have hwpos : 0 < ‖w‖ := lt_of_le_of_lt hε hsmall
  have hw : w ≠ 0 := norm_pos_iff.mp hwpos
  have hz := ne_zero_of_norm_sub_le z w ε hsmall herror
  rw [angularDist_eq_abs_arg_div z w hz hw]
  apply abs_arg_le_arcsin_of_norm_sub_one_le
  · exact (div_lt_one hwpos).2 hsmall
  · have heq : z / w - 1 = (z-w) / w := by
      field_simp
    rw [heq, norm_div]
    exact div_le_div_of_nonneg_right herror hwpos.le

/-- Sharp perturbation bound for the actual normalized orientations. -/
theorem phase_angularDist_le_arcsin (z w : ℂ) (ε : ℝ)
    (hε : 0 ≤ ε) (hsmall : ε < ‖w‖) (herror : ‖z-w‖ ≤ ε) :
    angularDist (phase z) (phase w) ≤ Real.arcsin (ε / ‖w‖) := by
  rw [angularDist_phase]
  exact angularDist_le_arcsin_of_norm_sub_le z w ε hε hsmall herror

/-- Unit-target form used by calibrated harmonic decoders. -/
theorem unit_phase_angularDist_le_arcsin (z u : ℂ) (ε : ℝ)
    (hu : ‖u‖ = 1) (hε : 0 ≤ ε) (hsmall : ε < 1) (herror : ‖z-u‖ ≤ ε) :
    angularDist (phase z) u ≤ Real.arcsin ε := by
  have h := phase_angularDist_le_arcsin z u ε hε (by simpa [hu] using hsmall) herror
  simpa [phase_of_norm_one u hu, hu] using h

/-- A tangent error example: projecting the point one onto the line of a
unit vector leaves precisely the vector's imaginary component as residual. -/
theorem tangent_error_norm (u : ℂ) (hu : ‖u‖ = 1) :
    ‖(u.re : ℂ)*u - 1‖ = |u.im| := by
  have hunit : u.re^2 + u.im^2 = 1 := by
    have h := Complex.sq_norm u
    rw [hu, Complex.normSq_apply] at h
    nlinarith
  apply (sq_eq_sq₀ (norm_nonneg _) (abs_nonneg _)).mp
  rw [Complex.sq_norm, Complex.normSq_apply]
  simp only [Complex.sub_re, Complex.mul_re, Complex.ofReal_re,
    Complex.ofReal_im, zero_mul, sub_zero, Complex.one_re,
    Complex.sub_im, Complex.mul_im, Complex.one_im, add_zero]
  nlinarith [sq_abs u.im, congrArg (fun q : ℝ => u.re^2 * q) hunit]

/-- For a tangent direction in the positive half-plane, normalization
recovers that direction. -/
theorem tangent_phase (u : ℂ) (hu : ‖u‖ = 1) (hre : 0 < u.re) :
    phase ((u.re : ℂ)*u) = u := by
  rw [phase, norm_mul, hu, mul_one, Complex.norm_of_nonneg hre.le]
  have hn : (u.re : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hre.ne'
  field_simp

/-- The arcsine bound is attained on the tangent examples; this is a
formal sharpness witness for the normalization estimate. -/
theorem tangent_angular_error (u : ℂ) (hu : ‖u‖ = 1) (hre : 0 < u.re) :
    angularDist (phase ((u.re : ℂ)*u)) 1 =
      Real.arcsin ‖(u.re : ℂ)*u - 1‖ := by
  rw [tangent_phase u hu hre, tangent_error_norm u hu]
  simp only [angularDist, Complex.arg_one, Real.Angle.coe_zero, sub_zero]
  rw [norm_arg_angle, Complex.arg_of_re_nonneg hre.le, hu, div_one, abs_arcsin]

end GRWTSK.FunctionsOfAComplexVariable.AngularRecovery
