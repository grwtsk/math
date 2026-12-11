/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticFractionProgram
import GRWTSK.FieldTheoryAndPolynomials.QuinticWordCircuit

/-! # Refinement of the fraction instructions by Boolean digit arithmetic -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticBitPrimitives
open QuinticFractionProgram QuinticBinaryArithmetic QuinticWordCircuit

def prodN (b x y : ℕ) := productBits (lanes b) b x y
theorem prodN_eq (b x y : ℕ) (hx : x<2^b) (hy : y<2^b) : prodN b x y=x*y :=
  (productBits_eq b b x y le_rfl hx hy).trans (multiply_correct b x y hx)

def quotN (b x d : ℕ) := (quotientBits (lanes b) b x d).1
theorem quotN_eq (b x d : ℕ) (hx : x<2^b) (hd : 0<d) (hh : d<2^b) : quotN b x d=x/d := by
  rw [quotN,quotientBits_eq b b x d le_rfl hx hd hh,divide_correct b x d hx hd]

def sqrtN (b x : ℕ) := (sqrtBits (lanes b) b x).1
theorem sqrtN_eq (b x : ℕ) (hx : x<2^b) : sqrtN b x=x.sqrt := by
  have hh := hx.trans_le (Nat.pow_le_pow_left (by decide : 2≤4) b)
  rw [sqrtN,sqrtBits_eq b b x hh hx,root_correct b x hh]

def sign (z : ℤ) : Bool := decide (z<0)
def signed (s : Bool) (n : ℕ) : ℤ := if s then -(n:ℤ) else n

theorem signed_abs (z : ℤ) : signed (sign z) z.natAbs=z := by
  by_cases h : z<0
  · simp [sign,signed,h,abs_of_neg h]
  · simp [sign,signed,h,abs_of_nonneg (le_of_not_gt h)]

def prodZ (b : ℕ) (x y : ℤ) := signed (sign x ^^ sign y) (prodN b x.natAbs y.natAbs)

theorem prodZ_eq (b : ℕ) (x y : ℤ) (hx : x.natAbs<2^b) (hy : y.natAbs<2^b) :
    prodZ b x y=x*y := by
  rw [prodZ,prodN_eq _ _ _ hx hy]
  conv_rhs => rw [← signed_abs x,← signed_abs y]
  cases (sign x) <;> cases (sign y) <;> simp [signed]

/-- Signed addition on two magnitude buses. Only one comparison/subtract is
needed after the signs and magnitude order have selected the output sign. -/
def sumZ (w : ℕ) (x y : ℤ) : ℤ :=
  let a := x.natAbs
  let b := y.natAbs
  if sign x = sign y then signed (sign x) (sumWord w a b)
  else
    let t := restore w a b
    if t.1 then signed (sign x) t.2 else signed (sign y) (restore w b a).2

theorem sumZ_eq (w : ℕ) (x y : ℤ) (h : x.natAbs+y.natAbs<2^w) :
    sumZ w x y=x+y := by
  have hx : x.natAbs<2^w := by omega
  have hy : y.natAbs<2^w := by omega
  simp only [sumZ,sumWord_eq _ _ _ hx hy h,restore_eq _ _ _ hx hy,restore_eq _ _ _ hy hx]
  conv_rhs => rw [← signed_abs x,← signed_abs y]
  generalize x.natAbs = n
  generalize y.natAbs = m
  cases (sign x) <;> cases (sign y) <;> by_cases h1 : m≤n <;>
    by_cases h2 : n≤m <;> simp [signed,h1,h2] <;> omega

/-- The positive proof is supplied by the calling width invariant; no
    positivity test executes on the runtime path. -/
def plusBits (b : ℕ) (x y : Fraction) (hx : Fits b x) (hy : Fits b y) : Fraction :=
  ⟨sumZ (lanes b) (prodZ b x.num y.den) (prodZ b y.num x.den),
   prodN b x.den y.den, by rw [prodN_eq _ _ _ hx.2 hy.2]; exact Nat.mul_pos x.positive y.positive⟩
def timesBits (b : ℕ) (x y : Fraction) (hx : Fits b x) (hy : Fits b y) : Fraction :=
  ⟨prodZ b x.num y.num,prodN b x.den y.den,
    by rw [prodN_eq _ _ _ hx.2 hy.2]; exact Nat.mul_pos x.positive y.positive⟩
def floorBits (b : ℕ) (x : Fraction) := quotN b x.num.toNat x.den
def sqrtBitsF (b : ℕ) (x : Fraction) := sqrtN b (floorBits b x)

theorem plusBits_eq (b : ℕ) (x y : Fraction) (hx : Fits b x) (hy : Fits b y) :
    plusBits b x y hx hy=plus x y := by
  have hxn : (x.den:ℤ).natAbs<2^b := hx.2
  have hyn : (y.den:ℤ).natAbs<2^b := hy.2
  have hxy := Nat.mul_le_mul hx.1.le hy.2.le
  have hyx := Nat.mul_le_mul hy.1.le hx.2.le
  have hmag : (x.num*(y.den:ℤ)).natAbs+(y.num*(x.den:ℤ)).natAbs<2^(lanes b) := by
    simp only [Int.natAbs_mul,Int.natAbs_natCast]
    rw [lanes,show 2*b+4=b+b+4 by omega,pow_add,pow_add]
    have hpos : 0<2^b*2^b := by positivity
    omega
  simp only [plusBits,plus,prodZ_eq _ _ _ hx.1 hyn,prodZ_eq _ _ _ hy.1 hxn,
    prodN_eq _ _ _ hx.2 hy.2,sumZ_eq _ _ _ hmag]

theorem timesBits_eq (b : ℕ) (x y : Fraction) (hx : Fits b x) (hy : Fits b y) :
    timesBits b x y hx hy=times x y := by
  simp only [timesBits,times,prodZ_eq _ _ _ hx.1 hy.1,prodN_eq _ _ _ hx.2 hy.2]

theorem toNat_le_abs (z : ℤ) : z.toNat≤z.natAbs := by cases z <;> simp

theorem floorBits_eq (b : ℕ) (x : Fraction) (hx : Fits b x) :
    floorBits b x=floorN x :=
  quotN_eq _ _ _ ((toNat_le_abs _).trans_lt hx.1) x.positive hx.2

theorem sqrtBitsF_eq (b : ℕ) (x : Fraction) (hx : Fits b x) :
    sqrtBitsF b x=(floorN x).sqrt := by
  rw [sqrtBitsF,floorBits_eq b x hx]
  exact sqrtN_eq _ _ ((Nat.div_le_self _ _).trans_lt ((toNat_le_abs _).trans_lt hx.1))

end GRWTSK.FieldTheoryAndPolynomials.QuinticBitPrimitives
