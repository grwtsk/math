/- Copyright (c) 2026 grwtsk contributors. MIT.
Human research direction: grwtsk contributors. Proof drafting assistance: OpenAI ChatGPT.
Mathlib results retain their upstream authorship and Apache-2.0 license. -/
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.TwinPrimePowerBoundary
import Mathlib.NumberTheory.Chebyshev
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic

set_option autoImplicit false

/-!
# Quantitative removal of proper prime powers at the literal shift two

This module estimates the actual correction defined by `TwinPrimePowerBoundary`.
It retains arbitrary subsets of the original cutoff and arbitrary bounded complex
weights, so residue classes and bounded radial windows remain available.

The proof first identifies the finite arithmetic support, then compares the
correction with the original nonprime Mangoldt mass `psi - theta`. The elementary
Chebyshev bound gives the explicit error `4 * sqrt (X+2) * log (X+2)^2`.
No signed divisor residual or shifted Mobius cancellation is supplied.
-/

namespace GRWTSK.NumberTheory.Primes.TwinPrimePowerEstimate

open scoped BigOperators ArithmeticFunction
open Finset Nat ArithmeticFunction
open GRWTSK.NumberTheory.Primes.ConfigurationCounts
open GRWTSK.NumberTheory.Primes.TwinMangoldtExpansion
open GRWTSK.NumberTheory.Primes.TwinPrimePowerBoundary

noncomputable section

/-- The exact nonnegative summand in the existing proper-prime-power correction. -/
def correctionTerm (n : ℕ) : ℝ :=
  Λ n * Λ (n + 2) - twinPrimePairLogWeight n

/-- Exact arithmetic support of a positive correction summand. -/
def correctionSupport (X : ℕ) : Finset ℕ :=
  (Icc 1 X).filter fun n =>
    IsPrimePow n ∧ IsPrimePow (n + 2) ∧ ¬ (n.Prime ∧ (n + 2).Prime)

/-- The Mangoldt mass restricted to nonprime inputs. -/
def nonprimeMangoldt (n : ℕ) : ℝ := if n.Prime then 0 else Λ n

/-- Every correction summand is nonnegative, using the literal inherited source. -/
theorem correctionTerm_nonneg (n : ℕ) : 0 ≤ correctionTerm n :=
  sub_nonneg.mpr (twinPrimePairLogWeight_le_mangoldt n)

/-- Positivity identifies both prime-power supports and excludes actual prime pairs. -/
theorem correctionTerm_pos_iff (n : ℕ) :
    0 < correctionTerm n ↔
      IsPrimePow n ∧ IsPrimePow (n + 2) ∧ ¬ (n.Prime ∧ (n + 2).Prime) := by
  by_cases hpair : n.Prime ∧ (n + 2).Prime
  · simp [correctionTerm, twinPrimePairLogWeight, hpair,
      vonMangoldt_apply_prime hpair.1, vonMangoldt_apply_prime hpair.2]
  · simp only [correctionTerm, twinPrimePairLogWeight, ite_eq_right hpair, sub_zero]
    constructor
    · intro hpos
      rcases mul_pos_iff.mp hpos with hpos | hneg
      · exact ⟨vonMangoldt_pos_iff.mp hpos.1, vonMangoldt_pos_iff.mp hpos.2, hpair⟩
      · have hnonneg : 0 ≤ Λ n := vonMangoldt_nonneg
        linarith [hneg.1]
    · rintro ⟨hn, hn2, _⟩
      exact mul_pos (vonMangoldt_pos_iff.mpr hn) (vonMangoldt_pos_iff.mpr hn2)

/-- The inherited correction is exactly the sum over its finite arithmetic support. -/
theorem correction_eq_sum_support (X : ℕ) :
    twinPrimePowerCorrection X = ∑ n ∈ correctionSupport X, correctionTerm n := by
  rw [twinPrimePowerCorrection_eq_source]
  unfold twinPrimePowerCorrectionSource correctionSupport
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro n hn
  change correctionTerm n = _
  by_cases h : IsPrimePow n ∧ IsPrimePow (n + 2) ∧ ¬ (n.Prime ∧ (n + 2).Prime)
  · simp [h]
  · have hnpos : ¬ 0 < correctionTerm n := mt (correctionTerm_pos_iff n).mp h
    have hz : correctionTerm n = 0 := le_antisymm (le_of_not_gt hnpos) (correctionTerm_nonneg n)
    simp [hz]

