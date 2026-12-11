/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticFractionGates

/-! # Execution of the expression compiler on the bounded Boolean backend -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticBitInterpreter
open QuinticFractionProgram QuinticFractionGates QuinticKernelCost

structure Result (a : Expr) (ρ : ℕ → Fraction) where
  val : Fraction
  correct : val=a.run ρ
  gates : ℕ

section
variable (ρ : ℕ → Fraction) (B w : ℕ) (hB : 0<B) (hin : ∀i,Fits B (ρ i))

include hB hin in
private theorem fitsResult (a : Expr) (v : Result a ρ) (h : a.factor*B≤w) : Fits w v.val :=
  v.correct ▸ (a.width ρ B hB hin).mono h

/-- The proof arguments enforce the bus width and are erased. On an ifNeg node
both branches are evaluated to give a data-independent upper schedule. -/
def execute (a : Expr) (hw : a.factor*B≤w) : Result a ρ :=
  match a with
  | .var i => ⟨ρ i,rfl,instructionCost .transfer w⟩
  | .const z => ⟨lit z,rfl,instructionCost .transfer w⟩
  | .neg x =>
    let u := execute x hw
    let op := negateSlot w u.val
    ⟨op.word,op.agrees.trans (congrArg _ u.correct),u.gates+op.ticks⟩
  | .inv x =>
    let u := execute x hw
    let op := reciprocalSlot w u.val (fitsResult ρ B w hB hin x u hw)
    ⟨op.word,op.agrees.trans (congrArg _ u.correct),u.gates+op.ticks⟩
  | .floor x =>
    let u := execute x hw
    let op := floorSlot w u.val (fitsResult ρ B w hB hin x u hw)
    ⟨op.word,op.agrees.trans (congrArg (fun v => lit (floorN v)) u.correct),u.gates+op.ticks⟩
  | .sqrtFloor x =>
    let u := execute x hw
    let op := rootSlot w u.val (fitsResult ρ B w hB hin x u hw)
    ⟨op.word,op.agrees.trans (congrArg (fun v => lit (floorN v).sqrt) u.correct),u.gates+op.ticks⟩
  | .add x y =>
    have h : (x.factor+y.factor+1)*B≤w := hw
    have hx : x.factor*B≤w := by rw [Nat.add_mul,Nat.add_mul] at h; omega
    have hy : y.factor*B≤w := by rw [Nat.add_mul,Nat.add_mul] at h; omega
    let u := execute x hx
    let v := execute y hy
    let op := addSlot w u.val v.val (fitsResult ρ B w hB hin x u hx) (fitsResult ρ B w hB hin y v hy)
    ⟨op.word,op.agrees.trans (congrArg₂ plus u.correct v.correct),u.gates+v.gates+op.ticks⟩
  | .mul x y =>
    have h : (x.factor+y.factor+1)*B≤w := hw
    have hx : x.factor*B≤w := by rw [Nat.add_mul,Nat.add_mul] at h; omega
    have hy : y.factor*B≤w := by rw [Nat.add_mul,Nat.add_mul] at h; omega
    let u := execute x hx
    let v := execute y hy
    let op := timesSlot w u.val v.val (fitsResult ρ B w hB hin x u hx) (fitsResult ρ B w hB hin y v hy)
    ⟨op.word,op.agrees.trans (congrArg₂ times u.correct v.correct),u.gates+v.gates+op.ticks⟩
  | .ifNeg x y z =>
    have h : (x.factor+y.factor+z.factor)*B≤w := hw
    have hbnd : x.factor*B+y.factor*B+z.factor*B≤w := by simpa only [Nat.add_mul] using h
    let u := execute x (by omega)
    let v := execute y (by omega)
    let t := execute z (by omega)
    let op := selectSlot w (negTest u.val) v.val t.val (fitsResult ρ B w hB hin y v (by omega))
      (fitsResult ρ B w hB hin z t (by omega))
    ⟨op.word,op.agrees.trans (by rw [u.correct,v.correct,t.correct]; rfl),u.gates+v.gates+t.gates+op.ticks⟩

theorem execute_gates (a : Expr) (hw : a.factor*B≤w) :
    (execute ρ B w hB hin a hw).gates = ((program a).map (fun i => instructionCost i w)).sum := by
  induction a with
  | var | const => simp [execute,program]
  | neg x ih | inv x ih | floor x ih | sqrtFloor x ih =>
    simp only [execute,Slot.ticks_eq,program,List.map_cons,List.sum_cons]
    rw [ih hw,Nat.add_comm]
  | add x y ihx ihy | mul x y ihx ihy =>
    simp only [execute,Slot.ticks_eq,program,List.map_cons,List.sum_cons,List.map_append,List.sum_append]
    rw [ihx,ihy]
    ac_rfl
  | ifNeg x y z ihx ihy ihz =>
    simp only [execute,Slot.ticks_eq,program,List.map_cons,List.sum_cons,List.map_append,List.sum_append]
    rw [ihx,ihy,ihz]
    ac_rfl

end

def run (a : Expr) (ρ : ℕ→Fraction) (B : ℕ) (hB : 0<B) (hin : ∀i,Fits B (ρ i)) :=
  execute ρ B (a.factor*B) hB hin a le_rfl

theorem run_spec (a : Expr) (ρ : ℕ→Fraction) (B : ℕ) (hB : 0<B) (hin : ∀i,Fits B (ρ i)) :
    let out := run a ρ B hB hin
    out.val=a.run ρ ∧ out.gates=schedule a B := by
  exact ⟨(run ..).correct,execute_gates ..⟩

end GRWTSK.FieldTheoryAndPolynomials.QuinticBitInterpreter
