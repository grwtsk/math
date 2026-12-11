/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticKernelOrbit
import GRWTSK.FieldTheoryAndPolynomials.QuinticBinaryArithmetic

/-! # Fixed-width circuit schedules for unreduced rational kernels

The cost here is a padded circuit schedule. Its arithmetic semantics are those of
QuinticFractionProgram. The word operations use signed-magnitude numerators and
unsigned denominators. The operands have a common width on each invocation.
-/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticKernelCost
open QuinticFractionProgram QuinticBinaryArithmetic QuinticDecoderKernel QuinticKernelOrbit
attribute [local irreducible] kernel

inductive Instruction
  | transfer | signChange | reciprocal | sum | product | natFloor | natRoot | select
  deriving Repr

/-- Product, division, and root are serial square-size digit blocks. The other
    entries budget sign handling, comparisons, copies, selection and addition.
    Both conditional branches can be instantiated on a fixed schedule. -/
def instructionCost (op : Instruction) (b : ℕ) : ℕ :=
  let w := lanes b
  let linear := 8*(addGates w+compareSubGates w+muxGates w+w+1)
  match op with
  | .transfer | .signChange | .reciprocal | .select => linear
  | .sum => 3*chargeRows .product b b + linear
  | .product => 2*chargeRows .product b b + linear
  | .natFloor => chargeRows .quotient b b + linear
  | .natRoot => chargeRows .quotient b b + chargeRows .squareRoot b b + linear

theorem instruction_bound (op : Instruction) (b : ℕ) :
    instructionCost op b ≤ 1000*(b+1)^2 := by
  cases op <;> simp [instructionCost,chargeRows_eq,cell,lanes,muxGates,addGates,compareSubGates] <;> nlinarith

def program : Expr → List Instruction
  | .var _ | .const _ => [.transfer]
  | .neg a => .signChange :: program a
  | .inv a => .reciprocal :: program a
  | .floor a => .natFloor :: program a
  | .sqrtFloor a => .natRoot :: program a
  | .add a b => .sum :: (program a ++ program b)
  | .mul a b => .product :: (program a ++ program b)
  | .ifNeg a b c => .select :: (program a ++ program b ++ program c)

def schedule (x : Expr) (B : ℕ) : ℕ := ((program x).map (fun i => instructionCost i (x.factor*B))).sum

theorem schedule_bound (x : Expr) (B : ℕ) :
    schedule x B ≤ ((program x).length*1000*(x.factor+1)^2)*(B+1)^2 := by
  have hb (xs : List Instruction) (w : ℕ) :
      (xs.map (fun i => instructionCost i w)).sum ≤ xs.length*(1000*(w+1)^2) := by
    induction xs with
    | nil => simp
    | cons i xs ih =>
      simp only [List.map_cons,List.sum_cons,List.length_cons]
      rw [Nat.succ_mul xs.length,Nat.add_comm (xs.length*_)]
      exact add_le_add (instruction_bound i w) ih
  apply (hb _ _).trans
  have h : x.factor*B+1 ≤ (x.factor+1)*(B+1) := by nlinarith
  have h' := Nat.pow_le_pow_left h 2
  calc
    _ ≤ (program x).length*(1000*((x.factor+1)*(B+1))^2) := by gcongr
    _ = _ := by ring

def stepCost (B : ℕ) := schedule kernel.x B + schedule kernel.y B
def kernelConstant :=
  (program kernel.x).length*1000*(kernel.x.factor+1)^2+
  (program kernel.y).length*1000*(kernel.y.factor+1)^2

theorem step_bound (B : ℕ) : stepCost B ≤ kernelConstant*(B+1)^2 := by
  unfold stepCost kernelConstant
  rw [Nat.add_mul (_ * _ * _) (_ * _ * _) ((B+1)^2)]
  exact add_le_add (schedule_bound kernel.x B) (schedule_bound kernel.y B)

def meteredLoop (d : Data) (s : ℕ) (hs : 0<s) (B : ℕ) : ℕ → (ℤ × ℤ) × ℕ
  | 0 => ((0,0),0)
  | k+1 =>
    let (z,cost) := meteredLoop d s hs B k
    (next d s hs z,cost+stepCost B)

theorem meteredLoop_eq (d : Data) (s : ℕ) (hs : 0<s) (B k : ℕ) :
    meteredLoop d s hs B k = (loop d s hs k,k*stepCost B) := by
  induction k with
  | zero => simp [meteredLoop,loop]
  | succ k ih => simp [meteredLoop,loop,ih,Nat.succ_mul]

/-- The physical register width and the loop bound refer to the same execution. -/
theorem orbit_schedule (d : Data) (e p : ℕ) (he : e ≤ height d) (hR : 0≤d.R)
    (hsize : (d.R:ℝ) ≤ 2^e) :
    let H := height d
    let s := 2^(p+4)
    let hs : 0<s := by positivity
    let k := p+e+1
    let B := H+e+(p+4)+2
    let result := meteredLoop d s hs B k
    (∀ j i, Fits B (d.env (loop d s hs j) s hs i)) ∧
    gridPoint result.1 s = QuinticFiniteDecoder.decode d.coeff d.center d.reading d.R e p ∧
    result.2 ≤ 49*kernelConstant*(H+p+1)^3 := by
  intro H s hs k B result
  refine ⟨fun j => env_fit d e (p+4) j hR hsize, ?_, ?_⟩
  · change gridPoint (meteredLoop d s hs B k).1 s = _
    rw [meteredLoop_eq]
    exact loop_eq d s hs k
  · change (meteredLoop d s hs B k).2 ≤ _
    rw [meteredLoop_eq]
    change k*stepCost B ≤ _
    have hk : k ≤ H+p+1 := by dsimp [k,H]; omega
    have hw : B+1 ≤ 7*(H+p+1) := by dsimp [B,H]; omega
    calc
      _ ≤ (H+p+1)*(kernelConstant*(B+1)^2) := Nat.mul_le_mul hk (step_bound B)
      _ ≤ (H+p+1)*(kernelConstant*(7*(H+p+1))^2) := by gcongr
      _ = _ := by ring

end GRWTSK.FieldTheoryAndPolynomials.QuinticKernelCost
