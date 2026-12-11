/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Data.Nat.Size
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Rat.Floor
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-! # Straight-line rational kernels on unreduced signed fractions -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticFractionProgram

structure Fraction where
  num : ℤ
  den : ℕ
  positive : 0 < den
  deriving Repr

def lit (z : ℤ) : Fraction := ⟨z,1,by decide⟩
def input (q : ℚ) : Fraction := ⟨q.num,q.den,q.den_pos⟩
def read (x : Fraction) : ℚ := (x.num:ℚ)/x.den
@[simp] theorem read_lit (z : ℤ) : read (lit z) = z := by simp [read,lit]
@[simp] theorem read_input (q : ℚ) : read (input q)=q := Rat.num_div_den q

def plus (x y : Fraction) : Fraction :=
  ⟨x.num*y.den+y.num*x.den,x.den*y.den,Nat.mul_pos x.positive y.positive⟩
def neg (x : Fraction) : Fraction := ⟨-x.num,x.den,x.positive⟩
def times (x y : Fraction) : Fraction :=
  ⟨x.num*y.num,x.den*y.den,Nat.mul_pos x.positive y.positive⟩
def inv (x : Fraction) : Fraction :=
  if h : x.num = 0 then lit 0 else
    ⟨if x.num < 0 then -(x.den:ℤ) else x.den, x.num.natAbs, Int.natAbs_pos.mpr h⟩
def floorN (x : Fraction) : ℕ := x.num.toNat / x.den
def negTest (x : Fraction) : Bool := decide (x.num < 0)

@[simp] theorem read_plus (x y : Fraction) : read (plus x y) = read x + read y := by
  have hx : (x.den:ℚ) ≠ 0 := by exact_mod_cast x.positive.ne'
  have hy : (y.den:ℚ) ≠ 0 := by exact_mod_cast y.positive.ne'
  simp [read,plus]
  field_simp
@[simp] theorem read_neg (x : Fraction) : read (neg x) = -read x := by simp [read,neg,neg_div]
@[simp] theorem read_times (x y : Fraction) : read (times x y) = read x * read y := by
  simp [read,times,mul_div_mul_comm]
