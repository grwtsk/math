/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticFractionProgram
import GRWTSK.FieldTheoryAndPolynomials.QuinticFiniteDecoder

/-! # Compilation of a rounded decoder step to fixed rational expressions -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticDecoderKernel
open QuinticFractionProgram QuinticRationalDisk QuinticFiniteDecoder CenteredQuintic

structure Pair where
  x : Expr
  y : Expr

def subE (a b : Expr) := a.add b.neg
def divE (a b : Expr) := a.mul b.inv
def sqE (a : Expr) := a.mul a
def realE (a : Expr) : Pair := ⟨a,.const 0⟩
def plusE (a b : Pair) : Pair := ⟨a.x.add b.x,a.y.add b.y⟩
def minusE (a b : Pair) : Pair := ⟨subE a.x b.x,subE a.y b.y⟩
def timesE (a b : Pair) : Pair :=
  ⟨subE (a.x.mul b.x) (a.y.mul b.y),(a.x.mul b.y).add (a.y.mul b.x)⟩
def squareE (z : Pair) := (sqE z.x).add (sqE z.y)
def overE (a b : Pair) : Pair :=
  ⟨divE ((a.x.mul b.x).add (a.y.mul b.y)) (squareE b),
   divE (subE (a.y.mul b.x) (a.x.mul b.y)) (squareE b)⟩
def scaleE (f : Expr) (z : Pair) : Pair := ⟨f.mul z.x,f.mul z.y⟩
def branch (cond : Expr) (a b : Pair) : Pair := ⟨.ifNeg cond a.x b.x,.ifNeg cond a.y b.y⟩

def Pair.eval (ρ : ℕ → ℚ) (a : Pair) : Point := ⟨a.x.eval ρ,a.y.eval ρ⟩
@[simp] theorem eval_real (ρ : ℕ → ℚ) (z : Expr) : (realE z).eval ρ=realPoint (z.eval ρ) := by
  simp [Pair.eval,realE,realPoint,Expr.eval]
@[simp] theorem eval_plus (ρ : ℕ → ℚ) (a b : Pair) :
    (plusE a b).eval ρ=add (a.eval ρ) (b.eval ρ) := rfl
@[simp] theorem eval_minus (ρ : ℕ → ℚ) (a b : Pair) :
    (minusE a b).eval ρ=sub (a.eval ρ) (b.eval ρ) := by simp [Pair.eval,minusE,subE,Expr.eval,sub,sub_eq_add_neg]
@[simp] theorem eval_times (ρ : ℕ → ℚ) (a b : Pair) :
    (timesE a b).eval ρ=mul (a.eval ρ) (b.eval ρ) := by simp [Pair.eval,timesE,subE,Expr.eval,mul,sub_eq_add_neg]
@[simp] theorem eval_over (ρ : ℕ → ℚ) (a b : Pair) :
    (overE a b).eval ρ=QuinticRationalDisk.div (a.eval ρ) (b.eval ρ) := by
  simp [Pair.eval,overE,divE,subE,squareE,sqE,Expr.eval,QuinticRationalDisk.div,square,sub_eq_add_neg,div_eq_mul_inv,pow_two]
@[simp] theorem eval_scale (ρ : ℕ → ℚ) (a : Expr) (b : Pair) :
    (scaleE a b).eval ρ=scale (a.eval ρ) (b.eval ρ) := rfl
@[simp] theorem eval_branch (ρ : ℕ → ℚ) (cond : Expr) (a b : Pair) :
    (branch cond a b).eval ρ = if cond.eval ρ < 0 then a.eval ρ else b.eval ρ := by
  by_cases h : cond.eval ρ < 0 <;> simp [Pair.eval,branch,Expr.eval,h]
@[simp] theorem eval_square (ρ : ℕ → ℚ) (a : Pair) :
    (squareE a).eval ρ = square (a.eval ρ) := by simp [squareE,sqE,Expr.eval,square,Pair.eval,pow_two]

def upperE (s : Expr) (z : Pair) : Expr :=
  divE (((squareE z).mul (sqE s)).sqrtFloor.add (.const 1)) s

theorem eval_upper (ρ : ℕ → ℚ) (s : Expr) (z : Pair) (n : ℕ) (hs : s.eval ρ=n) :
    (upperE s z).eval ρ=upperNorm n (z.eval ρ) := by
  simp [upperE,divE,Expr.eval,eval_square,sqE,hs,upperNorm,pow_two,div_eq_mul_inv]

def clipE (R s : Expr) (z : Pair) : Pair :=
  branch (subE (sqE R) (squareE z)) (scaleE (divE R (upperE s z)) z) z

theorem eval_clip (ρ : ℕ → ℚ) (R s : Expr) (z : Pair) (n : ℕ) (hs : s.eval ρ=n) :
    (clipE R s z).eval ρ=clip (R.eval ρ) n (z.eval ρ) := by
  rw [clipE,eval_branch]
  simp only [subE,Expr.eval,sqE,eval_square,eval_scale,divE,eval_upper ρ s z n hs]
  unfold clip
  rw [← pow_two]
  by_cases h : square (z.eval ρ) ≤ R.eval ρ ^ 2
  · rw [ite_eq_left h,ite_eq_right (by linarith)]
  · rw [ite_eq_right h,ite_eq_left (by linarith),div_eq_mul_inv]

