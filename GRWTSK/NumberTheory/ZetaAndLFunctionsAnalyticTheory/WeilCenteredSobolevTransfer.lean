/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredTransfer
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilGammaNearZeroEnclosure
import Mathlib.MeasureTheory.Integral.IntervalIntegral.AbsolutelyContinuousFun

/-! # The ordered transfer estimate on compactly supported H¹ representatives

In one dimension an H¹ class admits a continuous, locally absolutely
continuous representative whose increments integrate its L² weak derivative.
Use this representative description, so derivative jumps in the five hats
are allowed. The integral estimate applies on the full positive half-line.
-/

noncomputable section
open MeasureTheory Set Filter
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic
open WeilQuadraticForm WeilQuadraticForm.SourcePrimeCorrelation
open WeilQuadraticForm.OddRootProjection WeilQuadraticForm.TransferRemainder

/-- One-dimensional representative description with a Borel L² derivative. -/
structure CompactH1 (f g : ℝ → ℂ) : Prop where
  continuous : Continuous f
  compact : HasCompactSupport f
  measurable_derivative : Measurable g
  derivative_memLp : MemLp g 2 volume
  increment : ∀ x y : ℝ, f y - f x = ∫ t in x..y, g t

private theorem locally_intervalIntegrable {g : ℝ → ℂ} (hg : MemLp g 2 volume) (a b : ℝ) :
    IntervalIntegrable g volume a b :=
  (intervalIntegrable_iff' (by finiteness)).mpr
    ((hg.locallyIntegrable (by norm_num)).integrableOn_isCompact isCompact_uIcc)

/-- Choose the Borel representatives of the two real component derivatives. -/
def coordinateDerivative (f : ℝ → ℂ) (x : ℝ) : ℂ :=
  Complex.ofReal (deriv (fun t => (f t).re) x) +
    Complex.ofReal (deriv (fun t => (f t).im) x) * Complex.I

/-- Local absolute continuity and square-integrability of the component derivatives
supply the increment field, including for piecewise linear compact tests. -/
theorem CompactH1.of_locallyAbsolutelyContinuous {f : ℝ → ℂ} (hf : Continuous f)
    (hc : HasCompactSupport f)
    (hre : ∀ a b, AbsolutelyContinuousOnInterval (fun t => (f t).re) a b)
    (him : ∀ a b, AbsolutelyContinuousOnInterval (fun t => (f t).im) a b)
    (hd : MemLp (coordinateDerivative f) 2 volume) : CompactH1 f (coordinateDerivative f) := by
  refine ⟨hf, hc, ?_, hd, ?_⟩
  · unfold coordinateDerivative
    fun_prop
  · intro x y
    have hi : IntervalIntegrable (coordinateDerivative f) volume x y :=
      locally_intervalIntegrable hd x y
    apply Complex.ext
    · rw [Complex.sub_re, ← (hre x y).integral_deriv_eq_sub]
      simpa [coordinateDerivative] using Complex.reCLM.intervalIntegral_comp_comm hi
    · rw [Complex.sub_im, ← (him x y).integral_deriv_eq_sub]
      simpa [coordinateDerivative] using Complex.imCLM.intervalIntegral_comp_comm hi

private theorem interval_sq_bound (v : ℝ → ℂ) {r : ℝ} (hr : 0 < r)
    (hv : MemLp v 2 (volume.restrict (Ioc (0 : ℝ) r))) :
    ‖∫ u in Ioc (0 : ℝ) r, v u‖ ^ 2 ≤ r * ∫ u in Ioc (0 : ℝ) r, ‖v u‖ ^ 2 := by
  let μ := volume.restrict (Ioc (0 : ℝ) r)
  have : IsFiniteMeasure μ := ⟨by simp [μ, Real.volume_Ioc]⟩
  have hone : MemLp (fun _ : ℝ => (1 : ℂ)) (ENNReal.ofReal 2) μ := memLp_const _
  have hv' : MemLp v (ENNReal.ofReal 2) μ := by simpa [μ] using hv
  have hh := integral_mul_norm_le_Lp_mul_Lq Real.HolderConjugate.two_two hone hv'
  have hmass : (∫ _ : ℝ, (1 : ℝ) ∂μ) = r := by
    simp [μ, Real.volume_real_Ioc_of_le hr.le]
  simp only [norm_one, one_mul, Real.rpow_two, one_pow, hmass,
    ← Real.sqrt_eq_rpow] at hh
  have hn := (norm_integral_le_integral_norm (μ := μ) v).trans hh
  have h := pow_le_pow_left₀ (norm_nonneg _) hn 2
  rw [mul_pow, Real.sq_sqrt hr.le,
    Real.sq_sqrt (integral_nonneg (fun _ => sq_nonneg _))] at h
  exact h

/-- The full displacement bound from the representative's actual increments,
including the nonsmooth points of an H¹ function. -/
theorem CompactH1.shift_bound {f g : ℝ → ℂ} (h : CompactH1 f g) (r : ℝ) (hr : 0 < r) :
    energy (fun t => f (t + r) - f t) ≤ r ^ 2 * energy g := by
  let μ := volume.restrict (Ioc (0 : ℝ) r)
  have : IsFiniteMeasure μ := ⟨by simp [μ, Real.volume_Ioc]⟩
  have hgint : Integrable (fun t : ℝ => ‖g t‖ ^ 2) :=
    h.derivative_memLp.integrable_norm_pow (by norm_num)
  have hmeasure : AEStronglyMeasurable (fun z : ℝ × ℝ => ‖g (z.2 + z.1)‖ ^ 2) (μ.prod volume) :=
    ((h.measurable_derivative.comp (measurable_snd.add measurable_fst)).norm.pow_const 2).aestronglyMeasurable
  have hdouble : Integrable (fun z : ℝ × ℝ => ‖g (z.2 + z.1)‖ ^ 2) (μ.prod volume) := by
    apply (integrable_prod_iff hmeasure).mpr
    constructor
    · exact Eventually.of_forall fun u => (measurePreserving_add_right volume u).integrable_comp_of_integrable hgint
    · have heq (u : ℝ) : (∫ t : ℝ, ‖‖g (t + u)‖ ^ 2‖) = energy g := by
        simp only [Real.norm_of_nonneg (sq_nonneg _)]
        exact integral_add_right_eq_self (fun t : ℝ => ‖g t‖ ^ 2) u
      simp only [heq]
      exact integrable_const _
  have hpoint (t : ℝ) : ‖f (t + r) - f t‖ ^ 2 ≤ r * ∫ u, ‖g (t + u)‖ ^ 2 ∂μ := by
    have heq : f (t + r) - f t = ∫ u, g (t + u) ∂μ := by
      rw [h.increment]
      simp [μ, ← intervalIntegral.integral_of_le hr.le]
    rw [heq]
    exact interval_sq_bound _ hr
      ((h.derivative_memLp.comp_measurePreserving (measurePreserving_add_left volume t)).restrict _)
  have hfi : MemLp f 2 volume := h.continuous.memLp_of_hasCompactSupport h.compact
  have hdiff : MemLp (fun t : ℝ => f (t + r) - f t) 2 volume :=
    (hfi.comp_measurePreserving (measurePreserving_add_right volume r)).sub hfi
  calc
    energy (fun t => f (t + r) - f t) ≤ ∫ t : ℝ, r * ∫ u, ‖g (t + u)‖ ^ 2 ∂μ :=
      integral_mono (hdiff.integrable_norm_pow (by norm_num)) (hdouble.integral_prod_right.const_mul r) hpoint
    _ = r * (∫ u, ∫ t : ℝ, ‖g (t + u)‖ ^ 2 ∂volume ∂μ) := by
      rw [integral_const_mul, integral_integral_swap (μ := μ) (ν := volume) hdouble]
    _ = r ^ 2 * energy g := by
      simp only [integral_add_right_eq_self (fun t : ℝ => ‖g t‖ ^ 2)]
      simp [μ, Real.volume_real_Ioc_of_le hr.le, energy, sq, mul_assoc]

private theorem gamma_integrable_h1 {f g : ℝ → ℂ} (h : CompactH1 f g) :
    IntegrableOn (gammaCorrectionDensity 0 f) (Ioi 0) := by
  obtain ⟨A, hA, hball⟩ := h.compact.isCompact.isBounded.subset_closedBall_lt 0 (0 : ℝ)
  have hs : tsupport f ⊆ Icc (-A) A := by simpa [Real.closedBall_eq_Icc] using hball
  let R := 2 * A + 1
  have hR : 0 < R := by dsimp [R]; linarith
  have htail := (ExactGammaTail.gammaTail_integrable_and_eq 0
    (h.continuous.memLp_of_hasCompactSupport h.compact) hR
    (fun t ht => image_eq_zero_of_notMem_tsupport (fun hm => ht (hs hm)))
    (by dsimp [R]; linarith)).1
  rw [← Ioc_union_Ioi_eq_Ioi hR.le]
  refine IntegrableOn.union ?_ htail
  have hi := (GammaNearZero.kernel_moment_bounds 0 hR.le).1.mul_const (energy g)
  apply hi.mono' (GammaHeadIntegrability.gammaCorrectionDensity_measurable 0 h.continuous).aestronglyMeasurable
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with r hr
  have hk : 0 ≤ parityKernel 0 r :=
    div_nonneg (Real.exp_nonneg _) (sub_nonneg.mpr (Real.exp_le_one_iff.mpr (by linarith [hr.1])))
  have he : 0 ≤ energy (fun t => f (t + r) - f t) := integral_nonneg (fun _ => sq_nonneg _)
  simp only [gammaCorrectionDensity, Real.norm_of_nonneg (mul_nonneg hk he), mul_assoc]
  exact mul_le_mul_of_nonneg_left (h.shift_bound r hr.1) hk

/-- The ordered residue of Theorem 3.1 on compactly supported H¹ tests,
with the weak-derivative energy instead of a classical smoothness condition. -/
theorem CompactH1.form_sub_truncated {f g : ℝ → ℂ} (h : CompactH1 f g) (M : ℕ) :
    0 ≤ form f - truncated f M ∧ form f - truncated f M ≤ epsilon M * energy g := by
  have hb := slice_bounds (fun u => energy (fun t => f (t + u) - f t))
    (fun u _ => integral_nonneg (fun t => sq_nonneg _)) h.shift_bound
  have hsum := slice_hasSum_of_integrable h.continuous (gamma_integrable_h1 h)
  simpa only [form, truncated, hsum.tsum_eq] using
    ordered_remainder (signedPart f) (slice f) (D := energy g) (integral_nonneg (fun t => sq_nonneg _))
      (fun j => (hb j).1) (fun j => (hb j).2) M

private theorem add_h1 {f g v w : ℝ → ℂ} (h : CompactH1 f g) (k : CompactH1 v w) :
    CompactH1 (fun t => f t + v t) (fun t => g t + w t) where
  continuous := h.continuous.add k.continuous
  compact := h.compact.add k.compact
  measurable_derivative := h.measurable_derivative.add k.measurable_derivative
  derivative_memLp := h.derivative_memLp.add k.derivative_memLp
  increment a b := by
    rw [intervalIntegral.integral_add (locally_intervalIntegrable h.derivative_memLp a b)
      (locally_intervalIntegrable k.derivative_memLp a b), ← h.increment, ← k.increment]
    abel

private theorem mul_h1 {f g : ℝ → ℂ} (c : ℂ) (h : CompactH1 f g) :
    CompactH1 (fun t => c * f t) (fun t => c * g t) where
  continuous := continuous_const.mul h.continuous
  compact := h.compact.comp_left (mul_zero c)
  measurable_derivative := measurable_const.mul h.measurable_derivative
  derivative_memLp := h.derivative_memLp.const_mul c
  increment a b := by rw [intervalIntegral.integral_const_mul, ← h.increment, mul_sub]

/-- All complex coefficients are allowed in the estimate on a finite H¹ family.
The same linear combination of the actual derivatives supplies its energy budget. -/
theorem coherent_form_sub_truncated {ι : Type*} (s : Finset ι)
    (f g : ι → ℝ → ℂ) (h : ∀ i ∈ s, CompactH1 (f i) (g i))
    (c : ι → ℂ) (M : ℕ) :
    let F := fun t => ∑ i ∈ s, c i * f i t
    let G := fun t => ∑ i ∈ s, c i * g i t
    0 ≤ form F - truncated F M ∧ form F - truncated F M ≤ epsilon M * energy G := by
  apply CompactH1.form_sub_truncated
  classical
  induction s using Finset.induction_on with
  | empty =>
    simp only [Finset.sum_empty]
    exact ⟨continuous_const, HasCompactSupport.zero, measurable_const, MemLp.zero, by simp⟩
  | insert i s his ih =>
    simp only [Finset.sum_insert his]
    exact add_h1 (mul_h1 (c i) (h i (Finset.mem_insert_self i s)))
      (ih (fun j hj => h j (Finset.mem_insert_of_mem hj)))

end GRWTSK.NumberTheory.WeilCenteredArithmetic
