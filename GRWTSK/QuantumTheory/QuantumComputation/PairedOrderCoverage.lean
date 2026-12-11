/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import GRWTSK.QuantumTheory.QuantumComputation.PairedProbability
import Mathlib.Data.Finset.Max

/-!
# Probability outside the largest messages

For a finite list of square-root masses with sum at most one, the probability
outside the `k` largest entries is at most `1 / (4 * k)` when `k > 0`.
The ranking allows ties. The paired-message specialization uses independence
only through the square-root budget in `PairedProbability`.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.PairedOrderCoverage

variable {ι : Type*} [DecidableEq ι]

/-- A threshold separating the chosen entries from the others bounds both
the largest omitted square-root mass and the remaining square-root budget. -/
theorem tail_mass_le_envelope (s : ι → ℝ) (entries top : Finset ι)
    (hsub : top ⊆ entries) (hs : ∀ i ∈ entries, 0 ≤ s i)
    (hbudget : ∑ i ∈ entries, s i ≤ 1) {t : ℝ} (ht : 0 ≤ t)
    (hlarge : ∀ i ∈ top, t ≤ s i) (hsmall : ∀ i ∈ entries \ top, s i ≤ t) :
    ∑ i ∈ entries \ top, (s i) ^ 2 ≤ t * (1 - (top.card : ℝ) * t) := by
  have hpaid : (top.card : ℝ) * t ≤ ∑ i ∈ top, s i := by
    calc
      _ = ∑ _i ∈ top, t := by simp
      _ ≤ _ := Finset.sum_le_sum hlarge
  have hleft : ∑ i ∈ entries \ top, s i ≤ 1 - (top.card : ℝ) * t := by
    linarith [Finset.sum_sdiff (f := s) hsub]
  calc
    _ ≤ ∑ i ∈ entries \ top, t * s i := by
      apply Finset.sum_le_sum
      intro i hi
      rw [sq]
      exact mul_le_mul_of_nonneg_right (hsmall i hi) (hs i (Finset.mem_sdiff.mp hi).1)
    _ = t * ∑ i ∈ entries \ top, s i := (Finset.mul_sum ..).symm
    _ ≤ _ := mul_le_mul_of_nonneg_left hleft ht

/-- Completing the square optimizes the finite-sum envelope over its threshold. -/
theorem envelope_le_inverse {k t : ℝ} (hk : 0 < k) :
    t * (1 - k * t) ≤ 1 / (4 * k) := by
  apply (le_div_iff₀ (by linarith : 0 < 4 * k)).mpr
  nlinarith [sq_nonneg (2 * k * t - 1)]

/-- Omitted probability after keeping a nonempty collection of largest entries. -/
theorem ranked_tail_mass_le (s : ι → ℝ) (entries top : Finset ι)
    (hsub : top ⊆ entries) (hs : ∀ i ∈ entries, 0 ≤ s i)
    (hbudget : ∑ i ∈ entries, s i ≤ 1) (htop : top.Nonempty)
    (hrank : ∀ i ∈ top, ∀ j ∈ entries \ top, s j ≤ s i) :
    ∑ i ∈ entries \ top, (s i) ^ 2 ≤ 1 / (4 * (top.card : ℝ)) := by
  have hk : (0 : ℝ) < top.card := Nat.cast_pos.mpr (Finset.card_pos.mpr htop)
  by_cases htail : (entries \ top).Nonempty
  · obtain ⟨j, hj, hmax⟩ := Finset.exists_max_image (entries \ top) s htail
    exact (tail_mass_le_envelope s entries top hsub hs hbudget
      (hs j (Finset.mem_sdiff.mp hj).1) (fun i hi ↦ hrank i hi j hj) hmax).trans
      (envelope_le_inverse hk)
  · rw [Finset.not_nonempty_iff_eq_empty.mp htail, Finset.sum_empty]
    positivity

/-- Top-two coverage for paired messages, measured in their original probabilities. -/
theorem paired_top_two_residual {ρ : Type*} [Fintype ρ] [DecidableEq ρ]
    (p q : ρ → ℝ) (hp : ∀ i, p i ∈ Set.Icc 0 1) (hq : ∀ i, q i ∈ Set.Icc 0 1)
    (entries top : Finset (ρ → Bool)) (hsub : top ⊆ entries) (hcard : top.card = 2)
    (hrank : ∀ i ∈ top, ∀ j ∈ entries \ top,
      PairedProbability.messageMass p q j ≤ PairedProbability.messageMass p q i) :
    ∑ j ∈ entries \ top, PairedProbability.messageMass p q j ≤ 1 / 8 := by
  let s (x : ρ → Bool) := Real.sqrt (PairedProbability.messageMass p q x)
  have hbudget : ∑ x ∈ entries, s x ≤ 1 :=
    (Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ entries)
      (fun x _ _ ↦ Real.sqrt_nonneg _)).trans (PairedProbability.sum_sqrt_messageMass p q hp hq)
  have htop : top.Nonempty := Finset.card_pos.mp (by rw [hcard]; decide)
  calc
    _ ≤ ∑ j ∈ entries \ top, (s j) ^ 2 := by
      apply Finset.sum_le_sum
      intro j _
      dsimp [s]
      rw [Real.sq_sqrt']
      exact le_max_left _ _
    _ ≤ 1 / (4 * (top.card : ℝ)) := ranked_tail_mass_le s entries top hsub
      (fun _ _ ↦ Real.sqrt_nonneg _) hbudget htop
      (fun i hi j hj ↦ Real.sqrt_le_sqrt (hrank i hi j hj))
    _ = 1 / 8 := by rw [hcard]; norm_num

/-- When completions range from `lo` to `hi`, their midpoint has half the interval
width as an absolute error bound. -/
theorem completion_midpoint_error {lo hi p : ℝ} (hl : lo ≤ p) (hh : p ≤ hi) :
    |(lo + hi) / 2 - p| ≤ (hi - lo) / 2 :=
  abs_le.mpr ⟨by linarith, by linarith⟩

end GRWTSK.QuantumComputation.PairedOrderCoverage