def truncE (a : Expr) : Expr := .ifNeg a (a.neg.floor.neg) a.floor
def snapIntE (s : Expr) (z : Pair) : Pair := ⟨truncE (z.x.mul s),truncE (z.y.mul s)⟩

theorem trunc_den (a : Expr) (ρ : ℕ → Fraction) : ((truncE a).run ρ).den=1 := by
  simp only [truncE,Expr.run]
  split <;> rfl

theorem eval_grid (ρ : ℕ → ℚ) (a s : Expr) (n : ℕ) (hs : s.eval ρ=n) (hn : 0<n) :
    (truncE (a.mul s)).eval ρ / n = quant n (a.eval ρ) := by
  have hpos : (0:ℚ)<n := by exact_mod_cast hn
  by_cases h : a.eval ρ < 0
  · have h' := mul_neg_of_neg_of_pos h hpos
    simp [truncE,Expr.eval,hs,quant,quantPos,h,h',neg_mul,neg_div]
  · have h' := mul_nonneg (le_of_not_gt h) hpos.le
    simp [truncE,Expr.eval,hs,quant,quantPos,h,not_lt.mpr h']

def hornerE (a : List Expr) (z v : Pair) : Pair :=
  a.foldl (fun b c => plusE (timesE b z) (realE c)) v

theorem eval_horner (ρ : ℕ → ℚ) (a : List Expr) (z v : Pair) :
    (hornerE a z v).eval ρ = horner (a.map (Expr.eval ρ)) (z.eval ρ) (v.eval ρ) := by
  induction a generalizing v with
  | nil => rfl
  | cons c a ih => exact (ih (plusE (timesE v z) (realE c))).trans (by simp [horner])

/-- Inputs 0..4 are the descending nonleading coefficients, 5..6 the center,
    7..8 the reading, 9 the radius, 10 the integer scale, 11..12 the current displacement. -/
def coeffE : List Expr := [.var 0,.var 1,.var 2,.var 3,.var 4]
def derivE : List Expr := [(.const 4 : Expr).mul (.var 0),(.const 3 : Expr).mul (.var 1),
  (.const 2 : Expr).mul (.var 2),.var 3]
def centerE : Pair := ⟨.var 5,.var 6⟩
def readingE : Pair := ⟨.var 7,.var 8⟩
def currentE : Pair := ⟨.var 11,.var 12⟩
def rawE : Pair :=
  plusE currentE (overE (minusE readingE (hornerE coeffE (plusE centerE currentE) (realE (.const 1))))
    (hornerE derivE centerE (realE (.const 5))))
def kernel : Pair := snapIntE (.var 10) (clipE (.var 9) (.var 10) rawE)

def coefficients (ρ : ℕ → ℚ) : Coefficients ℚ := ⟨ρ 0,ρ 1,ρ 2,ρ 3,ρ 4⟩

theorem eval_raw (ρ : ℕ → ℚ) :
    rawE.eval ρ = raw (coefficients ρ) (centerE.eval ρ) (readingE.eval ρ)
      (gain (coefficients ρ) (centerE.eval ρ)) (currentE.eval ρ) := by
  simp [rawE,eval_horner,raw,gain,eval,coeffE,derivE,Expr.eval,coefficients]

/-- The kernel returns two *integer* numerators. Their common denominator is
    restored without a gcd. This reset bounds the next iteration's input size. -/
def unpack (x y : Fraction) (s : ℕ) : Point := ⟨read x/s,read y/s⟩

theorem kernel_refines (ρ : ℕ → Fraction) (s : ℕ) (hs : read (ρ 10)=s) (hn : 0<s) :
    let σ := fun i => read (ρ i)
    unpack (kernel.x.run ρ) (kernel.y.run ρ) s =
      advance (coefficients σ) (centerE.eval σ) (readingE.eval σ)
        (gain (coefficients σ) (centerE.eval σ)) (σ 9) s (currentE.eval σ) := by
  let σ := fun i => read (ρ i)
  have hse : (Expr.var 10).eval σ=s := hs
  have hc := eval_clip σ (.var 9) (.var 10) rawE s hse
  rw [eval_raw] at hc
  unfold unpack
  rw [Expr.correct,Expr.correct]
  change Point.mk (_ / (s:ℚ)) (_ / (s:ℚ)) = _
  unfold kernel snapIntE
  let z := clipE (.var 9) (.var 10) rawE
  change Point.mk ((truncE (z.x.mul (.var 10))).eval σ / s) ((truncE (z.y.mul (.var 10))).eval σ / s) = _
  rw [eval_grid σ z.x (.var 10) s hse hn,eval_grid σ z.y (.var 10) s hse hn]
  exact congrArg (snap s) hc

theorem kernel_integer (ρ : ℕ → Fraction) :
    (kernel.x.run ρ).den=1 ∧ (kernel.y.run ρ).den=1 :=
  ⟨trunc_den _ _,trunc_den _ _⟩

end GRWTSK.FieldTheoryAndPolynomials.QuinticDecoderKernel
