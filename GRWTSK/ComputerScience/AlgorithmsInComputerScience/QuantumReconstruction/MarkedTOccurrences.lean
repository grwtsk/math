/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.SourceSignatureFourier

/-!
Mark positive T occurrences in source order. The augmented path list identifies each
compiled path with its original index, endpoint and binary phase correction.
-/

set_option autoImplicit false
open scoped BigOperators
namespace GRWTSK.QuantumReconstruction.MarkedT
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude
open BinarySignatureFourier SourceSignatureFourier

variable {q n : ℕ}

/-- A coordinate belongs to this positive T occurrence. Raw gates, including T†, are unchanged. -/
inductive Instr (q n : ℕ)
  | raw (g : Gate q)
  | mark (wire : Fin q) (coordinate : Fin n)

def original : Instr q n → Gate q
  | .raw g => g
  | .mark w _ => .one .t w

def block (t : Bits n) : Instr q n → List (Gate q)
  | .raw g => [g]
  | .mark w i => if t i = 0 then [.one .t w] else
      [.one .t w, .one .t w, .one .t w, .one .t w, .one .t w]

/-- The cursor counts positive T occurrences in the original word only, starting at zero. -/
def annotate (pick : ℕ → Option (Fin n)) : ℕ → List (Gate q) → List (Instr q n)
  | _, [] => []
  | k, g :: gs =>
    match g with
    | .one .t w => ((pick k).elim (.raw (.one .t w)) (.mark w)) :: annotate pick (k+1) gs
    | _ => .raw g :: annotate pick k gs

def tCount : List (Gate q) → ℕ
  | [] => 0
  | .one .t _ :: gs => 1 + tCount gs
  | _ :: gs => tCount gs

/-- The default choice gives a distinct coordinate to every positive T, in source order. -/
def allOccurrences (C : Circuit) (k : ℕ) : Option (Fin (tCount C.gates)) :=
  if h : k < tCount C.gates then some ⟨k,h⟩ else none

theorem annotate_original (pick : ℕ → Option (Fin n)) (k : ℕ) (gs : List (Gate q)) :
    (annotate pick k gs).map original = gs := by
  induction gs generalizing k with
  | nil => rfl
  | cons g gs ih =>
    cases g with
    | one a w => cases a <;> simp [annotate, original, ih]
                 all_goals cases pick k <;> rfl
    | two a w v h => simp [annotate, original, ih]

def projPhase (a : ZMod 2) : ZMod 8 := if a = 0 then 0 else 4

theorem projPhase_add (a b : ZMod 2) : projPhase (a+b) = projPhase a + projPhase b := by
  fin_cases a <;> fin_cases b <;> decide

def oneBit (i : Fin n) (b : Bool) : Bits n := fun j => if j = i ∧ b = true then 1 else 0

theorem dot_oneBit (t : Bits n) (i : Fin n) (b : Bool) :
    dot t (oneBit i b) = if b then t i else 0 := by
  cases b <;> simp [dot, oneBit, mul_ite]

theorem dot_sum_right (t a b : Bits n) : dot t (a+b) = dot t a + dot t b := by
  simp [dot, mul_add, Finset.sum_add_distrib]

abbrev Record (q n : ℕ) := PathEndpoint q × Bits n

def children (g : Instr q n) (u : Record q n) : List (Record q n) :=
  let s := match g with
    | .raw _ => u.2
    | .mark w i => u.2 + oneBit i (u.1.1 w)
  (stepPath (original g) u.1).map fun p => (p,s)

def traceRun : List (Instr q n) → List (Record q n) → List (Record q n)
  | [], ps => ps
  | g :: gs, ps => traceRun gs (ps.flatMap (children g))

def project (t : Bits n) (u : Record q n) : PathEndpoint q :=
  (u.1.1, u.1.2 + projPhase (dot t u.2))

theorem run_append (gs hs : List (Gate q)) (ps : List (PathEndpoint q)) :
    runPaths (gs ++ hs) ps = runPaths hs (runPaths gs ps) := by
  induction gs generalizing ps with
  | nil => rfl
  | cons g gs ih => exact ih _

