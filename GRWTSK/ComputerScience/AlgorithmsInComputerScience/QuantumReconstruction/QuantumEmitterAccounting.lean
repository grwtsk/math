/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumPathCompiler
import Mathlib.Tactic

/-!
# Exact resource and freshness calculations for the existing emitter

Local attribution: grwtsk contributors. OpenAI ChatGPT formalization assistance.
SOURCE_PROOF_CANDIDATE: native elaboration and kernel/axiom audit NOT_RUN.
The consumer is the actual builder and filter of QuantumPathCompiler, not the
earlier abstract budget. See PhaseContractionExtension.md for the analytical
argument and source identity. No operational bit-cost or universal BQP claim.
-/

set_option autoImplicit false
namespace GRWTSK.QuantumReconstruction.QuantumEmitterAccounting

open QuantumPathCompiler FunctionalCNF

/-- Clause inventory of an instruction; its output address does not affect length. -/
def instructionClauses (g : Instruction) : Nat :=
  (gateFormula g.operation g.left g.right 0).length

def inventory (p : Program) : Nat :=
  (p.map instructionClauses).sum

theorem inventory_append (p q : Program) :
    inventory (p ++ q) = inventory p + inventory q := by
  simp [inventory]

theorem inventory_reverse (p : Program) : inventory p.reverse = inventory p := by
  simp [inventory, List.map_reverse, List.sum_reverse]

theorem compile_length_inventory (p : Program) (n : Nat) :
    (compile n p).length = inventory p := by
  induction p generalizing n with
  | nil => rfl
  | cons g p ih =>
    simp only [compile, List.length_append, ih, inventory, List.map_cons, List.sum_cons]
    cases g with
    | mk op a b => cases op <;> rfl

/-- The instructions appended by each actual emitter step, in time order. -/
def stepCode (g : Gate) (P : Path) (n : Nat) : Program :=
  match g with
  | .h w => [⟨.andGate, P.wire w, P.choice⟩, ⟨.xorGate, P.phase.hi, n⟩]
  | .t w => [⟨.andGate, P.phase.lo, P.wire w⟩, ⟨.andGate, P.phase.mid, n⟩,
      ⟨.xorGate, P.phase.lo, P.wire w⟩, ⟨.xorGate, P.phase.mid, n⟩,
      ⟨.xorGate, P.phase.hi, n+1⟩]
  | .cx a b => [⟨.xorGate, P.wire b, P.wire a⟩]

def variableCost : Gate → Nat
  | .h _ => 2
  | .t _ => 5
  | .cx _ _ => 1

def clauseCost : Gate → Nat
  | .h _ => 7
  | .t _ => 18
  | .cx _ _ => 4

def pathVariables (gs : List Gate) : Nat := (gs.map variableCost).sum
def pathClauses (gs : List Gate) : Nat := (gs.map clauseCost).sum

def tCount : List Gate → Nat
  | [] => 0
  | .t _ :: gs => 1 + tCount gs
  | _ :: gs => tCount gs

def cxCount : List Gate → Nat
  | [] => 0
  | .cx _ _ :: gs => 1 + cxCount gs
  | _ :: gs => cxCount gs

theorem step_code_length (g : Gate) (P : Path) (n : Nat) :
    (stepCode g P n).length = variableCost g := by cases g <;> rfl

theorem step_code_inventory (g : Gate) (P : Path) (n : Nat) :
    inventory (stepCode g P n) = clauseCost g := by cases g <;> rfl

theorem step_append (g : Gate) (P : Path) (B : Builder) :
    (step g P B).2.reversed.reverse = B.reversed.reverse ++ stepCode g P B.next := by
  cases g <;> simp [step, Builder.emit, stepCode, List.reverse_cons, List.append_assoc,
    Nat.add_assoc]

theorem step_next (g : Gate) (P : Path) (B : Builder) :
    (step g P B).2.next = B.next + variableCost g := by
  cases g <;> simp [step, Builder.emit, variableCost, Nat.add_assoc]

theorem pathVariables_eq (gs : List Gate) :
    pathVariables gs = 2*hCount gs + 5*tCount gs + cxCount gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih =>
    cases g <;> simp [pathVariables, variableCost, hCount, tCount, cxCount] at ih ⊢ <;> omega

