/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib

/-!
# Weighted certificate transfers for the shift-two remainder

Local attribution: grwtsk contributors.
The finite pair mask, signed port weights and scale remain parameters.
No certificate producer, arithmetic cancellation estimate, circuit encoding,
or uniform scheduling theorem is asserted here. See the adjacent companion.
-/

open scoped BigOperators
noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoPhaseCertificates

section Pairs
variable {P Row : Type*}

def pairTerm (keep : P → P → Bool) (f : P → ℝ) (p q : P) : ℝ :=
  if keep p q then f p * f q else 0

def signedPairs (rows : Finset Row) (ports : Row → Finset P)
    (keep : P → P → Bool) (f : P → ℝ) (M : ℝ) : ℝ :=
  M * ∑ m ∈ rows, ∑ p ∈ ports m, ∑ q ∈ ports m, pairTerm keep f p q

def pairVariation (rows : Finset Row) (ports : Row → Finset P)
    (keep : P → P → Bool) (f : P → ℝ) (M : ℝ) : ℝ :=
  M * ∑ m ∈ rows, ∑ p ∈ ports m, ∑ q ∈ ports m, |pairTerm keep f p q|

def rowEnvelope (rows : Finset Row) (ports : Row → Finset P)
    (f : P → ℝ) (M : ℝ) : ℝ :=
  M * ∑ m ∈ rows, (∑ p ∈ ports m, |f p|)^2

theorem signedPairs_abs_le_variation (rows : Finset Row) (ports : Row → Finset P)
    (keep : P → P → Bool) (f : P → ℝ) (M : ℝ) (hM : 0 ≤ M) :
    |signedPairs rows ports keep f M| ≤ pairVariation rows ports keep f M := by
  unfold signedPairs pairVariation
  rw [abs_mul, abs_of_nonneg hM]
  apply mul_le_mul_of_nonneg_left _ hM
  calc
    _ ≤ ∑ m ∈ rows, |∑ p ∈ ports m, ∑ q ∈ ports m, pairTerm keep f p q| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ _ := by
      apply Finset.sum_le_sum
      intro m _
      calc
        _ ≤ ∑ p ∈ ports m, |∑ q ∈ ports m, pairTerm keep f p q| :=
          Finset.abs_sum_le_sum_abs _ _
        _ ≤ _ := by
          apply Finset.sum_le_sum
          intro p _
          exact Finset.abs_sum_le_sum_abs _ _

