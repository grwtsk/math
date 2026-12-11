/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Data.Nat.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-! # Binary digit recurrences used by fixed-width arithmetic

Inputs to the recurrences are most-significant digit first, represented by their
prefixes. The register semantics are natural numbers. Quotient and square root
use one compare/subtract per digit; square root consumes pairs of input bits.
-/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticBinaryArithmetic

/-- Little-endian wires. A full adder uses two XOR, two AND and one OR gate. -/
def ripple : List Bool → List Bool → Bool → List Bool × Bool
  | a::as, b::bs, c =>
    let h := a ^^ b
    let tail := ripple as bs ((a && b) || (h && c))
    ((h ^^ c)::tail.1,tail.2)
  | _,_,c => ([],c)

def value : List Bool → ℕ
  | [] => 0
  | b::bs => b.toNat + 2*value bs

theorem fullAdder (a b c : Bool) :
    (a ^^ b ^^ c).toNat + 2*((a && b) || ((a ^^ b) && c)).toNat =
      a.toNat+b.toNat+c.toNat := by decide +revert

theorem ripple_correct (xs ys : List Bool) (h : xs.length = ys.length) (c : Bool) :
    value (ripple xs ys c).1 + 2^xs.length * (ripple xs ys c).2.toNat =
      value xs + value ys + c.toNat := by
  induction xs generalizing ys c with
  | nil => cases ys <;> simp_all [ripple,value]
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      have ht := ih ys (by simpa using h) ((x && y) || ((x ^^ y) && c))
      simp only [ripple, value, List.length_cons, pow_succ]
      linarith [fullAdder x y c]

theorem ripple_len (xs ys : List Bool) (h : xs.length = ys.length) (c : Bool) :
    (ripple xs ys c).1.length = xs.length := by
  induction xs generalizing ys c with
  | nil => cases ys <;> simp [ripple]
  | cons a as ih =>
    cases ys with
    | nil => simp at h
    | cons b bs => exact congrArg Nat.succ (ih bs (by simpa using h) _)

/-- A fixed-width pass has exactly one full-adder cell per bit. -/
def rippleGates : List Bool → List Bool → ℕ
  | _::as,_::bs => 5+rippleGates as bs
  | _,_ => 0

theorem ripple_gate_count (xs ys : List Bool) (h : xs.length=ys.length) :
    rippleGates xs ys = 5*xs.length := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp [rippleGates]
  | cons a as ih => cases ys <;> simp_all [rippleGates,Nat.mul_add,Nat.add_comm]

def digits (x : ℕ) : ℕ → List Bool
  | 0 => []
  | n+1 => decide (x%2=1) :: digits (x/2) n

theorem digits_len (x n : ℕ) : (digits x n).length=n := by
  induction n generalizing x <;> simp_all [digits]

