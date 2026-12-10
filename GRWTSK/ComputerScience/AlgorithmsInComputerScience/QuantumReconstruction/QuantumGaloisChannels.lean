/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuantumGaloisBridge

/-! The even/odd phase decomposition of the actual source path amplitudes.
Source proof candidate: pinned elaboration and kernel replay NOT_RUN. -/

set_option autoImplicit false
open scoped BigOperators

namespace GRWTSK.QuantumReconstruction.QuantumGaloisChannels
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude
open GRWTSK.QuantumReconstruction.SourceBornNormalization
open GRWTSK.QuantumReconstruction.QuantumGaloisBridge

noncomputable section

variable {n : ℕ}

/-- Parity of an oriented eighth-root exponent, not a new path label. -/
def evenPath (p : PathEndpoint n) : Bool := decide (p.2.val % 2 = 0)

def evenRaw (ps : List (PathEndpoint n)) (y : Basis n) : ℂ :=
  raw (ps.filter evenPath) y

def oddRaw (ps : List (PathEndpoint n)) (y : Basis n) : ℂ :=
  raw (ps.filter (fun p => !(evenPath p))) y

theorem root8_twist_parity (j : ZMod 8) :
    root8 (5*j) = if j.val % 2 = 0 then root8 j else -root8 j := by
  have htable : ∀ r : ZMod 8, 5*r = ![0,5,2,7,4,1,6,3] r := by
    intro r
    fin_cases r <;> decide
  rw [htable]
  fin_cases j <;> apply Complex.ext <;>
    norm_num [root8, phaseReal, phaseImag]

theorem raw_even_odd (ps : List (PathEndpoint n)) (y : Basis n) :
    raw ps y = evenRaw ps y + oddRaw ps y := by
  induction ps with
  | nil => simp [evenRaw, oddRaw, raw]
  | cons p ps ih =>
    unfold evenRaw oddRaw at *
    cases h : evenPath p <;> simp [List.filter_cons, h, raw, ih] <;> ring

theorem raw_twist_even_odd (ps : List (PathEndpoint n)) (y : Basis n) :
    raw (ps.map twistPath) y = evenRaw ps y - oddRaw ps y := by
  induction ps with
  | nil => simp [evenRaw, oddRaw, raw]
  | cons p ps ih =>
    unfold evenRaw oddRaw at *
    by_cases hp : p.2.val % 2 = 0
    · have h : evenPath p = true := by simp [evenPath, hp]
      simp [twistPath, raw, List.filter_cons, h, root8_twist_parity, hp, ih] <;>
        ring
    · have h : evenPath p = false := by simp [evenPath, hp]
      simp [twistPath, raw, List.filter_cons, h, root8_twist_parity, hp, ih] <;>
        split_ifs <;> ring

/-- Energy in the two phase sectors for the original accepted outputs. -/
def channelEnergy (C : Circuit) : ℝ :=
  ∑ y : Basis C.qubits, if y C.output = C.bit then
    Complex.normSq (evenRaw (sourcePaths C) y) +
      Complex.normSq (oddRaw (sourcePaths C) y) else 0

/-- The real cross term between the two unnormalized phase sectors. -/
def channelCross (C : Circuit) : ℝ :=
  ∑ y : Basis C.qubits, if y C.output = C.bit then
    (evenRaw (sourcePaths C) y * star (oddRaw (sourcePaths C) y)).re else 0

private theorem normSq_add_sub (a b : ℂ) :
    Complex.normSq (a+b) + Complex.normSq (a-b) =
      2 * (Complex.normSq a + Complex.normSq b) := by
  simp [Complex.normSq_apply, Complex.add_re, Complex.add_im,
    Complex.sub_re, Complex.sub_im] <;> ring

private theorem normSq_add_sub_difference (a b : ℂ) :
    Complex.normSq (a+b) - Complex.normSq (a-b) = 4 * (a * star b).re := by
  simp [Complex.normSq_apply, Complex.add_re, Complex.add_im,
    Complex.sub_re, Complex.sub_im, Complex.star_def, Complex.mul_re] <;> ring

theorem sourceScalar_channel_sum (C : Circuit) :
    sourceScalar C + sourceScalar (conjugateCircuit C) = 2 * channelEnergy C := by
  rw [sourceScalar_eq_normSq_sum, sourceScalar_eq_normSq_sum]
  simp_rw [← raw_source, conjugate_paths, raw_twist_even_odd, raw_even_odd]
  unfold channelEnergy
  rw [← Finset.sum_add_distrib, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  change (if y C.output = C.bit then
    Complex.normSq (evenRaw (sourcePaths C) y + oddRaw (sourcePaths C) y)
    else 0) + (if y C.output = C.bit then
    Complex.normSq (evenRaw (sourcePaths C) y - oddRaw (sourcePaths C) y)
    else 0) = _
  by_cases hy : y C.output = C.bit
  · simp only [hy, if_true]
    exact normSq_add_sub _ _
  · simp [hy]

theorem sourceScalar_channel_difference (C : Circuit) :
    sourceScalar C - sourceScalar (conjugateCircuit C) = 4 * channelCross C := by
  rw [sourceScalar_eq_normSq_sum, sourceScalar_eq_normSq_sum]
  simp_rw [← raw_source, conjugate_paths, raw_twist_even_odd, raw_even_odd]
  unfold channelCross
  rw [← Finset.sum_sub_distrib, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  change (if y C.output = C.bit then
    Complex.normSq (evenRaw (sourcePaths C) y + oddRaw (sourcePaths C) y)
    else 0) - (if y C.output = C.bit then
    Complex.normSq (evenRaw (sourcePaths C) y - oddRaw (sourcePaths C) y)
    else 0) = _
  by_cases hy : y C.output = C.bit
  · simp only [hy, if_true]
    exact normSq_add_sub_difference _ _
  · simp [hy]

/-- The rational numerator is a sum of two nonnegative energies. -/
theorem sourceU_channel_energy (C : Circuit) :
    (sourceU C : ℝ) = channelEnergy C := by
  have h := sourceScalar_channel_sum C
  rw [sourceScalar_normalization, sourceScalar_normalization,
    sourceU_conjugate, sourceV_conjugate, Int.cast_neg] at h
  linarith

/-- The irrational numerator is exactly the cross-sector interference. -/
theorem sourceV_channel_cross (C : Circuit) :
    (sourceV C : ℝ) * Real.sqrt 2 = 2 * channelCross C := by
  have h := sourceScalar_channel_difference C
  rw [sourceScalar_normalization, sourceScalar_normalization,
    sourceU_conjugate, sourceV_conjugate, Int.cast_neg] at h
  linarith

end
end GRWTSK.QuantumReconstruction.QuantumGaloisChannels
