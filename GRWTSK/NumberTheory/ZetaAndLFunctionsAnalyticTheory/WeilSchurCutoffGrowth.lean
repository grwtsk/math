/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Necessary cutoff size for the one-node Weil moment tail

The two energies below are normalized Rayleigh values on the same trial test.
The defect hypothesis is the supported-test lower bound for the difference
between the complete and moment-compressed forms. The trial upper bound is
Theorem 9.2, equation (73), of Connes and Kastoris, *On eigenvalues of the
Weil quadratic form* (arXiv:2612.11934), for the normalized prolate trial
vector. Their §2.4, equations (27)–(31), identifies its full arithmetic energy
and norm in additive support length `L = 2 log λ`. The constant absorbs the
Fuchs asymptotic from §2.3. We prove their numerical consequence
for any nonnegative lower operator. Both analytic estimates are explicit inputs.
-/

namespace GRWTSK.NumberTheory.WeilSchurCutoffGrowth

/-- A nonnegative normalized trial energy for the lower operator forces this
lower bound on the logarithm of its cutoff. -/
theorem log_cutoff_of_trial {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ 6 ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤ K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L)) :
    (2 * Real.pi / 3) * Real.exp L - 3 * L / 4 - 3 * Real.log L / 2 +
      (Real.log c - Real.log K) / 6 ≤ Real.log J := by
  have hcomp : c / (L * J) ^ 6 ≤ K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L) := by
    linarith
  have h := Real.log_le_log (div_pos hc (pow_pos (mul_pos hL hJ) _)) hcomp
  rw [Real.log_div hc.ne' (pow_pos (mul_pos hL hJ) _).ne', Real.log_pow,
      Real.log_mul hL.ne' hJ.ne', Real.log_mul (mul_pos hK (pow_pos hL _)).ne'
      (Real.exp_pos _).ne', Real.log_mul hK.ne' (pow_pos hL _).ne',
      Real.log_pow, Real.log_exp] at h
  linarith

/-- For every exponent below `2π/3`, all sufficiently long integer windows with
these trial bounds and positive cutoffs require `log J ≥ κ exp L`. -/
theorem eventually_log_cutoff {c K κ : ℝ} (hc : 0 < c) (hK : 0 < K)
    (hκ : κ < 2 * Real.pi / 3) (J : ℕ → ℕ) (exactEnergy lowerEnergy : ℕ → ℝ)
    (hdata : ∀ᶠ n : ℕ in Filter.atTop,
      0 < J n ∧ 0 ≤ lowerEnergy n ∧
      c / ((n : ℝ) * J n) ^ 6 ≤ exactEnergy n - lowerEnergy n ∧
      exactEnergy n ≤ K * (n : ℝ) ^ 3 * Real.exp (9 * n / 2 - 4 * Real.pi * Real.exp n)) :
    ∀ᶠ n : ℕ in Filter.atTop, κ * Real.exp n ≤ Real.log (J n) := by
  let d := 2 * Real.pi / 3 - κ
  have hd : 0 < d := sub_pos.mpr hκ
  let b := (Real.log c - Real.log K) / 6
  obtain ⟨N, hN⟩ := exists_nat_gt (2 * (9 / 4 + |b|) / d)
  filter_upwards [hdata, Filter.eventually_ge_atTop (max N 1)] with n hn hnN
  obtain ⟨hJ, hlo, hdefect, htrial⟩ := hn
  have hn1 : 1 ≤ n := le_trans (le_max_right _ _) hnN
  have hn1r : (1 : ℝ) ≤ n := by exact_mod_cast hn1
  have hnpos : 0 < (n : ℝ) := by linarith
  have hNc : (N : ℝ) ≤ n := by exact_mod_cast le_trans (le_max_left _ _) hnN
  have hnlarge : 2 * (9 / 4 + |b|) ≤ n * d :=
    (div_le_iff₀ hd).mp (hN.le.trans hNc)
  have hsq : (n : ℝ) ^ 2 / 2 ≤ Real.exp n := by
    simpa using Real.pow_div_factorial_le_exp (n : ℝ) hnpos.le 2
  have hterm := mul_le_mul_of_nonneg_right hnlarge hnpos.le
  have hexp := mul_le_mul_of_nonneg_left hsq hd.le
  have hb := mul_le_mul_of_nonneg_left hn1r (abs_nonneg b)
  have hlog := Real.log_le_self hnpos.le
  have hbound := log_cutoff_of_trial hnpos (by exact_mod_cast hJ) hc hK hlo hdefect htrial
  change _ + b ≤ _ at hbound
  dsimp [d] at hterm hexp
  nlinarith [neg_abs_le b]

end GRWTSK.NumberTheory.WeilSchurCutoffGrowth
