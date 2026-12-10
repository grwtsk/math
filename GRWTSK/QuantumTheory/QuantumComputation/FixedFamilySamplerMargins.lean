/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.Order.AbsoluteValue.Basic
import Mathlib.Basic.Real.Basic

namespace GRWTSK.QuantumComputation.FixedFamilySamplerMargins

/-- A no instance after amplification and the 5/16 mask. -/
theorem no_upper (p est : ℝ) (hlo : p ≤ 1/16) (herr : |est - (5/16)*p| ≤ 1/8) :
    est ≤ 37/256 := by
  have h := (abs_le.mp herr).2
  linarith

/-- A yes instance after amplification and the same mask. -/
theorem yes_lower (p est : ℝ) (hhi : 15/16 ≤ p) (herr : |est - (5/16)*p| ≤ 1/8) :
    43/256 ≤ est := by
  have h := (abs_le.mp herr).1
  linarith

/-- The midpoint already estimates every probability of the masked family to 1/6. -/
theorem midpoint (p : ℝ) (h0 : 0 ≤ p) (h1 : p ≤ 1/3) : |1/6 - p| ≤ 1/6 := by
  rw [abs_le]
  constructor <;> linarith

end GRWTSK.QuantumComputation.FixedFamilySamplerMargins
