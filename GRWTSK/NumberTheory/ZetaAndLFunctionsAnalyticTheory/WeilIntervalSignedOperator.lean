/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaForms
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.MeasureTheory.Group.Measure
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Function.LpSeminorm.Indicator
import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt

/-!
# The actual bounded signed operator on a finite Weil interval

The prime operator retains every active integer with its von Mangoldt weight,
including all prime powers. Both shift orientations are represented by an
operator and its adjoint. The two real exponential pole profiles give the
signed rank-two pole operator. The shared contact constant is exactly the
normalization already used by `WeilMomentBandTransfer`.

These are operators on physical complex Lebesgue L². The pole moment identity
is asserted for vectors supported on the stated interval. No positivity of
the full signed form is assumed.
-/

noncomputable section

open MeasureTheory Set
open scoped ComplexInnerProductSpace ComplexConjugate FourierTransform

namespace GRWTSK.NumberTheory.WeilIntervalSignedOperator

open WeilIntervalSupport (PhysicalL2 SupportedOn)

/-- Translation of an actual physical L² class by a real displacement. -/
def shift (r : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  (Lp.compMeasurePreservingₗᵢ ℂ (fun x : ℝ => x + r)
    (measurePreserving_add_right (volume : Measure ℝ) r)).toContinuousLinearMap

theorem shift_apply_ae (r : ℝ) (f : PhysicalL2) :
    shift r f =ᵐ[volume] fun x : ℝ => f (x + r) :=
  Lp.coeFn_compMeasurePreserving f (measurePreserving_add_right (volume : Measure ℝ) r)

/-- The adjoint translation is the actual opposite physical shift. -/
theorem shift_adjoint (r : ℝ) : (shift r).adjoint = shift (-r) := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro f g
  rw [L2.inner_def, L2.inner_def]
  calc
    (∫ x : ℝ, inner ℂ (shift (-r) f x) (g x)) =
        ∫ x : ℝ, inner ℂ (f (x + -r)) (g x) := by
      apply integral_congr_ae
      filter_upwards [shift_apply_ae (-r) f] with x hx
      rw [hx]
    _ = ∫ x : ℝ, inner ℂ (f x) (g (x + r)) := by
      simpa only [add_neg_cancel_right] using
        (integral_add_right_eq_self
          (fun x : ℝ => inner ℂ (f (x + -r)) (g x)) r (μ := volume)).symm
    _ = ∫ x : ℝ, inner ℂ (f x) (shift r g x) := by
      apply integral_congr_ae
      filter_upwards [shift_apply_ae r g] with x hx
      rw [hx]

/-- Autocorrelation of the zero-extended physical class. -/
def correlation (f : PhysicalL2) (r : ℝ) : ℂ := inner ℂ f (shift r f)

theorem correlation_neg (f : PhysicalL2) (r : ℝ) :
    correlation f (-r) = conj (correlation f r) := by
  unfold correlation
  rw [← shift_adjoint, (shift r).adjoint_inner_right]
  exact (inner_conj_symm (𝕜 := ℂ) (shift r f) f).symm

theorem correlation_integrable (f : PhysicalL2) (r : ℝ) :
    Integrable (fun x : ℝ => f (x + r) * conj (f x)) := by
  apply (L2.integrable_inner (𝕜 := ℂ) f (shift r f)).congr
  filter_upwards [shift_apply_ae r f] with x hx
  rw [RCLike.inner_apply, hx]

/-- The operator pairing is the actual physical autocorrelation integral. -/
theorem correlation_eq_integral (f : PhysicalL2) (r : ℝ) :
    correlation f r = ∫ x : ℝ, f (x + r) * conj (f x) := by
  unfold correlation
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [shift_apply_ae r f] with x hx
  rw [RCLike.inner_apply, hx]

/-- The finite inventory uses a strict physical displacement cutoff. -/
def activeIntegers (L : ℝ) : Finset ℕ :=
  (Finset.range (Nat.ceil (Real.exp L) + 1)).filter fun n => 2 ≤ n ∧ Real.log (n : ℝ) < L

/-- Every integer with a physically active displacement is in the inventory. -/
theorem mem_activeIntegers_iff (L : ℝ) (n : ℕ) :
    n ∈ activeIntegers L ↔ 2 ≤ n ∧ Real.log (n : ℝ) < L := by
  constructor
  · intro hn
    exact (Finset.mem_filter.mp hn).2
  · intro hn
    apply Finset.mem_filter.mpr
    refine ⟨Finset.mem_range.mpr ?_, hn⟩
    have hpos : 0 < (n : ℝ) := by exact_mod_cast (show 0 < n by omega)
    have hlt : (n : ℝ) < Real.exp L := (Real.log_lt_iff_lt_exp hpos).mp hn.2
    have hle : (n : ℝ) ≤ (Nat.ceil (Real.exp L) : ℝ) := hlt.le.trans (Nat.le_ceil _)
    have hnceil : n ≤ Nat.ceil (Real.exp L) := by exact_mod_cast hle
    omega

/-- All higher prime powers retain their original von Mangoldt weight. -/
def primeWeight (n : ℕ) : ℝ := ArithmeticFunction.vonMangoldt n / Real.sqrt (n : ℝ)

theorem primeWeight_nonneg (n : ℕ) : 0 ≤ primeWeight n :=
  div_nonneg ArithmeticFunction.vonMangoldt_nonneg (Real.sqrt_nonneg _)

theorem primeWeight_prime_pow {p k : ℕ} (hp : p.Prime) (hk : k ≠ 0) :
    primeWeight (p ^ k) = Real.log (p : ℝ) / Real.sqrt ((p ^ k : ℕ) : ℝ) := by
  rw [primeWeight, ArithmeticFunction.vonMangoldt_apply_pow hk,
    ArithmeticFunction.vonMangoldt_apply_prime hp]

private theorem adjoint_real_smul (r : ℝ) (A : PhysicalL2 →L[ℂ] PhysicalL2) :
    (r • A).adjoint = r • A.adjoint := by
  rw [RCLike.real_smul_eq_coe_smul (K := ℂ) r A,
    RCLike.real_smul_eq_coe_smul (K := ℂ) r A.adjoint, map_smulₛₗ]
  change conj (r : ℂ) • A.adjoint = (r : ℂ) • A.adjoint
  rw [Complex.conj_ofReal]

/-- Both actual translation orientations, with one common positive arithmetic weight. -/
def primeOperator (L : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  ∑ n ∈ activeIntegers L,
    primeWeight n • (shift (Real.log (n : ℝ)) + (shift (Real.log (n : ℝ))).adjoint)

theorem primeOperator_selfAdjoint (L : ℝ) : IsSelfAdjoint (primeOperator L) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff']
  unfold primeOperator
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro n _
  rw [adjoint_real_smul, map_add, ContinuousLinearMap.adjoint_adjoint, add_comm]

/-- The actual interval in logarithmic physical coordinates. -/
def supportInterval (L : ℝ) : Set ℝ := Icc (-L / 2) (L / 2)

/-- A real exponential pole profile, cut off on the actual interval. -/
def poleProfile (L c : ℝ) : ℝ → ℂ :=
  (supportInterval L).indicator (fun x : ℝ => (Real.exp (c * x) : ℂ))

private theorem poleProfile_memLp (L c : ℝ) : MemLp (poleProfile L c) 2 volume := by
  have hc : Continuous (fun x : ℝ => (Real.exp (c * x) : ℂ)) := by fun_prop
  unfold poleProfile
  apply (memLp_indicator_iff_restrict measurableSet_Icc).mpr
  apply (memLp_two_iff_integrable_sq_norm hc.aestronglyMeasurable).mpr
  exact (hc.norm.pow 2).continuousOn.integrableOn_Icc

/-- The pole profile as its actual physical L² class. -/
def poleVector (L c : ℝ) : PhysicalL2 := (poleProfile_memLp L c).toLp (poleProfile L c)

theorem poleVector_apply_ae (L c : ℝ) : poleVector L c =ᵐ[volume] poleProfile L c :=
  (poleProfile_memLp L c).coeFn_toLp

/-- A pole moment represented by the physical L² pairing. -/
def moment (L c : ℝ) (f : PhysicalL2) : ℂ := inner ℂ (poleVector L c) f

private theorem moment_integrand_ae (L c : ℝ) (f : PhysicalL2)
    (hf : SupportedOn (supportInterval L) f) :
    (fun x : ℝ => inner ℂ (poleVector L c x) (f x)) =ᵐ[volume]
      fun x : ℝ => f x * (Real.exp (c * x) : ℂ) := by
  filter_upwards [hf, poleVector_apply_ae L c] with x hsupport hvec
  rw [RCLike.inner_apply, hvec]
  by_cases hx : x ∈ supportInterval L
  · rw [poleProfile, indicator_of_mem hx, Complex.conj_ofReal]
  · simp [poleProfile, hx, hsupport hx]

theorem moment_integrable (L c : ℝ) (f : PhysicalL2)
    (hf : SupportedOn (supportInterval L) f) :
    Integrable (fun x : ℝ => f x * (Real.exp (c * x) : ℂ)) :=
  (L2.integrable_inner (𝕜 := ℂ) (poleVector L c) f).congr
    (moment_integrand_ae L c f hf)

/-- On the physical interval the rank-two moments are the full exponential moments. -/
theorem moment_eq_integral (L c : ℝ) (f : PhysicalL2)
    (hf : SupportedOn (supportInterval L) f) :
    moment L c f = ∫ x : ℝ, f x * (Real.exp (c * x) : ℂ) := by
  unfold moment
  rw [L2.inner_def]
  exact integral_congr_ae (moment_integrand_ae L c f hf)

/-- The strict cutoff loses no contribution, including the touching endpoint. -/
theorem correlation_eq_zero_of_support (L r : ℝ) (f : PhysicalL2)
    (hf : SupportedOn (supportInterval L) f) (hr : L ≤ r) :
    correlation f r = 0 := by
  rw [correlation_eq_integral]
  apply integral_eq_zero_of_ae
  have hshift : ∀ᵐ x : ℝ, x + r ∉ supportInterval L → f (x + r) = 0 :=
    (measurePreserving_add_right (volume : Measure ℝ) r).quasiMeasurePreserving.ae hf
  filter_upwards [hf, hshift, (volume : Measure ℝ).ae_ne (-L / 2)] with x hx hxshift hxne
  by_cases hin : x ∈ supportInterval L
  · have hout : x + r ∉ supportInterval L := by
      intro hboth
      apply hxne
      unfold supportInterval at hin hboth
      rcases hin with ⟨hlo, _⟩
      rcases hboth with ⟨_, hhi⟩
      linarith
    simp [hxshift hout]
  · simp [hx hin]

/-- Both pole orientations, including their signed complex interference. -/
def poleOperator (L : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  InnerProductSpace.rankOne ℂ (poleVector L (1 / 2)) (poleVector L (-(1 / 2))) +
  InnerProductSpace.rankOne ℂ (poleVector L (-(1 / 2))) (poleVector L (1 / 2))

theorem poleOperator_selfAdjoint (L : ℝ) : IsSelfAdjoint (poleOperator L) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff']
  simp [poleOperator, add_comm]

/-- The shared centered gamma contact constant. -/
def contact : ℝ := -GRWTSK.WeilMomentBandTransfer.normalization

/-- The actual bounded signed term: contact, both poles, and the complete active prime comb. -/
def signedOperator (L : ℝ) : PhysicalL2 →L[ℂ] PhysicalL2 :=
  contact • ContinuousLinearMap.id ℂ PhysicalL2 + poleOperator L - primeOperator L

theorem signedOperator_selfAdjoint (L : ℝ) : IsSelfAdjoint (signedOperator L) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff']
  have hp := (ContinuousLinearMap.isSelfAdjoint_iff').mp (primeOperator_selfAdjoint L)
  have hv := (ContinuousLinearMap.isSelfAdjoint_iff').mp (poleOperator_selfAdjoint L)
  simp only [signedOperator, map_sub, map_add, adjoint_real_smul,
    ContinuousLinearMap.adjoint_id, hp, hv]

private theorem shift_pair_quadratic (r : ℝ) (f : PhysicalL2) :
    (inner ℂ f ((shift r + (shift r).adjoint) f)).re = 2 * (correlation f r).re := by
  rw [add_apply, inner_add_right, Complex.add_re,
    (shift r).adjoint_inner_right]
  have hs : (inner ℂ (shift r f) f).re = (inner ℂ f (shift r f)).re := by
    simpa using (inner_re_symm (𝕜 := ℂ) (shift r f) f)
  unfold correlation
  linarith

/-- The prime operator has exactly the signed arithmetic autocorrelation sum. -/
theorem primeOperator_quadratic (L : ℝ) (f : PhysicalL2) :
    (inner ℂ f (primeOperator L f)).re =
      2 * ∑ n ∈ activeIntegers L, primeWeight n * (correlation f (Real.log (n : ℝ))).re := by
  unfold primeOperator
  simp only [sum_apply, inner_sum, Complex.re_sum]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro n _
  rw [smul_apply, inner_smul_right_eq_smul]
  change (primeWeight n • inner ℂ f
    ((shift (Real.log (n : ℝ)) + (shift (Real.log (n : ℝ))).adjoint) f)).re = _
  rw [Complex.real_smul, Complex.mul_re]
  simp only [Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
  rw [shift_pair_quadratic]
  ring

/-- The complete rank-two pole diagonal preserves the signed cross term. -/
theorem poleOperator_quadratic (L : ℝ) (f : PhysicalL2) :
    (inner ℂ f (poleOperator L f)).re =
      2 * (moment L (1 / 2) f * conj (moment L (-(1 / 2)) f)).re := by
  have hp : inner ℂ f (poleVector L (1 / 2)) = conj (moment L (1 / 2) f) := by
    simp [moment]
  have hm : inner ℂ f (poleVector L (-(1 / 2))) = conj (moment L (-(1 / 2)) f) := by
    simp [moment]
  simp only [poleOperator, add_apply, inner_add_right,
    InnerProductSpace.rankOne_apply, inner_smul_right]
  rw [hp, hm]
  change (moment L (-(1 / 2)) f * conj (moment L (1 / 2) f) +
    moment L (1 / 2) f * conj (moment L (-(1 / 2)) f)).re = _
  simp only [Complex.add_re, Complex.mul_re, Complex.conj_re, Complex.conj_im]
  ring

/-- Full signed diagonal of the actual interval operator. The gamma correction
is supplied separately by `WeilIntervalGammaForms`. -/
theorem signedOperator_quadratic (L : ℝ) (f : PhysicalL2) :
    (inner ℂ f (signedOperator L f)).re = contact * ‖f‖ ^ 2 +
      2 * (moment L (1 / 2) f * conj (moment L (-(1 / 2)) f)).re -
      2 * ∑ n ∈ activeIntegers L, primeWeight n * (correlation f (Real.log (n : ℝ))).re := by
  unfold signedOperator
  rw [sub_apply, add_apply,
    inner_sub_right, inner_add_right, Complex.sub_re, Complex.add_re,
    poleOperator_quadratic, primeOperator_quadratic,
    smul_apply, ContinuousLinearMap.id_apply,
    inner_smul_right_eq_smul, inner_self_eq_norm_sq_to_K]
  change (contact • (‖f‖ : ℂ) ^ 2).re + _ - _ = _
  rw [Complex.real_smul]
  norm_cast

/-- The signed operator is exactly the physical prime, pole, and contact expression. -/
theorem signedOperator_quadratic_integral (L : ℝ) (f : PhysicalL2)
    (hf : SupportedOn (supportInterval L) f) :
    (inner ℂ f (signedOperator L f)).re = contact * ‖f‖ ^ 2 +
      2 * ((∫ x : ℝ, f x * (Real.exp ((1 / 2) * x) : ℂ)) *
        conj (∫ x : ℝ, f x * (Real.exp ((-(1 / 2)) * x) : ℂ))).re -
      2 * ∑ n ∈ activeIntegers L, primeWeight n *
        (∫ x : ℝ, f (x + Real.log (n : ℝ)) * conj (f x)).re := by
  rw [signedOperator_quadratic, moment_eq_integral L (1 / 2) f hf,
    moment_eq_integral L (-(1 / 2)) f hf]
  simp_rw [correlation_eq_integral]

/-- Every finite stage has the actual Fourier gamma integral and the complete signed
physical arithmetic expression. -/
theorem signedStage_eq_integrals (L : ℝ) (J : ℕ) (f : PhysicalL2)
    (hf : SupportedOn (supportInterval L) f) :
    WeilIntervalGammaForms.signedStage (signedOperator L) J f =
      (∫ ξ : ℝ, WeilIntervalGammaForms.stageSymbol J ξ * ‖(𝓕 f) ξ‖ ^ 2) +
      (contact * ‖f‖ ^ 2 +
        2 * ((∫ x : ℝ, f x * (Real.exp ((1 / 2) * x) : ℂ)) *
          conj (∫ x : ℝ, f x * (Real.exp ((-(1 / 2)) * x) : ℂ))).re -
        2 * ∑ n ∈ activeIntegers L, primeWeight n *
          (∫ x : ℝ, f (x + Real.log (n : ℝ)) * conj (f x)).re) := by
  rw [WeilIntervalGammaForms.signedStage, WeilIntervalGammaForms.stageForm_eq_integral,
    signedOperator_quadratic_integral L f hf]

end GRWTSK.NumberTheory.WeilIntervalSignedOperator
