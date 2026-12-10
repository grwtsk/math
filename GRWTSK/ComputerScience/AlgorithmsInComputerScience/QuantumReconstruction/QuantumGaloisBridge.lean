/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.SourceBornNormalization
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuadraticProbability

/-!
# Source-derived quantum Galois bridge

The involution omega ↦ omega^5 fixes i and negates sqrt 2. At the
unnormalized path level it multiplies every phase exponent by 5 mod 8;
at the circuit level insert Z immediately after each T or Tdg. The signs
of the normalized H gates under the field involution give one common
global phase, which cancels in the Born pairing.

This source proof candidate uses the actual indexed source paths,
counts, and existing probability interface of #1867. Pinned Lean
elaboration, axiom audit and kernel replay are NOT_RUN.
-/

set_option autoImplicit false
open scoped BigOperators

namespace GRWTSK.QuantumReconstruction.QuantumGaloisBridge
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude
open GRWTSK.QuantumReconstruction.SourceBornNormalization

noncomputable section

variable {n : ℕ}

/-- Action on the unnormalized eighth-root path weight. -/
def twistPath (p : PathEndpoint n) : PathEndpoint n := (p.1, 5 * p.2)

private theorem five_four : (5 : ZMod 8) * 4 = 4 := by decide
private theorem five_two : (5 : ZMod 8) * 2 = 2 := by decide
private theorem five_six : (5 : ZMod 8) * 6 = 6 := by decide
private theorem five_one : (5 : ZMod 8) * 1 = 1 + 4 := by decide
private theorem five_seven : (5 : ZMod 8) * 7 = 7 + 4 := by decide

theorem five_iff (x y : ZMod 8) : 5 * x = y ↔ x = 5 * y := by
  fin_cases x <;> fin_cases y <;> decide

theorem twistPath_twice (p : PathEndpoint n) : twistPath (twistPath p) = p := by
  rcases p with ⟨x,j⟩
  have h : (5 : ZMod 8) * 5 = 1 := by decide
  simp [twistPath, ← mul_assoc, h]

/-- No new gate primitive: the conjugate T and Tdg are expressed as the
original gate followed by Z. All even-phase source gates remain unchanged. -/
def twistGate : Gate n → List (Gate n)
  | .one .t q => [.one .t q, .one .z q]
  | .one .tdg q => [.one .tdg q, .one .z q]
  | g => [g]

theorem run_append_gates (gs hs : List (Gate n)) (ps : List (PathEndpoint n)) :
    runPaths (gs ++ hs) ps = runPaths hs (runPaths gs ps) := by
  induction gs generalizing ps with
  | nil => rfl
  | cons g gs ih => simp [runPaths, ih]

theorem run_append_inputs (gs : List (Gate n)) (ps qs : List (PathEndpoint n)) :
    runPaths gs (ps ++ qs) = runPaths gs ps ++ runPaths gs qs := by
  induction gs generalizing ps qs with
  | nil => rfl
  | cons g gs ih => simp [runPaths, stepPaths, List.flatMap_append, ih]

theorem run_empty_inputs (gs : List (Gate n)) :
    runPaths gs ([] : List (PathEndpoint n)) = [] := by
  induction gs with
  | nil => rfl
  | cons g gs ih => simp [runPaths, stepPaths, ih]

/-- The exact local comparison, preserving the order of both H branches. -/
theorem twist_single (g : Gate n) (p : PathEndpoint n) :
    runPaths (twistGate g) [twistPath p] = (stepPath g p).map twistPath := by
  rcases p with ⟨x,j⟩
  cases g with
  | one tag q =>
    cases tag <;> cases hx : x q <;>
      simp [twistGate, runPaths, stepPaths, stepPath, twistPath, hx, mul_add,
        five_four, five_two, five_six, five_one, five_seven, add_assoc]
  | two tag q r hqr =>
    cases tag <;> cases hx : x q <;> cases hy : x r <;>
      simp [twistGate, runPaths, stepPaths, stepPath, twistPath, hx, hy, mul_add,
        five_four]

theorem twist_step (g : Gate n) (ps : List (PathEndpoint n)) :
    runPaths (twistGate g) (ps.map twistPath) = (stepPaths g ps).map twistPath := by
  induction ps with
  | nil => simp [run_empty_inputs, stepPaths]
  | cons p ps ih =>
    change runPaths (twistGate g) ([twistPath p] ++ ps.map twistPath) =
      (stepPath g p ++ stepPaths g ps).map twistPath
    rw [run_append_inputs, twist_single, ih, List.map_append]

theorem twist_run (gs : List (Gate n)) (ps : List (PathEndpoint n)) :
    runPaths (gs.flatMap twistGate) (ps.map twistPath) =
      (runPaths gs ps).map twistPath := by
  induction gs generalizing ps with
  | nil => rfl
  | cons g gs ih =>
    simp only [List.flatMap_cons, run_append_gates, twist_step, ih, runPaths]

