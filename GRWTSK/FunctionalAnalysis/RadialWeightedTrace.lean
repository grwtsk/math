/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.RadialLimits

/-!
# Quantitative weighted Hessian approximation

The mathematical consumer is the spectral form of Section 5.3 of
*Radial differentiation across dimensions* (7 December 2026).  The trace is an
actual absolutely convergent series of diagonal evaluations of a continuous
bilinear form. Its weights, unit directions, tail, and operator-norm estimates
are explicit. An arbitrary trace-class spectral decomposition is not assumed
or supplied by these results.
-/

noncomputable section

namespace GRWTSK.Analysis.RadialWeightedTrace

open scoped BigOperators
open Filter

variable {H : Type*} [NormedAddCommGroup H] [NormedSpace ℝ H]

abbrev BilinearForm := H →L[ℝ] H →L[ℝ] ℝ

def weightedTrace (e : ℕ → H) (w : ℕ → ℝ) (A : BilinearForm (H := H)) : ℝ :=
  ∑' n, w n * A (e n) (e n)

def finiteWeightedTrace (e : ℕ → H) (w : ℕ → ℝ)
    (A : BilinearForm (H := H)) (N : ℕ) : ℝ :=
  ∑ n ∈ Finset.range N, w n * A (e n) (e n)

def weightTail (w : ℕ → ℝ) (N : ℕ) : ℝ := ∑' n, ‖w (n + N)‖

theorem diagonal_norm_le (A : BilinearForm (H := H)) (e : H) (he : ‖e‖ = 1) :
    ‖A e e‖ ≤ ‖A‖ := by
  calc
    ‖A e e‖ ≤ ‖A e‖ * ‖e‖ := (A e).le_opNorm e
    _ = ‖A e‖ := by rw [he, mul_one]
    _ ≤ ‖A‖ * ‖e‖ := A.le_opNorm e
    _ = ‖A‖ := by rw [he, mul_one]

theorem summable_weighted_diagonal (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A : BilinearForm (H := H)) :
    Summable (fun n => w n * A (e n) (e n)) := by
  apply (hw.mul_right ‖A‖).of_norm_bounded
  intro n
  rw [norm_mul]
  exact mul_le_mul_of_nonneg_left (diagonal_norm_le A (e n) (he n)) (norm_nonneg _)

theorem weightedTrace_norm_le (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A : BilinearForm (H := H)) :
    ‖weightedTrace e w A‖ ≤ (∑' n, ‖w n‖) * ‖A‖ := by
  have hs := summable_weighted_diagonal e he w hw A
  calc
    ‖weightedTrace e w A‖ ≤ ∑' n, ‖w n * A (e n) (e n)‖ :=
      norm_tsum_le_tsum_norm hs.norm
    _ ≤ ∑' n, ‖w n‖ * ‖A‖ := Summable.tsum_le_tsum (fun n => by
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left (diagonal_norm_le A (e n) (he n)) (norm_nonneg _))
      hs.norm (hw.mul_right _)
    _ = _ := tsum_mul_right

theorem weightedTrace_sub (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A B : BilinearForm (H := H)) :
    weightedTrace e w (A - B) = weightedTrace e w A - weightedTrace e w B := by
  simp only [weightedTrace, sub_apply, mul_sub]
  exact (summable_weighted_diagonal e he w hw A).tsum_sub
    (summable_weighted_diagonal e he w hw B)

theorem weightedTrace_lipschitz_bound (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A B : BilinearForm (H := H)) :
    ‖weightedTrace e w A - weightedTrace e w B‖ ≤ (∑' n, ‖w n‖) * ‖A - B‖ := by
  rw [← weightedTrace_sub e he w hw]
  exact weightedTrace_norm_le e he w hw (A - B)

theorem weightTail_nonneg (w : ℕ → ℝ) (N : ℕ) : 0 ≤ weightTail w N :=
  tsum_nonneg fun _ => norm_nonneg _

theorem weightTail_eq_tsum_sub (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (N : ℕ) :
    weightTail w N = (∑' n, ‖w n‖) - ∑ n ∈ Finset.range N, ‖w n‖ := by
  have h := hw.sum_add_tsum_nat_add N
  change (∑' n, ‖w (n + N)‖) = (∑' n, ‖w n‖) - ∑ n ∈ Finset.range N, ‖w n‖
  linarith

theorem weightTail_tendsto_zero (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) :
    Tendsto (weightTail w) atTop (nhds 0) := by
  have h : Tendsto (fun N => (∑' n, ‖w n‖) - ∑ n ∈ Finset.range N, ‖w n‖)
      atTop (nhds ((∑' n, ‖w n‖) - (∑' n, ‖w n‖))) :=
    tendsto_const_nhds.sub hw.hasSum.tendsto_sum_nat
  simpa only [← weightTail_eq_tsum_sub w hw, sub_self] using h

theorem weightedTrace_truncation_error (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A : BilinearForm (H := H)) (N : ℕ) :
    ‖weightedTrace e w A - finiteWeightedTrace e w A N‖ ≤ weightTail w N * ‖A‖ := by
  have hs := summable_weighted_diagonal e he w hw A
  have hid : weightedTrace e w A - finiteWeightedTrace e w A N =
      weightedTrace (fun n => e (n + N)) (fun n => w (n + N)) A := by
    have h := hs.sum_add_tsum_nat_add N
    dsimp [weightedTrace, finiteWeightedTrace]
    linarith
  rw [hid]
  exact weightedTrace_norm_le (fun n => e (n + N)) (fun n => he (n + N))
    (fun n => w (n + N)) ((summable_nat_add_iff N).mpr hw) A

/-- The approximation may change the Hessian as well as truncate its trace.
The two errors remain separate and quantitatively controlled. -/
theorem weightedTrace_approximation_error (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A B : BilinearForm (H := H)) (N : ℕ) :
    ‖weightedTrace e w A - finiteWeightedTrace e w B N‖ ≤
      (∑' n, ‖w n‖) * ‖A - B‖ + weightTail w N * ‖B‖ := by
  calc
    ‖weightedTrace e w A - finiteWeightedTrace e w B N‖ ≤
        ‖weightedTrace e w A - weightedTrace e w B‖ +
          ‖weightedTrace e w B - finiteWeightedTrace e w B N‖ := by
      simpa only [sub_add_sub_cancel] using norm_add_le
        (weightedTrace e w A - weightedTrace e w B)
        (weightedTrace e w B - finiteWeightedTrace e w B N)
    _ ≤ _ := add_le_add (weightedTrace_lipschitz_bound e he w hw A B)
      (weightedTrace_truncation_error e he w hw B N)

/-- The report's Hessian error estimate in an explicit spectral realization. -/
theorem weightedTrace_hessian_error (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (A B : BilinearForm (H := H))
    (N : ℕ) {M₂ M₃ δ : ℝ} (hB : ‖B‖ ≤ M₂) (hAB : ‖A - B‖ ≤ M₃ * δ) :
    ‖weightedTrace e w A - finiteWeightedTrace e w B N‖ ≤
      M₂ * weightTail w N + M₃ * (∑' n, ‖w n‖) * δ := by
  apply (weightedTrace_approximation_error e he w hw A B N).trans
  have hs : 0 ≤ ∑' n, ‖w n‖ := tsum_nonneg fun _ => norm_nonneg _
  have h1 := mul_le_mul_of_nonneg_left hAB hs
  have h2 := mul_le_mul_of_nonneg_left hB (weightTail_nonneg w N)
  nlinarith

end GRWTSK.Analysis.RadialWeightedTrace