theorem pathClauses_eq (gs : List Gate) :
    pathClauses gs = 7*hCount gs + 18*tCount gs + 4*cxCount gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih =>
    cases g <;> simp [pathClauses, clauseCost, hCount, tCount, cxCount] at ih ⊢ <;> omega

theorem run_resources (gs : List Gate) (P : Path) (B : Builder) :
    (runPath gs P B).2.next = B.next + pathVariables gs ∧
    (runPath gs P B).2.reversed.length = B.reversed.length + pathVariables gs ∧
    inventory (runPath gs P B).2.reversed =
      inventory B.reversed + pathClauses gs := by
  induction gs generalizing P B with
  | nil => simp [runPath, pathVariables, pathClauses]
  | cons g gs ih =>
    let R := step g P B
    have hr := ih R.1 R.2
    have ha := step_append g P B
    have hl := congrArg List.length ha
    have hc := congrArg inventory ha
    simp only [List.length_reverse, List.length_append, step_code_length] at hl
    rw [inventory_reverse, inventory_append, inventory_reverse, step_code_inventory] at hc
    change R.2.reversed.length = _ at hl
    change inventory R.2.reversed = _ at hc
    have hn := step_next g P B
    change R.2.next = _ at hn
    simp only [runPath]
    change (runPath gs R.1 R.2).2.next = _ ∧
      (runPath gs R.1 R.2).2.reversed.length = _ ∧
      inventory (runPath gs R.1 R.2).2.reversed = _
    rw [hr.1, hr.2.1, hr.2.2, hn, hl, hc]
    simp [pathVariables, pathClauses, Nat.add_assoc, Nat.add_left_comm, Nat.add_comm]

/-- Actual three-bit population count, including k=0. -/
def residueBits (k : Fin 8) : Nat :=
  k.val % 2 + (k.val / 2) % 2 + (k.val / 4) % 2

def comparisonCode (p : Phase) (k : Fin 8) (n : Nat) : Program :=
  (addConstant p k.val ⟨n, []⟩).2.reversed.reverse

theorem comparison_append (p : Phase) (k : Fin 8) (B : Builder) :
    (addConstant p k.val B).2.reversed.reverse =
      B.reversed.reverse ++ comparisonCode p k B.next := by
  fin_cases k <;>
    norm_num [addConstant, Builder.emit, comparisonCode, List.reverse_cons,
      List.append_assoc, Nat.add_assoc]

theorem comparison_resources (p : Phase) (k : Fin 8) (B : Builder) :
    (addConstant p k.val B).2.next = B.next + 3 + residueBits k ∧
    (addConstant p k.val B).2.reversed.length =
      B.reversed.length + 3 + residueBits k ∧
    inventory (addConstant p k.val B).2.reversed =
      inventory B.reversed + 11 + 4 * residueBits k := by
  fin_cases k <;>
    norm_num [addConstant, Builder.emit, residueBits, inventory, instructionClauses,
      gateFormula] <;> omega

private theorem flatMap_length_const {A B : Type} (xs : List A) (f : A → List B)
    (k : Nat) (hf : ∀ x, (f x).length = k) :
    (xs.flatMap f).length = xs.length * k := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp [List.flatMap_cons, hf, ih, Nat.add_mul, Nat.add_comm]

private theorem endpoint_filter_length (n : Nat) (f g : Nat → Nat) :
    ((List.range n).flatMap (fun w => equalityFormula (f w) (g w))).length = 2*n := by
  rw [flatMap_length_const _ _ 2 (fun _ => equalityFormula_clause_count _ _)]
  simp [Nat.mul_comm]

private theorem retained_filter_length (n : Nat) :
    ((List.range n).flatMap (fun i => retainVariable (2+i))).length = n := by
  rw [flatMap_length_const _ _ 1 (fun _ => rfl)]
  simp

theorem filter_count (C : Circuit) (k : Fin 8) :
    (compileResidue C k).filter.length = 9 + 2*C.q + 2*hCount C.gates := by
  simp [compileResidue, endpoint_filter_length, retained_filter_length,
    equalityFormula_clause_count] <;> omega

