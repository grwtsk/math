/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Source-derived doubled paths in the fixed Clifford+T grammar

The finite path construction uses the actual basis input, addressed ordered
gate word, and selected output. Counts are constructed from that word and
are not oracle inputs. This file proves the path-count symmetry and scalar
normalization. Its path semantics is NOT silently identified with a separately
defined Hilbert-space circuit semantics or with the Python JSON decoder.
Those source-refinement obligations are recorded beside this file.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.CircuitSource

def sourceIdentifier : String := "explicit-clifford-t-selected-qubit-v1"
def sourceFormat : String := "finite-word-quantum-circuit-v1"

inductive OneGate where
  | h | x | y | z | s | sdg | t | tdg
  deriving DecidableEq, Repr

inductive TwoGate where
  | cnot | cz | swap
  deriving DecidableEq, Repr

inductive GateTag where
  | one (g : OneGate)
  | two (g : TwoGate)
  deriving DecidableEq, Repr

/-- Exactly the gate spellings accepted by the preserved source reference. -/
def decodeGateTag : String → Option GateTag
  | "H" => some (.one .h)
  | "X" => some (.one .x)
  | "Y" => some (.one .y)
  | "Z" => some (.one .z)
  | "S" => some (.one .s)
  | "Sdg" | "SDG" => some (.one .sdg)
  | "T" => some (.one .t)
  | "Tdg" | "TDG" => some (.one .tdg)
  | "CNOT" => some (.two .cnot)
  | "CZ" => some (.two .cz)
  | "SWAP" => some (.two .swap)
  | _ => none

theorem accepted_inverse_aliases :
    decodeGateTag "SDG" = decodeGateTag "Sdg" ∧
    decodeGateTag "TDG" = decodeGateTag "Tdg" := by decide

inductive Gate (n : ℕ) where
  | one (g : OneGate) (q : Fin n)
  | two (g : TwoGate) (q r : Fin n) (distinct : q ≠ r)

abbrev Basis (n : ℕ) := Fin n → Bool
abbrev PathEndpoint (n : ℕ) := Basis n × ZMod 8

structure Circuit where
  qubits : ℕ
  input : Basis qubits
  gates : List (Gate qubits)
  output : Fin qubits
  bit : Bool

def hadamardCost {n : ℕ} : Gate n → ℕ
  | .one .h _ => 1
  | _ => 0

def hadamards {n : ℕ} : List (Gate n) → ℕ
  | [] => 0
  | g :: gs => hadamardCost g + hadamards gs

def setBit {n : ℕ} (x : Basis n) (q : Fin n) (b : Bool) : Basis n :=
  fun i => if i = q then b else x i

def flipBit {n : ℕ} (x : Basis n) (q : Fin n) : Basis n :=
  setBit x q (!(x q))

/-- One exact unnormalized path update; phase exponents live in Z/8Z. -/
def stepPath {n : ℕ} : Gate n → PathEndpoint n → List (PathEndpoint n)
  | .one .h q, (x, j) =>
      [(setBit x q false, j), (setBit x q true, j + if x q then 4 else 0)]
  | .one .x q, (x, j) => [(flipBit x q, j)]
  | .one .y q, (x, j) => [(flipBit x q, j + if x q then 6 else 2)]
  | .one .z q, (x, j) => [(x, j + if x q then 4 else 0)]
  | .one .s q, (x, j) => [(x, j + if x q then 2 else 0)]
  | .one .sdg q, (x, j) => [(x, j + if x q then 6 else 0)]
  | .one .t q, (x, j) => [(x, j + if x q then 1 else 0)]
  | .one .tdg q, (x, j) => [(x, j + if x q then 7 else 0)]
  | .two .cnot q r _, (x, j) => [(if x q then flipBit x r else x, j)]
  | .two .cz q r _, (x, j) => [(x, j + if x q && x r then 4 else 0)]
  | .two .swap q r _, (x, j) => [(setBit (setBit x q (x r)) r (x q), j)]

def stepPaths {n : ℕ} (g : Gate n) (ps : List (PathEndpoint n)) :=
  ps.flatMap (stepPath g)

def runPaths {n : ℕ} : List (Gate n) → List (PathEndpoint n) → List (PathEndpoint n)
  | [], ps => ps
  | g :: gs, ps => runPaths gs (stepPaths g ps)

def sourcePaths (C : Circuit) : List (PathEndpoint C.qubits) :=
  runPaths C.gates [(C.input, 0)]

theorem stepPath_length {n : ℕ} (g : Gate n) (p : PathEndpoint n) :
    (stepPath g p).length = 2 ^ hadamardCost g := by
  cases p with
  | mk x j =>
    cases g with
    | one g q => cases g <;> simp [stepPath, hadamardCost]
    | two g q r h => cases g <;> simp [stepPath, hadamardCost]

theorem stepPaths_length {n : ℕ} (g : Gate n) (ps : List (PathEndpoint n)) :
    (stepPaths g ps).length = 2 ^ hadamardCost g * ps.length := by
  induction ps with
  | nil => simp [stepPaths]
  | cons p ps ih =>
    simp only [stepPaths, List.flatMap_cons, List.length_append, stepPath_length,
      List.length_cons] at *
    rw [ih]
    ring

theorem runPaths_length {n : ℕ} (gs : List (Gate n)) (ps : List (PathEndpoint n)) :
    (runPaths gs ps).length = 2 ^ hadamards gs * ps.length := by
  induction gs generalizing ps with
  | nil => simp [runPaths, hadamards]
  | cons g gs ih =>
    simp only [runPaths, hadamards, ih, stepPaths_length, pow_add]
    ring

theorem sourcePaths_length (C : Circuit) :
    (sourcePaths C).length = 2 ^ hadamards C.gates := by
  simp [sourcePaths, runPaths_length]

