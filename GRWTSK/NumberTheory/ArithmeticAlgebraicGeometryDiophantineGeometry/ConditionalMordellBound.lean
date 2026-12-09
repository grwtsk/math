/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Group.Unbundled.Int
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# A conditional polynomial coordinate bound for the Mordell equation

This file proves an elementary consequence of an explicitly supplied
cleared-denominator inequality with exponent `11`. It does not assert abc,
derive that inequality from primitive abc, or supply a complexity-theoretic
bridge. The exponent is the one obtained by formally clearing the denominator
in a proposed abc estimate at epsilon `1/11`.

For real `x,y`, a nonzero integer `k`, and `K >= 1`, the hypothesis is needed
only on the branch `x^3 > 2*|k|`. The proof bounds `y^12` by `12*x^18`,
then cancels the strictly positive factor `x^30`. This yields a global cubic
bound, followed by squared coordinate bounds for all signs of `x`.
-/

namespace GRWTSK.ConditionalMordellBound

/-- The exact pointwise arithmetic assumption consumed below. A derivation
from an abc statement, including primitive reduction and radical bounds,
is a separate obligation. -/
def ClearedABCBound (x y : ℝ) (k : ℤ) (K : ℝ) : Prop :=
  2 * |(k : ℝ)| < x ^ 3 →
    x ^ 33 ≤ K ^ 11 * x ^ 12 * y ^ 12 * |(k : ℝ)| ^ 12

/-- The integrality and nonvanishing of the Mordell parameter supply the
normalization needed for a uniform global estimate. -/
theorem one_le_abs_parameter {k : ℤ} (hk : k ≠ 0) : 1 ≤ |(k : ℝ)| := by
  exact_mod_cast Int.one_le_abs hk

/-- The polynomial scale dominates both the parameter and one. -/
theorem scale_lower_bounds {k : ℤ} {K : ℝ} (hk : k ≠ 0) (hK : 1 ≤ K) :
    1 ≤ K ^ 11 * |(k : ℝ)| ^ 12 ∧
    |(k : ℝ)| ≤ K ^ 11 * |(k : ℝ)| ^ 12 := by
  have hk1 := one_le_abs_parameter hk
  have hK11 : (1 : ℝ) ≤ K ^ 11 := one_le_pow₀ hK
  have hk12 : |(k : ℝ)| ≤ |(k : ℝ)| ^ 12 := le_self_pow₀ hk1 (by decide)
  have hscale : |(k : ℝ)| ≤ K ^ 11 * |(k : ℝ)| ^ 12 := by
    calc
      |(k : ℝ)| ≤ |(k : ℝ)| ^ 12 := hk12
      _ ≤ K ^ 11 * |(k : ℝ)| ^ 12 := by
        simpa using mul_le_mul_of_nonneg_right hK11
          (show 0 ≤ |(k : ℝ)| ^ 12 by positivity)
  exact ⟨hk1.trans hscale, hscale⟩

/-- Comparison of the twelfth power of `y` with the eighteenth power of `x`
on the large positive cubic branch of the Mordell equation. -/
theorem large_branch_y_power_bound {x y : ℝ} {k : ℤ}
    (hm : y ^ 2 = x ^ 3 + (k : ℝ))
    (hlarge : 2 * |(k : ℝ)| < x ^ 3) :
    y ^ 12 ≤ 12 * x ^ 18 := by
  have hy2 : y ^ 2 ≤ (3 / 2 : ℝ) * x ^ 3 := by
    have hkupper := le_abs_self (k : ℝ)
    linarith
  have hpow := pow_le_pow_left₀ (sq_nonneg y) hy2 6
  have hpow' : y ^ 12 ≤ (729 / 64 : ℝ) * x ^ 18 := by
    convert hpow using 1 <;> ring
  have hx18 : 0 ≤ x ^ 18 := by positivity
  nlinarith

