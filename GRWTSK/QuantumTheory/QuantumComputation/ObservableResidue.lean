/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Algebra.Module.LinearMap.Basic
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Tactic.Abel
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Exact residual transport and continuation-sensitive retirement

Mathematical consumer: the exact and approximate backward-observable routes in
the source-bound Weil/circuit research packet. This file proves finite algebra
and an exact two-dimensional counterexample. It does not prove a universal
compression theorem, a trace-norm channel theorem, or a geometric gate model.

The contraction estimate below consumes an explicitly stated norm contraction.
It does not obtain that contraction merely from the name of a channel.
The rational `hadamardConjugation` is the exact map `M ↦ B M B / 2`,
where `B = [[1,1],[1,-1]]`; it is the conjugation induced by `H = B/√2`.
OpenAI ChatGPT assisted in derivation, implementation, and audit. See the
adjacent provenance record for exact statement coverage and remaining bridges.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.ObservableResidue

section Transport

variable {R E F : Type*} [Semiring R]
  [AddCommGroup E] [AddCommGroup F] [Module R E] [Module R F]

/-- An exact resolution changes the retained term and the whole residual with
opposite signs. No part of the old residual is introduced as new noise. -/
theorem exact_resolution_identity (A : E →ₗ[R] F) (retained residual : E)
    (resolved : F) :
    A (retained + residual) =
      (A retained + resolved) + (A residual - resolved) := by
  rw [map_add]
  abel

/-- The source equality survives the exact update of both terms. -/
theorem source_transport (A : E →ₗ[R] F) {source retained residual : E}
    (hsource : source = retained + residual) (resolved : F) :
    A source = (A retained + resolved) + (A residual - resolved) := by
  rw [hsource]
  exact exact_resolution_identity A retained residual resolved

/-- A newly discarded contribution has the opposite convention from a
resolved contribution: it is added once to the transported residual. -/
theorem new_defect_identity (A : E →ₗ[R] F) (retained residual : E)
    (defect : F) :
    A (retained + residual) =
      (A retained - defect) + (A residual + defect) := by
  rw [map_add]
  abel

end Transport

section NormBudget

variable {E F : Type*} [SeminormedAddCommGroup E] [SeminormedAddCommGroup F]

/-- Every part of the previous residual is transported together; the estimate
charges only the norm of the genuinely new defect. -/
theorem transported_defect_bound (A : E → F) (residual : E) (defect : F)
    {oldBudget newBudget : ℝ}
    (hcontract : ‖A residual‖ ≤ ‖residual‖)
    (hold : ‖residual‖ ≤ oldBudget) (hnew : ‖defect‖ ≤ newBudget) :
    ‖A residual + defect‖ ≤ oldBudget + newBudget := by
  exact (norm_add_le _ _).trans (add_le_add (hcontract.trans hold) hnew)

/-- Exact transport alone does not incur an additional error charge. -/
theorem exact_transport_bound (A : E → F) (residual : E) {budget : ℝ}
    (hcontract : ‖A residual‖ ≤ ‖residual‖)
    (hbudget : ‖residual‖ ≤ budget) : ‖A residual‖ ≤ budget :=
  hcontract.trans hbudget

end NormBudget

section Readout

variable {E D T : Type*}

/-- A comparison through retained information must pay for every residual
that the compression sends to zero but the actual readout detects. -/
theorem compression_kernel_tail_floor [Zero D] [Zero T]
    (compress : E → D) (embed : D → T) (energy : T → ℝ)
    (readout : E → ℝ) (residual : E) {constant tail : ℝ}
    (hembed : embed 0 = 0) (hzero : energy 0 = 0)
    (hkernel : compress residual = 0)
    (hcomparison : (readout residual) ^ 2 ≤
      constant * energy (embed (compress residual)) + tail) :
    (readout residual) ^ 2 ≤ tail := by
  simpa only [hkernel, hembed, hzero, mul_zero, zero_add] using hcomparison

