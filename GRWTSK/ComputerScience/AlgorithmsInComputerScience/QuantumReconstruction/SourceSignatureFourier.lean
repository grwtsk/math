/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.BinarySignatureFourier
import GRWTSK.QuantumTheory.QuantumComputation.PathAmplitude

/-!
# Source-bound signature channels and their twisted Born transform

Local attribution: grwtsk contributors. OpenAI ChatGPT formalization assistance.
SOURCE_PROOF_CANDIDATE; native verification NOT_RUN.
The path weights, endpoints, selected bit and original Hadamard normalization
come from CircuitSource and PathAmplitude. A signature function on those
actual path indices is supplied. Identifying its coordinates with particular
ordered T occurrences, and proving total mass preservation for the corresponding
twisted circuits, remain separate implementation/semantics obligations.
-/

set_option autoImplicit false
open scoped BigOperators
noncomputable section
namespace GRWTSK.QuantumReconstruction.SourceSignatureFourier

open BinarySignatureFourier
open GRWTSK.QuantumComputation.CircuitSource
open GRWTSK.QuantumComputation.PathAmplitude

section Pairing

variable {P Y : Type*} [Fintype P] [Fintype Y] [DecidableEq Y]

def selectedBorn (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) : ℝ :=
  ∑ y, if accept y then Complex.normSq (endpointAmplitude endpoint a y) else 0

def pairReal (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) (p : P × P) : ℝ :=
  if endpoint p.1 = endpoint p.2 ∧ accept (endpoint p.1) then
    (a p.1 * star (a p.2)).re else 0

theorem selectedBorn_pairReal (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) :
    selectedBorn endpoint accept a = ∑ p : P × P, pairReal endpoint accept a p := by
  classical
  unfold selectedBorn
  rw [accepted_normSq_pairing]
  change Complex.reAddGroupHom _ = _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro p _
  by_cases hp : endpoint p.1 = endpoint p.2 ∧ accept (endpoint p.1) <;>
    simp [pairReal, hp]

theorem selectedBorn_nonneg (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) :
    0 ≤ selectedBorn endpoint accept a := by
  unfold selectedBorn
  apply Finset.sum_nonneg
  intro y _
  split_ifs
  · exact Complex.normSq_nonneg _
  · exact le_rfl

theorem selectedBorn_le_total (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) :
    selectedBorn endpoint accept a ≤
      ∑ y, Complex.normSq (endpointAmplitude endpoint a y) := by
  unfold selectedBorn
  apply Finset.sum_le_sum
  intro y _
  split_ifs
  · exact le_rfl
  · exact Complex.normSq_nonneg _

variable {n : Nat}

def channels (endpoint : P → Y) (accept : Y → Prop) [DecidablePred accept]
    (a : P → ℂ) (label : P → Bits n) (e : Bits n) : ℝ :=
  ∑ p : P × P, if label p.1+label p.2=e then pairReal endpoint accept a p else 0

def twistedWeight (a : P → ℂ) (label : P → Bits n) (t : Bits n) (p : P) : ℂ :=
  (chi t (label p) : ℂ) * a p

@[simp] theorem twistedWeight_zero (a : P → ℂ) (label : P → Bits n) :
    twistedWeight a label 0 = a := by
  funext p
  simp [twistedWeight]

/-- A real sign on each path multiplies a matched-pair contribution by the
character of its difference label (addition and subtraction coincide). -/
theorem pairReal_twist (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) (label : P → Bits n)
    (t : Bits n) (p : P × P) :
    pairReal endpoint accept (twistedWeight a label t) p =
      chi t (label p.1+label p.2) * pairReal endpoint accept a p := by
  by_cases hp : endpoint p.1 = endpoint p.2 ∧ accept (endpoint p.1)
  · simp [pairReal, hp, twistedWeight, chi_add_right, Complex.star_def,
      Complex.mul_re, Complex.mul_im]
    <;> ring
  · simp [pairReal, hp]

theorem channels_fourier (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) (label : P → Bits n) (t : Bits n) :
    fourier (channels endpoint accept a label) t =
      selectedBorn endpoint accept (twistedWeight a label t) := by
  classical
  rw [selectedBorn_pairReal]
  unfold fourier channels
  simp only [Finset.mul_sum, mul_ite, mul_zero]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro p _
  rw [Finset.sum_eq_single (label p.1+label p.2)]
  · simpa only [if_pos rfl] using (pairReal_twist endpoint accept a label t p).symm
  · intro e _ he
    simp [Ne.symm he]
  · simp

theorem channels_fourier_nonneg (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) (label : P → Bits n) (t : Bits n) :
    0 ≤ fourier (channels endpoint accept a label) t := by
  rw [channels_fourier]
  exact selectedBorn_nonneg _ _ _

/-- The upper probability bound requires the norm of the actual twisted
amplitudes. This does not follow from an arbitrary labeling of paths. -/
theorem channels_spectrum_of_normBound (endpoint : P → Y) (accept : Y → Prop)
    [DecidablePred accept] (a : P → ℂ) (label : P → Bits n)
    (h : ∀ t, (∑ y, Complex.normSq
      (endpointAmplitude endpoint (twistedWeight a label t) y)) ≤ 1) :
    ProbabilitySpectrum (channels endpoint accept a label) := by
  intro t
  rw [channels_fourier]
  exact ⟨selectedBorn_nonneg _ _ _, (selectedBorn_le_total _ _ _).trans (h t)⟩

