/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilConductorFrontier

/-!
# The full centered Riemann Weil form in logarithmic coordinates

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5,
2026, equations (1.1)–(2.3). `form` is the real diagonal on complex tests.
It takes no choice of window, parity projection, zero list or RH hypothesis.
The integrals and `tsum` are total Lean operations. Analytical claims concern
smooth compact tests, or the more general domains stated in each theorem.
-/

noncomputable section
open MeasureTheory Set
open scoped ComplexConjugate ContDiff

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open WeilQuadraticForm WeilQuadraticForm.LowSchur WeilQuadraticForm.OddRootProjection
open WeilQuadraticForm.SourcePrimeCorrelation

/-- Centering at one half sends the critical line to the Fourier axis. -/
def transform (f : ℝ → ℂ) (s : ℂ) : ℂ :=
  ∫ x : ℝ, f x * Complex.exp ((s - 1 / 2) * (x : ℂ))

/-- Both pole orientations, including their signed interference on complex tests. -/
def pole (f : ℝ → ℂ) : ℝ := 2 * (transform f 1 * conj (transform f 0)).re

/-- Each integer contributes its von Mangoldt weight, including powers with exponent > 1. -/
def primeSum (f : ℝ → ℂ) : ℝ :=
  2 * ∑' n : ℕ, primeWeight n * (correlation f (Real.log (n : ℝ))).re

/-- Contact, poles and primes are identical at every transfer truncation. -/
def signedPart (f : ℝ → ℂ) : ℝ := gammaConstant 1 0 * energy f + pole f - primeSum f

/-- The squared-translation integral uses the full half-line `(0,∞)`. -/
def form (f : ℝ → ℂ) : ℝ :=
  signedPart f + ∫ r in Ioi (0 : ℝ), gammaCorrectionDensity 0 f r

/-- Positivity on the manuscript's complete complex test class. -/
def Positive : Prop := ∀ f : ℝ → ℂ, ContDiff ℝ ∞ f → HasCompactSupport f → 0 ≤ form f

/-- The contact term in (2.1), including the compensation at zero displacement. -/
theorem contact_eq : gammaConstant 1 0 =
    -(Real.eulerMascheroniConstant + Real.log (8 * Real.pi) + Real.pi / 2) := by
  rw [gammaConstant_one_zero_eq, Real.log_mul (by norm_num) Real.pi_ne_zero,
    show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]
  push_cast
  ring

/-- For a supported function the series is exactly the existing finite prime inventory.
The translation at either touching endpoint has zero overlap almost everywhere. -/
theorem primeSum_eq_window {f : ℝ → ℂ} {A : ℝ}
    (hs : tsupport f ⊆ Icc (-A) A) :
    primeSum f = 2 * ∑ n ∈ activePrimePowers A,
      primeWeight n * (correlation f (Real.log (n : ℝ))).re := by
  unfold primeSum
  congr 1
  apply tsum_eq_sum
  intro n hn
  by_cases hsmall : n < 2
  · interval_cases n <;> simp [primeWeight]
  have hexp : Real.exp (2 * A) ≤ (n : ℝ) := by
    by_contra! h
    apply hn
    simp only [activePrimePowers, Finset.mem_filter, Finset.mem_range, Nat.lt_ceil]
    exact ⟨h, by omega, h⟩
  have hcut : 2 * A ≤ Real.log (n : ℝ) := by
    simpa only [Real.log_exp] using Real.log_le_log (Real.exp_pos _) hexp
  rw [correlation_eq_zero_of_cutoff (fun t ht => image_eq_zero_of_notMem_tsupport (fun h => ht (hs h))) hcut]
  simp

/-- The support-window display of the same global diagonal. -/
theorem form_eq_window {f : ℝ → ℂ} {A : ℝ} (hs : tsupport f ⊆ Icc (-A) A) :
    form f = gammaConstant 1 0 * energy f +
      (∫ r in Ioi (0 : ℝ), gammaCorrectionDensity 0 f r) -
      2 * ∑ n ∈ activePrimePowers A, primeWeight n * (correlation f (Real.log n)).re +
      pole f := by
  rw [form, signedPart, primeSum_eq_window hs]
  ring

end GRWTSK.NumberTheory.WeilCenteredArithmetic
