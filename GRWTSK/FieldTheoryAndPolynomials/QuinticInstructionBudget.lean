/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticGateModel
import GRWTSK.FieldTheoryAndPolynomials.QuinticBitPrimitives
import GRWTSK.FieldTheoryAndPolynomials.QuinticKernelCost

/-! # Primitive gate budgets for the signed-fraction interpreter

On a signed-magnitude bus a sign is a single bit. Negation toggles that wire
and a zero test is a bitwise OR reduction. A branch can select both magnitude
and denominator buses and the sign. Positive denominators are part of the
fraction representation. Digit blocks below count the gates that they execute.
-/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticInstructionBudget
open QuinticGateModel QuinticBitPrimitives QuinticWordCircuit QuinticBinaryArithmetic QuinticKernelCost

def zeroBus : List Bool → Run Bool
  | [] => pure true
  | x::xs => do
    let b ← zeroBus xs
    let nx ← invGate x
    land nx b

theorem zeroBus_spec (xs : List Bool) :
    ((zeroBus xs).val=true ↔ value xs=0) ∧ (zeroBus xs).count=2*xs.length := by
  induction xs with
  | nil => exact ⟨by decide,rfl⟩
  | cons a xs ih =>
    constructor
    · change ((!a && (zeroBus xs).val)=true ↔ a.toNat+2*value xs=0)
      cases a <;> simp [ih.1]
    · change (zeroBus xs).count+(1+1)=2*(xs.length+1)
      rw [ih.2]; omega

/-- Cost of positive-operand product, quotient, and square root obtained from the
    circuit evaluations, independent of the operand values. -/
theorem primitive_counts (b x y : ℕ) :
    (productRun b b x y).count=chargeRows .product b b ∧
    (divisionRun b b x y).count=chargeRows .quotient b b ∧
    (rootRun b b x).count=chargeRows .squareRoot b b :=
  ⟨(productRun_spec ..).2,(divisionRun_spec ..).2,(rootRun_spec ..).2⟩

theorem primitive_values (b x y : ℕ) (hx : x<2^b) (hy : y<2^b) (hpos : 0<y) :
    (productRun b b x y).val=x*y ∧ (divisionRun b b x y).val.1=x/y ∧
    (rootRun b b x).val.1=x.sqrt := by
  rw [(productRun_spec b b x y).1,(divisionRun_spec b b x y).1,(rootRun_spec b b x).1]
  exact ⟨prodN_eq b x y hx hy,quotN_eq b x y hx hpos hy,sqrtN_eq b x hx⟩

/-- Signed addition of two magnitudes: ripple add when signs agree; otherwise
    one or two conditional subtractions. Both magnitudes are on the full bus. -/
def signedAddRun (w : ℕ) (x y : ℤ) : Run ℤ :=
  let different := QuinticGateModel.xor (sign x) (sign y)
  if different.val then
    let r := restoreBus w x.natAbs y.natAbs
    if r.val.1 then ⟨signed (sign x) r.val.2,different.count+r.count⟩
    else
      let s := restoreBus w y.natAbs x.natAbs
      ⟨signed (sign y) s.val.2,different.count+r.count+s.count⟩
  else
    let s := addBus (digits x.natAbs w) (digits y.natAbs w) false
    ⟨signed (sign x) (value s.val.1),different.count+s.count⟩

theorem signedAddRun_spec (w : ℕ) (x y : ℤ) :
    (signedAddRun w x y).val=sumZ w x y ∧ (signedAddRun w x y).count ≤
      1+addGates w+2*(compareSubGates w+muxGates w) := by
  let r := restoreBus w x.natAbs y.natAbs
  let s := restoreBus w y.natAbs x.natAbs
  let a := addBus (digits x.natAbs w) (digits y.natAbs w) false
  have rv : r.val=restore w x.natAbs y.natAbs := (restoreBus_spec ..).1
  have rc : r.count=compareSubGates w+muxGates w := (restoreBus_spec ..).2
  have sv : s.val=restore w y.natAbs x.natAbs := (restoreBus_spec ..).1
  have sc : s.count=compareSubGates w+muxGates w := (restoreBus_spec ..).2
  obtain ⟨av,ac⟩ := addBus_spec (digits x.natAbs w) (digits y.natAbs w) false (by simp [digits_len])
  have ac' : a.count=addGates w := by simpa [a,digits_len] using ac
  have av' : value a.val.1=sumWord w x.natAbs y.natAbs := congrArg (fun v => value v.1) av
  have br : ∀ x y : Bool, (x ^^ y)=true ↔ x≠y := by decide
  by_cases h : sign x=sign y
  · have hh : (sign x ^^ sign y)=false := by rw [h]; cases (sign y) <;> rfl
    have he : signedAddRun w x y=⟨signed (sign x) (value a.val.1),1+a.count⟩ := by
      simp only [signedAddRun,QuinticGateModel.xor,hh,Bool.false_eq_true,↓reduceIte]
      rfl
    rw [he,av',ac']; simp [sumZ,h]
  · have hh := (br _ _).mpr h
    have f : signedAddRun w x y = if r.val.1 then ⟨signed (sign x) r.val.2,1+r.count⟩
        else ⟨signed (sign y) s.val.2,1+r.count+s.count⟩ := by
      simp only [signedAddRun,QuinticGateModel.xor,hh,↓reduceIte]
      rfl
    rw [f]; unfold sumZ; rw [ite_eq_right h,← rv]
    cases hb : r.val.1
    · simp only [Bool.false_eq_true,↓reduceIte]
      constructor
      · simp [hb,sv]
      · rw [rc,sc]; omega
    · simp only [↓reduceIte]
      constructor
      · simp [hb]
      · rw [rc]; omega

end GRWTSK.FieldTheoryAndPolynomials.QuinticInstructionBudget
