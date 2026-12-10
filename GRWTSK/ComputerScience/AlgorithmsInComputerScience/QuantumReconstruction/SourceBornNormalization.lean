/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.QuantumTheory.QuantumComputation.PathAmplitude
import Mathlib.Tactic

/-!
# Normalization of the actual addressed source paths

Source proof candidate; pinned Lean elaboration and kernel replay NOT_RUN.
No normalization premise is supplied: the intended proof works by the local
two-point Hadamard identity and the permutation/phase identity, retaining the
source's original multiplicities and Hadamard denominator.
-/

set_option autoImplicit false
open scoped BigOperators

namespace GRWTSK.QuantumReconstruction.SourceBornNormalization
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude

noncomputable section

variable {n : ℕ}

/-- List sum with multiplicity; no deduplication of coincident paths. -/
def raw : List (PathEndpoint n) → Basis n → ℂ
  | [], _ => 0
  | p :: ps, y => (if p.1 = y then root8 p.2 else 0) + raw ps y

theorem raw_append (ps qs : List (PathEndpoint n)) (y : Basis n) :
    raw (ps ++ qs) y = raw ps y + raw qs y := by
  induction ps with
  | nil => simp [raw]
  | cons p ps ih => simp [raw, ih, add_assoc]

theorem raw_indexed (ps : List (PathEndpoint n)) (y : Basis n) :
    raw ps y = ∑ i : Fin ps.length,
      if ps[i].1 = y then root8 ps[i].2 else 0 := by
  induction ps with
  | nil => simp [raw]
  | cons p ps ih => simp [raw, Fin.sum_univ_succ, ih]

theorem raw_source (C : Circuit) (y : Basis C.qubits) :
    raw (sourcePaths C) y = sourcePathAmplitude C y := by
  simpa only [sourcePathAmplitude, endpointAmplitude] using
    raw_indexed (sourcePaths C) y

def energy (ps : List (PathEndpoint n)) : ℝ :=
  ∑ y : Basis n, Complex.normSq (raw ps y)

private theorem set_self (x : Basis n) (q : Fin n) : setBit x q (x q) = x := by
  funext i
  by_cases hi : i = q
  · subst i; simp [setBit]
  · simp [setBit, hi]

private theorem flip_at (x : Basis n) (q : Fin n) :
    flipBit x q q = !(x q) := by simp [flipBit, setBit]

private theorem set_flip (x : Basis n) (q : Fin n) (b : Bool) :
    setBit (flipBit x q) q b = setBit x q b := by
  funext i
  by_cases hi : i = q <;> simp [setBit, flipBit, hi]

private theorem flip_twice (x : Basis n) (q : Fin n) :
    flipBit (flipBit x q) q = x := by
  unfold flipBit
  rw [show setBit x q (!(x q)) q = !(x q) by simp [setBit]]
  have h : setBit (setBit x q (!(x q))) q (!(!(x q))) =
      setBit x q (!(!(x q))) := by
    funext i
    by_cases hi : i = q <;> simp [setBit, hi]
  rw [h, Bool.not_not, set_self]

def flipEquiv (q : Fin n) : Basis n ≃ Basis n where
  toFun x := flipBit x q
  invFun x := flipBit x q
  left_inv x := flip_twice x q
  right_inv x := flip_twice x q

private theorem set_eq_iff (x y : Basis n) (q : Fin n) (b : Bool) :
    setBit x q b = y ↔ y q = b ∧ x = setBit y q (x q) := by
  constructor
  · intro h
    refine ⟨?_, ?_⟩
    · rw [← h]; simp [setBit]
    · funext i
      by_cases hi : i = q
      · subst i; simp [setBit]
      · simpa [setBit, hi] using congrFun h i
  · rintro ⟨hb, hx⟩
    funext i
    by_cases hi : i = q
    · subst i; simp [setBit, hb]
    · simpa [setBit, hi] using congrFun hx i

private theorem root8_four_local : root8 4 = -1 := by
  apply Complex.ext <;> norm_num [root8, phaseReal, phaseImag]

