/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Topology.Algebra.Order.Floor

/-! # Fourier leakage and a unit lower bound on the polynomial complement

Martone, *Weil positivity from signed transfer slices* (5 December 2026),
§8. The numerical coefficient uses the rational relaxation π ≥ 3.
The analytical identification and moment estimate are itemized in the
source-local record. The conclusions concern the polynomial complement.
-/
noncomputable section
open MeasureTheory Set Filter
open scoped Topology
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic

open WeilQuadraticForm.SourcePrimeCorrelation WeilQuadraticForm.LowSchur

def fourierDensity (f : ℝ → ℂ) (t : ℝ) : ℝ :=
  ‖transform f (1/2 + Complex.I * (t : ℂ))‖ ^ 2 / (2 * Real.pi)

def archSymbol (t : ℝ) : ℝ :=
  (Complex.digamma (1/4 + Complex.I * (t : ℂ) / 2)).re - Real.log Real.pi

def negativeAllowance (A : ℝ) : ℝ :=
  2 * ∑ q ∈ activePrimePowers A, primeWeight q + 2 * (Real.sinh A - A)

/-- The moments vanish on the zero-extended polynomial complement. -/
def vanishingMoments (f : ℝ → ℂ) (m : ℕ) : Prop :=
  ∀ k < m, (∫ u : ℝ, (u : ℂ) ^ k * f u) = 0

/-- Equation (8.6) with 3 in the denominator, expressed to expose the factorial limit. -/
def leakageBudget (A R : ℝ) (m : ℕ) : ℝ :=
  (2 * (A*R) / 3) * ((A*R)^m / (m.factorial : ℝ)) ^ 2 / (2 * (m : ℝ) + 1) ^ 2

/-- The polynomial order can always be chosen after the radius and frequency cutoff. -/
theorem exists_moment_order {A R J : ℝ} (hA : 0 ≤ A) (hR : 0 ≤ R) (hJ : -8 < J) :
    ∃ m : ℕ, leakageBudget A R m ≤ 1 / (J+8) := by
  have ht := FloorSemiring.tendsto_pow_div_factorial_atTop (A*R)
  have hs : Tendsto (fun m : ℕ => (2 * (A*R) / 3) * ((A*R)^m / (m.factorial : ℝ)) ^ 2)
      atTop (𝓝 0) := by simpa using (ht.pow 2).const_mul (2 * (A*R) / 3)
  have hp : 0 < 1 / (J+8) := by apply one_div_pos.mpr; linarith
  obtain ⟨m, hm⟩ := (hs.eventually_lt_const hp).exists
  refine ⟨m, le_trans ?_ hm.le⟩
  unfold leakageBudget
  apply div_le_self (by positivity)
  have hn : 0 ≤ (m : ℝ) := Nat.cast_nonneg _
  nlinarith [sq_nonneg (m : ℝ)]

/-- Combining the exact angular Plancherel normalization, frequency floor and
moment leakage yields the unit lower bound on a fixed window. -/
theorem form_ge_energy_of_vanishingMoments (A R J : ℝ) (m : ℕ) (f : ℝ → ℂ)
    (hJ : 0 < J+8) (hgap : negativeAllowance A + 2 ≤ J)
    (hbudget : leakageBudget A R m ≤ 1 / (J+8))
    (hFourier : Integrable (fourierDensity f))
    (hArch : Integrable (fun t => archSymbol t * fourierDensity f t))
    (hParseval : (∫ t, fourierDensity f t) = energy f)
    (hsource : (∫ t, archSymbol t * fourierDensity f t) - negativeAllowance A * energy f ≤ form f)
    (hfloor : ∀ t, -8 ≤ archSymbol t)
    (hhigh : ∀ t ∉ Icc (-R) R, J ≤ archSymbol t)
    (hTaylor : vanishingMoments f m →
      (∫ t in Icc (-R) R, fourierDensity f t) ≤ leakageBudget A R m * energy f)
    (horth : vanishingMoments f m) : energy f ≤ form f := by
  let I := Icc (-R) R
  have he : 0 ≤ energy f := integral_nonneg (fun t => sq_nonneg _)
  have hband := hFourier.indicator (measurableSet_Icc (a := -R) (b := R))
  have hcmp : ∀ t, J * fourierDensity f t - (J+8) * I.indicator (fourierDensity f) t ≤
      archSymbol t * fourierDensity f t := by
    intro t
    have ht : 0 ≤ fourierDensity f t := by unfold fourierDensity; positivity
    by_cases hin : t ∈ I
    · rw [indicator_of_mem hin]
      linarith [mul_le_mul_of_nonneg_right (hfloor t) ht]
    · rw [indicator_of_notMem hin, mul_zero, sub_zero]
      exact mul_le_mul_of_nonneg_right (hhigh t hin) ht
  have h := integral_mono ((hFourier.const_mul J).sub (hband.const_mul (J+8))) hArch hcmp
  simp only [Pi.sub_apply] at h
  rw [integral_sub (hFourier.const_mul J) (hband.const_mul (J+8)),
    integral_const_mul, integral_const_mul, integral_indicator measurableSet_Icc, hParseval] at h
  have hlow := (hTaylor horth).trans (mul_le_mul_of_nonneg_right hbudget he)
  have hprice : (J+8) * (∫ t in Icc (-R) R, fourierDensity f t) ≤ energy f := by
    calc
      _ ≤ (J+8) * (1 / (J+8) * energy f) := mul_le_mul_of_nonneg_left hlow hJ.le
      _ = _ := by field_simp
  nlinarith [mul_le_mul_of_nonneg_right hgap he]

end GRWTSK.NumberTheory.WeilCenteredArithmetic
