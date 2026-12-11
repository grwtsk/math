/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticInstructionBudget

/-! # Gate realizations for the fraction instructions

Register ports carry a sign, magnitude, and positive denominator. Construction
of a signed value from its two ports and static shifts are wiring. Conditional
routing of whole fractions can be charged to the explicitly sized transfer bus.
-/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticFractionGates
open QuinticGateModel QuinticBitPrimitives QuinticFractionProgram QuinticKernelCost
open QuinticInstructionBudget QuinticBinaryArithmetic

def signedProduct (b : ℕ) (x y : ℤ) : Run ℤ :=
  let s := QuinticGateModel.xor (sign x) (sign y)
  let n := productRun b b x.natAbs y.natAbs
  ⟨signed s.val n.val,s.count+n.count⟩

theorem signedProduct_spec (b : ℕ) (x y : ℤ) (hx : x.natAbs<2^b) (hy : y.natAbs<2^b) :
    (signedProduct b x y).val=x*y ∧ (signedProduct b x y).count=1+chargeRows .product b b := by
  obtain ⟨hv,hc⟩ := productRun_spec b b x.natAbs y.natAbs
  constructor
  · change signed (sign x ^^ sign y) (productRun b b x.natAbs y.natAbs).val=_
    rw [hv]; exact prodZ_eq _ _ _ hx hy
  · change 1+(productRun b b x.natAbs y.natAbs).count=_
    rw [hc]

def addProgram (b : ℕ) (x y : Fraction) : Run (ℤ×ℕ) :=
  let u := signedProduct b x.num y.den
  let v := signedProduct b y.num x.den
  let d := productRun b b x.den y.den
  let a := signedAddRun (lanes b) u.val v.val
  ⟨(a.val,d.val),u.count+v.count+d.count+a.count⟩

def mulProgram (b : ℕ) (x y : Fraction) : Run (ℤ×ℕ) :=
  let u := signedProduct b x.num y.num
  let d := productRun b b x.den y.den
  ⟨(u.val,d.val),u.count+d.count⟩

def ports (x : Fraction) : ℤ×ℕ := (x.num,x.den)

theorem addProgram_spec (b : ℕ) (x y : Fraction) (hx : Fits b x) (hy : Fits b y) :
    (addProgram b x y).val=ports (plus x y) ∧ (addProgram b x y).count ≤ instructionCost .sum b := by
  obtain ⟨uv,uc⟩ := signedProduct_spec b x.num y.den hx.1 hy.2
  obtain ⟨vv,vc⟩ := signedProduct_spec b y.num x.den hy.1 hx.2
  obtain ⟨dv,dc⟩ := productRun_spec b b x.den y.den
  obtain ⟨av,ac⟩ := signedAddRun_spec (lanes b) (signedProduct b x.num y.den).val (signedProduct b y.num x.den).val
  constructor
  · change ((signedAddRun _ _ _).val,(productRun b b x.den y.den).val)=_
    rw [av,uv,vv,dv]
    have h := congrArg ports (plusBits_eq b x y hx hy)
    simpa only [ports,plusBits,prodZ_eq b x.num y.den hx.1 hy.2,prodZ_eq b y.num x.den hy.1 hx.2,prodN] using h
  · change (signedProduct b _ _).count+(signedProduct b _ _).count+(productRun b b _ _).count+_≤_
    rw [uc,vc,dc]
    simp only [instructionCost]
    omega

theorem mulProgram_spec (b : ℕ) (x y : Fraction) (hx : Fits b x) (hy : Fits b y) :
    (mulProgram b x y).val=ports (times x y) ∧ (mulProgram b x y).count ≤ instructionCost .product b := by
  obtain ⟨uv,uc⟩ := signedProduct_spec b x.num y.num hx.1 hy.1
  obtain ⟨dv,dc⟩ := productRun_spec b b x.den y.den
  constructor
  · change ((signedProduct b _ _).val,(productRun b b _ _).val)=_
    rw [uv,dv]; exact congrArg (fun n : ℕ => (x.num*y.num,n)) (prodN_eq b x.den y.den hx.2 hy.2)
  · change (signedProduct b _ _).count+(productRun b b _ _).count≤_
    rw [uc,dc]; simp only [instructionCost]; omega

