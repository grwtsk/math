/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Order.Interval.Finset.Fin
import Mathlib.Tactic.Linarith

/-! # Count exponent for the retained zero layers

The Guth–Maynard density exponent enters the ramp estimate both in the number
of zeros in a layer and in its mean-square bound. The comparison below keeps
the loss from the latter bound explicit. The analytic density and mean-square
estimates are inputs to the application.
-/

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount

/-- Exponent of the Guth–Maynard zero-density estimate, Theorem 1.2. -/
noncomputable def densityExponent (σ : ℝ) : ℝ := 15 * (1 - σ) / (3 + 5 * σ)

/-- The density exponent ranges from zero to fifteen elevenths on the closed strip. -/
theorem densityExponent_bounds {σ : ℝ} (hleft : 1 / 2 ≤ σ) (hright : σ ≤ 1) :
    0 ≤ densityExponent σ ∧ densityExponent σ ≤ 15 / 11 := by
  have hden : 0 < 3 + 5 * σ := by linarith
  unfold densityExponent
  constructor
  · exact div_nonneg (by linarith) hden.le
  · apply (div_le_iff₀ hden).2
    linarith

/-- The rational coefficient leaves a uniform margin of `1/10000` below `63/500`
in the ratio of the left weight to `2 - densityExponent σ / 2`. -/
theorem densityExponent_margin {σ : ℝ} (hleft : 1 / 2 ≤ σ) :
    3 / 2 * (σ - 1 / 2) * densityExponent σ ≤
      1259 / 10000 * (2 - densityExponent σ / 2) := by
  have hden : 0 < 3 + 5 * σ := by linarith
  have hprod : densityExponent σ * (3 + 5 * σ) = 15 * (1 - σ) :=
    div_mul_cancel₀ _ hden.ne'
  apply (mul_le_mul_iff_of_pos_right hden).mp
  calc
    _ = 3 / 2 * (σ - 1 / 2) * (15 * (1 - σ)) := by rw [mul_assoc, hprod]
    _ ≤ 1259 / 10000 * (2 * (3 + 5 * σ) - 15 * (1 - σ) / 2) := by
      nlinarith [sq_nonneg (σ - 126187 / 180000)]
    _ = _ := by linarith only [hprod]

/-- On a retained layer the count exponent costs at most `1259/10000` per
unit of window start, plus at most `30/29` times the nonnegative retention error. -/
theorem count_exponent_le_of_retained {σ x v E : ℝ} (hleft : 1 / 2 ≤ σ) (hright : σ ≤ 1)
    (hv : 0 ≤ v) (hE : 0 ≤ E)
    (hret : (2 - densityExponent σ / 2) * x ≤ 3 / 2 * (σ - 1 / 2) * v + E) :
    densityExponent σ * x ≤ 1259 / 10000 * v + 30 / 29 * E := by
  obtain ⟨hA, hA'⟩ := densityExponent_bounds hleft hright
  have hden : 0 < 2 - densityExponent σ / 2 := by linarith
  have herr : densityExponent σ ≤ 30 / 29 * (2 - densityExponent σ / 2) := by linarith
  apply (mul_le_mul_iff_of_pos_right hden).mp
  nlinarith only [mul_le_mul_of_nonneg_left hret hA,
    mul_le_mul_of_nonneg_right (densityExponent_margin hleft) hv,
    mul_le_mul_of_nonneg_right herr hE]

/-- In a decreasing enumeration, counting every tie puts each rank at least at
its one-based position. Any selection then costs at most the harmonic sum. -/
theorem tie_rank_harmonic_bound {n : ℕ} (d : Fin n → ℝ) (hd : Antitone d)
    (D : Finset (Fin n)) :
    let r (j : Fin n) := (Finset.univ.filter (fun k => d j ≤ d k)).card
    (∀ j, j.val + 1 ≤ r j) ∧
      ∑ j ∈ D, 1 / (r j : ℝ) ≤ ∑ j : Fin n, 1 / ((j.val : ℝ) + 1) := by
  let r (j : Fin n) := (Finset.univ.filter (fun k => d j ≤ d k)).card
  have hr (j : Fin n) : j.val + 1 ≤ r j := by
    rw [← Fin.card_Iic j]
    exact Finset.card_le_card fun k hk =>
      Finset.mem_filter.mpr ⟨Finset.mem_univ k, hd (Finset.mem_Iic.mp hk)⟩
  refine ⟨hr, ?_⟩
  calc
    _ ≤ ∑ j ∈ D, 1 / ((j.val : ℝ) + 1) := by
      apply Finset.sum_le_sum
      intro j _
      apply one_div_le_one_div_of_le (by positivity)
      exact_mod_cast hr j
    _ ≤ _ := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ D)
      (fun j _ _ => by positivity)

end GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount
