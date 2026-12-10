/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.CyclotomicCoordinates
import GRWTSK.ComputerScience.AlgorithmsInComputerScience.QuantumReconstruction.QuadraticProbability
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Field

/-!
# Born probabilities from the two cyclotomic embeddings

For a finite vector of integral eighth-root coordinates, the two integer
normalization identities imply both probability bounds. The circuit module
constructs these identities from its explicit gates. The present module also
identifies the quadratic expression with the actual sum of complex squared
norms at either root of X²-2.
-/

namespace GRWTSK.QuantumReconstruction.GaloisBridge

open scoped BigOperators
open CyclotomicInt

/-- The coefficients are exact finite sums over the accepting basis states. -/
def coefficientA {ι : Type*} (s : Finset ι) (z : ι → CyclotomicInt) : ℤ :=
  ∑ i ∈ s, rationalPart (z i)

def coefficientB {ι : Type*} (s : Finset ι) (z : ι → CyclotomicInt) : ℤ :=
  ∑ i ∈ s, radicalPart (z i)

noncomputable section

/-- Evaluation with the common amplitude denominator r^h. -/
def amplitude (z : CyclotomicInt) (r : ℝ) (h : ℕ) : ℂ :=
  eval z r / (r : ℂ) ^ h

/-- Ordinary computational-basis Born readout, with no postselection. -/
def bornProbability {ι : Type*} (s : Finset ι) (z : ι → CyclotomicInt)
    (r : ℝ) (h : ℕ) : ℝ :=
  ∑ i ∈ s, Complex.normSq (amplitude (z i) r h)

theorem normSq_amplitude (z : CyclotomicInt) (r : ℝ) (h : ℕ)
    (hr : r ^ 2 = 2) :
    Complex.normSq (amplitude z r h) =
      ((rationalPart z : ℝ) + (radicalPart z : ℝ) * r) / (2 : ℝ) ^ h := by
  rw [amplitude, Complex.normSq_div, map_pow, Complex.normSq_ofReal,
    ← pow_two, hr, normSq_eval z r hr]

/-- Exact coefficient extraction agrees with Born's rule in either embedding. -/
theorem bornProbability_eq {ι : Type*} (s : Finset ι) (z : ι → CyclotomicInt)
    (r : ℝ) (h : ℕ) (hr : r ^ 2 = 2) :
    bornProbability s z r h =
      ((coefficientA s z : ℝ) + (coefficientB s z : ℝ) * r) / (2 : ℝ) ^ h := by
  simp only [bornProbability, normSq_amplitude _ r h hr]
  rw [← Finset.sum_div, Finset.sum_add_distrib, ← Finset.sum_mul]
  simp [coefficientA, coefficientB]

theorem bornProbability_nonneg {ι : Type*} (s : Finset ι)
    (z : ι → CyclotomicInt) (r : ℝ) (h : ℕ) :
    0 ≤ bornProbability s z r h := by
  exact Finset.sum_nonneg fun i _ => Complex.normSq_nonneg _

/-- The two exact integer identities are normalization in every real embedding. -/
theorem bornProbability_univ {ι : Type*} [Fintype ι]
    (z : ι → CyclotomicInt) (r : ℝ) (h : ℕ) (hr : r ^ 2 = 2)
    (hA : (∑ i, rationalPart (z i)) = (2 : ℤ) ^ h)
    (hB : (∑ i, radicalPart (z i)) = 0) :
    bornProbability Finset.univ z r h = 1 := by
  rw [bornProbability_eq _ _ _ _ hr]
  simp [coefficientA, coefficientB, hA, hB]

/-- Restricting a nonnegative normalized Born mass gives a probability. -/
theorem bornProbability_bounds {ι : Type*} [Fintype ι]
    (s : Finset ι) (z : ι → CyclotomicInt) (r : ℝ) (h : ℕ)
    (hr : r ^ 2 = 2)
    (hA : (∑ i, rationalPart (z i)) = (2 : ℤ) ^ h)
    (hB : (∑ i, radicalPart (z i)) = 0) :
    0 ≤ bornProbability s z r h ∧ bornProbability s z r h ≤ 1 := by
  refine ⟨bornProbability_nonneg _ _ _ _, ?_⟩
  rw [← bornProbability_univ z r h hr hA hB]
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ s)
    (fun i _ _ => Complex.normSq_nonneg _)

/-- The concrete supplier for the four hypotheses left open in issue 1867. -/
theorem probabilityPairBounds_of_normalization {ι : Type*} [Fintype ι]
    (s : Finset ι) (z : ι → CyclotomicInt) (h : ℕ)
    (hA : (∑ i, rationalPart (z i)) = (2 : ℤ) ^ h)
    (hB : (∑ i, radicalPart (z i)) = 0) :
    ProbabilityPairBounds (coefficientA s z : ℝ) (coefficientB s z : ℝ)
      ((2 : ℝ) ^ h) := by
  have hp : (Real.sqrt (2 : ℝ)) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hm : (-Real.sqrt (2 : ℝ)) ^ 2 = 2 := by simp [hp]
  obtain ⟨hp0, hp1⟩ := bornProbability_bounds s z (Real.sqrt 2) h hp hA hB
  obtain ⟨hm0, hm1⟩ := bornProbability_bounds s z (-Real.sqrt 2) h hm hA hB
  rw [bornProbability_eq _ _ _ _ hp] at hp0 hp1
  rw [bornProbability_eq _ _ _ _ hm] at hm0 hm1
  constructor
  · exact hp0
  · exact hp1
  · simpa [quadraticValue, neg_mul, mul_neg] using hm0
  · simpa [quadraticValue, neg_mul, mul_neg] using hm1

/-- Applying the coefficient involution changes exactly the irrational sign. -/
theorem coefficientA_sigma {ι : Type*} (s : Finset ι) (z : ι → CyclotomicInt) :
    coefficientA s (fun i => sigma (z i)) = coefficientA s z := by
  simp [coefficientA]

theorem coefficientB_sigma {ι : Type*} (s : Finset ι) (z : ι → CyclotomicInt) :
    coefficientB s (fun i => sigma (z i)) = -coefficientB s z := by
  simp [coefficientB]

end
end GRWTSK.QuantumReconstruction.GaloisBridge

