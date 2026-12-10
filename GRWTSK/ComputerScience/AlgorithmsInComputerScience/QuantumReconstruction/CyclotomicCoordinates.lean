/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Basic.Complex.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Integral eighth-root coordinates and their two real evaluations

The coordinate vector `(u,v,w,x)` represents `u + v ζ + w ζ² + x ζ³`,
where `ζ = (1 + i) / sqrt 2`.  The definitions below are integer arithmetic.
For either real root `r` of `r² = 2`, `eval z r` interprets the coordinates
at `ζ = (r/2)(1+i)`.  Its squared norm is `A(z) + B(z) r`.

The sign-changing coordinate involution is the actual Galois action fixing
`i` and sending `sqrt 2` to its negative.  No positivity of either embedding
is assumed here.  Circuit normalization will supply the probability bounds.

Arithmetic conventions are compared with Giles--Selinger,
https://arxiv.org/abs/1212.0506v3, §3.1, equation (3), and Selinger,
https://arxiv.org/abs/1212.6253v2, §3.2, Definition 2 and equations (8)--(9).
The concrete coordinate identities below are proved directly.
-/

namespace GRWTSK.QuantumReconstruction.GaloisBridge

/-- Integer coordinates in the basis `1, ζ, ζ², ζ³`, with `ζ⁴ = -1`. -/
structure CyclotomicInt where
  u : ℤ
  v : ℤ
  w : ℤ
  x : ℤ
  deriving DecidableEq, Repr

namespace CyclotomicInt

@[ext] theorem ext {a b : CyclotomicInt}
    (hu : a.u = b.u) (hv : a.v = b.v) (hw : a.w = b.w) (hx : a.x = b.x) : a = b := by
  cases a
  cases b
  simp_all

def zero : CyclotomicInt := ⟨0, 0, 0, 0⟩

def one : CyclotomicInt := ⟨1, 0, 0, 0⟩

def add (a b : CyclotomicInt) : CyclotomicInt :=
  ⟨a.u + b.u, a.v + b.v, a.w + b.w, a.x + b.x⟩

def sub (a b : CyclotomicInt) : CyclotomicInt :=
  ⟨a.u - b.u, a.v - b.v, a.w - b.w, a.x - b.x⟩

def neg (a : CyclotomicInt) : CyclotomicInt := ⟨-a.u, -a.v, -a.w, -a.x⟩

/-- Multiplication reduced by the relation `ζ⁴ = -1`. -/
def mul (a b : CyclotomicInt) : CyclotomicInt :=
  ⟨a.u * b.u - a.v * b.x - a.w * b.w - a.x * b.v,
   a.u * b.v + a.v * b.u - a.w * b.x - a.x * b.w,
   a.u * b.w + a.v * b.v + a.w * b.u - a.x * b.x,
   a.u * b.x + a.v * b.w + a.w * b.v + a.x * b.u⟩

/-- Multiplication by the eighth root `ζ`. -/
def phase (a : CyclotomicInt) : CyclotomicInt := ⟨-a.x, a.u, a.v, a.w⟩

/-- Rational coefficient of the squared complex norm. -/
def rationalPart (a : CyclotomicInt) : ℤ := a.u ^ 2 + a.v ^ 2 + a.w ^ 2 + a.x ^ 2

/-- Coefficient of `sqrt 2` in the squared complex norm. -/
def radicalPart (a : CyclotomicInt) : ℤ := a.u * a.v + a.v * a.w + a.w * a.x - a.u * a.x

@[simp] theorem rationalPart_zero : rationalPart zero = 0 := by norm_num [rationalPart, zero]

@[simp] theorem rationalPart_one : rationalPart one = 1 := by norm_num [rationalPart, one]

@[simp] theorem radicalPart_zero : radicalPart zero = 0 := by norm_num [radicalPart, zero]

@[simp] theorem radicalPart_one : radicalPart one = 0 := by norm_num [radicalPart, one]

@[simp] theorem rationalPart_phase (a : CyclotomicInt) :
    rationalPart (phase a) = rationalPart a := by
  simp only [rationalPart, phase]
  ring