/-- Every original Mangoldt value below a positive cutoff has its usual log bound. -/
theorem mangoldt_le_log_cutoff {n Y : ℕ} (hn : 1 ≤ n) (hnY : n ≤ Y) :
    Λ n ≤ Real.log (Y : ℝ) := by
  exact vonMangoldt_le_log.trans
    (Real.log_le_log (by exact_mod_cast hn) (by exact_mod_cast hnY))

/-- A pointwise bound on the complete correction, valid through the inclusive cutoff. -/
theorem correctionTerm_le_log_sq {n X : ℕ} (hn : n ∈ Icc 1 X) :
    correctionTerm n ≤ Real.log (X + 2 : ℝ) ^ 2 := by
  have hn1 := (Finset.mem_Icc.mp hn).1
  have hnX := (Finset.mem_Icc.mp hn).2
  have ha : Λ n ≤ Real.log (X + 2 : ℝ) := by
    simpa only [Nat.cast_add, Nat.cast_ofNat] using
      mangoldt_le_log_cutoff hn1 (show n ≤ X + 2 by omega)
  have hb : Λ (n + 2) ≤ Real.log (X + 2 : ℝ) := by
    simpa only [Nat.cast_add, Nat.cast_ofNat] using
      mangoldt_le_log_cutoff (show 1 ≤ n + 2 by omega) (show n + 2 ≤ X + 2 by omega)
  have hL : 0 ≤ Real.log (X + 2 : ℝ) := Real.log_nonneg (by have hX : 0 ≤ (X : ℝ) := Nat.cast_nonneg X; linarith)
  have hprod := mul_le_mul ha hb (vonMangoldt_nonneg (n := n + 2)) hL
  have hprime := twinPrimePairLogWeight_nonneg n
  dsimp [correctionTerm]
  nlinarith

/-- The first finite counting bound keeps the exact positive arithmetic support. -/
theorem correction_le_support_card (X : ℕ) :
    twinPrimePowerCorrection X ≤
      (correctionSupport X).card * Real.log (X + 2 : ℝ) ^ 2 := by
  rw [correction_eq_sum_support]
  calc
    ∑ n ∈ correctionSupport X, correctionTerm n ≤
        ∑ _n ∈ correctionSupport X, Real.log (X + 2 : ℝ) ^ 2 := by
      apply Finset.sum_le_sum
      intro n hn
      exact correctionTerm_le_log_sq (Finset.mem_filter.mp hn).1
    _ = _ := by simp

/-- The nonprime Mangoldt summand is nonnegative. -/
theorem nonprimeMangoldt_nonneg (n : ℕ) : 0 ≤ nonprimeMangoldt n := by
  unfold nonprimeMangoldt
  split_ifs <;> positivity

/-- The retained nonprime mass is exactly the classical `psi - theta` source. -/
theorem sum_nonprimeMangoldt_eq (Y : ℕ) :
    (∑ n ∈ Icc 1 Y, nonprimeMangoldt n) =
      Chebyshev.psi Y - Chebyshev.theta Y := by
  rw [Chebyshev.psi_sub_theta_eq_sum_not_prime]
  simp only [Nat.floor_natCast, Finset.sum_filter]
  have hinterval : Icc 1 Y = Ioc 0 Y := by ext n; simp only [mem_Icc, mem_Ioc]; omega
  rw [hinterval]
  apply Finset.sum_congr rfl
  intro n hn
  by_cases hp : n.Prime <;> simp [nonprimeMangoldt, hp]

/-- The complete pair defect is paid by the two original nonprime Mangoldt masses. -/
theorem correctionTerm_le_nonprime_mass {n X : ℕ} (hn : n ∈ Icc 1 X) :
    correctionTerm n ≤ Real.log (X + 2 : ℝ) *
      (nonprimeMangoldt n + nonprimeMangoldt (n + 2)) := by
  have hn1 := (Finset.mem_Icc.mp hn).1
  have hnX := (Finset.mem_Icc.mp hn).2
  have ha : Λ n ≤ Real.log (X + 2 : ℝ) := by
    simpa only [Nat.cast_add, Nat.cast_ofNat] using
      mangoldt_le_log_cutoff hn1 (show n ≤ X + 2 by omega)
  have hb : Λ (n + 2) ≤ Real.log (X + 2 : ℝ) := by
    simpa only [Nat.cast_add, Nat.cast_ofNat] using
      mangoldt_le_log_cutoff (show 1 ≤ n + 2 by omega) (show n + 2 ≤ X + 2 by omega)
  have hL : 0 ≤ Real.log (X + 2 : ℝ) := Real.log_nonneg (by have hX : 0 ≤ (X : ℝ) := Nat.cast_nonneg X; linarith)
  have ha0 : 0 ≤ Λ n := vonMangoldt_nonneg
  have hb0 : 0 ≤ Λ (n + 2) := vonMangoldt_nonneg
  by_cases hp : n.Prime
  · by_cases hq : (n + 2).Prime
    · simp [correctionTerm, twinPrimePairLogWeight, nonprimeMangoldt, hp, hq,
        vonMangoldt_apply_prime hp, vonMangoldt_apply_prime hq]
    · simp only [correctionTerm, twinPrimePairLogWeight, hp, hq, and_false,
        ite_false, sub_zero, nonprimeMangoldt, ite_true, zero_add]
      nlinarith
  · by_cases hq : (n + 2).Prime
    · simp only [correctionTerm, twinPrimePairLogWeight, hp, hq, false_and,
        ite_false, sub_zero, nonprimeMangoldt, ite_true, add_zero]
      nlinarith
    · simp only [correctionTerm, twinPrimePairLogWeight, hp, hq, false_and,
        ite_false, sub_zero, nonprimeMangoldt]
      nlinarith

/-- Source-identical comparison to the nonprime Chebyshev mass at the full shifted cutoff. -/
theorem correction_le_chebyshev (X : ℕ) :
    twinPrimePowerCorrection X ≤ 2 * Real.log (X + 2 : ℝ) *
      (Chebyshev.psi (X + 2 : ℝ) - Chebyshev.theta (X + 2 : ℝ)) := by
  have hfirst : (∑ n ∈ Icc 1 X, nonprimeMangoldt n) ≤
      ∑ n ∈ Icc 1 (X + 2), nonprimeMangoldt n := by
    apply Finset.sum_le_sum_of_subset_of_nonneg
    · intro n hn
      rcases Finset.mem_Icc.mp hn with ⟨hn1, hnX⟩
      exact Finset.mem_Icc.mpr ⟨hn1, by omega⟩
    · intro n hn hnot
      exact nonprimeMangoldt_nonneg n
  have hsecond : (∑ n ∈ Icc 1 X, nonprimeMangoldt (n + 2)) ≤
      ∑ n ∈ Icc 1 (X + 2), nonprimeMangoldt n := by
    apply Finset.sum_le_sum_of_injOn (fun n : ℕ => n + 2)
    · intro n hn m hm he
      exact Nat.add_right_cancel he
    · intro n hn
      rcases Finset.mem_image.mp hn with ⟨m, hm, rfl⟩
      rcases Finset.mem_Icc.mp hm with ⟨hm1, hmX⟩
      exact Finset.mem_Icc.mpr ⟨by omega, by omega⟩
    · intro n hn
      exact le_rfl
    · intro n hn hnot
      exact nonprimeMangoldt_nonneg n
  have hL : 0 ≤ Real.log (X + 2 : ℝ) := Real.log_nonneg (by have hX : 0 ≤ (X : ℝ) := Nat.cast_nonneg X; linarith)
  rw [twinPrimePowerCorrection_eq_source]
  change (∑ n ∈ Icc 1 X, correctionTerm n) ≤ _
  calc
    _ ≤ ∑ n ∈ Icc 1 X, Real.log (X + 2 : ℝ) *
        (nonprimeMangoldt n + nonprimeMangoldt (n + 2)) :=
      Finset.sum_le_sum fun n hn => correctionTerm_le_nonprime_mass hn
    _ = Real.log (X + 2 : ℝ) *
        ((∑ n ∈ Icc 1 X, nonprimeMangoldt n) +
          ∑ n ∈ Icc 1 X, nonprimeMangoldt (n + 2)) := by
      rw [← Finset.mul_sum, Finset.sum_add_distrib]
    _ ≤ Real.log (X + 2 : ℝ) *
        (2 * ∑ n ∈ Icc 1 (X + 2), nonprimeMangoldt n) := by
      apply mul_le_mul_of_nonneg_left _ hL
      linarith
    _ = _ := by
      rw [sum_nonprimeMangoldt_eq]
      push_cast
      ring

/-- Uniform explicit estimate for the entire existing proper-prime-power correction. -/
theorem correction_le_sqrt_log_sq (X : ℕ) :
    twinPrimePowerCorrection X ≤
      4 * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) ^ 2 := by
  have hL : 0 ≤ Real.log (X + 2 : ℝ) := Real.log_nonneg (by have hX : 0 ≤ (X : ℝ) := Nat.cast_nonneg X; linarith)
  calc
    _ ≤ 2 * Real.log (X + 2 : ℝ) *
        (Chebyshev.psi (X + 2 : ℝ) - Chebyshev.theta (X + 2 : ℝ)) :=
      correction_le_chebyshev X
    _ ≤ 2 * Real.log (X + 2 : ℝ) *
        (2 * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ)) := by
      exact mul_le_mul_of_nonneg_left
        (Chebyshev.psi_sub_theta_le (by have hX : 0 ≤ (X : ℝ) := Nat.cast_nonneg X; linarith)) (by positivity)
    _ = _ := by ring

/-- The complete correction with a retained finite mask and complex weight. -/
def weightedCorrection (s : Finset ℕ) (w : ℕ → ℂ) : ℂ :=
  ∑ n ∈ s, w n * (correctionTerm n : ℂ)

/-- The weighted object is exactly the original Mangoldt sum minus its prime-only part. -/
theorem weightedCorrection_eq_source (s : Finset ℕ) (w : ℕ → ℂ) :
    weightedCorrection s w =
      (∑ n ∈ s, w n * ((Λ n * Λ (n + 2) : ℝ) : ℂ)) -
        ∑ n ∈ s, w n * (twinPrimePairLogWeight n : ℂ) := by
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro n hn
  simp [correctionTerm, mul_sub]

/-- Arbitrary masks and bounded complex weights pay at most the entire original correction. -/
theorem weightedCorrection_le_total {X : ℕ} {s : Finset ℕ} {w : ℕ → ℂ} {W : ℝ}
    (hs : s ⊆ Icc 1 X) (hW : 0 ≤ W) (hw : ∀ n ∈ s, ‖w n‖ ≤ W) :
    ‖weightedCorrection s w‖ ≤ W * twinPrimePowerCorrection X := by
  have hsum : (∑ n ∈ s, correctionTerm n) ≤
      ∑ n ∈ Icc 1 X, correctionTerm n := by
    exact Finset.sum_le_sum_of_subset_of_nonneg hs
      (fun n _ _ => correctionTerm_nonneg n)
  calc
    ‖weightedCorrection s w‖ ≤ ∑ n ∈ s, ‖w n * (correctionTerm n : ℂ)‖ :=
      norm_sum_le _ _
    _ = ∑ n ∈ s, ‖w n‖ * correctionTerm n := by
      apply Finset.sum_congr rfl
      intro n hn
      rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (correctionTerm_nonneg n)]
    _ ≤ ∑ n ∈ s, W * correctionTerm n :=
      Finset.sum_le_sum fun n hn =>
        mul_le_mul_of_nonneg_right (hw n hn) (correctionTerm_nonneg n)
    _ = W * ∑ n ∈ s, correctionTerm n := (Finset.mul_sum s _ W).symm
    _ ≤ W * ∑ n ∈ Icc 1 X, correctionTerm n := mul_le_mul_of_nonneg_left hsum hW
    _ = W * twinPrimePowerCorrection X := by
      rw [twinPrimePowerCorrection_eq_source]
      rfl

/-- Explicit square-root/logarithm bound, uniformly over every retained finite mask and weight. -/
theorem weightedCorrection_le_sqrt_log_sq
    {X : ℕ} {s : Finset ℕ} {w : ℕ → ℂ} {W : ℝ}
    (hs : s ⊆ Icc 1 X) (hW : 0 ≤ W) (hw : ∀ n ∈ s, ‖w n‖ ≤ W) :
    ‖weightedCorrection s w‖ ≤
      4 * W * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) ^ 2 := by
  calc
    _ ≤ W * twinPrimePowerCorrection X := weightedCorrection_le_total hs hW hw
    _ ≤ W * (4 * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) ^ 2) :=
      mul_le_mul_of_nonneg_left (correction_le_sqrt_log_sq X) hW
    _ = _ := by ring

/-- The original inclusive cutoff intersected with one arithmetic progression. -/
def progressionCutoff (X q a : ℕ) : Finset ℕ :=
  (Icc 1 X).filter fun n => Nat.ModEq q n a

/-- The correction on the exact progression, retaining the supplied complex window. -/
def weightedProgressionCorrection (X q a : ℕ) (w : ℕ → ℂ) : ℂ :=
  weightedCorrection (progressionCutoff X q a) w

/-- The same explicit constant works for all moduli, residues, and bounded windows. -/
theorem weightedProgressionCorrection_le_sqrt_log_sq
    (X q a : ℕ) (w : ℕ → ℂ) {W : ℝ}
    (hW : 0 ≤ W) (hw : ∀ n ∈ progressionCutoff X q a, ‖w n‖ ≤ W) :
    ‖weightedProgressionCorrection X q a w‖ ≤
      4 * W * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) ^ 2 :=
  weightedCorrection_le_sqrt_log_sq (Finset.filter_subset _ _) hW hw

/-- The stronger elementary Chebyshev theorem supplies one square-root/log constant for all X. -/
theorem exists_correction_sqrt_log_bound :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ X : ℕ, twinPrimePowerCorrection X ≤
      C * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) := by
  obtain ⟨C, hC⟩ := Chebyshev.psi_sub_theta_le_mul_sqrt
  refine ⟨max (2 * C) 0, le_max_right _ _, fun X => ?_⟩
  have hL : 0 ≤ Real.log (X + 2 : ℝ) :=
    Real.log_nonneg (by have hX : 0 ≤ (X : ℝ) := Nat.cast_nonneg X; linarith)
  calc
    _ ≤ 2 * Real.log (X + 2 : ℝ) *
        (Chebyshev.psi (X + 2 : ℝ) - Chebyshev.theta (X + 2 : ℝ)) :=
      correction_le_chebyshev X
    _ ≤ 2 * Real.log (X + 2 : ℝ) * (C * Real.sqrt (X + 2 : ℝ)) :=
      mul_le_mul_of_nonneg_left (hC _) (by positivity)
    _ = (2 * C) * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) := by ring
    _ ≤ _ := by gcongr; exact le_max_left _ _

/-- A single constant is uniform in the cutoff, finite mask, weight, and its norm bound. -/
theorem exists_uniform_weighted_sqrt_log_bound :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (X : ℕ) (s : Finset ℕ) (w : ℕ → ℂ) (W : ℝ),
      s ⊆ Icc 1 X → 0 ≤ W → (∀ n ∈ s, ‖w n‖ ≤ W) →
      ‖weightedCorrection s w‖ ≤
        C * W * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) := by
  obtain ⟨C, hC, hbound⟩ := exists_correction_sqrt_log_bound
  refine ⟨C, hC, fun X s w W hs hW hw => ?_⟩
  calc
    _ ≤ W * twinPrimePowerCorrection X := weightedCorrection_le_total hs hW hw
    _ ≤ W * (C * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ)) :=
      mul_le_mul_of_nonneg_left (hbound X) hW
    _ = _ := by ring

/-- Quantitative prime-only lower bound after paying the actual signed residual and explicit correction. -/
theorem primeLogCorrelation_lower_of_divisor_residual
    {D X : ℕ} {localLower residualError : ℝ}
    (hlocal : localLower ≤ twinSmallDivisorSource D X)
    (hresidual : |twinSignedDivisorResidual D X| ≤ residualError) :
    localLower - residualError -
        4 * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) ^ 2 ≤
      twinPrimeLogCorrelation X := by
  have hsource := twinMangoldtCorrelation_eq_small_add_residual D X
  have hprime := twinMangoldtCorrelation_eq_prime_add_correction X
  have hpower := correction_le_sqrt_log_sq X
  have hlower := (abs_le.mp hresidual).1
  linarith

/-- The existing twin-count consumer with its proper-prime-power premise discharged. -/
theorem twinCount_pos_of_divisor_residual_with_prime_power_budget
    {D X : ℕ} {localLower residualError : ℝ}
    (hlocal : localLower ≤ twinSmallDivisorSource D X)
    (hresidual : |twinSignedDivisorResidual D X| ≤ residualError)
    (hstrict : residualError +
      4 * Real.sqrt (X + 2 : ℝ) * Real.log (X + 2 : ℝ) ^ 2 < localLower) :
    0 < twinCount X :=
  twinCount_pos_of_divisor_residual_bounds hlocal hresidual
    (correction_le_sqrt_log_sq X) hstrict

end
end GRWTSK.NumberTheory.Primes.TwinPrimePowerEstimate