def chooseWord (w : ℕ) (c : Bool) (x y : ℕ) : Run ℕ :=
  let r := muxBus c (digits x w) (digits y w)
  ⟨value r.val,r.count⟩

theorem chooseWord_spec (w : ℕ) (c : Bool) (x y : ℕ) (hx : x<2^w) (hy : y<2^w) :
    (chooseWord w c x y).val=(if c then x else y) ∧ (chooseWord w c x y).count=muxGates w := by
  obtain ⟨hv,hc⟩ := muxBus_spec (digits x w) (digits y w) c (by simp [digits_len])
  constructor
  · change value (muxBus c _ _).val=_
    rw [hv]; exact QuinticWordCircuit.muxWord_eq w c x y hx hy
  · simpa only [chooseWord,digits_len] using hc

def selectPorts (b : ℕ) (c : Bool) (x y : ℤ×ℕ) : Run (ℤ×ℕ) :=
  let a := chooseWord b c x.1.natAbs y.1.natAbs
  let d := chooseWord b c x.2 y.2
  let s := muxBus c [sign x.1] [sign y.1]
  ⟨(signed (s.val.headD false) a.val,d.val),a.count+d.count+s.count⟩

theorem selectPorts_spec (b : ℕ) (c : Bool) (x y : ℤ×ℕ) (hx : x.1.natAbs<2^b) (hy : y.1.natAbs<2^b)
    (hd : x.2<2^b) (he : y.2<2^b) :
    (selectPorts b c x y).val=(if c then x else y) ∧
    (selectPorts b c x y).count=2*muxGates b+muxGates 1 := by
  obtain ⟨av,ac⟩ := chooseWord_spec b c x.1.natAbs y.1.natAbs hx hy
  obtain ⟨dv,dc⟩ := chooseWord_spec b c x.2 y.2 hd he
  obtain ⟨sv,sc⟩ := muxBus_spec [sign x.1] [sign y.1] c rfl
  constructor
  · change (signed (List.headD _ false) _,_) = _
    rw [av,dv,sv,muxBits_correct c [sign x.1] [sign y.1] rfl]
    cases c <;> simp [signed_abs]
  · change (chooseWord b c _ _).count+(chooseWord b c _ _).count+(muxBus c _ _).count=_
    rw [ac,dc,sc]; change muxGates b+muxGates b+muxGates 1=_; omega

def reciprocal (b : ℕ) (x : Fraction) : Run (ℤ×ℕ) :=
  let z := zeroBus (digits x.num.natAbs b)
  let a := selectPorts b z.val (0,1) (signed (sign x.num) x.den,x.num.natAbs)
  ⟨a.val,z.count+a.count⟩

theorem reciprocal_spec (b : ℕ) (x : Fraction) (hx : Fits b x) :
    (reciprocal b x).val=ports (QuinticFractionProgram.inv x) ∧
    (reciprocal b x).count ≤ instructionCost .reciprocal b := by
  let z := zeroBus (digits x.num.natAbs b)
  have hv : z.val=true ↔ x.num=0 := by
    rw [show z.val=true ↔ _ from (zeroBus_spec (digits x.num.natAbs b)).1,digits_value _ _ hx.1,Int.natAbs_eq_zero]
  have hc : z.count=2*b := by simpa only [z,digits_len] using (zeroBus_spec (digits x.num.natAbs b)).2
  have hp : 1<2^b := lt_of_le_of_lt x.positive hx.2
  have hm : (signed (sign x.num) x.den).natAbs=x.den := by cases (sign x.num) <;> simp [signed]
  let y : ℤ×ℕ := (signed (sign x.num) x.den,x.num.natAbs)
  have hy : y.1.natAbs<2^b := by change (signed _ _).natAbs<_; rw [hm]; exact hx.2
  have h0 : (0:ℤ).natAbs<2^b := by simp
  obtain ⟨sv,sc⟩ := selectPorts_spec b z.val (0,1) y h0 hy hp hx.1
  constructor
  · change (selectPorts b z.val (0,1) y).val=_
    rw [sv]
    by_cases h : x.num=0
    · simp [hv.mpr h,QuinticFractionProgram.inv,h,lit,ports]
    · have hf : z.val=false := by cases hh : z.val <;> simp_all
      simp [hf,QuinticFractionProgram.inv,h,y,ports,signed,sign]
  · change z.count+(selectPorts b z.val (0,1) y).count≤_
    rw [hc,sc]
    simp [instructionCost,muxGates,addGates,compareSubGates,lanes]; omega