/-- The two exact, unnormalized H rows, derived from one source path. -/
private theorem raw_h_single (x : Basis n) (j : ZMod 8) (q : Fin n)
    (y : Basis n) :
    raw (stepPath (.one .h q) (x,j)) y =
      raw [(x,j)] (setBit y q false) +
        (if y q then -raw [(x,j)] (setBit y q true)
          else raw [(x,j)] (setBit y q true)) := by
  have hn0 : x q = true → x ≠ setBit y q false := by
    intro hx he
    have hh := congrFun he q
    simp [setBit, hx] at hh
  have hn1 : x q = false → x ≠ setBit y q true := by
    intro hx he
    have hh := congrFun he q
    simp [setBit, hx] at hh
  cases hx : x q <;> cases hy : y q <;>
    simp [stepPath, raw, set_eq_iff, hx, hy, hn0, hn1, root8_add,
      root8_zero, root8_four_local]

theorem raw_h (q : Fin n) (ps : List (PathEndpoint n)) (y : Basis n) :
    raw (stepPaths (.one .h q) ps) y =
      raw ps (setBit y q false) +
        (if y q then -raw ps (setBit y q true) else raw ps (setBit y q true)) := by
  induction ps with
  | nil => simp [stepPaths, raw]
  | cons p ps ih =>
    rcases p with ⟨x,j⟩
    rw [show stepPaths (.one .h q) ((x,j)::ps) =
        stepPath (.one .h q) (x,j) ++ stepPaths (.one .h q) ps by rfl,
      raw_append, raw_h_single, ih]
    cases hy : y q <;> simp [raw, hy] <;> ring

/-- Sum the two rows of the local Hadamard block before summing the cube. -/
private theorem h_pair (q : Fin n) (ps : List (PathEndpoint n)) (y : Basis n) :
    Complex.normSq (raw (stepPaths (.one .h q) ps) y) +
      Complex.normSq (raw (stepPaths (.one .h q) ps) (flipBit y q)) =
    2 * (Complex.normSq (raw ps y) + Complex.normSq (raw ps (flipBit y q))) := by
  rw [raw_h, raw_h, set_flip, set_flip]
  cases hy : y q
  · have h0 : setBit y q false = y := by simpa [hy] using set_self y q
    have h1 : setBit y q true = flipBit y q := by simp [flipBit, hy]
    rw [h0, h1]
    simp [hy, flip_at, Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.neg_re, Complex.neg_im] <;> ring
  · have h0 : setBit y q false = flipBit y q := by simp [flipBit, hy]
    have h1 : setBit y q true = y := by simpa [hy] using set_self y q
    rw [h0, h1]
    simp [hy, flip_at, Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.neg_re, Complex.neg_im] <;> ring

theorem energy_h (q : Fin n) (ps : List (PathEndpoint n)) :
    energy (stepPaths (.one .h q) ps) = 2 * energy ps := by
  have hs :
      (∑ y : Basis n, (Complex.normSq (raw (stepPaths (.one .h q) ps) y) +
        Complex.normSq (raw (stepPaths (.one .h q) ps) (flipBit y q)))) =
      ∑ y : Basis n, 2 * (Complex.normSq (raw ps y) +
        Complex.normSq (raw ps (flipBit y q))) :=
    Finset.sum_congr rfl (fun y _ => h_pair q ps y)
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum] at hs
  have h1 := Equiv.sum_comp (flipEquiv q)
    (fun y => Complex.normSq (raw (stepPaths (.one .h q) ps) y))
  have h2 := Equiv.sum_comp (flipEquiv q) (fun y => Complex.normSq (raw ps y))
  change (∑ y : Basis n, Complex.normSq
    (raw (stepPaths (.one .h q) ps) (flipBit y q))) = _ at h1
  change (∑ y : Basis n, Complex.normSq (raw ps (flipBit y q))) = _ at h2
  rw [h1, h2] at hs
  unfold energy
  linarith

/-- A source step with a permutation of the basis and a unit phase on each input. -/
theorem raw_monomial (g : Gate n) (e : Basis n ≃ Basis n)
    (phase : Basis n → ZMod 8)
    (h : ∀ x j, stepPath g (x,j) = [(e x,j + phase x)])
    (ps : List (PathEndpoint n)) (y : Basis n) :
    raw (stepPaths g ps) y = raw ps (e.symm y) * root8 (phase (e.symm y)) := by
  induction ps with
  | nil => simp [stepPaths, raw]
  | cons p ps ih =>
    rcases p with ⟨x,j⟩
    rw [show stepPaths g ((x,j)::ps) =
        stepPath g (x,j) ++ stepPaths g ps by rfl, raw_append, h, ih]
    have he : e x = y ↔ x = e.symm y := by
      constructor
      · intro hh
        exact e.injective (hh.trans (e.apply_symm_apply y).symm)
      · intro hh
        rw [hh, e.apply_symm_apply]
    by_cases hx : x = e.symm y
    · simp [raw, he, hx, root8_add] <;> ring
    · simp [raw, he, hx]

theorem energy_monomial (g : Gate n) (e : Basis n ≃ Basis n)
    (phase : Basis n → ZMod 8)
    (h : ∀ x j, stepPath g (x,j) = [(e x,j + phase x)])
    (ps : List (PathEndpoint n)) :
    energy (stepPaths g ps) = energy ps := by
  unfold energy
  simp_rw [raw_monomial g e phase h ps, Complex.normSq_mul, root8_normSq, mul_one]
  exact Equiv.sum_comp e.symm (fun y => Complex.normSq (raw ps y))

private theorem energy_diagonal (g : Gate n) (phase : Basis n → ZMod 8)
    (h : ∀ x j, stepPath g (x,j) = [(x,j + phase x)])
    (ps : List (PathEndpoint n)) :
    energy (stepPaths g ps) = energy ps :=
  energy_monomial g (Equiv.refl _) phase h ps

def cnotMap (q r : Fin n) (x : Basis n) : Basis n :=
  if x q then flipBit x r else x

private theorem cnot_control (q r : Fin n) (hqr : q ≠ r) (x : Basis n) :
    cnotMap q r x q = x q := by
  cases hx : x q <;> simp [cnotMap, hx, flipBit, setBit, hqr]

private theorem cnot_twice (q r : Fin n) (hqr : q ≠ r) (x : Basis n) :
    cnotMap q r (cnotMap q r x) = x := by
  have hc := cnot_control q r hqr x
  cases hx : x q
  · simp [cnotMap, hc, hx]
  · have hinner : cnotMap q r x = flipBit x r := by simp [cnotMap, hx]
    have hbit : (cnotMap q r x) q = true := hc.trans hx
    calc
      cnotMap q r (cnotMap q r x) = flipBit (cnotMap q r x) r := by
        simp [cnotMap, hbit]
      _ = x := by rw [hinner, flip_twice]

def cnotEquiv (q r : Fin n) (hqr : q ≠ r) : Basis n ≃ Basis n where
  toFun := cnotMap q r
  invFun := cnotMap q r
  left_inv := cnot_twice q r hqr
  right_inv := cnot_twice q r hqr

def swapMap (q r : Fin n) (x : Basis n) : Basis n :=
  setBit (setBit x q (x r)) r (x q)

private theorem swap_left (q r : Fin n) (hqr : q ≠ r) (x : Basis n) :
    swapMap q r x q = x r := by simp [swapMap, setBit, hqr]

private theorem swap_right (q r : Fin n) (x : Basis n) :
    swapMap q r x r = x q := by simp [swapMap, setBit]

private theorem swap_twice (q r : Fin n) (hqr : q ≠ r) (x : Basis n) :
    swapMap q r (swapMap q r x) = x := by
  funext i
  by_cases hi : i = q
  · subst i
    rw [swap_left q r hqr, swap_right]
  · by_cases hj : i = r
    · subst i
      rw [swap_right, swap_left q r hqr]
    · simp [swapMap, setBit, hi, hj]

def swapEquiv (q r : Fin n) (hqr : q ≠ r) : Basis n ≃ Basis n where
  toFun := swapMap q r
  invFun := swapMap q r
  left_inv := swap_twice q r hqr
  right_inv := swap_twice q r hqr

