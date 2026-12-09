/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.CircuitSource
import Mathlib.Basic.Complex.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Star.BigOperators
import Mathlib.Tactic.Linarith

/-!
# Complex amplitudes and the source-derived doubled-path scalar

The phase character and finite Born pairing are proved directly. Source counts
remain the counts of the actual ordered addressed path semantics in
`CircuitSource`; they are never free numeric inputs. The identification of each
path update with an independently specified gate-matrix implementation is a
separate source-refinement obligation, not assumed by changing the meaning of
the source counts.

Contribution: OpenAI ChatGPT assisted derivation, Lean implementation and audit.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.PathAmplitude

open scoped BigOperators
open CircuitSource

/-- Imaginary parts of the oriented eighth-root phases. -/
noncomputable def phaseImag (j : Fin 8) : ℝ :=
  ![0, Real.sqrt 2 / 2, 1, Real.sqrt 2 / 2, 0,
    -(Real.sqrt 2 / 2), -1, -(Real.sqrt 2 / 2)] j

/-- The actual complex phase values; `ZMod 8` has underlying type `Fin 8`. -/
noncomputable def root8 (j : ZMod 8) : ℂ := ⟨phaseReal j, phaseImag j⟩

theorem root8_zero : root8 0 = 1 := by
  apply Complex.ext <;> norm_num [root8, phaseReal, phaseImag]

theorem root8_re (j : ZMod 8) : (root8 j).re = phaseReal j := rfl

theorem root8_add_one (a : ZMod 8) :
    root8 (a + 1) = root8 a * root8 1 := by
  have hs : (Real.sqrt 2) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have htable : ∀ a : ZMod 8, a + 1 = ![1, 2, 3, 4, 5, 6, 7, 0] a := by
    intro a
    fin_cases a <;> decide
  rw [htable]
  fin_cases a <;> apply Complex.ext <;>
    norm_num [root8, phaseReal, phaseImag, Complex.mul_re, Complex.mul_im] <;>
    nlinarith only [hs]

theorem root8_natCast (n : ℕ) : root8 (n : ZMod 8) = (root8 1) ^ n := by
  induction n with
  | zero => simp [root8_zero]
  | succ n ih => rw [Nat.cast_succ, root8_add_one, ih, pow_succ]

theorem root8_add_natCast (a : ZMod 8) (n : ℕ) :
    root8 (a + (n : ZMod 8)) = root8 a * (root8 1) ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Nat.cast_succ, ← add_assoc, root8_add_one, ih, pow_succ, mul_assoc]

theorem root8_add (a b : ZMod 8) : root8 (a + b) = root8 a * root8 b := by
  have hh := root8_add_natCast a b.val
  rw [← root8_natCast, ZMod.natCast_zmod_val] at hh
  exact hh

theorem root8_normSq (j : ZMod 8) : Complex.normSq (root8 j) = 1 := by
  have hs : (Real.sqrt 2) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  fin_cases j <;> norm_num [root8, phaseReal, phaseImag, Complex.normSq_apply] <;>
    nlinarith only [hs]

theorem root8_mul_star (j : ZMod 8) : root8 j * star (root8 j) = 1 := by
  rw [Complex.star_def, Complex.mul_conj, root8_normSq]
  rfl

theorem root8_sub (a b : ZMod 8) :
    root8 (a - b) = root8 a * star (root8 b) := by
  calc
    root8 (a - b) = root8 (a - b) * (root8 b * star (root8 b)) := by
      rw [root8_mul_star, mul_one]
    _ = (root8 (a - b) * root8 b) * star (root8 b) := by ring
    _ = root8 a * star (root8 b) := by rw [← root8_add, sub_add_cancel]

section FinitePairing

variable {P E : Type*} [Fintype P] [Fintype E] [DecidableEq E]

/-- Sum of the weights of exactly the paths ending at `x`. -/
noncomputable def endpointAmplitude (endpoint : P → E) (weight : P → ℂ) (x : E) : ℂ :=
  ∑ p, if endpoint p = x then weight p else 0