/-- The nontrivial algebraic step: multiply the twelfth-power estimate and
cancel `x^30`, which is positive on this branch. -/
theorem cubic_bound_on_large_branch {x y K : ℝ} {k : ℤ}
    (hK : 1 ≤ K) (hm : y ^ 2 = x ^ 3 + (k : ℝ))
    (hlarge : 2 * |(k : ℝ)| < x ^ 3)
    (habc : ClearedABCBound x y k K) :
    x ^ 3 ≤ 12 * K ^ 11 * |(k : ℝ)| ^ 12 := by
  have hx : 0 < x := by
    by_contra hn
    have hxn : x ≤ 0 := le_of_not_gt hn
    have hp := mul_nonpos_of_nonpos_of_nonneg hxn (sq_nonneg x)
    have hk0 := abs_nonneg (k : ℝ)
    nlinarith
  have hK0 : 0 ≤ K := le_trans (by norm_num) hK
  have hy12 := large_branch_y_power_bound hm hlarge
  have hbound : x ^ 33 ≤ (12 * K ^ 11 * |(k : ℝ)| ^ 12) * x ^ 30 := by
    calc
      x ^ 33 ≤ K ^ 11 * x ^ 12 * y ^ 12 * |(k : ℝ)| ^ 12 := habc hlarge
      _ = (K ^ 11 * |(k : ℝ)| ^ 12 * x ^ 12) * y ^ 12 := by ring
      _ ≤ (K ^ 11 * |(k : ℝ)| ^ 12 * x ^ 12) * (12 * x ^ 18) :=
        mul_le_mul_of_nonneg_left hy12 (by positivity)
      _ = (12 * K ^ 11 * |(k : ℝ)| ^ 12) * x ^ 30 := by ring
  apply le_of_mul_le_mul_right _ (show 0 < x ^ 30 by positivity)
  calc
    x ^ 3 * x ^ 30 = x ^ 33 := by ring
    _ ≤ (12 * K ^ 11 * |(k : ℝ)| ^ 12) * x ^ 30 := hbound

/-- The small branch is unconditional; the large branch uses exactly
`ClearedABCBound`. The conclusion covers negative as well as positive `x`. -/
theorem global_cubic_bound {x y K : ℝ} {k : ℤ}
    (hk : k ≠ 0) (hK : 1 ≤ K) (hm : y ^ 2 = x ^ 3 + (k : ℝ))
    (habc : ClearedABCBound x y k K) :
    x ^ 3 ≤ 12 * K ^ 11 * |(k : ℝ)| ^ 12 := by
  by_cases hlarge : 2 * |(k : ℝ)| < x ^ 3
  · exact cubic_bound_on_large_branch hK hm hlarge habc
  · have hsmall : x ^ 3 ≤ 2 * |(k : ℝ)| := le_of_not_gt hlarge
    obtain ⟨hscale1, hscale⟩ := scale_lower_bounds hk hK
    nlinarith

/-- A two-sided cubic bound with scale at least one controls the square.
This elementary lemma avoids any fractional-power operations. -/
theorem square_le_of_cube_bounds {x B : ℝ} (hB : 1 ≤ B)
    (hlower : -B ≤ x ^ 3) (hupper : x ^ 3 ≤ B) : x ^ 2 ≤ B := by
  by_cases hx : 1 ≤ x
  · have hprod := mul_nonneg (sub_nonneg.mpr hx) (sq_nonneg x)
    nlinarith
  · by_cases hxn : x ≤ -1
    · have hprod := mul_nonpos_of_nonpos_of_nonneg
        (show x + 1 ≤ 0 by linarith) (sq_nonneg x)
      nlinarith
    · have hxm : 0 ≤ x + 1 := by linarith
      have hxp : 0 ≤ 1 - x := by linarith
      have hprod := mul_nonneg hxm hxp
      nlinarith

/-- Sharper constants than the common bound: `12` for the square of `x`
and `13` for the square of `y`. -/
theorem global_squared_coordinate_bounds {x y K : ℝ} {k : ℤ}
    (hk : k ≠ 0) (hK : 1 ≤ K) (hm : y ^ 2 = x ^ 3 + (k : ℝ))
    (habc : ClearedABCBound x y k K) :
    x ^ 2 ≤ 12 * K ^ 11 * |(k : ℝ)| ^ 12 ∧
    y ^ 2 ≤ 13 * K ^ 11 * |(k : ℝ)| ^ 12 := by
  have hcubic := global_cubic_bound hk hK hm habc
  obtain ⟨hscale1, hscale⟩ := scale_lower_bounds hk hK
  have hkupper := le_abs_self (k : ℝ)
  have hlower : -(12 * K ^ 11 * |(k : ℝ)| ^ 12) ≤ x ^ 3 := by
    have hy0 := sq_nonneg y
    nlinarith
  constructor
  · apply square_le_of_cube_bounds _ hlower hcubic
    nlinarith
  · nlinarith

/-- The requested single polynomial bound, valid for every sign of the real
coordinates and every nonzero integer parameter. -/
theorem global_common_squared_bound {x y K : ℝ} {k : ℤ}
    (hk : k ≠ 0) (hK : 1 ≤ K) (hm : y ^ 2 = x ^ 3 + (k : ℝ))
    (habc : ClearedABCBound x y k K) :
    x ^ 2 ≤ 25 * K ^ 11 * |(k : ℝ)| ^ 12 ∧
    y ^ 2 ≤ 25 * K ^ 11 * |(k : ℝ)| ^ 12 := by
  obtain ⟨hx, hy⟩ := global_squared_coordinate_bounds hk hK hm habc
  obtain ⟨hscale1, _hscale⟩ := scale_lower_bounds hk hK
  constructor <;> nlinarith

end GRWTSK.ConditionalMordellBound
