/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumPathCompiler
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.BinarySignatureFourier
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.MixedPhaseElimination

/-!
# Ordered symbolic affine paths for the H/T/CNOT compiler

Local attribution: grwtsk contributors. OpenAI ChatGPT formalization assistance.
SOURCE_PROOF_CANDIDATE; native verification NOT_RUN.
The source is the existing QuantumPathCompiler.Gate and Circuit. Symbolic
evaluation retains the actual initial bits and the ordered Hadamard choices.
This is the mathematical walk of phase_contraction.py, not yet a refinement
of its mask implementation or the literal CNF emitter execution.
-/

set_option autoImplicit false
open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.AffinePathReduction

open QuantumPathCompiler BinarySignatureFourier

structure AffineBit (n : Nat) where
  constant : ZMod 2
  coeff : Bits n

def AffineBit.eval {n : Nat} (a : AffineBit n) (x : Bits n) : ZMod 2 :=
  a.constant + dot a.coeff x

def fixedBit {n : Nat} (b : Bool) : AffineBit n :=
  ⟨if b then 1 else 0, 0⟩

def choiceBit (n k : Nat) : AffineBit n :=
  ⟨0, fun i => if i.val=k then 1 else 0⟩

def readChoice {n : Nat} (x : Bits n) (k : Nat) : ZMod 2 :=
  if hk : k<n then x ⟨k,hk⟩ else 0

def xorBit {n : Nat} (a b : AffineBit n) : AffineBit n :=
  ⟨a.constant+b.constant,a.coeff+b.coeff⟩

theorem dot_add_left {n : Nat} (a b x : Bits n) :
    dot (a+b) x = dot a x+dot b x := by
  simp [dot, Pi.add_apply, add_mul, Finset.sum_add_distrib]

theorem dot_add_right {n : Nat} (a x y : Bits n) :
    dot a (x+y) = dot a x+dot a y := by
  simp [dot, Pi.add_apply, mul_add, Finset.sum_add_distrib]

@[simp] theorem fixed_eval {n : Nat} (b : Bool) (x : Bits n) :
    (fixedBit b).eval x = if b then 1 else 0 := by
  simp [fixedBit, AffineBit.eval, dot]