theorem actual_emitted_resources (C : Circuit) (k : Fin 8) :
    let h := hCount C.gates
    let t := tCount C.gates
    let c := cxCount C.gates
    let E := compileResidue C k
    E.ninputs + E.program.length = 6*h+10*t+2*c+5+residueBits k ∧
    (emittedCNF E).length = 16*h+36*t+8*c+2*C.q+20+4*residueBits k := by
  let n := 2 + 2*hCount C.gates
  let B : Builder := ⟨n, []⟩
  let P := runPath C.gates (initialPath C 2) B
  let Q := runPath C.gates (initialPath C (2+hCount C.gates)) P.2
  let R := addConstant Q.1.phase k.val Q.2
  have hp := run_resources C.gates (initialPath C 2) B
  have hq := run_resources C.gates (initialPath C (2+hCount C.gates)) P.2
  have hr := comparison_resources Q.1.phase k Q.2
  have hf := filter_count C k
  change P.2.next = _ ∧ P.2.reversed.length = _ ∧ inventory P.2.reversed = _ at hp
  change Q.2.next = _ ∧ Q.2.reversed.length = _ ∧ inventory Q.2.reversed = _ at hq
  change R.2.next = _ ∧ R.2.reversed.length = _ ∧ inventory R.2.reversed = _ at hr
  simp only [emittedCNF, List.length_append, compile_length_inventory, hf]
  change n + R.2.reversed.reverse.length = _ ∧
    inventory R.2.reversed.reverse + (9+2*C.q+2*hCount C.gates) = _
  simp only [List.length_reverse, inventory_reverse]
  rw [hr.2.1, hr.2.2, hq.2.1, hq.2.2, hp.2.1, hp.2.2,
    pathVariables_eq, pathClauses_eq]
  simp [B, inventory, n]
  <;> omega

/-- Exact well-formedness of concatenated functional programs. -/
theorem wellFormed_append (p q : Program) (n : Nat)
    (hp : WellFormed n p) (hq : WellFormed (n+p.length) q) :
    WellFormed n (p ++ q) := by
  induction p generalizing n with
  | nil => simpa using hq
  | cons g p ih =>
    obtain ⟨hl, hr, ht⟩ := hp
    refine ⟨hl, hr, ih (n+1) ht ?_⟩
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using hq

structure Ready (base : Nat) (B : Builder) : Prop where
  next_eq : B.next = base + B.reversed.length
  wf : WellFormed base B.reversed.reverse

structure Below (P : Path) (n : Nat) : Prop where
  wire : ∀ w, P.wire w < n
  lo : P.phase.lo < n
  mid : P.phase.mid < n
  hi : P.phase.hi < n

theorem step_code_wf (g : Gate) (P : Path) (n : Nat)
    (hp : Below P n) (hc : ∀ w, g = Gate.h w → P.choice < n) :
    WellFormed n (stepCode g P n) := by
  cases g with
  | h w =>
    have hw := hp.wire w
    have hh := hp.hi
    have hch := hc w rfl
    simp only [stepCode, WellFormed]
    omega
  | t w =>
    have hw := hp.wire w
    have hl := hp.lo
    have hm := hp.mid
    have hh := hp.hi
    simp only [stepCode, WellFormed]
    omega
  | cx a b =>
    have ha := hp.wire a
    have hb := hp.wire b
    simp only [stepCode, WellFormed]
    omega

theorem step_below (g : Gate) (P : Path) (B : Builder) (hp : Below P B.next)
    (hc : ∀ w, g = Gate.h w → P.choice < B.next) :
    Below (step g P B).1 (step g P B).2.next := by
  have hl := hp.lo
  have hm := hp.mid
  have hh := hp.hi
  constructor
  · intro w
    have hw := hp.wire w
    cases g with
    | h v =>
      have hv := hc v rfl
      by_cases h : w = v <;> simp [step, Builder.emit, changeWire, h] <;> omega
    | t v => simp [step, Builder.emit] <;> omega
    | cx a b =>
      by_cases h : w = b <;> simp [step, Builder.emit, changeWire, h] <;> omega
  · cases g <;> simp [step, Builder.emit] <;> omega
  · cases g <;> simp [step, Builder.emit] <;> omega
  · cases g <;> simp [step, Builder.emit] <;> omega

theorem step_choice_remaining (g : Gate) (gs : List Gate) (P : Path) (B : Builder) :
    (step g P B).1.choice + hCount gs = P.choice + hCount (g :: gs) := by
  cases g <;> simp [step, Builder.emit, hCount] <;> omega

