/-
Copyright (c) 2026 grwtsk contributors.
SPDX-License-Identifier: Apache-2.0
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses.WeilH1ShiftFTC
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Tactic

/-! # Truncating the stable transfers in the centered Weil form

The rates and error coefficient follow R. A. Jacob Martone,
*Weil positivity from signed transfer slices* (2026-12-05),
equations (2.3) and (3.1)–(3.3). Each slice is nonnegative and bounded by
a cubic reciprocal times the squared derivative norm. A telescoping
majorant below controls their entire omitted sum. The other signed terms
in the arithmetic formula are identical on both sides of the truncation.
-/

namespace GRWTSK.NumberTheory.WeilQuadraticForm.TransferRemainder

open Finset

/-- The archimedean decay rate in slice `j`, beginning at `1/2`. -/
noncomputable def rate (j : ℕ) : ℝ := 2 * j + 1 / 2

/-- Coefficient multiplying the squared derivative norm in the ordered residue. -/
noncomputable def epsilon (M : ℕ) : ℝ := (8 * M + 18) / (4 * M + 1) ^ 3

private theorem epsilon_nonneg (M : ℕ) : 0 ≤ epsilon M := by
  unfold epsilon
  positivity

private theorem slice_le_difference (j : ℕ) :
    2 / rate j ^ 3 ≤ epsilon j - epsilon (j + 1) := by
  unfold rate epsilon
  push_cast
  field_simp
  apply sub_nonneg.mp
  ring_nf
  positivity

private theorem partial_bound (E : ℕ → ℝ) {D : ℝ} (hD : 0 ≤ D)
    (hbound : ∀ j, E j ≤ 2 / rate j ^ 3 * D) (M n : ℕ) :
    ∑ j ∈ range n, E (j + M) ≤ (epsilon M - epsilon (n + M)) * D := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ]
    have hs := (hbound (n + M)).trans
      (mul_le_mul_of_nonneg_right (slice_le_difference (n + M)) hD)
    rw [Nat.succ_add]
    linarith

private theorem tail_bound (E : ℕ → ℝ) {D : ℝ} (hD : 0 ≤ D)
    (hbound : ∀ j, E j ≤ 2 / rate j ^ 3 * D) (M n : ℕ) :
    ∑ j ∈ range n, E (j + M) ≤ epsilon M * D :=
  (partial_bound E hD hbound M n).trans (mul_le_mul_of_nonneg_right
    (sub_le_self _ (epsilon_nonneg _)) hD)

