/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticWordCircuit

/-! # Gate-level metering of the unsigned word primitives

Each gate contributes one to the writer counter. Register and bit selection by
a static port index are wires. The circuit counts both branches of a multiplexer.
-/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticGateModel
open QuinticBinaryArithmetic QuinticWordCircuit

structure Run (α : Type) where
  val : α
  count : ℕ

instance : Monad Run where
  pure x := ⟨x,0⟩
  bind x f := let y := f x.val; ⟨y.val,x.count+y.count⟩

def xor (a b : Bool) : Run Bool := ⟨a ^^ b,1⟩
def land (a b : Bool) : Run Bool := ⟨a && b,1⟩
def lor (a b : Bool) : Run Bool := ⟨a || b,1⟩
def invGate (a : Bool) : Run Bool := ⟨!a,1⟩

def full (a b c : Bool) : Run (Bool × Bool) := do
  let h ← xor a b
  let s ← xor h c
  let k ← land a b
  let l ← land h c
  let carry ← lor k l
  return (s,carry)

def addBus : List Bool → List Bool → Bool → Run (List Bool × Bool)
  | a::xs,b::ys,c => do
    let (s,carry) ← full a b c
    let (tail,out) ← addBus xs ys carry
    return (s::tail,out)
  | _,_,c => pure ([],c)

theorem addBus_spec (xs ys : List Bool) (c : Bool) (h : xs.length=ys.length) :
    (addBus xs ys c).val=ripple xs ys c ∧ (addBus xs ys c).count=addGates xs.length := by
  induction xs generalizing ys c with
  | nil => cases ys <;> simp_all [addBus,ripple,addGates]; exact ⟨rfl,rfl⟩
  | cons a xs ih =>
    cases ys with
    | nil => simp at h
    | cons b ys =>
      obtain ⟨hv,hc⟩ := ih ys ((a && b) || ((a ^^ b) && c)) (by simpa using h)
      let z := (a && b) || ((a ^^ b) && c)
      constructor
      · change ((a ^^ b ^^ c)::(addBus xs ys z).val.1,(addBus xs ys z).val.2)=_
        rw [show (addBus xs ys z).val=ripple xs ys z from hv]
        rfl
      · change 5+((addBus xs ys z).count+0)=5*(xs.length+1)
        rw [show (addBus xs ys z).count=5*xs.length from hc]
        omega

def selectTail (c nc : Bool) : List Bool → List Bool → Run (List Bool)
  | x::xs,y::ys => do
    let a ← land c x
    let b ← land nc y
    let bit ← lor a b
    let rest ← selectTail c nc xs ys
    return bit::rest
  | _,_ => pure []

def muxBus (c : Bool) (xs ys : List Bool) : Run (List Bool) := do
  let nc ← invGate c
  selectTail c nc xs ys

theorem muxBus_spec (xs ys : List Bool) (c : Bool) (h : xs.length=ys.length) :
    (muxBus c xs ys).val=muxBits c xs ys ∧ (muxBus c xs ys).count=muxGates xs.length := by
  have aux (xs ys : List Bool) (h : xs.length=ys.length) :
      (selectTail c (!c) xs ys).val=muxBits c xs ys ∧
      (selectTail c (!c) xs ys).count=3*xs.length := by
    induction xs generalizing ys with
    | nil => cases ys <;> simp_all [selectTail,muxBits]; exact ⟨rfl,rfl⟩
    | cons x xs ih =>
      cases ys with
      | nil => simp at h
      | cons y ys =>
        obtain ⟨hv,hc⟩ := ih ys (by simpa using h)
        constructor
        · change ((c && x || !c && y)::(selectTail c (!c) xs ys).val)=_
          rw [hv]; rfl
        · change 1+(1+(1+((selectTail c (!c) xs ys).count+0)))=3*(xs.length+1)
          rw [hc]; omega
  obtain ⟨hv,hc⟩ := aux xs ys h
  exact ⟨hv,show 1+(selectTail c (!c) xs ys).count=muxGates xs.length from by rw [hc]; unfold muxGates; omega⟩

def flipBus : List Bool → Run (List Bool)
  | [] => pure []
  | x::xs => do
    let h ← invGate x
    let rest ← flipBus xs
    return h::rest

theorem flipBus_spec (xs : List Bool) :
    (flipBus xs).val=xs.map (!·) ∧ (flipBus xs).count=xs.length := by
  induction xs with
  | nil => exact ⟨rfl,rfl⟩
  | cons x xs ih =>
    change ((!x) :: (flipBus xs).val)=_ ∧ 1+((flipBus xs).count+0)=_
    simp [ih,Nat.add_comm]

def restoreBus (w x d : ℕ) : Run (Bool×ℕ) := do
  let xs := digits x w
  let ys ← flipBus (digits d w)
  let out ← addBus xs ys true
  let rest ← muxBus out.2 out.1 xs
  return (out.2,value rest)

theorem restoreBus_spec (w x d : ℕ) :
    (restoreBus w x d).val=restore w x d ∧
    (restoreBus w x d).count=compareSubGates w+muxGates w := by
  let xs := digits x w
  let ys := digits d w
  obtain ⟨fv,fc⟩ := flipBus_spec ys
  have he : xs.length=(flipBus ys).val.length := by simp [fv,xs,ys,digits_len]
  obtain ⟨av,ac⟩ := addBus_spec xs (flipBus ys).val true he
  have al : (addBus xs (flipBus ys).val true).val.1.length=xs.length := by rw [av,ripple_len _ _ he]
  obtain ⟨mv,mc⟩ := muxBus_spec _ xs (addBus xs (flipBus ys).val true).val.2 al
  let out := (addBus xs (flipBus ys).val true).val
  constructor
  · change (out.2,value (muxBus out.2 out.1 xs).val) = _
    rw [show (muxBus out.2 out.1 xs).val=muxBits out.2 out.1 xs from mv]
    dsimp only [out]; rw [av,fv]; rfl
  · change (flipBus ys).count+((addBus xs (flipBus ys).val true).count+((muxBus out.2 out.1 xs).count+0))=_
    rw [show (muxBus out.2 out.1 xs).count=muxGates out.1.length from mc,show out.1.length=xs.length from al,ac,fc]
    simp [xs,ys,digits_len,compareSubGates,Nat.add_assoc]

/-- One selected addend, one ripple addition; the factor of two is a static shift. -/
def productRow (w u y : ℕ) (bit : Bool) : Run ℕ := do
  let addend ← muxBus bit (digits y w) (digits 0 w)
  let out ← addBus (digits u w) addend false
  return value out.1

theorem productRow_spec (w u y : ℕ) (bit : Bool) :
    (productRow w u y bit).val = sumWord w u (muxWord w bit y 0) ∧
    (productRow w u y bit).count=muxGates w+addGates w := by
  let r := muxBus bit (digits y w) (digits 0 w)
  obtain ⟨mv,mc⟩ := muxBus_spec (digits y w) (digits 0 w) bit (by simp [digits_len])
  have hm : r.val = if bit then digits y w else digits 0 w := by
    rw [show r.val=_ from mv,muxBits_correct _ _ _ (by simp [digits_len])]
  have hr : r.val.length=w := by rw [hm]; split <;> exact digits_len _ _
  obtain ⟨av,ac⟩ := addBus_spec (digits u w) r.val false (by rw [digits_len,hr])
  have rewire : digits (muxWord w bit y 0) w=r.val := by
    have roundtrip (xs : List Bool) : digits (value xs) xs.length=xs := by
      induction xs with
      | nil => rfl
      | cons a xs ih =>
        have hdiv : (1+2*value xs)/2=value xs := by omega
        cases a <;> simp [digits,value,ih,hdiv]
    rw [show muxWord w bit y 0=value r.val from congrArg value mv.symm,← hr,roundtrip]
  constructor
  · change value (addBus (digits u w) r.val false).val.1=_
    rw [av,sumWord,rewire]
  · change r.count+((addBus (digits u w) r.val false).count+0)=_
    rw [ac,show r.count=muxGates (digits y w).length from mc,digits_len,digits_len,Nat.add_zero]

