/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticBinaryArithmetic

/-! # Boolean implementations of the arithmetic digit rows

A register is interpreted by its unsigned value. Encoding a register, reading a
bit, shifting and padding are port wiring in this circuit model. The arithmetic
outputs below are evaluations of ripple gates and bit multiplexers.
-/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticWordCircuit
open QuinticBinaryArithmetic

def sumWord (w x y : ℕ) : ℕ := value (ripple (digits x w) (digits y w) false).1
def muxWord (w : ℕ) (c : Bool) (x y : ℕ) : ℕ :=
  value (muxBits c (digits x w) (digits y w))

theorem sumWord_eq (w x y : ℕ) (hx : x<2^w) (hy : y<2^w) (hs : x+y<2^w) :
    sumWord w x y=x+y := by
  have h := ripple_correct (digits x w) (digits y w) (by simp [digits_len]) false
  simp only [digits_len,digits_value _ _ hx,digits_value _ _ hy,Bool.toNat_false,Nat.add_zero] at h
  unfold sumWord
  cases hc : (ripple (digits x w) (digits y w) false).2 <;> simp [hc] at h <;> omega

theorem muxWord_eq (w : ℕ) (c : Bool) (x y : ℕ) (hx : x<2^w) (hy : y<2^w) :
    muxWord w c x y = if c then x else y := by
  unfold muxWord
  rw [muxBits_correct _ _ _ (by simp [digits_len])]
  cases c <;> simp [digits_value _ _ hx,digits_value _ _ hy]

/-- Compare and conditionally subtract in one pass. The carry is the quotient bit. -/
def restore (w v d : ℕ) : Bool × ℕ :=
  let xs := digits v w
  let ys := digits d w
  let out := ripple xs (ys.map (!·)) true
  (out.2,value (muxBits out.2 out.1 xs))

theorem restore_eq (w v d : ℕ) (hv : v<2^w) (hd : d<2^w) :
    restore w v d = if d≤v then (true,v-d) else (false,v) := by
  let xs := digits v w
  let ys := digits d w
  let out := ripple xs (ys.map (!·)) true
  have leq : xs.length=ys.length := by simp [xs,ys,digits_len]
  have he := subtract_compare xs ys leq
  change (out.2=true ↔ value ys ≤ value xs) ∧ (value ys ≤ value xs → value out.1=value xs-value ys) at he
  have hx : value xs=v := digits_value _ _ hv
  have hy : value ys=d := digits_value _ _ hd
  rw [hx,hy] at he
  have hl : out.1.length=xs.length := ripple_len _ _ (by simpa using leq) true
  change (out.2,value (muxBits out.2 out.1 xs))=_
  rw [muxBits_correct _ _ _ hl]
  by_cases h : d≤v
  · simp [h,he.1.mpr h,he.2 h]
  · have hf : out.2=false := by cases hc : out.2 <;> simp_all
    simp [h,hf,hx]

def productBits (w : ℕ) : ℕ → ℕ → ℕ → ℕ
  | 0,_,_ => 0
  | k+1,x,y => sumWord w (2*productBits w k (x/2) y) (muxWord w (decide (x%2=1)) y 0)

theorem productBits_eq (b k x y : ℕ) (hk : k≤b) (hx : x<2^k) (hy : y<2^b) :
    productBits (lanes b) k x y=multiply k x y := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih =>
    have hx' := (Nat.div_lt_iff_lt_mul (by decide : 0<2)).mpr (by simpa [pow_succ] using hx)
    have hp := product_fits b (k+1) x y hk hx hy
    have hby : 2^b ≤ 2^(lanes b) := Nat.pow_le_pow_right (by decide) (by simp [lanes]; omega)
    rw [productBits,ih _ (by omega) hx',muxWord_eq _ _ _ _ (hy.trans_le hby) (by positivity)]
    simp only [decide_eq_true_eq]
    rw [multiply] at hp ⊢
    exact sumWord_eq _ _ _ (by omega) (by split <;> omega) hp

def quotientBits (w : ℕ) : ℕ → ℕ → ℕ → ℕ × ℕ
  | 0,_,_ => (0,0)
  | k+1,x,d =>
    let (q,r) := quotientBits w k (x/2) d
    let (b,r') := restore w (2*r+x%2) d
    (2*q+b.toNat,r')

theorem quotientBits_eq (b k x d : ℕ) (hk : k≤b) (hx : x<2^k) (hd : 0<d) (hdb : d<2^b) :
    quotientBits (lanes b) k x d=divide k x d := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih =>
    have hx' := (Nat.div_lt_iff_lt_mul (by decide : 0<2)).mpr (by simpa [pow_succ] using hx)
    have hk' : k≤b := by omega
    have hv := (division_registers b k (x/2) d hk' hx' hd hdb).2
    have hby : 2^b ≤ 2^(lanes b) := Nat.pow_le_pow_right (by decide) (by simp [lanes]; omega)
    have hh := restore_eq (lanes b) (2*(divide k (x/2) d).2+x%2) d (by omega) (hdb.trans_le hby)
    simp only [quotientBits,ih _ hk' hx',divide]
    split <;> rename_i h <;> simp [hh,h]

def sqrtBits (w : ℕ) : ℕ → ℕ → ℕ × ℕ
  | 0,_ => (0,0)
  | k+1,x =>
    let (q,r) := sqrtBits w k (x/4)
    let (b,r') := restore w (4*r+x%4) (4*q+1)
    (2*q+b.toNat,r')

theorem sqrtBits_eq (b k x : ℕ) (hx : x<4^k) (hb : x<2^b) :
    sqrtBits (lanes b) k x=root k x := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih =>
    have hx' := (Nat.div_lt_iff_lt_mul (by decide : 0<4)).mpr (by simpa [pow_succ] using hx)
    have hb' := (Nat.div_le_self x 4).trans_lt hb
    obtain ⟨ht,hv⟩ := root_registers b k (x/4) hx' hb'
    have hh := restore_eq (lanes b) (4*(root k (x/4)).2+x%4) (4*(root k (x/4)).1+1) (by omega) ht
    simp only [sqrtBits,ih _ hx' hb',root]
    split <;> rename_i h <;> simp [hh,h]

end GRWTSK.FieldTheoryAndPolynomials.QuinticWordCircuit