theorem hadamards_append (gs hs : List (Gate n)) :
    hadamards (gs ++ hs) = hadamards gs + hadamards hs := by
  induction gs with
  | nil => simp [hadamards]
  | cons g gs ih => simp [hadamards, ih, Nat.add_assoc]

theorem twistGate_hadamards (g : Gate n) :
    hadamards (twistGate g) = hadamardCost g := by
  cases g with
  | one tag q => cases tag <;> simp [twistGate, hadamards, hadamardCost]
  | two tag q r hqr => cases tag <;> simp [twistGate, hadamards, hadamardCost]

theorem twist_hadamards (gs : List (Gate n)) :
    hadamards (gs.flatMap twistGate) = hadamards gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih =>
    simp only [List.flatMap_cons, hadamards_append, twistGate_hadamards, ih, hadamards]

theorem twistGate_length (g : Gate n) : (twistGate g).length ≤ 2 := by
  cases g with
  | one tag q => cases tag <;> simp [twistGate]
  | two tag q r hqr => cases tag <;> simp [twistGate]

theorem twist_length (gs : List (Gate n)) :
    (gs.flatMap twistGate).length ≤ 2 * gs.length := by
  induction gs with
  | nil => simp
  | cons g gs ih =>
    have hg := twistGate_length g
    simp only [List.flatMap_cons, List.length_append, List.length_cons]
    omega

def conjugateCircuit (C : Circuit) : Circuit :=
  { C with gates := C.gates.flatMap twistGate }

theorem conjugate_hadamards (C : Circuit) :
    hadamards (conjugateCircuit C).gates = hadamards C.gates :=
  twist_hadamards C.gates

theorem conjugate_length (C : Circuit) :
    (conjugateCircuit C).gates.length ≤ 2 * C.gates.length :=
  twist_length C.gates

theorem conjugate_paths (C : Circuit) :
    sourcePaths (conjugateCircuit C) = (sourcePaths C).map twistPath := by
  have h := twist_run C.gates [(C.input, (0 : ZMod 8))]
  simpa [sourcePaths, conjugateCircuit, twistPath] using h

section Counts

variable {P Q : Type*} [Fintype P] [Fintype Q]

/-- Reindexing both witnesses is a bijection of the actual matched-pair fibers. -/
theorem phaseCount_reindex (e : P ≃ Q) (ep : Q → Basis n)
    (ph : Q → ZMod 8) (q : Fin n) (b : Bool) (j : ZMod 8) :
    phaseCount (fun p => ep (e p)) (fun p => ph (e p)) q b j =
      phaseCount ep ph q b j := by
  classical
  unfold phaseCount
  apply Finset.card_bij (fun p _ => (e p.1, e p.2))
  · intro p hp
    simpa only [phaseFiber, Finset.mem_filter, Finset.mem_univ, true_and,
      acceptsPair] using hp
  · intro p hp r hr he
    exact Prod.ext (e.injective (congrArg Prod.fst he))
      (e.injective (congrArg Prod.snd he))
  · intro p hp
    refine ⟨(e.symm p.1,e.symm p.2), ?_, ?_⟩
    · simpa [phaseFiber, acceptsPair] using hp
    · simp

theorem phaseCount_twist (ep : P → Basis n) (ph : P → ZMod 8)
    (q : Fin n) (b : Bool) (j : ZMod 8) :
    phaseCount ep (fun p => 5 * ph p) q b j = phaseCount ep ph q b (5*j) := by
  classical
  unfold phaseCount
  congr 1
  ext p
  simp only [phaseFiber, Finset.mem_filter, Finset.mem_univ, true_and,
    ← mul_sub, five_iff]

end Counts

/-- Counts indexed by positions in a list, not by distinct endpoint/phase values. -/
def listCount (ps : List (PathEndpoint n)) (q : Fin n) (b : Bool) (j : ZMod 8) : ℕ :=
  phaseCount (fun p : Fin ps.length => ps[p].1)
    (fun p : Fin ps.length => ps[p].2) q b j

theorem listCount_twist (ps : List (PathEndpoint n)) (q : Fin n)
    (b : Bool) (j : ZMod 8) :
    listCount (ps.map twistPath) q b j = listCount ps q b (5*j) := by
  classical
  let e : Fin (ps.map twistPath).length ≃ Fin ps.length := finCongr (by simp)
  have hep (p : Fin (ps.map twistPath).length) :
      (ps.map twistPath)[p].1 = ps[e p].1 := by simp [e, twistPath]
  have hph (p : Fin (ps.map twistPath).length) :
      (ps.map twistPath)[p].2 = 5 * ps[e p].2 := by simp [e, twistPath]
  unfold listCount
  simp_rw [hep, hph]
  exact (phaseCount_reindex e (fun p => ps[p].1)
    (fun p => 5 * ps[p].2) q b j).trans
    (phaseCount_twist (fun p : Fin ps.length => ps[p].1)
      (fun p : Fin ps.length => ps[p].2) q b j)