@[simp] theorem read_inv (x : Fraction) : read (inv x) = (read x)⁻¹ := by
  by_cases hz : x.num=0
  · simp [inv,read,hz,lit]
  · unfold inv
    rw [dite_eq_right hz]
    by_cases h : x.num<0
    · have h' : (x.num:ℚ)<0 := by exact_mod_cast h
      simp only [ite_eq_left h,read,Int.cast_neg,Int.cast_natCast,Nat.cast_natAbs,Int.cast_abs,
        abs_of_neg h',inv_div,div_neg,neg_div,neg_neg]
    · have h' : 0≤(x.num:ℚ) := by exact_mod_cast le_of_not_gt h
      simp only [ite_eq_right h,read,Int.cast_natCast,Nat.cast_natAbs,Int.cast_abs,abs_of_nonneg h',inv_div]
theorem floorN_eq (x : Fraction) : floorN x=⌊read x⌋₊ := by
  rcases x with ⟨n,d,hd⟩
  cases n with
  | ofNat k => simp [read,floorN,Rat.natFloor_natCast_div_natCast]
  | negSucc k =>
    have hd' : (0:ℚ)<d := by exact_mod_cast hd
    have hn : ((Int.negSucc k : ℤ):ℚ) / d ≤ 0 :=
      div_nonpos_of_nonpos_of_nonneg (by exact_mod_cast (Int.negSucc_lt_zero k).le) hd'.le
    change 0/d = ⌊((Int.negSucc k : ℤ):ℚ)/d⌋₊
    rw [Nat.zero_div,Nat.floor_of_nonpos hn]
theorem negTest_spec (x : Fraction) : negTest x = true ↔ read x < 0 := by
  have hd : (0:ℚ)<x.den := by exact_mod_cast x.positive
  simp only [negTest,decide_eq_true_eq,read,div_lt_iff₀ hd,zero_mul]
  exact_mod_cast Iff.rfl

inductive Expr
  | var (i : ℕ)
  | const (z : ℤ)
  | neg (a : Expr)
  | inv (a : Expr)
  | floor (a : Expr)
  | sqrtFloor (a : Expr)
  | add (a b : Expr)
  | mul (a b : Expr)
  | ifNeg (a yes no : Expr)
  deriving Inhabited

def Expr.run (ρ : ℕ → Fraction) : Expr → Fraction
  | .var i => ρ i
  | .const z => lit z
  | .neg a => QuinticFractionProgram.neg (a.run ρ)
  | .inv a => QuinticFractionProgram.inv (a.run ρ)
  | .floor a => lit (floorN (a.run ρ))
  | .sqrtFloor a => lit (floorN (a.run ρ)).sqrt
  | .add a b => plus (a.run ρ) (b.run ρ)
  | .mul a b => times (a.run ρ) (b.run ρ)
  | .ifNeg a b c => if negTest (a.run ρ) then b.run ρ else c.run ρ

def Expr.eval (ρ : ℕ → ℚ) : Expr → ℚ
  | .var i => ρ i
  | .const z => z
  | .neg a => -(a.eval ρ)
  | .inv a => (a.eval ρ)⁻¹
  | .floor a => ⌊a.eval ρ⌋₊
  | .sqrtFloor a => (⌊a.eval ρ⌋₊.sqrt:ℕ)
  | .add a b => a.eval ρ + b.eval ρ
  | .mul a b => a.eval ρ * b.eval ρ
  | .ifNeg a b c => if a.eval ρ < 0 then b.eval ρ else c.eval ρ

theorem Expr.correct (a : Expr) (ρ : ℕ → Fraction) :
    read (a.run ρ) = a.eval (fun i => read (ρ i)) := by
  induction a <;> simp_all [Expr.run,Expr.eval,floorN_eq,negTest_spec,apply_ite read]

/-- Width is measured on the actual numerator and denominator stored in memory. -/
def Fits (b : ℕ) (x : Fraction) : Prop := x.num.natAbs < 2^b ∧ x.den < 2^b
theorem Fits.mono {a b : ℕ} {x : Fraction} (h : Fits a x) (hab : a ≤ b) : Fits b x :=
  ⟨h.1.trans_le (Nat.pow_le_pow_right (by decide) hab),h.2.trans_le (Nat.pow_le_pow_right (by decide) hab)⟩

theorem fits_lit (x : ℤ) : Fits (x.natAbs.size+1) (lit x) := by
  constructor
  · exact (Nat.lt_size_self _).trans_le (Nat.pow_le_pow_right (by decide) (Nat.le_succ _))
  · change 1 < 2^(x.natAbs.size+1)
    rw [pow_succ]
    have := Nat.two_pow_pos x.natAbs.size
    omega

private theorem product_lt {a b n m : ℕ} (ha : a<2^n) (hb : b<2^m) : a*b < 2^(n+m) := by
  rw [pow_add]
  exact (Nat.mul_le_mul_right b ha.le).trans_lt (Nat.mul_lt_mul_of_pos_left hb (by positivity))

theorem fits_plus {b c : ℕ} {x y : Fraction} (hx : Fits b x) (hy : Fits c y) :
    Fits (b+c+1) (plus x y) := by
  have h1 := product_lt hx.1 hy.2
  have h2 := product_lt hy.1 hx.2
  rw [Nat.add_comm c b] at h2
  have h3 := product_lt hx.2 hy.2
  constructor
  · apply (Int.natAbs_add_le _ _).trans_lt
    simp only [Int.natAbs_mul,Int.natAbs_natCast,pow_succ]
    omega
  · change x.den*y.den < _
    rw [pow_succ]; omega

theorem fits_times {b c : ℕ} {x y : Fraction} (hx : Fits b x) (hy : Fits c y) :
    Fits (b+c) (times x y) := by
  constructor
  · simpa [times,Int.natAbs_mul] using product_lt hx.1 hy.1
  · exact product_lt hx.2 hy.2

theorem fits_neg {b : ℕ} {x : Fraction} (hx : Fits b x) : Fits b (neg x) := by
  simpa [Fits,neg] using hx

theorem fits_inv {b : ℕ} {x : Fraction} (hx : Fits b x) : Fits b (inv x) := by
  have h1 : 1<2^b := lt_of_le_of_lt x.positive hx.2
  unfold inv
  split
  · exact ⟨by simp [lit],h1⟩
  · split <;> simpa [Fits] using And.intro hx.2 hx.1

private theorem floor_le_num (x : Fraction) : floorN x ≤ x.num.natAbs := by
  apply (Nat.div_le_self _ _).trans
  cases x.num <;> simp

theorem fits_floor {b : ℕ} {x : Fraction} (hx : Fits b x) : Fits b (lit (floorN x)) :=
  ⟨by simpa [lit] using (floor_le_num x).trans_lt hx.1,lt_of_le_of_lt x.positive hx.2⟩

theorem fits_sqrt {b : ℕ} {x : Fraction} (hx : Fits b x) : Fits b (lit (floorN x).sqrt) :=
  ⟨by simpa [lit] using ((Nat.sqrt_le_self _).trans (floor_le_num x)).trans_lt hx.1,
    lt_of_le_of_lt x.positive hx.2⟩

/-- The coefficient depends only on the fixed syntax tree of the kernel. -/
def Expr.factor : Expr → ℕ
  | .var _ => 1
  | .const z => z.natAbs.size+1
  | .neg a | .inv a | .floor a | .sqrtFloor a => a.factor
  | .add a b | .mul a b => a.factor+b.factor+1
  | .ifNeg a b c => a.factor+b.factor+c.factor

theorem Expr.width (a : Expr) (ρ : ℕ → Fraction) (B : ℕ) (hB : 0<B)
    (hin : ∀ i, Fits B (ρ i)) : Fits (a.factor*B) (a.run ρ) := by
  induction a with
  | var i => simpa [factor,run] using hin i
  | const z => exact (fits_lit z).mono (Nat.le_mul_of_pos_right _ hB)
  | neg a ih => exact fits_neg ih
  | inv a ih => exact fits_inv ih
  | floor a ih => exact fits_floor ih
  | sqrtFloor a ih => exact fits_sqrt ih
  | add a b ha hb => apply (fits_plus ha hb).mono; simp [factor,Nat.add_mul]; omega
  | mul a b ha hb => apply (fits_times ha hb).mono; simp [factor,Nat.add_mul]
  | ifNeg a b c ha hb hc =>
    simp only [run]
    split
    · apply hb.mono; simp [factor,Nat.add_mul]; omega
    · apply hc.mono; simp [factor,Nat.add_mul]

end GRWTSK.FieldTheoryAndPolynomials.QuinticFractionProgram