/-- The complete existing gate grammar, with exactly the original H cost. -/
theorem energy_step (g : Gate n) (ps : List (PathEndpoint n)) :
    energy (stepPaths g ps) = (2 : ℝ)^hadamardCost g * energy ps := by
  cases g with
  | one g q =>
    cases g with
    | h => simpa [hadamardCost] using energy_h q ps
    | x =>
      simpa [hadamardCost] using energy_monomial (.one .x q) (flipEquiv q)
        (fun _ => 0) (by intro x j; simp [stepPath, flipEquiv]) ps
    | y =>
      simpa [hadamardCost] using energy_monomial (.one .y q) (flipEquiv q)
        (fun x => if x q then 6 else 2) (by intro x j; rfl) ps
    | z =>
      simpa [hadamardCost] using energy_diagonal (.one .z q)
        (fun x => if x q then 4 else 0) (by intro x j; rfl) ps
    | s =>
      simpa [hadamardCost] using energy_diagonal (.one .s q)
        (fun x => if x q then 2 else 0) (by intro x j; rfl) ps
    | sdg =>
      simpa [hadamardCost] using energy_diagonal (.one .sdg q)
        (fun x => if x q then 6 else 0) (by intro x j; rfl) ps
    | t =>
      simpa [hadamardCost] using energy_diagonal (.one .t q)
        (fun x => if x q then 1 else 0) (by intro x j; rfl) ps
    | tdg =>
      simpa [hadamardCost] using energy_diagonal (.one .tdg q)
        (fun x => if x q then 7 else 0) (by intro x j; rfl) ps
  | two g q r hqr =>
    cases g with
    | cnot =>
      simpa [hadamardCost] using energy_monomial (.two .cnot q r hqr)
        (cnotEquiv q r hqr) (fun _ => 0)
        (by intro x j; simp [stepPath, cnotEquiv, cnotMap]) ps
    | cz =>
      simpa [hadamardCost] using energy_diagonal (.two .cz q r hqr)
        (fun x => if x q && x r then 4 else 0) (by intro x j; rfl) ps
    | swap =>
      simpa [hadamardCost] using energy_monomial (.two .swap q r hqr)
        (swapEquiv q r hqr) (fun _ => 0)
        (by intro x j; simp [stepPath, swapEquiv, swapMap]) ps

theorem energy_run (gs : List (Gate n)) (ps : List (PathEndpoint n)) :
    energy (runPaths gs ps) = (2 : ℝ)^hadamards gs * energy ps := by
  induction gs generalizing ps with
  | nil => simp [runPaths, hadamards]
  | cons g gs ih =>
    rw [runPaths, ih, energy_step, hadamards, pow_add]
    ring

theorem energy_basis (x : Basis n) : energy [(x,0)] = 1 := by
  classical
  unfold energy
  calc
    _ = Complex.normSq (raw [(x,0)] x) := by
      apply Finset.sum_eq_single x
      · intro y _ hy
        simp [raw, Ne.symm hy]
      · simp
    _ = 1 := by simp [raw, root8_zero, Complex.normSq_apply]

theorem source_total_mass (C : Circuit) :
    (∑ y : Basis C.qubits, Complex.normSq (sourceAmplitude C y)) = 1 := by
  simp_rw [sourceAmplitude_normSq, ← raw_source]
  rw [← Finset.sum_div]
  change energy (sourcePaths C) / (2 : ℝ)^hadamards C.gates = 1
  rw [sourcePaths, energy_run, energy_basis, mul_one]
  exact div_self (pow_ne_zero _ (by norm_num))

theorem sourceProbability_le_one (C : Circuit) : sourceProbability C ≤ 1 := by
  rw [sourceProbability_eq_born_readout, ← source_total_mass C]
  apply Finset.sum_le_sum
  intro y _
  split_ifs
  · exact le_rfl
  · exact Complex.normSq_nonneg _

theorem sourceProbability_bounds (C : Circuit) :
    0 ≤ sourceProbability C ∧ sourceProbability C ≤ 1 :=
  ⟨sourceProbability_nonneg C, sourceProbability_le_one C⟩

end
end GRWTSK.QuantumReconstruction.SourceBornNormalization