theorem run_distrib (gs : List (Gate q)) (ps qs : List (PathEndpoint q)) :
    runPaths gs (ps ++ qs) = runPaths gs ps ++ runPaths gs qs := by
  induction gs generalizing ps qs with
  | nil => rfl
  | cons g gs ih => simp only [runPaths, stepPaths, List.flatMap_append, ih]

theorem run_empty (gs : List (Gate q)) : runPaths gs [] = [] := by
  induction gs with
  | nil => rfl
  | cons g gs ih => exact ih

theorem children_project (g : Instr q n) (t : Bits n) (u : Record q n) :
    (children g u).map (project t) = runPaths (block t g) [project t u] := by
  rcases u with ⟨⟨x,j⟩,s⟩
  cases g with
  | raw g =>
    cases g with
    | one a w => cases a <;> simp [children, original, project, block, runPaths,
                                  stepPaths, stepPath, add_assoc, add_comm, add_left_comm]
    | two a w v hv => cases a <;> simp [children, original, project, block, runPaths,
                                  stepPaths, stepPath, add_assoc, add_comm, add_left_comm]
  | mark w i =>
    have k : projPhase (t i) = (if t i = 0 then 0 else 4) := rfl
    cases hb : x w <;> by_cases ht : t i = 0 <;>
      simp [children, original, project, block, runPaths, stepPaths, stepPath, hb, ht,
        dot_sum_right, projPhase_add, dot_oneBit, k, add_assoc] <;> ring

theorem layer_project (g : Instr q n) (t : Bits n) (ps : List (Record q n)) :
    (ps.flatMap (children g)).map (project t) = runPaths (block t g) (ps.map (project t)) := by
  induction ps with
  | nil => simp [run_empty]
  | cons p ps ih =>
    change _ = runPaths (block t g) ([project t p] ++ ps.map (project t))
    rw [run_distrib]
    simp [children_project, ih]

theorem trace_project (gs : List (Instr q n)) (t : Bits n) (ps : List (Record q n)) :
    (traceRun gs ps).map (project t) = runPaths (gs.flatMap (block t)) (ps.map (project t)) := by
  induction gs generalizing ps with
  | nil => rfl
  | cons g gs ih => simp only [traceRun, ih, layer_project, List.flatMap_cons, run_append]

theorem hadamards_append (g h : List (Gate q)) :
    hadamards (g++h) = hadamards g + hadamards h := by
  induction g with
  | nil => simp [hadamards]
  | cons a g ih => simp [hadamards, ih, Nat.add_assoc]

theorem hcost_compile (gs : List (Instr q n)) (t : Bits n) :
    hadamards (gs.flatMap (block t)) = hadamards (gs.map original) := by
  induction gs with
  | nil => rfl
  | cons a gs ih =>
    simp only [List.flatMap_cons, List.map_cons, hadamards_append, hadamards, ih]
    cases a with
    | raw g => simp [original, block, hadamards]
    | mark w i => by_cases h : t i = 0 <;> simp [original, block, h, hadamards, hadamardCost]

variable (C : Circuit) (pick : ℕ → Option (Fin n))
def word := annotate pick 0 C.gates

abbrev compile (t : Bits n) : Circuit :=
  { C with gates := (word C pick).flatMap (block t) }

def records : List (Record C.qubits n) := traceRun (word C pick) [((C.input,0),0)]

def selectedCount (t : Bits n) : List (Instr q n) → ℕ
  | [] => 0
  | .raw _ :: gs => selectedCount t gs
  | .mark _ i :: gs => (if t i = 0 then 0 else 1) + selectedCount t gs

theorem block_length (gs : List (Instr q n)) (t : Bits n) :
    (gs.flatMap (block t)).length = gs.length + 4 * selectedCount t gs := by
  induction gs with
  | nil => rfl
  | cons a gs ih =>
    cases a with
    | raw g => simp [block, selectedCount, ih, Nat.add_assoc, Nat.add_comm]
    | mark w i => by_cases h : t i = 0 <;> simp [block, selectedCount, ih, h] <;> omega

