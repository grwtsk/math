/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.Calculus.FDeriv.Prod
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

/-!
# Vanishing ray derivatives do not establish Fréchet differentiability

The concrete function `x³y / (x⁴ + y²)` has derivative zero along every
straight line through the origin, but its composition with `(t,t²)` is `t/2`.
The chain rule therefore rules out a Fréchet derivative at the origin.
This is the hostile check for claims that radial readout alone is complete.
Lean's division by zero makes the value at the origin exactly zero.
-/

noncomputable section

namespace GRWTSK.RealFunctions.RadialDirectionalCounterexample

open scoped Topology

/-- The rational counterexample, with value zero wherever the denominator is zero. -/
def counterexample (p : ℝ × ℝ) : ℝ := p.1 ^ 3 * p.2 / (p.1 ^ 4 + p.2 ^ 2)

@[simp] theorem counterexample_origin : counterexample (0, 0) = 0 := by
  simp [counterexample]

@[simp] theorem counterexample_horizontal (t : ℝ) : counterexample (t, 0) = 0 := by
  simp [counterexample]

/-- The function is small uniformly in the second coordinate. -/
theorem abs_counterexample_le (p : ℝ × ℝ) :
    |counterexample p| ≤ |p.1| / 2 := by
  have hnonneg : 0 ≤ p.1 ^ 4 + p.2 ^ 2 := by positivity
  by_cases hd : p.1 ^ 4 + p.2 ^ 2 = 0
  · simp only [counterexample, hd, div_zero, abs_zero]
    positivity
  · have hdpos : 0 < p.1 ^ 4 + p.2 ^ 2 := lt_of_le_of_ne hnonneg (Ne.symm hd)
    have hnum : |p.1 ^ 3 * p.2| = |p.1| * p.1 ^ 2 * |p.2| := by
      rw [abs_mul, abs_pow, show |p.1| ^ 3 = |p.1| * |p.1| ^ 2 by ring, sq_abs]
    have hpoly : 2 * |p.1 ^ 3 * p.2| ≤ |p.1| * (p.1 ^ 4 + p.2 ^ 2) := by
      rw [hnum, ← sq_abs p.2]
      nlinarith only [mul_nonneg (abs_nonneg p.1) (sq_nonneg (p.1 ^ 2 - |p.2|))]
    rw [counterexample, abs_div, abs_of_pos hdpos]
    exact (div_le_div_iff₀ hdpos (by norm_num : (0 : ℝ) < 2)).2 (by
      simpa only [mul_comm] using hpoly)

theorem continuousAt_origin : ContinuousAt counterexample (0, 0) := by
  change Filter.Tendsto counterexample (𝓝 ((0 : ℝ), (0 : ℝ)))
    (𝓝 (counterexample (0, 0)))
  rw [counterexample_origin]
  apply tendsto_zero_iff_norm_tendsto_zero.mpr
  have hcont : Continuous (fun p : ℝ × ℝ => ‖p.1‖ / 2) :=
    continuous_fst.norm.div_const 2
  apply squeeze_zero (fun p => norm_nonneg (counterexample p))
    (fun p => by simpa only [Real.norm_eq_abs] using abs_counterexample_le p)
  simpa [Real.norm_eq_abs] using hcont.tendsto ((0 : ℝ), (0 : ℝ))

theorem counterexample_ray_normalized (a b t : ℝ) :
    counterexample (t * a, t * b) =
      t ^ 2 * a ^ 3 * b / (t ^ 2 * a ^ 4 + b ^ 2) := by
  by_cases ht : t = 0
  · simp [ht, counterexample]
  · unfold counterexample
    dsimp
    rw [show (t * a) ^ 3 * (t * b) = t ^ 2 * (t ^ 2 * a ^ 3 * b) by ring,
      show (t * a) ^ 4 + (t * b) ^ 2 = t ^ 2 * (t ^ 2 * a ^ 4 + b ^ 2) by ring]
    exact mul_div_mul_left _ _ (pow_ne_zero 2 ht)

/-- Every ray has an actual two-sided derivative, and that derivative is zero. -/
theorem hasDerivAt_every_ray (a b : ℝ) :
    HasDerivAt (fun t : ℝ => counterexample (t * a, t * b)) 0 0 := by
  by_cases hb : b = 0
  · simpa [hb] using (hasDerivAt_const (0 : ℝ) (0 : ℝ))
  · have hden : (0 : ℝ) ^ 2 * a ^ 4 + b ^ 2 ≠ 0 := by
      simpa using pow_ne_zero 2 hb
    have hd := ((((hasDerivAt_id (0 : ℝ)).pow 2).mul_const (a ^ 3)).mul_const b).div
      ((((hasDerivAt_id (0 : ℝ)).pow 2).mul_const (a ^ 4)).add_const (b ^ 2)) hden
    convert! hd using 1 <;> simp [counterexample_ray_normalized, id]
    funext t
    rfl

theorem counterexample_parabola (t : ℝ) :
    counterexample (t, t ^ 2) = t / 2 := by
  by_cases ht : t = 0
  · simp [ht]
  · simp only [counterexample]
    rw [show t ^ 4 + (t ^ 2) ^ 2 = 2 * t ^ 4 by ring]
    field_simp [ht]

theorem hasDerivAt_parabola :
    HasDerivAt (fun t : ℝ => counterexample (t, t ^ 2)) (1 / 2) 0 := by
  convert! (hasDerivAt_id (0 : ℝ)).div_const 2 using 1
  simp only [counterexample_parabola, id]

/-- No bounded linear map can be a Fréchet derivative at the origin. -/
theorem not_hasFDerivAt_origin (L : (ℝ × ℝ) →L[ℝ] ℝ) :
    ¬ HasFDerivAt counterexample L (0, 0) := by
  intro hL
  have haxis : HasDerivAt (fun t : ℝ => (t, (0 : ℝ))) (1, 0) 0 :=
    (hasDerivAt_id 0).prodMk (hasDerivAt_const 0 0)
  have haxisComp := hL.comp_hasDerivAt (f := fun t : ℝ => (t, (0 : ℝ))) 0 haxis
  have hzero : L (1, 0) = 0 := by
    apply haxisComp.unique
    simpa [Function.comp_def] using hasDerivAt_every_ray 1 0
  have hcurve : HasDerivAt (fun t : ℝ => (t, t ^ 2)) (1, 0) 0 := by
    simpa using (hasDerivAt_id (0 : ℝ)).prodMk ((hasDerivAt_id (0 : ℝ)).pow 2)
  have hcurveComp : HasDerivAt (counterexample ∘ fun t : ℝ => (t, t ^ 2))
      (L (1, 0)) 0 :=
    hL.comp_hasDerivAt_of_eq (f := fun t : ℝ => (t, t ^ 2)) 0 hcurve (by simp)
  have hhalf : L (1, 0) = 1 / 2 := by
    apply hcurveComp.unique
    simpa only [Function.comp_def] using hasDerivAt_parabola
  rw [hzero] at hhalf
  norm_num at hhalf

theorem not_differentiableAt_origin :
    ¬ DifferentiableAt ℝ counterexample (0, 0) := by
  intro h
  exact not_hasFDerivAt_origin _ h.hasFDerivAt

end GRWTSK.RealFunctions.RadialDirectionalCounterexample