section PhaseCounts

variable {P : Type*} [Fintype P] [DecidableEq P]

/-- The endpoint predicate includes both equality and selected-qubit acceptance. -/
def acceptsPair {n : ℕ} (endpoint : P → Basis n) (q : Fin n) (b : Bool)
    (p : P × P) : Prop := endpoint p.1 = endpoint p.2 ∧ endpoint p.1 q = b

omit [Fintype P] [DecidableEq P] in
theorem acceptsPair_swap {n : ℕ} (endpoint : P → Basis n) (q : Fin n) (b : Bool)
    (p : P × P) : acceptsPair endpoint q b (p.2, p.1) ↔ acceptsPair endpoint q b p := by
  rcases p with ⟨s, t⟩
  constructor
  · rintro ⟨h, hb⟩
    exact ⟨h.symm, h ▸ hb⟩
  · rintro ⟨h, hb⟩
    exact ⟨h.symm, h ▸ hb⟩

def phaseFiber {n : ℕ} (endpoint : P → Basis n) (phase : P → ZMod 8)
    (q : Fin n) (b : Bool) (j : ZMod 8) : Finset (P × P) := by
  letI : DecidablePred (acceptsPair endpoint q b) := fun p => by
    unfold acceptsPair
    infer_instance
  exact Finset.univ.filter (fun p => acceptsPair endpoint q b p ∧ phase p.1 - phase p.2 = j)

def phaseCount {n : ℕ} (endpoint : P → Basis n) (phase : P → ZMod 8)
    (q : Fin n) (b : Bool) (j : ZMod 8) : ℕ :=
  (phaseFiber endpoint phase q b j).card

omit [DecidableEq P] in
theorem phaseCount_neg {n : ℕ} (endpoint : P → Basis n) (phase : P → ZMod 8)
    (q : Fin n) (b : Bool) (j : ZMod 8) :
    phaseCount endpoint phase q b (-j) = phaseCount endpoint phase q b j := by
  classical
  unfold phaseCount
  apply Finset.card_bij (fun p _ => (p.2, p.1))
  · intro p hp
    simp only [phaseFiber, Finset.mem_filter, Finset.mem_univ, true_and] at hp ⊢
    refine ⟨(acceptsPair_swap endpoint q b p).mpr hp.1, ?_⟩
    have hh := congrArg Neg.neg hp.2
    simpa only [neg_sub, neg_neg] using hh
  · intro p hp r hr heq
    exact Prod.ext (congrArg Prod.snd heq) (congrArg Prod.fst heq)
  · intro p hp
    refine ⟨(p.2, p.1), ?_, rfl⟩
    simp only [phaseFiber, Finset.mem_filter, Finset.mem_univ, true_and] at hp ⊢
    exact ⟨(acceptsPair_swap endpoint q b p).mpr hp.1,
      by simpa only [neg_sub] using congrArg Neg.neg hp.2⟩

end PhaseCounts

def sourceCount (C : Circuit) (j : ZMod 8) : ℕ :=
  phaseCount (fun p : Fin (sourcePaths C).length => (sourcePaths C)[p].1)
    (fun p : Fin (sourcePaths C).length => (sourcePaths C)[p].2) C.output C.bit j

theorem sourceCount_neg (C : Circuit) (j : ZMod 8) :
    sourceCount C (-j) = sourceCount C j := phaseCount_neg _ _ _ _ _

theorem sourceCount_pairs (C : Circuit) :
    sourceCount C 7 = sourceCount C 1 ∧
    sourceCount C 6 = sourceCount C 2 ∧
    sourceCount C 5 = sourceCount C 3 := by
  have h1 := sourceCount_neg C 1
  have h2 := sourceCount_neg C 2
  have h3 := sourceCount_neg C 3
  exact ⟨h1, h2, h3⟩

/-- Real parts of the eight oriented eighth-root phases. -/
noncomputable def phaseReal (j : Fin 8) : ℝ :=
  ![1, Real.sqrt 2 / 2, 0, -(Real.sqrt 2 / 2), -1,
    -(Real.sqrt 2 / 2), 0, Real.sqrt 2 / 2] j

noncomputable def sourceScalar (C : Circuit) : ℝ :=
  ∑ j : Fin 8, (sourceCount C (j.val : ZMod 8) : ℝ) * phaseReal j

def sourceU (C : Circuit) : ℤ :=
  (sourceCount C 0 : ℤ) - (sourceCount C 4 : ℤ)

def sourceV (C : Circuit) : ℤ :=
  (sourceCount C 1 : ℤ) - (sourceCount C 3 : ℤ)

theorem sourceScalar_normalization (C : Circuit) :
    sourceScalar C = (sourceU C : ℝ) + (sourceV C : ℝ) * Real.sqrt 2 := by
  obtain ⟨h1, h2, h3⟩ := sourceCount_pairs C
  norm_num [sourceScalar, phaseReal, Fin.sum_univ_succ, sourceU, sourceV]
  rw [h1, h3]
  ring

noncomputable def sourceProbability (C : Circuit) : ℝ :=
  sourceScalar C / (2 : ℝ) ^ hadamards C.gates

theorem sourceProbability_scaled (C : Circuit) :
    (2 : ℝ) ^ hadamards C.gates * sourceProbability C = sourceScalar C := by
  unfold sourceProbability
  exact mul_div_cancel₀ _ (pow_ne_zero _ (by norm_num))

/-- Five angular bits preserve a root's exponent; they do not count records. -/
theorem sector32_identity {R : Type*} [Monoid R] (zeta32 : R) (j : ℕ) :
    (zeta32 ^ 4) ^ j = zeta32 ^ (4 * j) := by rw [pow_mul]

end GRWTSK.QuantumComputation.CircuitSource
