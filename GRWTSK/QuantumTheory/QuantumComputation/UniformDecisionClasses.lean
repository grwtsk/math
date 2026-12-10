/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.MachineIntervalContract
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumGaloisBridge

/-!
# Total binary languages and uniform bounded-error quantum decision

This file states the equality as a proposition. It supplies neither an
inhabitant of that proposition nor a simulation assumption.
-/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.UniformDecisionClasses

open MachineIntervalContract (Bits BitMachine RunsInTime)
open GRWTSK.QuantumReconstruction.GaloisBridge (Gate Basis circuitProbability)

abbrev Language := Bits → Prop

/-- A single deterministic finite stack machine produces one decision bit on
every input. The polynomial bounds actual TM2 transitions. -/
def P : Set Language := fun L =>
  ∃ M : BitMachine, ∃ a k : Nat, ∀ x : Bits, ∃ b : Bool,
    RunsInTime M x [b] (a * (x.length + 2) ^ k) ∧ (b = true ↔ L x)

/-- A length-indexed circuit template. The input is supplied separately.
All qubits with indices past the input are initialized to zero. -/
structure Program where
  wires : Nat
  gates : List (Gate wires)
  readout : Fin wires

/-- Unary fields end in a zero. Unary addressing costs at most polynomial
overhead when the number of wires and gates is polynomial in the input length. -/
def field (v : Nat) : Bits := List.replicate v true ++ [false]

def gateCode {n : Nat} : Gate n → Bits
  | .h q => [false, false] ++ field q.val
  | .t q => [false, true] ++ field q.val
  | .cx c t _ => [true, false] ++ field c.val ++ field t.val

def programCode (C : Program) : Bits :=
  field C.wires ++ field C.readout.val ++ field C.gates.length ++ C.gates.flatMap gateCode

/-- Length uniformity. An actual fixed machine writes the full description
using only the unary input length. Wires and gates are explicitly charged. -/
def Uniform (family : Nat → Program) : Prop :=
  ∃ M : BitMachine, ∃ a k : Nat, ∀ n,
    let C := family n
    n ≤ C.wires ∧ C.wires + C.gates.length ≤ a * (n + 2) ^ k ∧
      RunsInTime M (List.replicate n true) (programCode C) (a * (n + 2) ^ k)

/-- The computational-basis input contains the literal string followed by
zeroes. Observing one on the selected wire counts as acceptance. -/
noncomputable def acceptance (C : Program) (x : Bits) : ℝ :=
  circuitProbability C.gates (fun i => x[i.val]?.getD false)
    (Finset.univ.filter fun y : Basis C.wires => y C.readout = true) (Real.sqrt 2)

/-- Both inequalities apply to every input in their respective cases.
The probability is the Born probability of the displayed H/T/CNOT circuit. -/
def BQP : Set Language := fun L =>
  ∃ F : Nat → Program, Uniform F ∧ ∀ x : Bits,
    (L x → (2 / 3 : ℝ) ≤ acceptance (F x.length) x) ∧
    (¬ L x → acceptance (F x.length) x ≤ (1 / 3 : ℝ))

/-- Research target. Equality of sets of languages includes both directions. -/
def PEqualsBQP : Prop := P = BQP

end GRWTSK.QuantumComputation.UniformDecisionClasses
