/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticNamedCenter
import GRWTSK.FieldTheoryAndPolynomials.QuinticDecoderKernel

/-! # A fixed fraction program for signed calibration and normalization -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticDirectionKernel
open QuinticFractionProgram QuinticRationalDisk QuinticDecoderKernel QuinticNamedCenter

def absE (x : Expr) := Expr.ifNeg x x.neg x
def maxE (x y : Expr) := Expr.ifNeg (subE x y) y x
def preE (z : Pair) := scaleE (maxE (absE z.x) (absE z.y)).inv z
def unitE (s : Expr) (z : Pair) := scaleE (upperE s (preE z)).inv (preE z)

theorem eval_abs (ρ : ℕ → ℚ) (x : Expr) : (absE x).eval ρ=|x.eval ρ| := by
  by_cases h : x.eval ρ<0 <;> simp_all [absE,Expr.eval,abs_of_neg,abs_of_nonneg]
theorem eval_max (ρ : ℕ → ℚ) (x y : Expr) : (maxE x y).eval ρ=max (x.eval ρ) (y.eval ρ) := by
  by_cases h : x.eval ρ<y.eval ρ
  · have hn : x.eval ρ + -y.eval ρ < 0 := by linarith
    simp [maxE,subE,Expr.eval,hn,max_eq_right h.le]
  · have hn : ¬ x.eval ρ + -y.eval ρ < 0 := by linarith
    simp [maxE,subE,Expr.eval,hn,max_eq_left (le_of_not_gt h)]
theorem eval_pre (ρ : ℕ → ℚ) (z : Pair) :
    (preE z).eval ρ=prescale (z.eval ρ) := by
  rw [preE,eval_scale]
  simp only [Expr.eval,eval_max,eval_abs,prescale,Pair.eval]
theorem eval_unit (ρ : ℕ → ℚ) (s : Expr) (z : Pair) (n : ℕ) (hs : s.eval ρ=n) :
    (unitE s z).eval ρ=unitRepresentative n (z.eval ρ) := by
  simp only [unitE,eval_scale,Expr.eval,eval_upper ρ s (preE z) n hs,eval_pre,unitRepresentative]

/-- Inputs are dx, dy, the signed probe and the norm grid scale. -/
def finish : Pair :=
  unitE (.var 3) (scaleE (.inv (.var 2)) ⟨.var 0,.var 1⟩)

theorem finish_correct (ρ : ℕ → Fraction) (s : ℕ) (hs : read (ρ 3)=s) :
    Point.mk (read (finish.x.run ρ)) (read (finish.y.run ρ)) =
      unitRepresentative s (calibrated ⟨read (ρ 0),read (ρ 1)⟩ (read (ρ 2))) := by
  rw [Expr.correct,Expr.correct]
  change finish.eval _ = _
  let σ := fun i => QuinticFractionProgram.read (ρ i)
  rw [finish,eval_unit σ (.var 3) _ s hs,eval_scale]
  rfl

end GRWTSK.FieldTheoryAndPolynomials.QuinticDirectionKernel
