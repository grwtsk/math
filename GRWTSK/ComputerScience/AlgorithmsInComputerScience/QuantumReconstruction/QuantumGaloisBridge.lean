/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.CyclotomicCircuit
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.GaloisProbability

/-!
# The quantum Galois probability bridge

The input is a finite typed H/T/CNOT circuit, a computational-basis input,
and an accepting set of basis outputs. Exact integer coefficients are
constructed by the circuit evaluator. Neither their existence nor either
probability bound is an assumption.

The result supplies ProbabilityPairBounds to the certified comparison from
issue 1867. This finite evaluator has no polynomial-time complexity claim.
See QuantumGaloisBridge.md for the analytical proof and source correspondence.
-/

namespace GRWTSK.QuantumReconstruction.GaloisBridge

open scoped BigOperators

def circuitA {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n)) : ℤ :=
  coefficientA accept (run gs (initial input))

def circuitB {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n)) : ℤ :=
  coefficientB accept (run gs (initial input))

/-- The ordinary Born readout of the complex circuit, evaluated at r. -/
noncomputable def circuitProbability {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n)) (r : ℝ) : ℝ :=
  ∑ x ∈ accept, Complex.normSq (complexRun r gs (basisAmplitude input) x)

/-- The actual complex circuit and its integral numerator evaluator agree. -/
theorem circuit_probability_eq_born {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n)) (r : ℝ) (hr : r ^ 2 = 2) :
    circuitProbability gs input accept r =
      bornProbability accept (run gs (initial input)) r (hCount gs) := by
  unfold circuitProbability
  rw [← run_decoded_from_basis gs input r hr]
  rfl

/-- Both real embeddings of the circuit's Born probability have these exact coefficients. -/
theorem circuit_probability_eq {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n)) (r : ℝ) (hr : r ^ 2 = 2) :
    circuitProbability gs input accept r =
      ((circuitA gs input accept : ℝ) + (circuitB gs input accept : ℝ) * r) /
        (2 : ℝ) ^ hCount gs := by
  rw [circuit_probability_eq_born gs input accept r hr,
    bornProbability_eq _ _ r _ hr]
  rfl

/-- The circuit discharges every probability hypothesis of issue 1867. -/
theorem circuit_probabilityPairBounds {n : ℕ} (gs : List (Gate n))
    (input : Basis n) (accept : Finset (Basis n)) :
    ProbabilityPairBounds (circuitA gs input accept : ℝ)
      (circuitB gs input accept : ℝ) ((2 : ℝ) ^ hCount gs) := by
  obtain ⟨hA, hB⟩ := totals_run gs input
  exact probabilityPairBounds_of_normalization accept (run gs (initial input))
    (hCount gs) hA hB

/-- Normalization at either real root is proved, not postulated as unitarity. -/
theorem circuit_probability_bounds {n : ℕ} (gs : List (Gate n))
    (input : Basis n) (accept : Finset (Basis n)) (r : ℝ) (hr : r ^ 2 = 2) :
    0 ≤ circuitProbability gs input accept r ∧
      circuitProbability gs input accept r ≤ 1 := by
  rw [circuit_probability_eq_born gs input accept r hr]
  obtain ⟨hA, hB⟩ := totals_run gs input
  exact bornProbability_bounds accept _ r _ hr hA hB

/-- Full explicit bridge, retaining the two complex observations being compared. -/
theorem quantum_galois_bridge {n : ℕ} (gs : List (Gate n))
    (input : Basis n) (accept : Finset (Basis n)) :
    circuitProbability gs input accept (Real.sqrt 2) =
        quadraticValue (circuitA gs input accept) (circuitB gs input accept)
          ((2 : ℝ) ^ hCount gs) ∧
      circuitProbability gs input accept (-Real.sqrt 2) =
        quadraticValue (circuitA gs input accept) (-(circuitB gs input accept : ℝ))
          ((2 : ℝ) ^ hCount gs) ∧
      ProbabilityPairBounds (circuitA gs input accept) (circuitB gs input accept)
        ((2 : ℝ) ^ hCount gs) := by
  have hp : (Real.sqrt (2 : ℝ)) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hm : (-Real.sqrt (2 : ℝ)) ^ 2 = 2 := by simp [hp]
  refine ⟨circuit_probability_eq gs input accept _ hp, ?_,
    circuit_probabilityPairBounds gs input accept⟩
  simpa [quadraticValue, neg_mul, mul_neg] using
    circuit_probability_eq gs input accept _ hm

/-- The constant-width rational interval now applies to a constructed circuit value. -/
theorem circuit_interval_certificate {n : ℕ} (gs : List (Gate n))
    (input : Basis n) (accept : Finset (Basis n)) :
    (dyadicLower (circuitA gs input accept) (circuitB gs input accept) (hCount gs) : ℝ) ≤
        circuitProbability gs input accept (Real.sqrt 2) ∧
      circuitProbability gs input accept (Real.sqrt 2) ≤
        (dyadicUpper (circuitA gs input accept) (circuitB gs input accept) (hCount gs) : ℝ) ∧
      (dyadicUpper (circuitA gs input accept) (circuitB gs input accept) (hCount gs) : ℝ) -
        (dyadicLower (circuitA gs input accept) (circuitB gs input accept) (hCount gs) : ℝ) ≤
          (1 : ℝ) / 16 := by
  rw [(quantum_galois_bridge gs input accept).1]
  exact dyadic_interval_certificate _ _ _ (circuit_probabilityPairBounds gs input accept)

/-- Exact finite coefficient extraction followed by the rational comparison. -/
def circuitDecision {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n)) : Bool :=
  dyadicDecision (circuitA gs input accept) (circuitB gs input accept) (hCount gs)

theorem circuitDecision_of_low {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n))
    (hlow : circuitProbability gs input accept (Real.sqrt 2) ≤ 1 / 3) :
    circuitDecision gs input accept = false := by
  rw [(quantum_galois_bridge gs input accept).1] at hlow
  exact dyadicDecision_of_low _ _ _ (circuit_probabilityPairBounds gs input accept) hlow

theorem circuitDecision_of_high {n : ℕ} (gs : List (Gate n)) (input : Basis n)
    (accept : Finset (Basis n))
    (hhigh : 2 / 3 ≤ circuitProbability gs input accept (Real.sqrt 2)) :
    circuitDecision gs input accept = true := by
  rw [(quantum_galois_bridge gs input accept).1] at hhigh
  exact dyadicDecision_of_high _ _ _ (circuit_probabilityPairBounds gs input accept) hhigh

/-- A concrete sign-sensitive example: chronological H, T, H on one qubit. -/
def hthGates : List (Gate 1) := [.h 0, .t 0, .h 0]

def zeroInput : Basis 1 := fun _ => false

def acceptZero : Finset (Basis 1) := {zeroInput}

/-- The exact coefficients differ under Galois conjugation. -/
theorem hth_coefficients :
    circuitA hthGates zeroInput acceptZero = 2 ∧
      circuitB hthGates zeroInput acceptZero = 1 ∧ hCount hthGates = 2 := by
  decide

theorem hth_probability :
    circuitProbability hthGates zeroInput acceptZero (Real.sqrt 2) =
      (2 + Real.sqrt 2) / 4 := by
  rw [circuit_probability_eq _ _ _ _ (Real.sq_sqrt (by norm_num))]
  rw [hth_coefficients.1, hth_coefficients.2.1, hth_coefficients.2.2]
  norm_num

theorem hth_conjugate_probability :
    circuitProbability hthGates zeroInput acceptZero (-Real.sqrt 2) =
      (2 - Real.sqrt 2) / 4 := by
  have hr : (-Real.sqrt (2 : ℝ)) ^ 2 = 2 := by simp
  rw [circuit_probability_eq _ _ _ _ hr]
  rw [hth_coefficients.1, hth_coefficients.2.1, hth_coefficients.2.2]
  norm_num [sub_eq_add_neg]

/-- The actual executable coefficient/readout composition decides this example. -/
theorem hth_decision : circuitDecision hthGates zeroInput acceptZero = true := by
  unfold circuitDecision
  rw [hth_coefficients.1, hth_coefficients.2.1, hth_coefficients.2.2]
  norm_num [dyadicDecision, dyadicLower]

end GRWTSK.QuantumReconstruction.GaloisBridge