omit [Fintype E] in
theorem endpointAmplitude_pairing (endpoint : P → E) (weight : P → ℂ) (x : E) :
    endpointAmplitude endpoint weight x * star (endpointAmplitude endpoint weight x) =
      ∑ p : P, ∑ q : P,
        if endpoint p = x ∧ endpoint q = x then weight p * star (weight q) else 0 := by
  classical
  unfold endpointAmplitude
  simp only [star_sum, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro p _
  apply Finset.sum_congr rfl
  intro q _
  by_cases hp : endpoint p = x <;> by_cases hq : endpoint q = x <;> simp [hp, hq]

theorem endpoint_indicator_partition (left right : E) (accept : E → Prop)
    [DecidablePred accept] (value : ℂ) :
    (∑ x : E, if accept x then
      (if left = x ∧ right = x then value else 0) else 0) =
      if left = right ∧ accept left then value else 0 := by
  classical
  calc
    _ = if accept left then (if left = left ∧ right = left then value else 0) else 0 := by
      apply Finset.sum_eq_single left
      · intro x _ hx
        simp [Ne.symm hx]
      · intro h
        exact False.elim (h (Finset.mem_univ left))
    _ = _ := by
      by_cases ha : accept left <;> by_cases he : left = right <;>
        simp [ha, he, eq_comm]

/-- The accepted Born pairing expands to exactly the endpoint-matched doubled sum. -/
theorem accepted_amplitude_pairing (endpoint : P → E) (weight : P → ℂ)
    (accept : E → Prop) [DecidablePred accept] :
    (∑ x : E, if accept x then
      endpointAmplitude endpoint weight x * star (endpointAmplitude endpoint weight x)
      else 0) =
      ∑ p : P × P,
        if endpoint p.1 = endpoint p.2 ∧ accept (endpoint p.1)
        then weight p.1 * star (weight p.2) else 0 := by
  classical
  simp_rw [endpointAmplitude_pairing, Finset.ite_sum_zero]
  rw [Fintype.sum_prod_type, Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro p _
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro q _
  exact endpoint_indicator_partition (endpoint p) (endpoint q) accept _

theorem accepted_normSq_pairing (endpoint : P → E) (weight : P → ℂ)
    (accept : E → Prop) [DecidablePred accept] :
    (∑ x : E, if accept x then Complex.normSq (endpointAmplitude endpoint weight x) else 0) =
      (∑ p : P × P,
        if endpoint p.1 = endpoint p.2 ∧ accept (endpoint p.1)
        then weight p.1 * star (weight p.2) else 0).re := by
  classical
  rw [← accepted_amplitude_pairing endpoint weight accept]
  change _ = Complex.reAddGroupHom _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro x _
  by_cases hx : accept x <;>
    simp [hx, Complex.star_def, Complex.mul_conj]

end FinitePairing

section PhaseGrouping

variable {P : Type*} [Fintype P]

/-- Regroup the actual accepted pairs by their eight phase classes. -/
theorem phaseCount_weighted_sum {n : ℕ}
    (endpoint : P → Basis n) (phase : P → ZMod 8) (q : Fin n) (b : Bool)
    (weight : ZMod 8 → ℂ) :
    (∑ j : ZMod 8, (phaseCount endpoint phase q b j : ℂ) * weight j) =
      ∑ p : P × P, if endpoint p.1 = endpoint p.2 ∧ endpoint p.1 q = b
        then weight (phase p.1 - phase p.2) else 0 := by
  classical
  let s : Finset (P × P) := Finset.univ.filter (acceptsPair endpoint q b)
  have hf (j : ZMod 8) :
      (s.filter (fun p => phase p.1 - phase p.2 = j)).card =
        phaseCount endpoint phase q b j := by
    unfold phaseCount
    congr 1
    ext p
    simp [s, phaseFiber]
  have hh := Finset.sum_fiberwise' s (fun p => phase p.1 - phase p.2) weight
  simp_rw [Finset.sum_const, nsmul_eq_mul, hf] at hh
  simp only [s, Finset.sum_filter] at hh
  refine hh.trans ?_
  apply Finset.sum_congr rfl
  intro p _
  by_cases hp : endpoint p.1 = endpoint p.2 ∧ endpoint p.1 q = b <;>
    simp [acceptsPair, hp]

/-- The real part of the phase-count sum is the finite Born sum. -/
theorem phaseCount_eq_normSq_sum {n : ℕ}
    (endpoint : P → Basis n) (phase : P → ZMod 8) (q : Fin n) (b : Bool) :
    (∑ j : ZMod 8, (phaseCount endpoint phase q b j : ℂ) * root8 j).re =
      ∑ x : Basis n, if x q = b then
        Complex.normSq (endpointAmplitude endpoint (fun p => root8 (phase p)) x) else 0 := by
  classical
  rw [accepted_normSq_pairing, phaseCount_weighted_sum]
  apply congrArg Complex.re
  apply Finset.sum_congr rfl
  intro p _
  by_cases hp : endpoint p.1 = endpoint p.2 ∧ endpoint p.1 q = b
  · simp only [hp]
    exact root8_sub _ _
  · simp only [hp, ite_false]

end PhaseGrouping

/-- Endpoint of an indexed path actually generated by the complete source. -/
def sourceEndpoint (C : Circuit) (p : Fin (sourcePaths C).length) : Basis C.qubits :=
  (sourcePaths C)[p].1

/-- Phase of an indexed path actually generated by the complete source. -/
def sourcePhase (C : Circuit) (p : Fin (sourcePaths C).length) : ZMod 8 :=
  (sourcePaths C)[p].2

/-- The unnormalized sum of the phases of the source paths ending at `x`. -/
noncomputable def sourcePathAmplitude (C : Circuit) (x : Basis C.qubits) : ℂ :=
  endpointAmplitude (fun p : Fin (sourcePaths C).length => (sourcePaths C)[p].1)
    (fun p => root8 (sourcePaths C)[p].2) x

/-- Normalize by the original source Hadamard count, without changing its word. -/
noncomputable def sourceAmplitude (C : Circuit) (x : Basis C.qubits) : ℂ :=
  sourcePathAmplitude C x / (Real.sqrt 2 : ℂ) ^ hadamards C.gates

theorem sourceScalar_eq_phase_sum_re (C : Circuit) :
    sourceScalar C = (∑ j : ZMod 8, (sourceCount C j : ℂ) * root8 j).re := by
  unfold sourceScalar
  have hr : (∑ j : ZMod 8, (sourceCount C j : ℂ) * root8 j).re =
      ∑ j : ZMod 8, ((sourceCount C j : ℂ) * root8 j).re := by
    simpa only [Complex.coe_reAddGroupHom] using
      (map_sum Complex.reAddGroupHom
        (fun j : ZMod 8 => (sourceCount C j : ℂ) * root8 j) Finset.univ)
  rw [hr]
  apply Finset.sum_congr rfl
  intro j _
  have hj := ZMod.natCast_zmod_val (show ZMod 8 from j)
  change (j.val : ZMod 8) = (show ZMod 8 from j) at hj
  rw [hj]
  simp [root8, Complex.mul_re]

/-- Actual source-derived counts give the unnormalized Born scalar. -/
theorem sourceScalar_eq_normSq_sum (C : Circuit) :
    sourceScalar C = ∑ x : Basis C.qubits, if x C.output = C.bit then
      Complex.normSq (sourcePathAmplitude C x) else 0 := by
  rw [sourceScalar_eq_phase_sum_re]
  simpa only [sourceCount, sourcePathAmplitude] using
    phaseCount_eq_normSq_sum
      (fun p : Fin (sourcePaths C).length => (sourcePaths C)[p].1)
      (fun p => (sourcePaths C)[p].2) C.output C.bit

theorem sourceAmplitude_normSq (C : Circuit) (x : Basis C.qubits) :
    Complex.normSq (sourceAmplitude C x) =
      Complex.normSq (sourcePathAmplitude C x) / (2 : ℝ) ^ hadamards C.gates := by
  unfold sourceAmplitude
  rw [Complex.normSq_div, map_pow, Complex.normSq_ofReal,
    Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

/-- The normalized source scalar equals the selected finite Born readout of the
source-path amplitude. This does not assume independent gate-matrix equivalence. -/
theorem sourceProbability_eq_born_readout (C : Circuit) :
    sourceProbability C = ∑ x : Basis C.qubits, if x C.output = C.bit then
      Complex.normSq (sourceAmplitude C x) else 0 := by
  unfold sourceProbability
  rw [sourceScalar_eq_normSq_sum, Finset.sum_div]
  apply Finset.sum_congr rfl
  intro x _
  by_cases hx : x C.output = C.bit <;> simp [hx, sourceAmplitude_normSq]

theorem sourceProbability_nonneg (C : Circuit) : 0 ≤ sourceProbability C := by
  rw [sourceProbability_eq_born_readout]
  apply Finset.sum_nonneg
  intro x _
  split_ifs
  · exact Complex.normSq_nonneg _
  · exact le_rfl

end GRWTSK.QuantumComputation.PathAmplitude
