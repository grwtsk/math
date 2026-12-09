/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Std
import Lean.Elab.Tactic.Omega

/-!
# Functional Boolean gates and parsimonious auxiliary extensions

Local source attribution: grwtsk contributors.

This file formalizes the Boolean core used by the paired-path counting
construction. It does not assert that a quantum circuit has already been
translated to these gates. The quantum path semantics and their translation
are separate obligations.

Every gate gets a fresh output variable, and its inputs refer to the earlier
variable prefix. The compiled clauses are actual AND/OR/XOR Tseitin clauses.
The main theorems construct a satisfying extension and prove uniqueness on
all variables occurring in the finite program.
-/

namespace GRWTSK.QuantumReconstruction.FunctionalCNF

abbrev Assignment := Nat → Bool

structure Literal where
  index : Nat
  positive : Bool
  deriving DecidableEq, Repr

abbrev Clause := List Literal
abbrev Formula := List Clause

def pos (v : Nat) : Literal := ⟨v, true⟩
def neg (v : Nat) : Literal := ⟨v, false⟩

def Literal.eval (literal : Literal) (assignment : Assignment) : Bool :=
  if literal.positive then assignment literal.index else !(assignment literal.index)

def evalClause (clause : Clause) (assignment : Assignment) : Bool :=
  clause.any (fun literal => literal.eval assignment)

def evalFormula (formula : Formula) (assignment : Assignment) : Bool :=
  formula.all (fun clause => evalClause clause assignment)

@[simp] theorem evalFormula_append (first second : Formula) (assignment : Assignment) :
    evalFormula (first ++ second) assignment =
      (evalFormula first assignment && evalFormula second assignment) := by
  simp [evalFormula]

inductive Operation where
  | andGate
  | orGate
  | xorGate
  deriving DecidableEq, Repr

def Operation.eval : Operation → Bool → Bool → Bool
  | .andGate, a, b => a && b
  | .orGate, a, b => a || b
  | .xorGate, a, b => xor a b

/-- Functional Tseitin encoding of one gate. All clauses have width at most three. -/
def gateFormula (op : Operation) (a b out : Nat) : Formula :=
  match op with
  | .andGate =>
      [[neg a, neg b, pos out], [pos a, neg out], [pos b, neg out]]
  | .orGate =>
      [[pos a, pos b, neg out], [neg a, pos out], [neg b, pos out]]
  | .xorGate =>
      [[pos a, pos b, neg out], [pos a, neg b, pos out],
       [neg a, pos b, pos out], [neg a, neg b, neg out]]

/-- The clauses describe the complete graph of the Boolean operation. -/
theorem gateFormula_correct (op : Operation) (a b out : Nat) (assignment : Assignment) :
    evalFormula (gateFormula op a b out) assignment = true ↔
      assignment out = op.eval (assignment a) (assignment b) := by
  cases op <;>
    cases ha : assignment a <;>
    cases hb : assignment b <;>
    cases ho : assignment out <;>
    simp [gateFormula, evalFormula, evalClause, Literal.eval, pos, neg,
      Operation.eval, ha, hb, ho]

/-- Equality is encoded by two clauses, without introducing a free auxiliary variable. -/
def equalityFormula (a b : Nat) : Formula :=
  [[neg a, pos b], [pos a, neg b]]

theorem equalityFormula_correct (a b : Nat) (assignment : Assignment) :
    evalFormula (equalityFormula a b) assignment = true ↔ assignment a = assignment b := by
  cases ha : assignment a <;> cases hb : assignment b <;>
    simp [equalityFormula, evalFormula, evalClause, Literal.eval, pos, neg, ha, hb]

/-- Tautologies retain an explicitly counted variable without constraining its value. -/
def retainVariable (v : Nat) : Formula := [[pos v, neg v]]