@[simp] theorem radicalPart_phase (a : CyclotomicInt) :
    radicalPart (phase a) = radicalPart a := by
  simp only [radicalPart, phase]
  ring

@[simp] theorem rationalPart_neg (a : CyclotomicInt) :
    rationalPart (neg a) = rationalPart a := by
  simp [rationalPart, neg]

@[simp] theorem radicalPart_neg (a : CyclotomicInt) :
    radicalPart (neg a) = radicalPart a := by
  simp [radicalPart, neg]

theorem rationalPart_parallelogram (a b : CyclotomicInt) :
    rationalPart (add a b) + rationalPart (sub a b) =
      2 * (rationalPart a + rationalPart b) := by
  simp only [rationalPart, add, sub]
  ring

theorem radicalPart_parallelogram (a b : CyclotomicInt) :
    radicalPart (add a b) + radicalPart (sub a b) =
      2 * (radicalPart a + radicalPart b) := by
  simp only [radicalPart, add, sub]
  ring

theorem rationalPart_sub_swap (a b : CyclotomicInt) :
    rationalPart (sub b a) = rationalPart (sub a b) := by
  simp only [rationalPart, sub]
  ring

theorem radicalPart_sub_swap (a b : CyclotomicInt) :
    radicalPart (sub b a) = radicalPart (sub a b) := by
  simp only [radicalPart, sub]
  ring

/-- Evaluation at `ζ = (r/2)(1+i)`; callers supply `r² = 2` where required. -/
noncomputable def eval (a : CyclotomicInt) (r : ℝ) : ℂ :=
  ⟨a.u + (a.v - a.x) * r / 2, a.w + (a.v + a.x) * r / 2⟩

/-- The evaluated eighth root. -/
noncomputable def omega (r : ℝ) : ℂ := ⟨r / 2, r / 2⟩

@[simp] theorem eval_zero (r : ℝ) : eval zero r = 0 := by
  apply Complex.ext <;> simp [eval, zero]

@[simp] theorem eval_one (r : ℝ) : eval one r = 1 := by
  apply Complex.ext <;> simp [eval, one]

@[simp] theorem eval_add (a b : CyclotomicInt) (r : ℝ) :
    eval (add a b) r = eval a r + eval b r := by
  apply Complex.ext <;> simp [eval, add] <;> ring

@[simp] theorem eval_sub (a b : CyclotomicInt) (r : ℝ) :
    eval (sub a b) r = eval a r - eval b r := by
  apply Complex.ext <;> simp [eval, sub] <;> ring

@[simp] theorem eval_neg (a : CyclotomicInt) (r : ℝ) :
    eval (neg a) r = -eval a r := by
  apply Complex.ext <;> simp [eval, neg] <;> ring

/-- Evaluation respects the explicitly constructed multiplication. -/
theorem eval_mul (a b : CyclotomicInt) (r : ℝ) (hr : r ^ 2 = 2) :
    eval (mul a b) r = eval a r * eval b r := by
  apply Complex.ext <;> simp only [eval, mul, Complex.mul_re, Complex.mul_im]
  all_goals push_cast
  all_goals ring_nf
  all_goals rw [hr]
  all_goals ring

/-- The two integral coefficients exactly describe either squared norm. -/
theorem normSq_eval (a : CyclotomicInt) (r : ℝ) (hr : r ^ 2 = 2) :
    Complex.normSq (eval a r) = (rationalPart a : ℝ) + (radicalPart a : ℝ) * r := by
  simp only [eval, Complex.normSq_mk, rationalPart, radicalPart]
  push_cast
  ring_nf
  rw [hr]
  ring

/-- The phase update is multiplication by the evaluated eighth root. -/
theorem eval_phase (a : CyclotomicInt) (r : ℝ) (hr : r ^ 2 = 2) :
    eval (phase a) r = omega r * eval a r := by
  apply Complex.ext <;> simp only [eval, phase, omega, Complex.mul_re, Complex.mul_im]
  all_goals push_cast
  all_goals ring_nf
  all_goals rw [hr]
  all_goals ring