end Pairing

/-- The exact original source path indices, including multiplicity. -/
abbrev PathIndex (C : Circuit) := Fin (sourcePaths C).length

def normalizedWeight (C : Circuit) (p : PathIndex C) : ℂ :=
  root8 (sourcePhase C p) / (Real.sqrt 2 : ℂ)^hadamards C.gates

theorem endpointWeight_eq_sourceAmplitude (C : Circuit) (x : Basis C.qubits) :
    endpointAmplitude (sourceEndpoint C) (normalizedWeight C) x =
      sourceAmplitude C x := by
  classical
  unfold sourceAmplitude sourcePathAmplitude normalizedWeight
    endpointAmplitude sourceEndpoint sourcePhase
  rw [Finset.sum_div]
  apply Finset.sum_congr rfl
  intro p _
  by_cases hp : (sourcePaths C)[p].1=x <;> simp [hp]

def sourceChannels (C : Circuit) {n : Nat} (label : PathIndex C → Bits n) :
    Bits n → ℝ :=
  channels (sourceEndpoint C) (fun x => x C.output=C.bit) (normalizedWeight C) label

def twistedBorn (C : Circuit) {n : Nat} (label : PathIndex C → Bits n)
    (t : Bits n) : ℝ :=
  selectedBorn (sourceEndpoint C) (fun x => x C.output=C.bit)
    (twistedWeight (normalizedWeight C) label t)

theorem source_fourier (C : Circuit) {n : Nat} (label : PathIndex C → Bits n)
    (t : Bits n) :
    fourier (sourceChannels C label) t = twistedBorn C label t :=
  channels_fourier _ _ _ _ _

theorem source_fourier_zero (C : Circuit) {n : Nat} (label : PathIndex C → Bits n) :
    fourier (sourceChannels C label) 0 = sourceProbability C := by
  rw [source_fourier, sourceProbability_eq_born_readout]
  unfold twistedBorn selectedBorn
  rw [twistedWeight_zero]
  simp only [endpointWeight_eq_sourceAmplitude]

theorem source_fourier_nonneg (C : Circuit) {n : Nat} (label : PathIndex C → Bits n)
    (t : Bits n) :
    0 ≤ fourier (sourceChannels C label) t :=
  channels_fourier_nonneg _ _ _ _ _

def TwistedNormBound (C : Circuit) {n : Nat} (label : PathIndex C → Bits n) : Prop :=
  ∀ t, (∑ x : Basis C.qubits, Complex.normSq
    (endpointAmplitude (sourceEndpoint C)
      (twistedWeight (normalizedWeight C) label t) x)) ≤ 1

theorem source_probabilitySpectrum (C : Circuit) {n : Nat}
    (label : PathIndex C → Bits n) (h : TwistedNormBound C label) :
    ProbabilitySpectrum (sourceChannels C label) :=
  channels_spectrum_of_normBound _ _ _ _ h

theorem source_channel_energy (C : Circuit) {n : Nat}
    (label : PathIndex C → Bits n) (h : TwistedNormBound C label) :
    (∑ e, (sourceChannels C label e)^2) ≤ sourceChannels C label 0 :=
  energy_le_zero _ (source_probabilitySpectrum C label h)

theorem source_cell_bound (C : Circuit) {n m : Nat}
    (label : PathIndex C → Bits n) (h : TwistedNormBound C label)
    (L : Fin m → Fin n → ZMod 2) (a : Bits m) :
    |cellMass L (sourceChannels C label) a| ≤ cellMass L (sourceChannels C label) 0 ∧
      cellMass L (sourceChannels C label) 0 ≤ 1 :=
  affine_cell_bound L _ (source_probabilitySpectrum C label h) a

/-- Local phase law for a Z insertion, expressed in the existing root8 table. -/
theorem root8_four : root8 4 = -1 := by
  apply Complex.ext <;> norm_num [root8, phaseReal, phaseImag]

theorem root8_binary_twist {n : Nat} (t s : Bits n) (r : ZMod 8) :
    root8 (r + if dot t s=0 then 0 else 4) = (chi t s : ℂ)*root8 r := by
  rw [root8_add]
  by_cases h : dot t s=0 <;>
    simp [chi, binarySign, h, root8_zero, root8_four]

/-- Four consecutive T steps preserve the wire and add precisely the
selected Z phase. This is the local insertion used by the twist compiler.
A global marked-occurrence refinement is not postulated by this lemma. -/
theorem four_t_path {q : Nat} (w : Fin q) (x : Basis q) (r : ZMod 8) :
    runPaths [Gate.one OneGate.t w, Gate.one OneGate.t w,
      Gate.one OneGate.t w, Gate.one OneGate.t w] [(x,r)] =
      [(x, r + if x w then 4 else 0)] := by
  cases h : x w <;> simp [runPaths, stepPaths, stepPath, h, add_assoc]
  <;> norm_num

end GRWTSK.QuantumReconstruction.SourceSignatureFourier