theorem step_ready (base : Nat) (g : Gate) (P : Path) (B : Builder)
    (hb : Ready base B) (hp : Below P B.next)
    (hc : ∀ w, g = Gate.h w → P.choice < B.next) :
    Ready base (step g P B).2 := by
  have ha := step_append g P B
  have hl := congrArg List.length ha
  simp only [List.length_reverse, List.length_append, step_code_length] at hl
  refine ⟨?_, ?_⟩
  · rw [step_next, hl, hb.next_eq]
    omega
  · rw [ha]
    apply wellFormed_append _ _ _ hb.wf
    simpa only [List.length_reverse, ← hb.next_eq] using step_code_wf g P B.next hp hc

theorem run_ready (gs : List Gate) (base : Nat) (P : Path) (B : Builder)
    (hb : Ready base B) (hp : Below P B.next)
    (hc : P.choice + hCount gs ≤ base) :
    Ready base (runPath gs P B).2 ∧ Below (runPath gs P B).1 (runPath gs P B).2.next := by
  induction gs generalizing P B with
  | nil => exact ⟨hb, hp⟩
  | cons g gs ih =>
    have hchoice : ∀ w, g = Gate.h w → P.choice < B.next := by
      intro w hw
      subst g
      simp only [hCount] at hc
      have hn := hb.next_eq
      omega
    have h1 := step_ready base g P B hb hp hchoice
    have h2 := step_below g P B hp hchoice
    have h3 := step_choice_remaining g gs P B
    exact ih (step g P B).1 (step g P B).2 h1 h2 (by omega)

theorem comparison_ready (base : Nat) (p : Phase) (k : Fin 8) (B : Builder)
    (hb : Ready base B) (hn : 1 < B.next)
    (hl : p.lo < B.next) (hm : p.mid < B.next) (hh : p.hi < B.next) :
    Ready base (addConstant p k.val B).2 := by
  have hr := comparison_resources p k B
  constructor
  · rw [hr.1, hr.2.1, hb.next_eq]
    omega
  · rw [comparison_append]
    apply wellFormed_append _ _ _ hb.wf
    rw [List.length_reverse, ← hb.next_eq]
    fin_cases k <;>
      norm_num [comparisonCode, addConstant, Builder.emit, WellFormed, List.reverse_cons]
      <;> omega

theorem initial_below (C : Circuit) (offset n : Nat) (hn : 1 < n) :
    Below (initialPath C offset) n := by
  constructor
  · intro w
    cases h : C.initial w <;> simp [initialPath, h] <;> omega
  · simp [initialPath]; omega
  · simp [initialPath]; omega
  · simp [initialPath]; omega

/-- All original independent choices are allocated before emitting either path.
Freshness does not require an oracle for the counts. -/
theorem emitted_wellFormed (C : Circuit) (k : Fin 8) :
    WellFormed (compileResidue C k).ninputs (compileResidue C k).program := by
  let n := 2 + 2*hCount C.gates
  let B : Builder := ⟨n, []⟩
  let P := runPath C.gates (initialPath C 2) B
  let Q := runPath C.gates (initialPath C (2+hCount C.gates)) P.2
  have hb : Ready n B := ⟨by simp [B], trivial⟩
  have hP := run_ready C.gates n (initialPath C 2) B hb
    (initial_below C 2 B.next (by dsimp [B, n]; omega))
    (by simp [initialPath, n]; omega)
  have hQ := run_ready C.gates n (initialPath C (2+hCount C.gates)) P.2
    hP.1 (initial_below C _ P.2.next (by have := hP.1.next_eq; dsimp [n] at this; omega))
    (by simp [initialPath, n]; omega)
  have hR := comparison_ready n Q.1.phase k Q.2 hQ.1
    (by have := hQ.1.next_eq; dsimp [n] at this; omega)
    hQ.2.lo hQ.2.mid hQ.2.hi
  exact hR.wf

theorem emitted_count_without_freshness_premise (C : Circuit) (k : Fin 8) :
    Fintype.card {output : Fin ((compileResidue C k).ninputs +
      (compileResidue C k).program.length) → Bool //
      evalFormula (emittedCNF (compileResidue C k)) (finiteAssignment output) = true} =
    Fintype.card {input : Fin (compileResidue C k).ninputs → Bool //
      evalFormula (compileResidue C k).filter
        (finiteAssignment (finiteExecution (compileResidue C k).program
          (compileResidue C k).ninputs input)) = true} := by
  exact count_from_functional_execution _ (emitted_wellFormed C k)

end GRWTSK.QuantumReconstruction.QuantumEmitterAccounting