theorem compile_length (t : Bits n) :
    (compile C pick t).gates.length = C.gates.length + 4 * selectedCount t (word C pick) := by
  have hl := congrArg List.length (annotate_original pick 0 C.gates)
  simpa only [compile, block_length, word, List.length_map] using
    congrArg (fun k => k + 4 * selectedCount t (word C pick)) hl

theorem compile_h (t : Bits n) :
    hadamards (compile C pick t).gates = hadamards C.gates := by
  change hadamards ((word C pick).flatMap _) = _
  rw [hcost_compile, word, annotate_original]

theorem project_paths (t : Bits n) :
    (records C pick).map (project t) = sourcePaths (compile C pick t) := by
  simpa [records, sourcePaths, compile, project, dot, projPhase] using
    trace_project (word C pick) t [((C.input,0),0)]

theorem zeros (gs : List (Instr q n)) :
    gs.flatMap (block 0) = gs.map original := by
  induction gs with
  | nil => rfl
  | cons a gs ih => cases a <;> simp [original, block, ih]

theorem erase_paths : (records C pick).map Prod.fst = sourcePaths C := by
  have hz : (project (0 : Bits n) : Record C.qubits n → _) = Prod.fst := by
    funext u
    rcases u with ⟨⟨x,j⟩,s⟩
    simp [project,dot,projPhase]
  simpa only [hz, sourcePaths, compile, word, zeros, annotate_original] using project_paths C pick 0

private theorem sameLength {α β : Type*} {l : List α} {s : List β} {f : α → β}
    (h : l.map f = s) : l.length = s.length := by simpa using congrArg List.length h

private theorem read_map {α β : Type*} {l : List α} {s : List β} {f : α → β}
    (h : l.map f = s) (i : Fin l.length) : s[i.cast (sameLength h)] = f l[i] := by
  subst s
  simp

def recIndex (p : PathIndex C) : Fin (records C pick).length :=
  p.cast (sameLength (erase_paths C pick)).symm

def occurrenceSignature (p : PathIndex C) : Bits n := (records C pick)[recIndex C pick p].2

def indexEquiv (t : Bits n) : PathIndex C ≃ PathIndex (compile C pick t) :=
  finCongr ((sameLength (erase_paths C pick)).symm.trans (sameLength (project_paths C pick t)))

theorem index_value (t : Bits n) (p : PathIndex C) :
    ((indexEquiv C pick t) p).val = p.val := rfl

theorem index_data (t : Bits n) (p : PathIndex C) :
    sourceEndpoint (compile C pick t) (indexEquiv C pick t p) = sourceEndpoint C p ∧
    sourcePhase (compile C pick t) (indexEquiv C pick t p) =
      sourcePhase C p + projPhase (dot t (occurrenceSignature C pick p)) := by
  let i := recIndex C pick p
  have h := read_map (project_paths C pick t) i
  have h0 := read_map (erase_paths C pick) i
  change (sourcePaths (compile C pick t))[indexEquiv C pick t p] = _ at h
  change (sourcePaths C)[p] = _ at h0
  unfold sourceEndpoint sourcePhase
  rw [h, h0]
  exact ⟨rfl,rfl⟩

theorem twistedAmplitude (t : Bits n) (x : Basis C.qubits) :
    endpointAmplitude (sourceEndpoint C)
      (twistedWeight (normalizedWeight C) (occurrenceSignature C pick) t) x =
    sourceAmplitude (compile C pick t) x := by
  rw [← endpointWeight_eq_sourceAmplitude]
  unfold endpointAmplitude
  rw [← Equiv.sum_comp (indexEquiv C pick t)]
  apply Finset.sum_congr rfl
  intro p _
  obtain ⟨he, hj⟩ := index_data C pick t p
  simp only [he, twistedWeight, normalizedWeight, hj, projPhase,
    root8_binary_twist, mul_div_assoc]
  rw [hcost_compile, word, annotate_original]

end GRWTSK.QuantumReconstruction.MarkedT