theorem variation_le_rowEnvelope (rows : Finset Row) (ports : Row → Finset P)
    (keep : P → P → Bool) (f : P → ℝ) (M : ℝ) (hM : 0 ≤ M) :
    pairVariation rows ports keep f M ≤ rowEnvelope rows ports f M := by
  unfold pairVariation rowEnvelope
  apply mul_le_mul_of_nonneg_left _ hM
  apply Finset.sum_le_sum
  intro m _
  calc
    _ ≤ ∑ p ∈ ports m, ∑ q ∈ ports m, |f p| * |f q| := by
      apply Finset.sum_le_sum
      intro p _
      apply Finset.sum_le_sum
      intro q _
      unfold pairTerm
      split_ifs
      · simp [abs_mul]
      · simpa using mul_nonneg (abs_nonneg (f p)) (abs_nonneg (f q))
    _ = (∑ p ∈ ports m, |f p|)^2 := by
      rw [pow_two, Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro p _
      rw [Finset.mul_sum]

theorem zero_variation_forces_zero (rows : Finset Row) (ports : Row → Finset P)
    (keep : P → P → Bool) (f : P → ℝ) (M : ℝ) (hM : 0 ≤ M)
    (hz : pairVariation rows ports keep f M = 0) :
    signedPairs rows ports keep f M = 0 := by
  have h := signedPairs_abs_le_variation rows ports keep f M hM
  rw [hz] at h
  exact abs_nonpos_iff.mp h

end Pairs

section Precision

/-- A normalized certificate controls the raw sum only after both the
reported center and its residual radius are controlled. -/
theorem normalized_certificate_transfer (R B c eps : ℝ) (hB : 0 < B)
    (hcert : |R / B - c| ≤ eps) :
    |R| ≤ B * (|c| + eps) := by
  have hnorm : |R / B| ≤ |c| + eps := by
    calc
      _ = |c + (R / B - c)| := by congr 1; ring
      _ ≤ |c| + |R / B - c| := abs_add_le _ _
      _ ≤ _ := by linarith [hcert]
  calc
    |R| = B * |R / B| := by rw [abs_div, abs_of_pos hB]; field_simp
    _ ≤ _ := mul_le_mul_of_nonneg_left hnorm hB.le

/-- The coarse arithmetic normalization costs exactly 21 logarithmic
powers. The small normalized center is an explicit arithmetic obligation. -/
theorem log_precision_transfer (R B c eps X L C K : ℝ)
    (hB : 0 < B) (hL : 0 < L) (hK : 0 ≤ K)
    (hsize : B ≤ C * X^2 * L^11)
    (hcert : |R / B - c| ≤ eps)
    (hsmall : |c| + eps ≤ K / L^21) :
    |R| ≤ (C * K) * X^2 / L^10 := by
  calc
    |R| ≤ B * (|c| + eps) := normalized_certificate_transfer R B c eps hB hcert
    _ ≤ B * (K / L^21) := mul_le_mul_of_nonneg_left hsmall hB.le
    _ ≤ (C * X^2 * L^11) * (K / L^21) :=
      mul_le_mul_of_nonneg_right hsize (div_nonneg hK (pow_nonneg hL.le _))
    _ = (C * K) * X^2 / L^10 := by
      have hp : L^21 = L^11 * L^10 := by rw [← pow_add]
      rw [hp]
      field_simp

/-- Approximate encoding of arithmetic weights incurs its own raw error;
it is not absorbed by the phase compiler's certificate radius. -/
theorem certificate_with_encoding_error (R encoded B c eps delta : ℝ)
    (hB : 0 < B) (hencode : |R - encoded| ≤ delta)
    (hcert : |encoded / B - c| ≤ eps) :
    |R| ≤ delta + B * (|c| + eps) := by
  have hc := normalized_certificate_transfer encoded B c eps hB hcert
  calc
    |R| = |(R - encoded) + encoded| := by congr 1; ring
    _ ≤ |R - encoded| + |encoded| := abs_add_le _ _
    _ ≤ _ := add_le_add hencode hc

def signedProbability (R B : ℝ) : ℝ := (1 + R / B) / 2

theorem signedProbability_unit (R B : ℝ) (hB : 0 < B) (hR : |R| ≤ B) :
    0 ≤ signedProbability R B ∧ signedProbability R B ≤ 1 := by
  have hn : -1 ≤ R / B ∧ R / B ≤ 1 := by
    constructor
    · apply (le_div_iff₀ hB).mpr
      linarith [(abs_le.mp hR).1]
    · apply (div_le_iff₀ hB).mpr
      linarith [(abs_le.mp hR).2]
  unfold signedProbability
  constructor <;> linarith [hn.1, hn.2]

/-- Reading a signed arithmetic sum through a probability requires a
bias near zero, equivalently a probability near one half. -/
theorem probability_certificate_transfer (R B approx eps : ℝ) (hB : 0 < B)
    (hcert : |signedProbability R B - approx| ≤ eps) :
    |R| ≤ B * (|2 * approx - 1| + 2 * eps) := by
  apply normalized_certificate_transfer R B (2 * approx - 1) (2 * eps) hB
  calc
    _ = |2 * (signedProbability R B - approx)| := by
      congr 1
      unfold signedProbability
      ring
    _ = 2 * |signedProbability R B - approx| := by rw [abs_mul]; norm_num
    _ ≤ _ := mul_le_mul_of_nonneg_left hcert (by norm_num)

/-- The energy readout gives a remainder interval only after restoring the
actual collision terms; no collision or encoding error is silently omitted. -/
theorem energy_readout_remainder_error (R E collision B approx eps : ℝ)
    (hB : 0 < B) (hsource : R = E - collision)
    (hcert : |E / B - approx| ≤ eps) :
    |R - (B * approx - collision)| ≤ B * eps := by
  calc
    _ = |B * (E / B - approx)| := by
      rw [hsource]
      congr 1
      field_simp
      ring
    _ = B * |E / B - approx| := by rw [abs_mul, abs_of_pos hB]
    _ ≤ _ := mul_le_mul_of_nonneg_left hcert hB.le

/-- For the positive Gram energy the required readout is near zero.
An accurately computed positive constant is insufficient. -/
theorem energy_log_precision_transfer (E B approx eps X L C K : ℝ)
    (hB : 0 < B) (hL : 0 < L) (hK : 0 ≤ K)
    (hsize : B ≤ C * X^2 * L^11)
    (hcert : |E / B - approx| ≤ eps)
    (hsmall : approx + eps ≤ K / L^21) :
    E ≤ (C * K) * X^2 / L^10 := by
  have he : E / B ≤ approx + eps := by
    linarith [(abs_le.mp hcert).2]
  calc
    E = B * (E / B) := by field_simp
    _ ≤ B * (approx + eps) := mul_le_mul_of_nonneg_left he hB.le
    _ ≤ B * (K / L^21) := mul_le_mul_of_nonneg_left hsmall hB.le
    _ ≤ (C * X^2 * L^11) * (K / L^21) :=
      mul_le_mul_of_nonneg_right hsize (div_nonneg hK (pow_nonneg hL.le _))
    _ = (C * K) * X^2 / L^10 := by
      have hp : L^21 = L^11 * L^10 := by rw [← pow_add]
      rw [hp]
      field_simp

end Precision

section WeightedSymmetry
variable {V : Type*} [Fintype V]

/-- A permutation preserves the complete original source sum. -/
theorem permutation_defect_identity (sigma : Equiv.Perm V) (f : V → ℝ) :
    2 * (∑ x, f x) = ∑ x, (f x + f (sigma x)) := by
  rw [Finset.sum_add_distrib, Equiv.sum_comp sigma f]
  ring

/-- Quantitative cancellation from an actual near-sign-reversing
permutation. Zero extension retains every original cutoff and congruence. -/
theorem permutation_defect_bound (sigma : Equiv.Perm V) (f : V → ℝ) :
    |∑ x, f x| ≤ (∑ x, |f x + f (sigma x)|) / 2 := by
  have he := permutation_defect_identity sigma f
  have hb : |2 * (∑ x, f x)| ≤ ∑ x, |f x + f (sigma x)| := by
    rw [he]
    exact Finset.abs_sum_le_sum_abs _ _
  rw [abs_mul] at hb
  norm_num at hb
  linarith

/-- Phase reversal alone leaves an exact amplitude-mismatch term. The
amplitude can already include the original support/CRT mask. -/
theorem weighted_phase_reversal_identity (sigma : Equiv.Perm V) (a phase : V → ℝ)
    (hphase : ∀ x, phase (sigma x) = -phase x) :
    2 * (∑ x, a x * phase x) =
      ∑ x, (a x - a (sigma x)) * phase x := by
  have hs : (∑ x, a (sigma x) * phase (sigma x)) = ∑ x, a x * phase x :=
    Equiv.sum_comp sigma (fun x => a x * phase x)
  simp_rw [hphase, mul_neg] at hs
  rw [Finset.sum_neg_distrib] at hs
  simp_rw [sub_mul]
  rw [Finset.sum_sub_distrib]
  linarith

theorem weighted_phase_reversal_bound (sigma : Equiv.Perm V) (a phase : V → ℝ)
    (hphase : ∀ x, phase (sigma x) = -phase x)
    (hunit : ∀ x, |phase x| ≤ 1) :
    |∑ x, a x * phase x| ≤ (∑ x, |a x - a (sigma x)|) / 2 := by
  have he := weighted_phase_reversal_identity sigma a phase hphase
  have hb : |2 * (∑ x, a x * phase x)| ≤ ∑ x, |a x - a (sigma x)| := by
    rw [he]
    calc
      _ ≤ ∑ x, |(a x - a (sigma x)) * phase x| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ _ := by
        apply Finset.sum_le_sum
        intro x _
        rw [abs_mul]
        simpa using mul_le_mul_of_nonneg_left (hunit x) (abs_nonneg (a x - a (sigma x)))
  rw [abs_mul] at hb
  norm_num at hb
  linarith

theorem weighted_phase_cancellation (sigma : Equiv.Perm V) (a phase : V → ℝ)
    (hphase : ∀ x, phase (sigma x) = -phase x)
    (hweight : ∀ x, a (sigma x) = a x) :
    (∑ x, a x * phase x) = 0 := by
  have he := weighted_phase_reversal_identity sigma a phase hphase
  simp only [hweight, sub_self, zero_mul, Finset.sum_const_zero] at he
  linarith

/-- The phases 1,-1 cancel, but amplitudes 2,1 leave one unit. -/
theorem unequal_amplitude_control :
    (∑ b : Bool, (if b then (1 : ℝ) else 2) * (if b then (-1 : ℝ) else 1)) = 1 := by
  norm_num

/-- Keeping only one endpoint destroys phase cancellation. -/
theorem clipped_mask_control :
    (∑ b : Bool, (if b then (0 : ℝ) else 1) * (if b then (-1 : ℝ) else 1)) = 1 := by
  norm_num

end WeightedSymmetry

section Polarization
variable {V : Type*} [AddCommGroup V]

/-- The compiler's exact character interface at translation zero forces
constant amplitude. Nonuniform arithmetic weights need another bridge. -/
theorem polarization_forces_constant_amplitude (f : V → ℂ) (chi : V → V → ℂ)
    (hpolar : ∀ x z, f (x + z) * star (f x) =
      (f z * star (f 0)) * chi x z)
    (hzero : ∀ x, chi x 0 = 1) (x : V) :
    ‖f x‖^2 = ‖f 0‖^2 := by
  have he : f x * star (f x) = f 0 * star (f 0) := by
    simpa [hzero x] using hpolar x 0
  have hn := congrArg norm he
  simpa [norm_mul, norm_star, pow_two] using hn

end Polarization

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoPhaseCertificates
