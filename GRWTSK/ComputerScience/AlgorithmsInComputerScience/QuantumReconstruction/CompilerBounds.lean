/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.FunctionalCNF
import Mathlib.Data.Fintype.BigOperators

/-!
# Parsimonious finite counting and paired-path accounting bounds

Local source attribution: grwtsk contributors.

The first part proves actual cardinality preservation for the Boolean compiler
in `FunctionalCNF`: auxiliary outputs are uniquely determined, including when
an arbitrary additional CNF filter is imposed.

The second part verifies the proposed paired-path resource formulas as natural
number inequalities. These formulas are an accounting specification. This file
does not identify them with the emitted resources of a complete H/T/CNOT-to-CNF
compiler, and does not establish the missing quantum path-semantics bridge.
-/

namespace GRWTSK.QuantumReconstruction.FunctionalCNF

/-- Satisfying assignments on exactly the declared input and auxiliary variables. -/
abbrev Solutions (program : Program) (n : Nat) :=
  {output : Fin (n + program.length) → Bool //
    evalFormula (compile n program) (finiteAssignment output) = true}

/-- The compiler preserves one model per input vector, with no auxiliary multiplicity. -/
def solutionEquiv (program : Program) (n : Nat) (hwf : WellFormed n program) :
    (Fin n → Bool) ≃ Solutions program n where
  toFun input := ⟨finiteExecution program n input,
    finiteExecution_satisfies program n input hwf⟩
  invFun output := restrictInputs program n output.val
  left_inv input := finiteExecution_restrict program n input
  right_inv output := by
    apply Subtype.ext
    exact finiteExecution_reconstruct program n hwf output.val output.property

/-- Counting all declared variables gives precisely `2 ^ n` models. -/
theorem solution_count (program : Program) (n : Nat) (hwf : WellFormed n program) :
    Fintype.card (Solutions program n) = 2 ^ n := by
  rw [← Fintype.card_congr (solutionEquiv program n hwf)]
  simp

/-- A CNF filter on the determined output vector selects the same input witnesses. -/
def filteredSolutionEquiv (program : Program) (n : Nat) (hwf : WellFormed n program)
    (filter : Formula) :
    {input : Fin n → Bool //
      evalFormula filter (finiteAssignment (finiteExecution program n input)) = true} ≃
    {output : Fin (n + program.length) → Bool //
      evalFormula (compile n program ++ filter) (finiteAssignment output) = true} where
  toFun input := ⟨finiteExecution program n input.val, by
    rw [evalFormula_append, Bool.and_eq_true]
    exact ⟨finiteExecution_satisfies program n input.val hwf, input.property⟩⟩
  invFun output := ⟨restrictInputs program n output.val, by
    have hsat := output.property
    rw [evalFormula_append, Bool.and_eq_true] at hsat
    rw [finiteExecution_reconstruct program n hwf output.val hsat.1]
    exact hsat.2⟩
  left_inv input := by
    apply Subtype.ext
    exact finiteExecution_restrict program n input.val
  right_inv output := by
    apply Subtype.ext
    have hsat := output.property
    rw [evalFormula_append, Bool.and_eq_true] at hsat
    exact finiteExecution_reconstruct program n hwf output.val hsat.1

/-- Parsimonious counting remains valid after appending actual filtering clauses. -/
theorem filtered_solution_count (program : Program) (n : Nat)
    (hwf : WellFormed n program) (filter : Formula) :
    Fintype.card {output : Fin (n + program.length) → Bool //
      evalFormula (compile n program ++ filter) (finiteAssignment output) = true} =
    Fintype.card {input : Fin n → Bool //
      evalFormula filter (finiteAssignment (finiteExecution program n input)) = true} :=
  (Fintype.card_congr (filteredSolutionEquiv program n hwf filter)).symm

end GRWTSK.QuantumReconstruction.FunctionalCNF

namespace GRWTSK.QuantumReconstruction

/-- Specified variable accounting for two paths and their comparison circuitry. -/
def pairedPathVariableBudget (h t c : Nat) : Nat :=
  6 * h + 10 * t + 2 * c + 11

/-- Specified clause accounting, including two clauses per retained endpoint bit. -/
def pairedPathClauseBudget (h t c q : Nat) : Nat :=
  16 * h + 36 * t + 8 * c + 2 * q + 41

/-- The specified variable budget is at most ten per gate plus eleven. -/
theorem pairedPath_variables_le (h t c : Nat) :
    pairedPathVariableBudget h t c ≤ 10 * (h + t + c) + 11 := by
  unfold pairedPathVariableBudget
  omega

/-- Given the active-wire premise, the specified clause budget is linear. -/
theorem pairedPath_clauses_le (h t c q : Nat)
    (hactive : q ≤ 2 * (h + t + c) + 1) :
    pairedPathClauseBudget h t c q ≤ 40 * (h + t + c) + 43 := by
  unfold pairedPathClauseBudget
  omega

/-- The coarser proposed uniform clause bound follows with room to spare. -/
theorem pairedPath_clauses_le_fifty (h t c q : Nat)
    (hactive : q ≤ 2 * (h + t + c) + 1) :
    pairedPathClauseBudget h t c q ≤ 50 * (h + t + c) + 50 := by
  have := pairedPath_clauses_le h t c q hactive
  omega

/-- An external total gate cap can replace the three separate operation counts. -/
theorem pairedPath_budget_under_cap (h t c q m : Nat)
    (hgate : h + t + c ≤ m) (hactive : q ≤ 2 * m + 1) :
    pairedPathVariableBudget h t c ≤ 10 * m + 11 ∧
      pairedPathClauseBudget h t c q ≤ 40 * m + 43 := by
  unfold pairedPathVariableBudget pairedPathClauseBudget
  omega

end GRWTSK.QuantumReconstruction
