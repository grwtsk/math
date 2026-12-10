/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.CompilerBounds
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuadraticProbability

/-!
# H/T/CNOT paired-path CNF emitter
Local attribution: grwtsk contributors. Source candidate; pinned Lean replay pending.
The Boolean compiler is the actual FunctionalCNF compiler from #1867.
The fresh-variable and full circuit-to-path comparison are separate obligations;
the conditional count theorem below does not discharge them.
-/

namespace GRWTSK.QuantumReconstruction.QuantumPathCompiler
open GRWTSK.QuantumReconstruction.FunctionalCNF

inductive Gate where
  | h (wire : Nat)
  | t (wire : Nat)
  | cx (control target : Nat)
  deriving Repr

structure Circuit where
  q : Nat
  gates : List Gate
  readout : Nat
  initial : Nat → Bool

def validGate (q : Nat) : Gate → Prop
  | .h w => w < q
  | .t w => w < q
  | .cx a b => a < q ∧ b < q ∧ a ≠ b

def Valid (C : Circuit) : Prop :=
  C.readout < C.q ∧ ∀ g ∈ C.gates, validGate C.q g

def hCount : List Gate → Nat
  | [] => 0
  | .h _ :: rest => 1 + hCount rest
  | _ :: rest => hCount rest

structure Phase where
  lo : Nat
  mid : Nat
  hi : Nat
  deriving Repr

structure Path where
  wire : Nat → Nat
  phase : Phase
  choice : Nat

structure Builder where
  next : Nat
  reversed : Program

def Builder.emit (B : Builder) (op : Operation) (a b : Nat) : Nat × Builder :=
  (B.next, ⟨B.next + 1, ⟨op, a, b⟩ :: B.reversed⟩)

def initialPath (C : Circuit) (offset : Nat) : Path :=
  ⟨fun i => if C.initial i then 1 else 0, ⟨0,0,0⟩, offset⟩

def changeWire (wire : Nat → Nat) (w v : Nat) : Nat → Nat :=
  fun i => if i = w then v else wire i

def step (g : Gate) (P : Path) (B : Builder) : Path × Builder :=
  match g with
  | .h w =>
      let (a, B1) := B.emit .andGate (P.wire w) P.choice
      let (p2, B2) := B1.emit .xorGate P.phase.hi a
      (⟨changeWire P.wire w P.choice, ⟨P.phase.lo, P.phase.mid, p2⟩,
        P.choice + 1⟩, B2)
  | .t w =>
      let a := P.wire w
      let (c1, B1) := B.emit .andGate P.phase.lo a
      let (c2, B2) := B1.emit .andGate P.phase.mid c1
      let (p0, B3) := B2.emit .xorGate P.phase.lo a
      let (p1, B4) := B3.emit .xorGate P.phase.mid c1
      let (p2, B5) := B4.emit .xorGate P.phase.hi c2
      (⟨P.wire, ⟨p0,p1,p2⟩, P.choice⟩, B5)
  | .cx a b =>
      let (v, B1) := B.emit .xorGate (P.wire b) (P.wire a)
      (⟨changeWire P.wire b v, P.phase, P.choice⟩, B1)

def runPath : List Gate → Path → Builder → Path × Builder
  | [], P, B => (P,B)
  | g :: rest, P, B =>
      let (P1,B1) := step g P B
      runPath rest P1 B1

/-- Add a fixed residue to the second path; 0 and 1 are pinned by filters. -/
def addConstant (p : Phase) (k : Nat) (B : Builder) : Phase × Builder :=
  let ((s0, carry0), B1) :=
    if k % 2 = 1 then
      let (s,B') := B.emit .xorGate p.lo 1
      ((s,p.lo), B')
    else ((p.lo,0),B)
  let (s1a,B2) := B1.emit .xorGate p.mid carry0
  let (s1,B3) := if (k / 2) % 2 = 1 then B2.emit .xorGate s1a 1 else (s1a,B2)
  let (carry1,B4) := B3.emit
    (if (k / 2) % 2 = 1 then .orGate else .andGate) p.mid carry0
  let (s2a,B5) := B4.emit .xorGate p.hi carry1
  let (s2,B6) := if (k / 4) % 2 = 1 then B5.emit .xorGate s2a 1 else (s2a,B5)
  (⟨s0,s1,s2⟩,B6)

structure Compiled where
  ninputs : Nat
  program : Program
  filter : Formula

def compileResidue (C : Circuit) (k : Fin 8) : Compiled :=
  let h := hCount C.gates
  let n := 2 + 2*h
  let (P,B1) := runPath C.gates (initialPath C 2) ⟨n,[]⟩
  let (Q,B2) := runPath C.gates (initialPath C (2+h)) B1
  let (s,B3) := addConstant Q.phase k.val B2
  let endpoints := (List.range C.q).flatMap
    (fun w => equalityFormula (P.wire w) (Q.wire w))
  let phases := equalityFormula P.phase.lo s.lo ++
    equalityFormula P.phase.mid s.mid ++ equalityFormula P.phase.hi s.hi
  let keep := (List.range (2*h)).flatMap (fun i => retainVariable (2+i))
  ⟨n, B3.reversed.reverse,
    [[neg 0], [pos 1], [pos (P.wire C.readout)]] ++ endpoints ++ phases ++ keep⟩

def emittedCNF (E : Compiled) : Formula := compile E.ninputs E.program ++ E.filter

theorem count_from_functional_execution (E : Compiled)
    (hwf : WellFormed E.ninputs E.program) :
    Fintype.card {output : Fin (E.ninputs + E.program.length) → Bool //
      evalFormula (emittedCNF E) (finiteAssignment output) = true} =
    Fintype.card {input : Fin E.ninputs → Bool //
      evalFormula E.filter (finiteAssignment
        (finiteExecution E.program E.ninputs input)) = true} := by
  exact filtered_solution_count E.program E.ninputs hwf E.filter

def bitValue (b : Bool) : Nat := if b then 1 else 0

def phaseValue (a b c : Bool) : Nat := bitValue a + 2 * bitValue b + 4 * bitValue c

theorem t_phase_update (a b c x : Bool) :
    phaseValue (xor a x) (xor b (a && x)) (xor c (b && (a && x))) =
      (phaseValue a b c + bitValue x) % 8 := by
  cases a <;> cases b <;> cases c <;> cases x <;> decide

theorem h_phase_update (a b c x y : Bool) :
    phaseValue a b (xor c (x && y)) =
      (phaseValue a b c + 4 * bitValue x * bitValue y) % 8 := by
  cases a <;> cases b <;> cases c <;> cases x <;> cases y <;> decide

end GRWTSK.QuantumReconstruction.QuantumPathCompiler