theorem normSq_omega (r : ℝ) (hr : r ^ 2 = 2) : Complex.normSq (omega r) = 1 := by
  simp only [omega, Complex.normSq_mk]
  nlinarith

@[simp] theorem omega_neg (r : ℝ) : omega (-r) = -omega r := by
  apply Complex.ext <;> simp [omega] <;> ring

theorem omega_sq (r : ℝ) (hr : r ^ 2 = 2) : omega r ^ 2 = Complex.I := by
  apply Complex.ext <;>
    simp only [pow_two, omega, Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im]
  · ring
  · nlinarith

theorem omega_pow_four (r : ℝ) (hr : r ^ 2 = 2) : omega r ^ 4 = -1 := by
  calc
    omega r ^ 4 = (omega r ^ 2) ^ 2 := by ring
    _ = -1 := by rw [omega_sq r hr, Complex.I_sq]

theorem omega_pow_five (r : ℝ) (hr : r ^ 2 = 2) : omega r ^ 5 = -omega r := by
  calc
    omega r ^ 5 = omega r ^ 4 * omega r := by ring
    _ = -omega r := by rw [omega_pow_four r hr]; ring

/-- The conjugate phase is the fifth power of the ordinary eighth-root phase. -/
theorem omega_neg_eq_pow_five (r : ℝ) (hr : r ^ 2 = 2) :
    omega (-r) = omega r ^ 5 := by
  rw [omega_neg, omega_pow_five r hr]

/-- The Galois involution fixing `i` and negating the chosen square root. -/
def sigma (a : CyclotomicInt) : CyclotomicInt := ⟨a.u, -a.v, a.w, -a.x⟩

@[simp] theorem sigma_zero : sigma zero = zero := by rfl

@[simp] theorem sigma_one : sigma one = one := by rfl

@[simp] theorem sigma_add (a b : CyclotomicInt) :
    sigma (add a b) = add (sigma a) (sigma b) := by
  apply ext <;> simp [sigma, add] <;> ring

@[simp] theorem sigma_sub (a b : CyclotomicInt) :
    sigma (sub a b) = sub (sigma a) (sigma b) := by
  apply ext <;> simp [sigma, sub] <;> ring

@[simp] theorem sigma_mul (a b : CyclotomicInt) :
    sigma (mul a b) = mul (sigma a) (sigma b) := by
  apply ext <;> simp only [sigma, mul] <;> ring

theorem sigma_phase (a : CyclotomicInt) :
    sigma (phase a) = neg (phase (sigma a)) := by
  apply ext <;> simp [sigma, phase, neg]

@[simp] theorem sigma_sigma (a : CyclotomicInt) : sigma (sigma a) = a := by
  cases a
  simp [sigma]

@[simp] theorem rationalPart_sigma (a : CyclotomicInt) :
    rationalPart (sigma a) = rationalPart a := by
  simp [rationalPart, sigma]

@[simp] theorem radicalPart_sigma (a : CyclotomicInt) :
    radicalPart (sigma a) = -radicalPart a := by
  simp only [radicalPart, sigma]
  ring

@[simp] theorem eval_sigma (a : CyclotomicInt) (r : ℝ) :
    eval (sigma a) r = eval a (-r) := by
  apply Complex.ext <;> simp [eval, sigma] <;> ring

/-- Complex conjugation in the same integral coordinate basis. -/
def conjugate (a : CyclotomicInt) : CyclotomicInt := ⟨a.u, -a.x, -a.w, -a.v⟩

@[simp] theorem conjugate_conjugate (a : CyclotomicInt) :
    conjugate (conjugate a) = a := by
  cases a
  simp [conjugate]

theorem sigma_conjugate (a : CyclotomicInt) :
    sigma (conjugate a) = conjugate (sigma a) := by
  rfl

@[simp] theorem eval_conjugate (a : CyclotomicInt) (r : ℝ) :
    eval (conjugate a) r = star (eval a r) := by
  apply Complex.ext <;>
    simp only [eval, conjugate, Complex.star_def, Complex.conj_re, Complex.conj_im,
      Int.cast_neg] <;> ring

end CyclotomicInt

end GRWTSK.QuantumReconstruction.GaloisBridge