attribute [local irreducible] productRow restoreBus

def productRun (b : ℕ) : ℕ → ℕ → ℕ → Run ℕ
  | 0,_,_ => pure 0
  | k+1,x,y => do
    let z ← productRun b k (x/2) y
    productRow (lanes b) (2*z) y (decide (x%2=1))

theorem productRun_spec (b k x y : ℕ) :
    (productRun b k x y).val=productBits (lanes b) k x y ∧
    (productRun b k x y).count=chargeRows .product b k := by
  induction k generalizing x with
  | zero => exact ⟨rfl,rfl⟩
  | succ k ih =>
    let q := productRun b k (x/2) y
    have h := ih (x/2)
    have hp := productRow_spec (lanes b) (2*q.val) y (decide (x%2=1))
    constructor
    · change (productRow (lanes b) (2*q.val) y (decide (x%2=1))).val=_
      rw [hp.1,show q.val=_ from h.1]; rfl
    · change q.count+(productRow (lanes b) (2*q.val) y (decide (x%2=1))).count=_
      rw [hp.2,show q.count=_ from h.2]; rfl

def divisionRun (b : ℕ) : ℕ → ℕ → ℕ → Run (ℕ × ℕ)
  | 0,_,_ => pure (0,0)
  | k+1,x,d => do
    let q ← divisionRun b k (x/2) d
    let t ← restoreBus (lanes b) (2*q.2+x%2) d
    return (2*q.1+t.1.toNat,t.2)

def rootRun (b : ℕ) : ℕ → ℕ → Run (ℕ × ℕ)
  | 0,_ => pure (0,0)
  | k+1,x => do
    let q ← rootRun b k (x/4)
    let t ← restoreBus (lanes b) (4*q.2+x%4) (4*q.1+1)
    return (2*q.1+t.1.toNat,t.2)

theorem divisionRun_spec (b k x d : ℕ) :
    (divisionRun b k x d).val=quotientBits (lanes b) k x d ∧
    (divisionRun b k x d).count=chargeRows .quotient b k := by
  induction k generalizing x with
  | zero => exact ⟨rfl,rfl⟩
  | succ k ih =>
    let q := divisionRun b k (x/2) d
    have h := ih (x/2)
    let v := 2*q.val.2+x%2
    have hr := restoreBus_spec (lanes b) v d
    constructor
    · change (2*q.val.1+(restoreBus (lanes b) v d).val.1.toNat,(restoreBus (lanes b) v d).val.2)=_
      rw [hr.1]; dsimp only [v]; rw [show q.val=_ from h.1]; rfl
    · change q.count+((restoreBus (lanes b) v d).count+0)=_
      rw [hr.2,show q.count=_ from h.2,Nat.add_zero]; rfl

theorem rootRun_spec (b k x : ℕ) :
    (rootRun b k x).val=sqrtBits (lanes b) k x ∧
    (rootRun b k x).count=chargeRows .squareRoot b k := by
  induction k generalizing x with
  | zero => exact ⟨rfl,rfl⟩
  | succ k ih =>
    let q := rootRun b k (x/4)
    have h := ih (x/4)
    let v := 4*q.val.2+x%4
    let d := 4*q.val.1+1
    have hr := restoreBus_spec (lanes b) v d
    constructor
    · change (2*q.val.1+(restoreBus (lanes b) v d).val.1.toNat,(restoreBus (lanes b) v d).val.2)=_
      rw [hr.1]; dsimp only [v,d]; rw [show q.val=_ from h.1]; rfl
    · change q.count+((restoreBus (lanes b) v d).count+0)=_
      rw [hr.2,show q.count=_ from h.2,Nat.add_zero]; rfl

end GRWTSK.FieldTheoryAndPolynomials.QuinticGateModel