theorem retainVariable_correct (v : Nat) (assignment : Assignment) :
    evalFormula (retainVariable v) assignment = true := by
  cases hv : assignment v <;>
    simp [retainVariable, evalFormula, evalClause, Literal.eval, pos, neg, hv]

structure Instruction where
  operation : Operation
  left : Nat
  right : Nat
  deriving DecidableEq, Repr

abbrev Program := List Instruction

/-- At stage `n`, variables below `n` have already been defined. -/
def WellFormed : Nat → Program → Prop
  | _, [] => True
  | n, gate :: rest =>
      gate.left < n ∧ gate.right < n ∧ WellFormed (n + 1) rest

/-- The current output variable is always fresh. -/
def compile : Nat → Program → Formula
  | _, [] => []
  | n, gate :: rest =>
      gateFormula gate.operation gate.left gate.right n ++ compile (n + 1) rest

/-- Update one variable, leaving the remaining assignment unchanged. -/
def write (assignment : Assignment) (v : Nat) (value : Bool) : Assignment :=
  fun index => if index = v then value else assignment index

@[simp] theorem write_same (assignment : Assignment) (v : Nat) (value : Bool) :
    write assignment v value v = value := by
  simp [write]

theorem write_of_ne (assignment : Assignment) (v index : Nat) (value : Bool)
    (hne : index ≠ v) :
    write assignment v value index = assignment index := by
  simp [write, hne]

/-- Execute each functional gate once; the gate order is part of the source. -/
def execute : Assignment → Nat → Program → Assignment
  | assignment, _, [] => assignment
  | assignment, n, gate :: rest =>
      execute (write assignment n
        (gate.operation.eval (assignment gate.left) (assignment gate.right))) (n + 1) rest

/-- Later writes preserve every variable of the earlier prefix. -/
theorem execute_preserves_prefix (program : Program) (assignment : Assignment)
    (n index : Nat) (hindex : index < n) :
    execute assignment n program index = assignment index := by
  induction program generalizing assignment n with
  | nil => rfl
  | cons gate rest ih =>
      simp only [execute]
      rw [ih _ (n + 1) (by omega)]
      exact write_of_ne assignment n index _ (by omega)

/-- The compiled conjunction is the current gate graph followed by the remaining graphs. -/
theorem compile_cons_correct (n : Nat) (gate : Instruction) (rest : Program)
    (assignment : Assignment) :
    evalFormula (compile n (gate :: rest)) assignment = true ↔
      assignment n = gate.operation.eval (assignment gate.left) (assignment gate.right) ∧
      evalFormula (compile (n + 1) rest) assignment = true := by
  simp only [compile, evalFormula, List.all_append, Bool.and_eq_true]
  exact and_congr (gateFormula_correct gate.operation gate.left gate.right n assignment) Iff.rfl

/-- Execution constructs an extension satisfying every emitted clause. -/
theorem execute_satisfies (program : Program) (assignment : Assignment) (n : Nat)
    (hwf : WellFormed n program) :
    evalFormula (compile n program) (execute assignment n program) = true := by
  induction program generalizing assignment n with
  | nil => rfl
  | cons gate rest ih =>
      obtain ⟨hleft, hright, hrest⟩ := hwf
      rw [compile_cons_correct]
      constructor
      · simp only [execute]
        rw [execute_preserves_prefix rest _ (n + 1) n (by omega)]
        rw [execute_preserves_prefix rest _ (n + 1) gate.left (by omega)]
        rw [execute_preserves_prefix rest _ (n + 1) gate.right (by omega)]
        rw [write_same]
        rw [write_of_ne assignment n gate.left _ (by omega)]
        rw [write_of_ne assignment n gate.right _ (by omega)]
      · exact ih _ (n + 1) hrest

/-- A satisfying assignment has the same values as execution on the entire used prefix. -/
theorem satisfying_extension_unique (program : Program) (assignment candidate : Assignment)
    (n : Nat) (hwf : WellFormed n program)
    (hinput : ∀ index, index < n → candidate index = assignment index)
    (hsat : evalFormula (compile n program) candidate = true) :
    ∀ index, index < n + program.length →
      candidate index = execute assignment n program index := by
  induction program generalizing assignment n with
  | nil =>
      intro index hindex
      exact hinput index (by simpa using hindex)
  | cons gate rest ih =>
      obtain ⟨hleft, hright, hrest⟩ := hwf
      obtain ⟨hgate, htail⟩ := (compile_cons_correct n gate rest candidate).mp hsat
      let next := write assignment n
        (gate.operation.eval (assignment gate.left) (assignment gate.right))
      have hnext : ∀ index, index < n + 1 → candidate index = next index := by
        intro index hindex
        by_cases heq : index = n
        · subst index
          dsimp [next]
          rw [write_same, hgate, hinput gate.left hleft, hinput gate.right hright]
        · have hlt : index < n := by omega
          dsimp [next]
          rw [write_of_ne assignment n index _ heq]
          exact hinput index hlt
      intro index hindex
      exact ih next (n + 1) hrest hnext htail index (by
        simp only [List.length_cons] at hindex
        omega)

/-- A well-formed compiled program depends only on its finite variable prefix. -/
theorem compile_sat_congr (program : Program) (n : Nat) (hwf : WellFormed n program)
    (first second : Assignment)
    (hagrees : ∀ index, index < n + program.length → first index = second index) :
    evalFormula (compile n program) first = true ↔
      evalFormula (compile n program) second = true := by
  induction program generalizing n with
  | nil => rfl
  | cons gate rest ih =>
      obtain ⟨hleft, hright, hrest⟩ := hwf
      have hn := hagrees n (by simp only [List.length_cons]; omega)
      have hl := hagrees gate.left (by simp only [List.length_cons]; omega)
      have hr := hagrees gate.right (by simp only [List.length_cons]; omega)
      rw [compile_cons_correct, compile_cons_correct, hn, hl, hr]
      apply and_congr Iff.rfl
      apply ih (n + 1) hrest
      intro index hindex
      apply hagrees index
      simp only [List.length_cons]
      omega

/-- Interpret a finite assignment as a total function, padding unused variables by `false`. -/
def finiteAssignment {n : Nat} (assignment : Fin n → Bool) : Assignment :=
  fun index => if hindex : index < n then assignment ⟨index, hindex⟩ else false

@[simp] theorem finiteAssignment_at {n : Nat} (assignment : Fin n → Bool) (index : Fin n) :
    finiteAssignment assignment index.val = assignment index := by
  simp [finiteAssignment, index.isLt]

/-- The finite vector of all input and gate-output bits. -/
def finiteExecution (program : Program) (n : Nat) (input : Fin n → Bool) :
    Fin (n + program.length) → Bool :=
  fun index => execute (finiteAssignment input) n program index.val

/-- Restrict a complete finite assignment to the free input bits. -/
def restrictInputs (program : Program) (n : Nat)
    (output : Fin (n + program.length) → Bool) : Fin n → Bool :=
  fun index => output ⟨index.val, by have := index.isLt; omega⟩

/-- Finite execution fixes precisely the supplied input vector. -/
theorem finiteExecution_restrict (program : Program) (n : Nat) (input : Fin n → Bool) :
    restrictInputs program n (finiteExecution program n input) = input := by
  funext index
  dsimp [restrictInputs, finiteExecution]
  rw [execute_preserves_prefix program _ n index.val index.isLt]
  exact finiteAssignment_at input index

/-- The finite output of execution satisfies the actual compiled CNF. -/
theorem finiteExecution_satisfies (program : Program) (n : Nat) (input : Fin n → Bool)
    (hwf : WellFormed n program) :
    evalFormula (compile n program)
      (finiteAssignment (finiteExecution program n input)) = true := by
  apply (compile_sat_congr program n hwf
    (execute (finiteAssignment input) n program)
    (finiteAssignment (finiteExecution program n input)) ?_).mp
    (execute_satisfies program (finiteAssignment input) n hwf)
  intro index hindex
  simp [finiteAssignment, finiteExecution, hindex]

/-- Every satisfying finite assignment is exactly execution on its own input prefix. -/
theorem finiteExecution_reconstruct (program : Program) (n : Nat)
    (hwf : WellFormed n program) (output : Fin (n + program.length) → Bool)
    (hsat : evalFormula (compile n program) (finiteAssignment output) = true) :
    finiteExecution program n (restrictInputs program n output) = output := by
  have hinputs : ∀ index, index < n →
      finiteAssignment output index = finiteAssignment (restrictInputs program n output) index := by
    intro index hindex
    have htotal : index < n + program.length := by omega
    simp [finiteAssignment, restrictInputs, hindex, htotal]
  have huniq := satisfying_extension_unique program
    (finiteAssignment (restrictInputs program n output)) (finiteAssignment output) n
    hwf hinputs hsat
  funext index
  have hindex := huniq index.val index.isLt
  simpa [finiteExecution] using hindex.symm

/-- Existence and uniqueness on an explicit finite variable type. -/
theorem finite_unique_extension (program : Program) (n : Nat)
    (hwf : WellFormed n program) (input : Fin n → Bool) :
    ∃ output : Fin (n + program.length) → Bool,
      restrictInputs program n output = input ∧
      evalFormula (compile n program) (finiteAssignment output) = true ∧
      ∀ candidate : Fin (n + program.length) → Bool,
        restrictInputs program n candidate = input →
        evalFormula (compile n program) (finiteAssignment candidate) = true →
        candidate = output := by
  refine ⟨finiteExecution program n input, finiteExecution_restrict program n input,
    finiteExecution_satisfies program n input hwf, ?_⟩
  intro candidate hinput hsat
  have hrec := finiteExecution_reconstruct program n hwf candidate hsat
  rw [hinput] at hrec
  exact hrec.symm

/-- All program clauses have width at most three. -/
theorem gateFormula_width (op : Operation) (a b out : Nat) :
    ∀ clause ∈ gateFormula op a b out, clause.length ≤ 3 := by
  cases op <;> simp [gateFormula]

theorem compile_width (program : Program) (n : Nat) :
    ∀ clause ∈ compile n program, clause.length ≤ 3 := by
  induction program generalizing n with
  | nil => simp [compile]
  | cons gate rest ih =>
      intro clause hclause
      simp only [compile, List.mem_append] at hclause
      rcases hclause with hhead | htail
      · exact gateFormula_width gate.operation gate.left gate.right n clause hhead
      · exact ih (n + 1) clause htail

theorem andGate_clause_count (a b out : Nat) :
    (gateFormula .andGate a b out).length = 3 := rfl

theorem orGate_clause_count (a b out : Nat) :
    (gateFormula .orGate a b out).length = 3 := rfl

theorem xorGate_clause_count (a b out : Nat) :
    (gateFormula .xorGate a b out).length = 4 := rfl

theorem equalityFormula_clause_count (a b : Nat) :
    (equalityFormula a b).length = 2 := rfl

/-- The gate encoding uses at most four clauses per gate. -/
theorem gateFormula_length_le (op : Operation) (a b out : Nat) :
    (gateFormula op a b out).length ≤ 4 := by
  cases op <;> simp [gateFormula]

theorem compile_length_le (program : Program) (n : Nat) :
    (compile n program).length ≤ 4 * program.length := by
  induction program generalizing n with
  | nil => simp [compile]
  | cons gate rest ih =>
      have hgate := gateFormula_length_le gate.operation gate.left gate.right n
      have hrest := ih (n + 1)
      simp only [compile, List.length_append, List.length_cons]
      omega

end GRWTSK.QuantumReconstruction.FunctionalCNF