/-- Two source states with equal retained data cannot have different exact
readouts under a single-valued decoder. -/
theorem equal_retained_readout (compress : E → D) (decode : D → T)
    (readout : E → T) (correct : ∀ x, decode (compress x) = readout x)
    {x y : E} (hsame : compress x = compress y) : readout x = readout y := by
  rw [← correct x, ← correct y, hsame]

/-- A single collided pair rules out every exact decoder for this readout. -/
theorem no_decoder_of_collision (compress : E → D) (readout : E → T)
    {x y : E} (hsame : compress x = compress y) (hdifferent : readout x ≠ readout y) :
    ¬ ∃ decode : D → T, ∀ z, decode (compress z) = readout z := by
  rintro ⟨decode, correct⟩
  exact hdifferent (equal_retained_readout compress decode readout correct hsame)

/-- A complete readout-family bound states which future functionals are covered. -/
def ReadoutBound (family : Set (E → ℝ)) (residual : E) (budget : ℝ) : Prop :=
  ∀ readout ∈ family, |readout residual| ≤ budget

theorem readoutBound_mono {family : Set (E → ℝ)} {residual : E} {a b : ℝ}
    (h : ReadoutBound family residual a) (hab : a ≤ b) :
    ReadoutBound family residual b := by
  intro readout hreadout
  exact (h readout hreadout).trans hab

end Readout

section ExactEcho

abbrev QubitMatrix := Matrix (Fin 2) (Fin 2) ℚ

def rawHadamard : QubitMatrix := !![1, 1; 1, -1]
def plusState : QubitMatrix := !![1 / 2, 1 / 2; 1 / 2, 1 / 2]
def minusState : QubitMatrix := !![1 / 2, -1 / 2; -1 / 2, 1 / 2]
def mixedState : QubitMatrix := !![1 / 2, 0; 0, 1 / 2]
def zeroState : QubitMatrix := !![1, 0; 0, 0]
def xResidual : QubitMatrix := !![0, 1 / 2; 1 / 2, 0]
def zResidual : QubitMatrix := !![1 / 2, 0; 0, -1 / 2]

/-- Exact rational formula for conjugation by the normalized Hadamard. -/
def hadamardConjugation (M : QubitMatrix) : QubitMatrix :=
  (1 / 2 : ℚ) • (rawHadamard * M * rawHadamard)

def diagonalPinch (M : QubitMatrix) : QubitMatrix :=
  Matrix.of (fun i j => if i = j then M i j else 0)

def zeroReadout (M : QubitMatrix) : ℚ := M 0 0
def echoReadout (M : QubitMatrix) : ℚ := zeroReadout (hadamardConjugation M)

theorem plus_decomposition : plusState = mixedState + xResidual := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [plusState, mixedState, xResidual]

theorem pinch_plus : diagonalPinch plusState = mixedState := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [diagonalPinch, plusState, mixedState]

theorem pinch_minus : diagonalPinch minusState = mixedState := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [diagonalPinch, minusState, mixedState]

theorem pinch_residual : diagonalPinch xResidual = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [diagonalPinch, xResidual]

theorem hadamard_plus : hadamardConjugation plusState = zeroState := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [hadamardConjugation, rawHadamard, plusState, zeroState,
      Matrix.mul_apply, Fin.sum_univ_two]

theorem hadamard_mixed : hadamardConjugation mixedState = mixedState := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [hadamardConjugation, rawHadamard, mixedState,
      Matrix.mul_apply, Fin.sum_univ_two]

theorem hadamard_residual : hadamardConjugation xResidual = zResidual := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [hadamardConjugation, rawHadamard, xResidual, zResidual,
      Matrix.mul_apply, Fin.sum_univ_two]