theorem select_budget (b : ℕ) : 2*muxGates b+muxGates 1 ≤ instructionCost .select b := by
  simp [instructionCost,muxGates,addGates,compareSubGates,lanes]; omega

/-- Padding the instruction to its specified clock changes only the count.
    Every padding step is an identity wire through a one-bit OR with zero. -/
def paddedCount (used cap : ℕ) := used+(cap-used)
theorem paddedCount_eq (used cap : ℕ) (h : used≤cap) : paddedCount used cap=cap := by
  unfold paddedCount; omega

def negateProgram (x : Fraction) : Run (ℤ×ℕ) :=
  let s := invGate (sign x.num)
  ⟨(signed s.val x.num.natAbs,x.den),s.count⟩

theorem negateProgram_spec (b : ℕ) (x : Fraction) :
    (negateProgram x).val=ports (QuinticFractionProgram.neg x) ∧
    (negateProgram x).count ≤ instructionCost .signChange b := by
  constructor
  · have flip (s : Bool) (n : ℕ) : signed (!s) n = -signed s n := by cases s <;> simp [signed]
    change (signed (!(sign x.num)) x.num.natAbs,x.den)=(-x.num,x.den)
    rw [flip,signed_abs]
  · change 1 ≤ instructionCost .signChange b
    simp only [instructionCost]; omega

def clippedFloor (b : ℕ) (x : Fraction) : Run ℕ :=
  let n := chooseWord b (sign x.num) 0 x.num.natAbs
  let q := divisionRun b b n.val x.den
  ⟨q.val.1,n.count+q.count⟩

theorem clippedFloor_spec (b : ℕ) (x : Fraction) (hx : Fits b x) :
    (clippedFloor b x).val=floorN x ∧ (clippedFloor b x).count=muxGates b+chargeRows .quotient b b := by
  let n := chooseWord b (sign x.num) 0 x.num.natAbs
  have hn : (if sign x.num then 0 else x.num.natAbs)=x.num.toNat := by
    cases x.num <;> simp [sign]
  have nv : n.val=x.num.toNat := (chooseWord_spec b _ _ _ (Nat.two_pow_pos _) hx.1).1.trans hn
  have nc : n.count=muxGates b := (chooseWord_spec b _ _ _ (Nat.two_pow_pos _) hx.1).2
  obtain ⟨qv,qc⟩ := divisionRun_spec b b n.val x.den
  constructor
  · change (divisionRun b b n.val x.den).val.1=_
    rw [qv,nv]; exact floorBits_eq b x hx
  · change n.count+(divisionRun b b n.val x.den).count=_
    rw [nc,qc]

def clippedRoot (b : ℕ) (x : Fraction) : Run ℕ :=
  let q := clippedFloor b x
  let r := rootRun b b q.val
  ⟨r.val.1,q.count+r.count⟩

theorem clippedRoot_spec (b : ℕ) (x : Fraction) (hx : Fits b x) :
    (clippedRoot b x).val=(floorN x).sqrt ∧ (clippedRoot b x).count ≤ instructionCost .natRoot b := by
  obtain ⟨fv,fc⟩ := clippedFloor_spec b x hx
  obtain ⟨rv,rc⟩ := rootRun_spec b b (clippedFloor b x).val
  constructor
  · change (rootRun b b _).val.1=_
    rw [rv,fv]; exact sqrtN_eq _ _ ((Nat.div_le_self _ _).trans_lt ((toNat_le_abs _).trans_lt hx.1))
  · change (clippedFloor b x).count+(rootRun b b _).count ≤ _
    rw [fc,rc]; simp only [instructionCost,muxGates,lanes]; omega

