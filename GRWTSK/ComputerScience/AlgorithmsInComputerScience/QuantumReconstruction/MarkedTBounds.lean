/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.MarkedTOccurrences
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.SourceGaloisAdapter

/-!
Physical occurrence signatures satisfy the source twisted norm bound. The transform
is the selected Born probability, with its integer coefficients and affine-cell bounds.
-/

set_option autoImplicit false
open scoped BigOperators
namespace GRWTSK.QuantumReconstruction.MarkedT
open BinarySignatureFourier SourceSignatureFourier
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude

variable {n m : ℕ} (C : Circuit) (pick : ℕ → Option (Fin n))

theorem norm_one (t : Bits n) :
    (∑ x, Complex.normSq (endpointAmplitude (sourceEndpoint C)
      (twistedWeight (normalizedWeight C) (occurrenceSignature C pick) t) x)) = 1 := by
  simp_rw [twistedAmplitude]
  exact Adapter.source_norm (compile C pick t)

theorem occurrenceNormBound : TwistedNormBound C (occurrenceSignature C pick) :=
  fun t => (norm_one C pick t).le

theorem fourier_eq_probability (t : Bits n) :
    fourier (sourceChannels C (occurrenceSignature C pick)) t =
      sourceProbability (compile C pick t) := by
  rw [source_fourier, sourceProbability_eq_born_readout]
  unfold twistedBorn selectedBorn
  simp_rw [twistedAmplitude]

/-- Coefficients from the normalized integer evaluator on this physical mask. -/
theorem fourier_coefficients (t : Bits n) :
    let D := compile C pick t
    let gs := D.gates.flatMap Adapter.lower
    let z := Adapter.emb D.input
    let E := Adapter.accepted D
    fourier (sourceChannels C (occurrenceSignature C pick)) t =
      ((GaloisBridge.circuitA gs z E : ℝ) +
        (GaloisBridge.circuitB gs z E : ℝ) * Real.sqrt 2) / (2 : ℝ)^hadamards C.gates := by
  dsimp only
  rw [fourier_eq_probability, Adapter.readout_compare, GaloisBridge.circuit_probability_eq]
  · rw [Adapter.lower_h_word, compile_h]
  · exact Real.sq_sqrt (by norm_num)

theorem occurrenceSpectrum : ProbabilitySpectrum (sourceChannels C (occurrenceSignature C pick)) :=
  source_probabilitySpectrum C _ (occurrenceNormBound C pick)

theorem occurrenceEnergy :
    (∑ e, (sourceChannels C (occurrenceSignature C pick) e)^2) ≤
      sourceChannels C (occurrenceSignature C pick) 0 :=
  source_channel_energy C _ (occurrenceNormBound C pick)

theorem occurrenceCell (L : Fin m → Fin n → ZMod 2) (a : Bits m) :
    |cellMass L (sourceChannels C (occurrenceSignature C pick)) a| ≤
      cellMass L (sourceChannels C (occurrenceSignature C pick)) 0 ∧
      cellMass L (sourceChannels C (occurrenceSignature C pick)) 0 ≤ 1 :=
  source_cell_bound C _ (occurrenceNormBound C pick) L a

theorem occurrenceResidual (L : Fin m → Fin n → ZMod 2) (K R : Finset (Bits m))
    (hd : Disjoint K R) (hc : K ∪ R = Finset.univ) :
    let S := cellMass L (sourceChannels C (occurrenceSignature C pick))
    (∑ a ∈ R, S a)^2 ≤ (R.card : ℝ) * (S 0 - ∑ a ∈ K, (S a)^2) :=
  remaining_energy_bound _ (cell_probabilitySpectrum L _ (occurrenceSpectrum C pick)) K R hd hc

/-- A source family accepting exactly mask zero saturates the cardinality obstruction. -/
theorem flat_channels_of_delta
    (hd : ∀ t : Bits n, sourceProbability (compile C pick t) = if t=0 then 1 else 0)
    (e : Bits n) : sourceChannels C (occurrenceSignature C pick) e = 1 / (2 : ℝ)^n := by
  have inv := inverse_raw (sourceChannels C (occurrenceSignature C pick)) e
  simp_rw [fourier_eq_probability C pick, hd] at inv
  simp [mul_ite, size_eq] at inv
  apply (eq_div_iff (by positivity)).mpr
  simpa [mul_comm] using inv.symm

/-- For a delta spectrum the unresolved cardinality bound is attained on singleton cells. -/
theorem residual_eq_of_delta
    (hd : ∀ t : Bits n, sourceProbability (compile C pick t) = if t=0 then 1 else 0)
    (K R : Finset (Bits n)) (disjoint : Disjoint K R) (covers : K ∪ R = Finset.univ) :
    let W := sourceChannels C (occurrenceSignature C pick)
    (∑ e ∈ R, W e)^2 = (R.card : ℝ) * (W 0 - ∑ e ∈ K, (W e)^2) := by
  dsimp only
  simp_rw [flat_channels_of_delta C pick hd]
  simp only [Finset.sum_const, nsmul_eq_mul]
  have hnat : K.card + R.card = 2^n := by
    rw [← Finset.card_union_of_disjoint disjoint, covers, Finset.card_univ]
    simp [Bits, ZMod.card]
  have hreal : (K.card : ℝ) + R.card = 2^n := by exact_mod_cast hnat
  field_simp
  linear_combination (R.card : ℝ) * hreal

end GRWTSK.QuantumReconstruction.MarkedT