theorem digits_value (x n : ℕ) (h : x<2^n) : value (digits x n) = x := by
  induction n generalizing x with
  | zero => simp_all [digits,value]
  | succ n ih =>
    have h' : x/2 < 2^n := (Nat.div_lt_iff_lt_mul (by decide)).mpr (by simpa [pow_succ] using h)
    simp only [digits,value,ih _ h']
    by_cases hm : x%2=1 <;> simp [hm] <;> omega

theorem value_lt (xs : List Bool) : value xs < 2^xs.length := by
  induction xs with
  | nil => decide
  | cons b bs ih => cases b <;> simp_all [value,pow_succ] <;> omega

theorem not_value (xs : List Bool) :
    value (xs.map (!·)) + value xs + 1 = 2^xs.length := by
  induction xs with
  | nil => decide
  | cons b bs ih => cases b <;> simp_all [value,pow_succ] <;> omega

/-- The carry wire compares inputs; the low word gives their difference when ordered. -/
theorem subtract_compare (xs ys : List Bool) (hlen : xs.length=ys.length) :
    let out := ripple xs (ys.map (!·)) true
    (out.2=true ↔ value ys ≤ value xs) ∧
      (value ys ≤ value xs → value out.1 = value xs - value ys) := by
  let out := ripple xs (ys.map (!·)) true
  have len : xs.length=(ys.map (!·)).length := by simpa using hlen
  have h := ripple_correct xs _ len true
  change value out.1 + 2^xs.length*out.2.toNat = _ at h
  have hlt := value_lt out.1
  have hout : out.1.length=xs.length := ripple_len xs _ len true
  rw [hout] at hlt
  have hn := not_value ys
  rw [← hlen] at hn
  change (out.2=true ↔ value ys ≤ value xs) ∧ (value ys ≤ value xs → value out.1=value xs-value ys)
  cases hc : out.2 <;> simp [hc] at h ⊢ <;> omega

/-- Shift and add, consuming one bit of the multiplicand per iteration. -/
def multiply : ℕ → ℕ → ℕ → ℕ
  | 0,_,_ => 0
  | w+1,x,y => 2*multiply w (x/2) y + (if x%2=1 then y else 0)

theorem multiply_correct (w x y : ℕ) (hx : x<2^w) : multiply w x y=x*y := by
  induction w generalizing x with
  | zero => have := Nat.eq_zero_of_le_zero (show x≤0 by simpa using hx); simp [this,multiply]
  | succ w ih =>
    rw [multiply, ih _ ((Nat.div_lt_iff_lt_mul (by decide)).mpr (by simpa [pow_succ] using hx))]
    have h := Nat.mod_add_div x 2
    by_cases b : x%2=1
    · rw [ite_eq_left b]
      rw [b] at h
      nlinarith only [congrArg (· * y) h]
    · have h0 : x%2=0 := by omega
      rw [ite_eq_right b]
      rw [h0] at h
      nlinarith only [congrArg (· * y) h]

/-- Restoring division. The second register holds the remainder. -/
def divide : ℕ → ℕ → ℕ → ℕ × ℕ
  | 0,_,_ => (0,0)
  | w+1,x,d =>
    let (q,r) := divide w (x/2) d
    let v := 2*r+x%2
    if d≤v then (2*q+1,v-d) else (2*q,v)

theorem divide_spec (w x d : ℕ) (hx : x<2^w) (hd : 0<d) :
    (divide w x d).1*d + (divide w x d).2=x ∧ (divide w x d).2<d := by
  induction w generalizing x with
  | zero =>
    have : x=0 := by simpa using hx
    subst x
    simp [divide,hd]
  | succ w ih =>
    have hi := ih (x/2) ((Nat.div_lt_iff_lt_mul (by decide)).mpr (by simpa [pow_succ] using hx))
    obtain ⟨hq,hr⟩ := hi
    simp only [divide]
    split <;> rename_i hc <;> simp only [Nat.add_mul,Nat.one_mul,Nat.mul_assoc] <;> omega

theorem divide_correct (w x d : ℕ) (hx : x<2^w) (hd : 0<d) :
    (divide w x d).1 = x/d := by
  obtain ⟨he,hr⟩ := divide_spec w x d hx hd
  apply (Nat.div_eq_of_lt_le _ _).symm
  · omega
  · rw [Nat.add_mul]; omega

/-- Restoring square root, with root and remainder registers. -/
def root : ℕ → ℕ → ℕ × ℕ
  | 0,_ => (0,0)
  | w+1,x =>
    let (q,r) := root w (x/4)
    let v := 4*r+x%4
    let trial := 4*q+1
    if trial ≤ v then (2*q+1,v-trial) else (2*q,v)

theorem root_spec (w x : ℕ) (hx : x<4^w) :
    (root w x).1^2 + (root w x).2=x ∧ (root w x).2≤2*(root w x).1 := by
  induction w generalizing x with
  | zero =>
    have : x=0 := by simpa using hx
    subst x
    simp [root]
  | succ w ih =>
    have hi := ih (x/4) ((Nat.div_lt_iff_lt_mul (by decide)).mpr (by simpa [pow_succ] using hx))
    obtain ⟨hq,hr⟩ := hi
    have hrange := Nat.mod_lt x (by decide : 0<4)
    have hid := Nat.mod_add_div x 4
    simp only [root]
    split <;> rename_i hc
    · simp only
      have hsub := Nat.sub_add_cancel hc
      constructor <;> nlinarith
    · simp only
      constructor <;> nlinarith

theorem root_correct (w x : ℕ) (hx : x<4^w) : (root w x).1=x.sqrt := by
  obtain ⟨he,hr⟩ := root_spec w x hx
  calc
    _ = ((root w x).1^2 + (root w x).2).sqrt := (Nat.sqrt_add_eq' _ (by omega)).symm
    _ = x.sqrt := congrArg Nat.sqrt he

/-- A schedule counts one-bit gates and uses fixed wiring for digit shifts.
    mux is three gates per bit plus one shared inversion; complement is one per bit. -/
def muxGates (w : ℕ) := 3*w+1
def addGates (w : ℕ) := 5*w
def compareSubGates (w : ℕ) := w+addGates w

def muxBits (c : Bool) (xs ys : List Bool) : List Bool :=
  List.zipWith (fun a b => (c && a) || (!c && b)) xs ys

theorem muxBits_correct (c : Bool) (xs ys : List Bool) (h : xs.length=ys.length) :
    muxBits c xs ys=if c then xs else ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp_all [muxBits]
  | cons a as ih =>
    cases ys with
    | nil => simp at h
    | cons b bs =>
      have ht := ih bs (by simpa using h)
      cases c <;> simp_all [muxBits,List.zipWith]

inductive DigitTask | product | quotient | squareRoot deriving DecidableEq, Repr
/-- The two extra high bits hold carry and the root trial. Wires are padded to
    twice the operand width plus four. A long product uses the full product bus. -/
def lanes (b : ℕ) := 2*b+4
def cell (t : DigitTask) (b : ℕ) : ℕ :=
  match t with
  | .product => muxGates (lanes b)+addGates (lanes b)
  | .quotient | .squareRoot => compareSubGates (lanes b)+muxGates (lanes b)

def chargeRows (t : DigitTask) (b : ℕ) : ℕ → ℕ
  | 0 => 0
  | k+1 => chargeRows t b k+cell t b

theorem chargeRows_eq (t : DigitTask) (b k : ℕ) : chargeRows t b k=k*cell t b := by
  induction k with
  | zero => simp [chargeRows]
  | succ k ih => simp [chargeRows,ih,Nat.succ_mul]

theorem digit_cost (t : DigitTask) (b : ℕ) : chargeRows t b b ≤ 40*(b+1)^2 := by
  cases t <;> simp [chargeRows_eq,cell,lanes,muxGates,addGates,compareSubGates] <;> nlinarith

/-- At every multiplication call the bus holds the product without wraparound. -/
theorem product_fits (b k x y : ℕ) (hk : k≤b) (hx : x<2^k) (hy : y<2^b) :
    multiply k x y < 2^(lanes b) := by
  rw [multiply_correct k x y hx]
  have hx' := hx.trans_le (Nat.pow_le_pow_right (by decide) hk : 2^k ≤ 2^b)
  have hxy : x*y < 2^b * 2^b := by nlinarith
  apply hxy.trans_le
  rw [← pow_add]
  exact Nat.pow_le_pow_right (by decide) (by simp [lanes]; omega)

theorem division_registers (b k x d : ℕ) (hk : k≤b) (hx : x<2^k)
    (hd : 0<d) (hdb : d<2^b) :
    (divide k x d).1 < 2^(lanes b) ∧ 2*(divide k x d).2+1 < 2^(lanes b) := by
  obtain ⟨_,hr⟩ := divide_spec k x d hx hd
  have hpow : 2^(b+2) ≤ 2^(lanes b) := Nat.pow_le_pow_right (by decide) (by simp [lanes]; omega)
  rw [pow_add] at hpow
  have hx' := hx.trans_le (Nat.pow_le_pow_right (by decide) hk : 2^k≤2^b)
  rw [divide_correct k x d hx hd]
  have hdiv := Nat.div_le_self x d
  omega

theorem root_registers (b k x : ℕ) (hx : x<4^k) (hlt : x<2^b) :
    4*(root k x).1+1 < 2^(lanes b) ∧ 4*(root k x).2+3 < 2^(lanes b) := by
  obtain ⟨he,hr⟩ := root_spec k x hx
  have hq : (root k x).1≤x := by rw [root_correct k x hx]; exact Nat.sqrt_le_self _
  have hpow : 2^(b+4) ≤ 2^(lanes b) := Nat.pow_le_pow_right (by decide) (by simp [lanes]; omega)
  rw [pow_add] at hpow
  omega

end GRWTSK.FieldTheoryAndPolynomials.QuinticBinaryArithmetic
