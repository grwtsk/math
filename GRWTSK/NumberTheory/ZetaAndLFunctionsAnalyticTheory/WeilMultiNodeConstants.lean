/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Explicit separated-block constants and their logarithmic cost

These constants use the elementary spacing 4/(4m+4)^3. This is slightly
smaller than the sharper spacing in the analytic note, but it has the same
node-budget scale. The factorial estimate is derived from one positive term
of the exponential series. No asymptotic Stirling estimate is required.
-/

namespace GRWTSK.WeilMultiNodeConstants

noncomputable section

def spacing (m : ℕ) : ℝ := 4 / (4*((m : ℝ)+1))^3

def normConstant (m : ℕ) : ℝ :=
  (m.factorial : ℝ)^2 * (spacing m)^(2*m) /
    ((4 : ℝ)^m * (4*((m : ℝ)+1))^3)

def windowConstant (m : ℕ) : ℝ :=
  (1-1/Real.pi)*2*(25/29 : ℝ)^(2*m+1)*normConstant m

theorem spacing_pos (m : ℕ) : 0 < spacing m := by unfold spacing; positivity

theorem normConstant_pos (m : ℕ) : 0 < normConstant m := by
  have hf : (0 : ℝ) < m.factorial := by exact_mod_cast Nat.factorial_pos m
  unfold normConstant
  have := spacing_pos m
  positivity

theorem window_factor_ge_one : (1 : ℝ) ≤ (1-1/Real.pi)*2 := by
  have hp : 0 < Real.pi := Real.pi_pos
  have hi : 1/Real.pi ≤ 1/2 := one_div_le_one_div_of_le (by norm_num) Real.two_le_pi
  linarith

theorem windowConstant_pos (m : ℕ) : 0 < windowConstant m := by
  have hf : 0 < (1-1/Real.pi)*2 := lt_of_lt_of_le (by norm_num) window_factor_ge_one
  have hb := normConstant_pos m
  unfold windowConstant
  positivity

