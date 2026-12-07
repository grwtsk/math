/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Analysis.Asymptotics.Defs
import Mathlib.Order.Filter.AtTopBot.Basic
import Mathlib.Tactic.Linarith

/-! # Integer radii covering a translated ramp interval

The upper end of the terminal prime-sampling window is twice the radius.
Rounding five eighths of the displacement leaves room on each side for
a fixed translation and for an eventual one-quarter loss in that radius.
-/

open Filter Asymptotics

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.RampRadii

/-- Integer radius selected at real displacement `v`. -/
noncomputable def radius (v : ℝ) : ℕ := ⌊5 * v / 8⌋₊

/-- Every eventual condition on integer radii also holds at the selected radii. -/
theorem radius_tendsto_atTop : Tendsto radius atTop atTop := by
  apply tendsto_atTop.2
  intro n
  filter_upwards [eventually_ge_atTop (8 * (n : ℝ))] with v hv
  exact Nat.le_floor (by linarith [Nat.cast_nonneg (α := ℝ) n])

/-- An eventual one-quarter loss permits every fixed translation margin `R`. -/
theorem eventually_window {E : ℕ → ℝ} (R : ℝ)
    (hE : ∀ᶠ n in atTop, E n ≤ (n : ℝ) / 4) :
    ∀ᶠ v in atTop, v + R ≤ 2 * (radius v : ℝ) - E (radius v) ∧
      2 * (radius v : ℝ) ≤ 3 * v / 2 - R := by
  filter_upwards [radius_tendsto_atTop.eventually hE,
    eventually_ge_atTop (32 * (|R| + 2))] with v he hv
  have hpos : 0 ≤ 5 * v / 8 := by linarith [abs_nonneg R]
  have hlo : 5 * v / 8 < (radius v : ℝ) + 1 := Nat.lt_floor_add_one _
  have hhi : (radius v : ℝ) ≤ 5 * v / 8 := Nat.floor_le hpos
  constructor <;> linarith [le_abs_self R, abs_nonneg R]

/-- Every loss sublinear in the integer radius satisfies the same covering estimate. -/
theorem eventually_window_of_isLittleO {E : ℕ → ℝ} (R : ℝ)
    (hE : E =o[atTop] (fun n : ℕ => (n : ℝ))) :
    ∀ᶠ v in atTop, v + R ≤ 2 * (radius v : ℝ) - E (radius v) ∧
      2 * (radius v : ℝ) ≤ 3 * v / 2 - R := by
  apply eventually_window R
  filter_upwards [hE.bound (show (0 : ℝ) < 1 / 4 by norm_num)] with n hn
  simp only [Real.norm_eq_abs, abs_of_nonneg (Nat.cast_nonneg (α := ℝ) n)] at hn
  linarith [le_abs_self (E n)]

end GRWTSK.NumberTheory.WeilCenteredArithmetic.RampRadii