theorem choice_eval {n : Nat} (k : Nat) (x : Bits n) :
    (choiceBit n k).eval x = readChoice x k := by
  classical
  unfold choiceBit AffineBit.eval dot readChoice
  simp only [zero_add, ite_mul, one_mul, zero_mul]
  by_cases hk : k<n
  · rw [dif_pos hk]
    rw [Finset.sum_eq_single (⟨k,hk⟩ : Fin n)]
    · simp
    · intro j _ hj
      have hj' : j.val ≠ k := by
        intro h
        exact hj (Fin.ext h)
      simp [hj']
    · simp
  · rw [dif_neg hk]
    apply Finset.sum_eq_zero
    intro i _
    have hi : i.val ≠ k := by
      have := i.isLt
      omega
    simp [hi]

@[simp] theorem xor_eval {n : Nat} (a b : AffineBit n) (x : Bits n) :
    (xorBit a b).eval x = a.eval x+b.eval x := by
  simp [xorBit, AffineBit.eval, dot_add_left] <;> abel

/-- Matching endpoints cancels the affine constant, not any phase witness. -/
theorem affine_equal_iff {n : Nat} (a : AffineBit n) (x y : Bits n) :
    a.eval x = a.eval y ↔ dot a.coeff (x+y)=0 := by
  have hz : ∀ b c : ZMod 2, b+c=0 ↔ b=c := by
    intro b c
    fin_cases b <;> fin_cases c <;> decide
  rw [dot_add_right, hz]
  unfold AffineBit.eval
  exact add_left_cancel_iff

/-- Integer representative in Z/8Z of the actual binary value. -/
def liftBit (x : ZMod 2) : ZMod 8 := if x=0 then 0 else 1

theorem liftBit_add (a b : ZMod 2) :
    liftBit (a+b) = liftBit a+liftBit b-2*liftBit a*liftBit b := by
  fin_cases a <;> fin_cases b <;> decide

theorem liftBit_four_add (a b : ZMod 2) :
    4*liftBit (a+b) = 4*liftBit a+4*liftBit b := by
  fin_cases a <;> fin_cases b <;> decide

inductive Event (n : Nat) where
  | hadamard (old new : AffineBit n)
  | phaseT (a : AffineBit n)

def Event.eval {n : Nat} (e : Event n) (x : Bits n) : ZMod 8 :=
  match e with
  | .hadamard a b => 4*liftBit (a.eval x)*liftBit (b.eval x)
  | .phaseT a => liftBit (a.eval x)

structure Symbolic (n : Nat) where
  wire : Nat → AffineBit n
  reversedEvents : List (Event n)
  choice : Nat

structure Concrete where
  wire : Nat → ZMod 2
  phase : ZMod 8
  choice : Nat

def put {A : Type} (w : Nat → A) (j : Nat) (a : A) : Nat → A :=
  fun i => if i=j then a else w i

def initialSymbolic (C : Circuit) (n offset : Nat) : Symbolic n :=
  ⟨fun i => fixedBit (C.initial i), [], offset⟩

def initialConcrete (C : Circuit) (offset : Nat) : Concrete :=
  ⟨fun i => if C.initial i then 1 else 0,0,offset⟩

def evalSymbolic {n : Nat} (S : Symbolic n) (x : Bits n) : Concrete :=
  ⟨fun i => (S.wire i).eval x,
    (S.reversedEvents.map (fun e => e.eval x)).sum, S.choice⟩

def symbolicStep {n : Nat} (g : Gate) (S : Symbolic n) : Symbolic n :=
  match g with
  | .h w =>
      let v := choiceBit n S.choice
      ⟨put S.wire w v, .hadamard (S.wire w) v :: S.reversedEvents, S.choice+1⟩
  | .t w => ⟨S.wire,.phaseT (S.wire w) :: S.reversedEvents,S.choice⟩
  | .cx a b => ⟨put S.wire b (xorBit (S.wire b) (S.wire a)),S.reversedEvents,S.choice⟩

def concreteStep {n : Nat} (x : Bits n) (g : Gate) (S : Concrete) : Concrete :=
  match g with
  | .h w =>
      let v := readChoice x S.choice
      ⟨put S.wire w v,S.phase+4*liftBit (S.wire w)*liftBit v,S.choice+1⟩
  | .t w => ⟨S.wire,S.phase+liftBit (S.wire w),S.choice⟩
  | .cx a b => ⟨put S.wire b (S.wire b+S.wire a),S.phase,S.choice⟩

theorem eval_initial (C : Circuit) (n offset : Nat) (x : Bits n) :
    evalSymbolic (initialSymbolic C n offset) x = initialConcrete C offset := by
  simp [evalSymbolic, initialSymbolic, initialConcrete]

theorem eval_put {n : Nat} (w : Nat → AffineBit n) (j i : Nat)
    (a : AffineBit n) (x : Bits n) :
    (put w j a i).eval x = put (fun i => (w i).eval x) j (a.eval x) i := by
  by_cases h : i=j <;> simp [put,h]

theorem eval_step {n : Nat} (x : Bits n) (g : Gate) (S : Symbolic n) :
    evalSymbolic (symbolicStep g S) x = concreteStep x g (evalSymbolic S x) := by
  cases g <;>
    simp [symbolicStep, concreteStep, evalSymbolic, eval_put, choice_eval,
      Event.eval, add_comm]

def symbolicRun {n : Nat} : List Gate → Symbolic n → Symbolic n
  | [], S => S
  | g::gs,S => symbolicRun gs (symbolicStep g S)

def concreteRun {n : Nat} (x : Bits n) : List Gate → Concrete → Concrete
  | [],S => S
  | g::gs,S => concreteRun x gs (concreteStep x g S)

theorem eval_run {n : Nat} (gs : List Gate) (S : Symbolic n) (x : Bits n) :
    evalSymbolic (symbolicRun gs S) x = concreteRun x gs (evalSymbolic S x) := by
  induction gs generalizing S with
  | nil => rfl
  | cons g gs ih =>
    simp only [symbolicRun, concreteRun, ih, eval_step]

theorem choice_count {n : Nat} (gs : List Gate) (S : Symbolic n) :
    (symbolicRun gs S).choice = S.choice+hCount gs := by
  induction gs generalizing S with
  | nil => simp [symbolicRun,hCount]
  | cons g gs ih =>
    cases g <;> simp [symbolicRun, symbolicStep, ih, hCount, Nat.add_assoc]

def sourceSymbolic (C : Circuit) : Symbolic (hCount C.gates) :=
  symbolicRun C.gates (initialSymbolic C (hCount C.gates) 0)

def sourceConcrete (C : Circuit) (x : Bits (hCount C.gates)) : Concrete :=
  concreteRun x C.gates (initialConcrete C 0)

theorem source_eval (C : Circuit) (x : Bits (hCount C.gates)) :
    evalSymbolic (sourceSymbolic C) x = sourceConcrete C x := by
  simp [sourceSymbolic, sourceConcrete, eval_run, eval_initial]

theorem source_endpoint_affine (C : Circuit) (x : Bits (hCount C.gates)) (w : Nat) :
    (sourceConcrete C x).wire w = ((sourceSymbolic C).wire w).eval x := by
  rw [← source_eval]
  rfl

theorem source_phase_events (C : Circuit) (x : Bits (hCount C.gates)) :
    (sourceConcrete C x).phase =
      ((sourceSymbolic C).reversedEvents.map (fun e => e.eval x)).sum := by
  rw [← source_eval]
  rfl

/-- The actual source endpoint constraints on paired paths are homogeneous. -/
theorem paired_endpoint_kernel (C : Circuit) (x y : Bits (hCount C.gates)) :
    (∀ w : Fin C.q, (sourceConcrete C x).wire w.val = (sourceConcrete C y).wire w.val) ↔
      ∀ w : Fin C.q, dot ((sourceSymbolic C).wire w.val).coeff (x+y)=0 := by
  simp only [source_endpoint_affine, affine_equal_iff]

/-- A supplied exact RREF parameterization preserves the complete finite sum.
This does not construct the RREF equivalence or assert its bit cost. -/
theorem exact_kernel_sum {X : Type*} [Fintype X] (m : Nat) (J : Bits m ≃ X)
    (f : X → ℂ) :
    (∑ x : X, f x) = ∑ y : Bits m, f (J y) :=
  (Equiv.sum_comp J f).symm

end GRWTSK.QuantumReconstruction.AffinePathReduction