theorem sourceCount_conjugate (C : Circuit) (j : ZMod 8) :
    sourceCount (conjugateCircuit C) j = sourceCount C (5*j) := by
  change listCount (sourcePaths (conjugateCircuit C)) C.output C.bit j =
    listCount (sourcePaths C) C.output C.bit (5*j)
  rw [conjugate_paths, listCount_twist]

theorem sourceU_conjugate (C : Circuit) : sourceU (conjugateCircuit C) = sourceU C := by
  unfold sourceU
  rw [sourceCount_conjugate, sourceCount_conjugate, mul_zero, five_four]

theorem sourceV_conjugate (C : Circuit) : sourceV (conjugateCircuit C) = -sourceV C := by
  have h1 : (5 : ZMod 8) * 1 = 5 := by decide
  have h3 : (5 : ZMod 8) * 3 = 7 := by decide
  obtain ⟨h7, _, h5⟩ := sourceCount_pairs C
  unfold sourceV
  rw [sourceCount_conjugate, sourceCount_conjugate, h1, h3, h5, h7]
  ring

theorem source_probability_formula (C : Circuit) :
    sourceProbability C = quadraticValue (sourceU C : ℝ) (sourceV C : ℝ)
      ((2 : ℝ)^hadamards C.gates) := by
  unfold sourceProbability quadraticValue
  rw [sourceScalar_normalization]

theorem conjugate_probability (C : Circuit) :
    sourceProbability (conjugateCircuit C) =
      quadraticValue (sourceU C : ℝ) (-(sourceV C : ℝ)) ((2 : ℝ)^hadamards C.gates) := by
  rw [source_probability_formula, sourceU_conjugate, sourceV_conjugate,
    conjugate_hadamards]
  simp only [Int.cast_neg]

/-- The actual #1867 hypothesis, now derived from source gates and counts.
No coefficient extractor or second probability normalization is assumed. -/
theorem source_pair_bounds (C : Circuit) :
    ProbabilityPairBounds (sourceU C : ℝ) (sourceV C : ℝ)
      ((2 : ℝ)^hadamards C.gates) := by
  constructor
  · rw [← source_probability_formula]
    exact sourceProbability_nonneg C
  · rw [← source_probability_formula]
    exact sourceProbability_le_one C
  · rw [← conjugate_probability]
    exact sourceProbability_nonneg (conjugateCircuit C)
  · rw [← conjugate_probability]
    exact sourceProbability_le_one (conjugateCircuit C)

/-- The sharp interference budget retains the distance from both endpoints. -/
theorem source_interference_bound (C : Circuit) :
    |(sourceV C : ℝ)| * Real.sqrt 2 ≤
      min (sourceU C : ℝ) ((2 : ℝ)^hadamards C.gates - (sourceU C : ℝ)) := by
  have hD : 0 < (2 : ℝ)^hadamards C.gates := by positivity
  obtain ⟨hp0, hp1, hm0, hm1⟩ := numerator_bounds hD (source_pair_bounds C)
  rw [le_min_iff]
  rcases le_total 0 (sourceV C : ℝ) with hb | hb
  · rw [abs_of_nonneg hb]
    constructor <;> linarith
  · rw [abs_of_nonpos hb]
    constructor <;> linarith

theorem source_interval (C : Circuit) :
    (dyadicLower (sourceU C) (sourceV C) (hadamards C.gates) : ℝ) ≤ sourceProbability C ∧
    sourceProbability C ≤ (dyadicUpper (sourceU C) (sourceV C) (hadamards C.gates) : ℝ) ∧
    (dyadicUpper (sourceU C) (sourceV C) (hadamards C.gates) : ℝ) -
      (dyadicLower (sourceU C) (sourceV C) (hadamards C.gates) : ℝ) ≤ 1 / 16 := by
  rw [source_probability_formula]
  exact dyadic_interval_certificate (sourceU C) (sourceV C) (hadamards C.gates)
    (source_pair_bounds C)

theorem source_decision_low (C : Circuit) (h : sourceProbability C ≤ 1 / 3) :
    dyadicDecision (sourceU C) (sourceV C) (hadamards C.gates) = false := by
  apply dyadicDecision_of_low _ _ _ (source_pair_bounds C)
  rw [← source_probability_formula]
  exact h

theorem source_decision_high (C : Circuit) (h : 2 / 3 ≤ sourceProbability C) :
    dyadicDecision (sourceU C) (sourceV C) (hadamards C.gates) = true := by
  apply dyadicDecision_of_high _ _ _ (source_pair_bounds C)
  rw [← source_probability_formula]
  exact h

end
end GRWTSK.QuantumReconstruction.QuantumGaloisBridge