theorem log_factorial_lower {m : ℕ} (hm : 1 ≤ m) :
    (m : ℝ)*Real.log m-m ≤ Real.log (m.factorial : ℝ) := by
  have hmp : (0 : ℝ) < m := by exact_mod_cast (show 0 < m by omega)
  have hfp : (0 : ℝ) < m.factorial := by exact_mod_cast Nat.factorial_pos m
  have he := Real.pow_div_factorial_le_exp (m : ℝ) hmp.le m
  have hl := Real.log_le_log (div_pos (pow_pos hmp m) hfp) he
  rw [Real.log_div (pow_ne_zero m hmp.ne') hfp.ne', Real.log_pow, Real.log_exp] at hl
  linarith

theorem log_nat_add_one_upper (m : ℕ) :
    Real.log ((m : ℝ)+1) ≤ (m : ℝ)*Real.log 2 := by
  have hb : (m : ℝ)+1 ≤ (2 : ℝ)^m := by
    exact_mod_cast (show m+1 ≤ 2^m from m.lt_two_pow_self)
  have hl := Real.log_le_log (by positivity : 0 < (m : ℝ)+1) hb
  simpa only [Real.log_pow] using hl

theorem log_step_bound {m : ℕ} (hm : 1 ≤ m) :
    (m : ℝ)*(Real.log ((m : ℝ)+1)-Real.log m) ≤ 1 := by
  have hp : (0 : ℝ) < m := by exact_mod_cast (show 0 < m by omega)
  have h := Real.log_le_sub_one_of_pos (div_pos (by positivity : 0 < (m : ℝ)+1) hp)
  rw [Real.log_div (by positivity : (m : ℝ)+1 ≠ 0) hp.ne'] at h
  have he : (m : ℝ)*(((m : ℝ)+1)/m-1) = 1 := by field_simp; ring
  simpa only [he] using mul_le_mul_of_nonneg_left h hp.le

theorem log_two_upper : Real.log 2 ≤ (4/5 : ℝ) := by
  have h1 := Real.log_le_log (by norm_num : (0 : ℝ) < 2)
    (show (2 : ℝ) ≤ (6/5 : ℝ)^4 by norm_num)
  rw [Real.log_pow] at h1
  have h2 := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 6/5 by norm_num)
  norm_num at h1 h2 ⊢
  linarith

/-- Exact logarithmic accounting for the displayed factorial constant. -/
theorem log_normConstant (m : ℕ) :
    Real.log (normConstant m) = 2*Real.log (m.factorial : ℝ) -
      (10*(m : ℝ)+6)*Real.log 2 - (6*(m : ℝ)+3)*Real.log ((m : ℝ)+1) := by
  have hf : (0 : ℝ) < m.factorial := by exact_mod_cast Nat.factorial_pos m
  have hb : 0 < 4*((m : ℝ)+1) := by positivity
  have h4 : Real.log 4 = 2*Real.log 2 := by
    rw [show (4 : ℝ) = (2 : ℝ)^2 by norm_num, Real.log_pow]
    norm_num
  have hbase : Real.log (4*((m : ℝ)+1)) = Real.log 4+Real.log ((m : ℝ)+1) :=
    Real.log_mul (by norm_num) (by positivity)
  have hs : Real.log (spacing m) = Real.log 4-3*Real.log (4*((m : ℝ)+1)) := by
    unfold spacing
    rw [Real.log_div (by norm_num) (by positivity), Real.log_pow]
    norm_num
  unfold normConstant
  rw [Real.log_div (by have := spacing_pos m; positivity) (by positivity),
    Real.log_mul (by positivity : (m.factorial : ℝ)^2 ≠ 0)
      (pow_ne_zero _ (spacing_pos m).ne'),
    Real.log_mul (by positivity : (4 : ℝ)^m ≠ 0) (by positivity)]
  simp only [Real.log_pow, hs, hbase, h4]
  push_cast
  ring

/-- The factorial terms cancel two of the six leading logarithmic powers. -/
theorem neg_log_normConstant_le {m : ℕ} (hm : 1 ≤ m) :
    -Real.log (normConstant m) ≤
      4*(m : ℝ)*Real.log ((m : ℝ)+1)+4*m+19*m*Real.log 2 := by
  have hmr : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have hf := log_factorial_lower hm
  have hg := log_step_bound hm
  have hu := log_nat_add_one_upper m
  have h2 : 0 ≤ Real.log 2 := Real.log_nonneg (by norm_num)
  have hh := mul_nonneg (sub_nonneg.mpr hmr) h2
  rw [log_normConstant]
  nlinarith only [hmr, hf, hg, hu, hh]

/-- The explicit weaker block constant has the logarithmic cost used in the
sharp variable-node necessity theorem. -/
theorem neg_log_windowConstant_le {m : ℕ} (hm : 1 ≤ m) :
    -Real.log (windowConstant m) ≤
      4*(m : ℝ)*Real.log ((m : ℝ)+1)+20*m := by
  have hmr : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have hm0 : (0 : ℝ) ≤ m := by positivity
  have hb := normConstant_pos m
  have hsmall : 0 < (25/29 : ℝ)^(2*m+1)*normConstant m := by positivity
  have hcomp : (25/29 : ℝ)^(2*m+1)*normConstant m ≤ windowConstant m := by
    unfold windowConstant
    have he := mul_le_mul_of_nonneg_right window_factor_ge_one hsmall.le
    simpa only [one_mul, mul_assoc] using he
  have hl := neg_le_neg (Real.log_le_log hsmall hcomp)
  rw [Real.log_mul (by positivity) hb.ne', Real.log_pow] at hl
  have hr : Real.log (25/29 : ℝ) = -Real.log (29/25 : ℝ) := by
    simpa using Real.log_inv (29/25 : ℝ)
  rw [hr] at hl
  have hbnd := neg_log_normConstant_le hm
  have htwo := mul_le_mul_of_nonneg_left log_two_upper (show (0 : ℝ) ≤ 19*m by positivity)
  have hrb := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 29/25 by norm_num)
  have hrb' := mul_le_mul_of_nonneg_left hrb (show (0 : ℝ) ≤ 2*m+1 by positivity)
  push_cast at hl
  nlinarith only [hl, hbnd, htwo, hrb', hmr, hm0]

end

end GRWTSK.WeilMultiNodeConstants