/-- The rational conjugation respects the inverse-word identity H H = I. -/
theorem hadamardConjugation_involutive (M : QubitMatrix) :
    hadamardConjugation (hadamardConjugation M) = M := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp only [hadamardConjugation, Matrix.smul_apply, smul_eq_mul,
      Matrix.mul_apply, Fin.sum_univ_two] <;> norm_num [rawHadamard] <;> ring

/-- This explicitly chosen conjugation preserves the full trace. -/
theorem hadamardConjugation_trace (M : QubitMatrix) :
    hadamardConjugation M 0 0 + hadamardConjugation M 1 1 = M 0 0 + M 1 1 := by
  simp only [hadamardConjugation, Matrix.smul_apply, smul_eq_mul,
    Matrix.mul_apply, Fin.sum_univ_two]
  norm_num [rawHadamard]
  ring

theorem echo_residual : echoReadout xResidual = 1 / 2 := by
  rw [echoReadout, hadamard_residual]
  norm_num [zeroReadout, zResidual]

theorem echo_plus : echoReadout plusState = 1 := by
  rw [echoReadout, hadamard_plus]
  norm_num [zeroReadout, zeroState]

theorem echo_minus : echoReadout minusState = 0 := by
  norm_num [echoReadout, zeroReadout, hadamardConjugation, rawHadamard,
    minusState, Matrix.mul_apply, Fin.sum_univ_two]

/-- The known suffix distinguishes two states whose retained diagonals agree. -/
theorem no_exact_diagonal_echo_decoder :
    ¬ ∃ decode : QubitMatrix → ℚ,
      ∀ M, decode (diagonalPinch M) = echoReadout M := by
  apply no_decoder_of_collision diagonalPinch echoReadout
    (x := plusState) (y := minusState)
  · rw [pinch_plus, pinch_minus]
  · rw [echo_plus, echo_minus]
    norm_num

/-- No choice of positive-form comparison constant repairs the erased echo
residual: this compression requires a squared tail of at least one quarter. -/
theorem diagonal_echo_tail_floor {T : Type*} [Zero T]
    (embed : QubitMatrix → T) (energy : T → ℝ) {constant tail : ℝ}
    (hembed : embed 0 = 0) (hzero : energy 0 = 0)
    (hcomparison : (echoReadout xResidual : ℝ) ^ 2 ≤
      constant * energy (embed (diagonalPinch xResidual)) + tail) :
    (1 / 4 : ℝ) ≤ tail := by
  have h := compression_kernel_tail_floor diagonalPinch embed energy
    (fun M => (echoReadout M : ℝ)) xResidual hembed hzero pinch_residual hcomparison
  norm_num [echo_residual] at h
  exact h

/-- One retained coherence scalar repairs this entire one-parameter family. -/
def coherentState (a : ℚ) : QubitMatrix := !![1 / 2, a / 2; a / 2, 1 / 2]

theorem coherent_echo_readout (a : ℚ) : echoReadout (coherentState a) = (1 + a) / 2 := by
  simp [echoReadout, zeroReadout, hadamardConjugation, rawHadamard,
    coherentState]
  ring

theorem coherent_trace (a : ℚ) : coherentState a 0 0 + coherentState a 1 1 = 1 := by
  norm_num [coherentState]

/-- The retained one-parameter repair has a directly checked nonnegative
quadratic form on rational vectors throughout the physical interval. -/
theorem coherent_quadratic_nonneg (a : ℚ) (ha : -1 ≤ a) (ha' : a ≤ 1)
    (v : Fin 2 → ℚ) : 0 ≤ ∑ i, ∑ j, v i * coherentState a i j * v j := by
  have hp := mul_nonneg (show 0 ≤ 1 + a by linarith) (sq_nonneg (v 0 + v 1))
  have hm := mul_nonneg (show 0 ≤ 1 - a by linarith) (sq_nonneg (v 0 - v 1))
  norm_num [Fin.sum_univ_two, coherentState]
  nlinarith

end ExactEcho

end GRWTSK.QuantumComputation.ObservableResidue