/-- The signed full form dominates every truncation. The complete error,
uniform at fixed derivative budget `D`, includes all omitted slices. -/
theorem ordered_remainder (signed : ℝ) (E : ℕ → ℝ) {D : ℝ} (hD : 0 ≤ D)
    (hpos : ∀ j, 0 ≤ E j) (hbound : ∀ j, E j ≤ 2 / rate j ^ 3 * D) (M : ℕ) :
    0 ≤ (signed + ∑' j, E j) - (signed + ∑ j ∈ range M, E j) ∧
    (signed + ∑' j, E j) - (signed + ∑ j ∈ range M, E j) ≤ epsilon M * D := by
  have hsum : Summable E := summable_of_sum_range_le hpos
    (fun n => by simpa using tail_bound E hD hbound 0 n)
  have hsplit := hsum.sum_add_tsum_nat_add M
  have hlo : 0 ≤ ∑' j, E (j + M) := tsum_nonneg (fun j => hpos _)
  have hhi := Real.tsum_le_of_sum_range_le (fun j => hpos (j + M))
    (tail_bound E hD hbound M)
  constructor <;> linarith

open MeasureTheory Set

private theorem exp_second_moment {a : ℝ} (ha : 0 < a) :
    (∫ u in Ioi (0 : ℝ), u ^ 2 * Real.exp (-(a * u))) = 2 / a ^ 3 := by
  have h := Real.integral_rpow_mul_exp_neg_mul_Ioi (show 0 < (3 : ℝ) by norm_num) ha
  have hgamma := Real.Gamma_nat_eq_factorial 2
  norm_num at hgamma
  norm_num [hgamma, Real.rpow_two, one_div_pow] at h
  convert h using 1
  ring

/-- The pointwise squared translation estimate yields the cubic slice majorant
by integration against the positive exponential at its actual decay rate. -/
theorem slice_bounds (Δ : ℝ → ℝ) {D : ℝ} (hpos : ∀ u > 0, 0 ≤ Δ u)
    (hshift : ∀ u > 0, Δ u ≤ u ^ 2 * D) (j : ℕ) :
    0 ≤ ∫ u in Ioi (0 : ℝ), Real.exp (-(rate j * u)) * Δ u ∧
    (∫ u in Ioi (0 : ℝ), Real.exp (-(rate j * u)) * Δ u) ≤ 2 / rate j ^ 3 * D := by
  have ha : 0 < rate j := by unfold rate; positivity
  have hm := exp_second_moment ha
  have hi : IntegrableOn (fun u : ℝ => u ^ 2 * Real.exp (-(rate j * u))) (Ioi 0) :=
    .of_integral_ne_zero (by rw [hm]; positivity)
  constructor
  · exact setIntegral_nonneg measurableSet_Ioi (fun u hu => mul_nonneg
      (Real.exp_nonneg _) (hpos u hu))
  calc
    _ ≤ ∫ u in Ioi (0 : ℝ), (u ^ 2 * Real.exp (-(rate j * u))) * D := by
      refine integral_mono_of_nonneg ?_ (hi.mul_const D) ?_
      · filter_upwards [ae_restrict_mem measurableSet_Ioi] with u hu
        exact mul_nonneg (Real.exp_nonneg _) (hpos u hu)
      · filter_upwards [ae_restrict_mem measurableSet_Ioi] with u hu
        have hh := mul_le_mul_of_nonneg_left (hshift u hu)
          (Real.exp_nonneg (-(rate j * u)))
        simpa only [mul_assoc, mul_left_comm, mul_comm] using hh
    _ = _ := by rw [integral_mul_const, hm]

private theorem energy_split {f : ℝ → ℂ} (hf : MemLp f 2 volume) :
    SourcePrimeCorrelation.energy f =
      (∫ t, (f t).re ^ 2) + ∫ t, (f t).im ^ 2 := by
  have hre : MemLp (fun t => (f t).re) 2 volume := Complex.reCLM.comp_memLp' hf
  have him : MemLp (fun t => (f t).im) 2 volume := Complex.imCLM.comp_memLp' hf
  rw [← integral_add hre.integrable_sq him.integrable_sq]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun t => by
    change ‖f t‖ ^ 2 = (f t).re ^ 2 + (f t).im ^ 2
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring

/-- The displacement profile of each complex compact C¹ test satisfies the
hypothesis of the slice bound on the whole positive half-line. -/
theorem shiftEnergy_le_derivative_energy {f : ℝ → ℂ} (hf : ContDiff ℝ 1 f)
    (hc : HasCompactSupport f) (u : ℝ) (hu : 0 < u) :
    SourcePrimeCorrelation.energy (fun t => f (t + u) - f t) ≤
      u ^ 2 * SourcePrimeCorrelation.energy (deriv f) := by
  have hf' := hf.continuous_deriv le_rfl
  have hd (t : ℝ) : HasDerivAt f (deriv f t) t := (hf.differentiable one_ne_zero t).hasDerivAt
  have hLf : MemLp f 2 volume := hf.continuous.memLp_of_hasCompactSupport hc
  have hLd : MemLp (deriv f) 2 volume := hf'.memLp_of_hasCompactSupport hc.deriv
  have bound (L : ℂ →L[ℝ] ℝ) :
      NativeGammaH1ShiftBudget.realShiftEnergy (fun t => L (f t)) u ≤
        u ^ 2 * ∫ t, (L (deriv f t)) ^ 2 :=
    NativeH1ShiftFTC.realShiftEnergy_le_derivative_energy _ _
      (fun t => L.hasFDerivAt.comp_hasDerivAt t (hd t)) (L.continuous.comp hf')
      (L.comp_memLp' hLf) (L.comp_memLp' hLd) u hu
  have hshift : MemLp (fun t => f (t + u) - f t) 2 volume :=
    (hLf.comp_measurePreserving (measurePreserving_add_right volume u)).sub hLf
  rw [energy_split hshift, energy_split hLd, mul_add]
  simpa only [NativeGammaH1ShiftBudget.realShiftEnergy, Complex.reCLM_apply,
    Complex.imCLM_apply, Complex.sub_re, Complex.sub_im] using
      add_le_add (bound Complex.reCLM) (bound Complex.imCLM)

/-- The rational coefficient of Theorem 3.1 decays at least quadratically. -/
theorem epsilon_le_inverse_square {M : ℕ} (hM : 1 ≤ M) :
    epsilon M ≤ 3 / (8 * (M : ℝ) ^ 2) := by
  have hpos : 0 < (M : ℝ) := by exact_mod_cast hM
  unfold epsilon
  field_simp
  nlinarith only [hpos, pow_pos hpos 3]

end GRWTSK.NumberTheory.WeilQuadraticForm.TransferRemainder