theorem floor_budget (b : ℕ) : muxGates b+chargeRows .quotient b b ≤ instructionCost .natFloor b := by
  simp only [instructionCost,muxGates,lanes]; omega

/-- Convert the two physical output ports back to a positive-denominator word.
    The specification proof is erased. -/
def pack (out : Run (ℤ×ℕ)) (expected : Fraction) (hv : out.val=ports expected) : Fraction :=
  ⟨out.val.1,out.val.2,by rw [hv]; exact expected.positive⟩

theorem pack_eq (out : Run (ℤ×ℕ)) (expected : Fraction) (hv : out.val=ports expected) :
    pack out expected hv=expected := by
  cases expected; unfold pack; simp [hv,ports]

structure Slot (expected : Fraction) (budget : ℕ) where
  word : Fraction
  agrees : word=expected
  used : ℕ
  within : used≤budget

def Slot.ticks {x : Fraction} {b : ℕ} (s : Slot x b) := paddedCount s.used b
theorem Slot.ticks_eq {x : Fraction} {b : ℕ} (s : Slot x b) : s.ticks=b := paddedCount_eq _ _ s.within

def portSlot (r : Run (ℤ×ℕ)) (x : Fraction) (b : ℕ)
    (hv : r.val=ports x) (hc : r.count≤b) : Slot x b :=
  ⟨pack r x hv,pack_eq r x hv,r.count,hc⟩

def negateSlot (w : ℕ) (x : Fraction) : Slot (QuinticFractionProgram.neg x) (instructionCost .signChange w) :=
  portSlot _ _ _ (negateProgram_spec w x).1 (negateProgram_spec w x).2

def reciprocalSlot (w : ℕ) (x : Fraction) (h : Fits w x) :
    Slot (QuinticFractionProgram.inv x) (instructionCost .reciprocal w) :=
  portSlot _ _ _ (reciprocal_spec w x h).1 (reciprocal_spec w x h).2

def floorSlot (w : ℕ) (x : Fraction) (h : Fits w x) :
    Slot (lit (floorN x)) (instructionCost .natFloor w) :=
  let r := clippedFloor w x
  let proof := clippedFloor_spec w x h
  ⟨lit r.val,congrArg (fun n : ℕ => lit n) proof.1,r.count,proof.2.le.trans (floor_budget w)⟩

def rootSlot (w : ℕ) (x : Fraction) (h : Fits w x) :
    Slot (lit (floorN x).sqrt) (instructionCost .natRoot w) :=
  let r := clippedRoot w x
  let proof := clippedRoot_spec w x h
  ⟨lit r.val,congrArg (fun n : ℕ => lit n) proof.1,r.count,proof.2⟩

def addSlot (w : ℕ) (x y : Fraction) (hx : Fits w x) (hy : Fits w y) :
    Slot (plus x y) (instructionCost .sum w) :=
  portSlot _ _ _ (addProgram_spec w x y hx hy).1 (addProgram_spec w x y hx hy).2

def timesSlot (w : ℕ) (x y : Fraction) (hx : Fits w x) (hy : Fits w y) :
    Slot (times x y) (instructionCost .product w) :=
  portSlot _ _ _ (mulProgram_spec w x y hx hy).1 (mulProgram_spec w x y hx hy).2

def selectSlot (w : ℕ) (c : Bool) (x y : Fraction) (hx : Fits w x) (hy : Fits w y) :
    Slot (if c then x else y) (instructionCost .select w) :=
  let r := selectPorts w c (ports x) (ports y)
  let h := selectPorts_spec w c (ports x) (ports y) hx.1 hy.1 hx.2 hy.2
  portSlot r _ _ (by rw [show r.val=_ from h.1]; cases c <;> rfl) (h.2.le.trans (select_budget w))

end GRWTSK.FieldTheoryAndPolynomials.QuinticFractionGates
