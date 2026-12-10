/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum
import GRWTSK.FieldTheoryAndPolynomials.QuinticAngularHarmonics
import GRWTSK.FieldTheoryAndPolynomials.QuinticRadialRecovery
import GRWTSK.FieldTheoryAndPolynomials.QuinticLocalInverse
import GRWTSK.FieldTheoryAndPolynomials.QuinticRootConditioning
import GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumAngularRecovery
import GRWTSK.FunctionsOfAComplexVariable.AngularRecovery
import Mathlib.FieldTheory.Separable
import Mathlib.Algebra.Polynomial.RingDivision
import Mathlib.Tactic.LinearCombination

/-!
# Stable angular recovery at the retained quintic root

The consumer uses the actual complex realization from `RetainedRootFulcrum`.
The retained root equation, derivative calibration, and measurement assumptions
remain explicit. The companion records the primary analytic proof and scope.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery

open Polynomial CenteredQuintic RetainedRootFulcrum
open GRWTSK.FunctionsOfAComplexVariable.AngularRecovery
open QuinticAngularHarmonics

/-- The first angular gain is the derivative of the original rational quintic
evaluated at the actual retained fulcrum. -/
def gain (a : Coefficients ℚ) : ℂ :=
  aeval (fulcrum a) (polynomial a).derivative

/-- Explicit calibration of the first harmonic at the retained root. -/
theorem gain_eq (a : Coefficients ℚ) :
    gain a = 5 * fulcrum a ^ 4 + 4 * (a.a4 : ℂ) * fulcrum a ^ 3 +
      3 * (a.a3 : ℂ) * fulcrum a ^ 2 + 2 * (a.a2 : ℂ) * fulcrum a +
      (a.a1 : ℂ) := by
  simp [gain, polynomial, derivative_add, derivative_mul, derivative_pow]
  ring

/-- Separability of the original quintic proves the first angular gain nonzero. -/
theorem gain_ne_zero_of_separable (a : Coefficients ℚ)
    (hsep : (polynomial a).Separable) : gain a ≠ 0 :=
  hsep.aeval_derivative_ne_zero (fulcrum_is_root a)

/-- An irreducible rational quintic is separable, so the first decoder has a
nonzero gain. This asserts nonvanishing, not a uniform numerical lower bound. -/
theorem gain_ne_zero_of_irreducible (a : Coefficients ℚ)
    (hirr : Irreducible (polynomial a)) : gain a ≠ 0 :=
  gain_ne_zero_of_separable a hirr.separable

/-- The fourth Taylor coefficient at the retained fulcrum. -/
def fourthGain (a : Coefficients ℚ) : ℂ := 5 * fulcrum a + (a.a4 : ℂ)

/-- The fourth channel is also nonzero for an irreducible rational quintic:
its vanishing would put the retained degree-five root in the rational field. -/
theorem fourthGain_ne_zero_of_irreducible (a : Coefficients ℚ)
    (hirr : Irreducible (polynomial a)) : fourthGain a ≠ 0 := by
  intro h
  have hr : fulcrum a = algebraMap ℚ ℂ (-a.a4 / 5) := by
    dsimp [fourthGain] at h
    change fulcrum a = ((-a.a4 / 5 : ℚ) : ℂ)
    push_cast
    linear_combination (1 / 5 : ℂ) * h
  exact (hirr.aeval_ne_zero_of_natDegree_ne_one (by simp)
    ⟨-a.a4 / 5, hr.symm⟩) (fulcrum_is_root a)

/-- Calibrated complex signal decoder. -/
def recover (g y : ℂ) : ℂ := phase (y / g)

/-- A nonzero gain permits exact recovery of a unit orientation. -/
theorem recover_exact (g u : ℂ) (hg : g ≠ 0) (hu : ‖u‖ = 1) :
    recover g (g * u) = u := by
  have h : g * u / g = u := by field_simp
  rw [recover, h, phase_of_norm_one u hu]

/-- Normalizing the observation by its gain divides the absolute noise by
the gain magnitude. -/
theorem norm_calibrated_error (g y u : ℂ) (hg : g ≠ 0) :
    ‖y / g - u‖ = ‖y - g * u‖ / ‖g‖ := by
  have h : y / g - u = (y - g * u) / g := by field_simp
  rw [h, norm_div]

/-- Sharp wrapped angular recovery from a unit signal with known complex gain. -/
theorem recover_error (g y u : ℂ) (ε : ℝ) (hu : ‖u‖ = 1)
    (hε : 0 ≤ ε) (hsmall : ε < ‖g‖) (herr : ‖y - g * u‖ ≤ ε) :
    angularDist (recover g y) u ≤ Real.arcsin (ε / ‖g‖) := by
  have hgpos : 0 < ‖g‖ := lt_of_le_of_lt hε hsmall
  have hg : g ≠ 0 := norm_pos_iff.mp hgpos
  have he : ‖y / g - u‖ ≤ ε / ‖g‖ := by
    rw [norm_calibrated_error g y u hg]
    exact div_le_div_of_nonneg_right herr hgpos.le
  have hs : ε / ‖g‖ < ‖u‖ := by
    rw [hu]
    exact (div_lt_one hgpos).2 hsmall
  have h := phase_angularDist_le_arcsin (y / g) u (ε / ‖g‖)
    (div_nonneg hε hgpos.le) hs he
  simpa [recover, phase_of_norm_one u hu, hu] using h

/-- The recovered signal is a unit orientation under the same noise margin. -/
theorem norm_recover (g y u : ℂ) (ε : ℝ) (hu : ‖u‖ = 1)
    (hε : 0 ≤ ε) (hsmall : ε < ‖g‖) (herr : ‖y - g * u‖ ≤ ε) :
    ‖recover g y‖ = 1 := by
  have hgpos : 0 < ‖g‖ := lt_of_le_of_lt hε hsmall
  have hg : g ≠ 0 := norm_pos_iff.mp hgpos
  have hs : ε < ‖g * u‖ := by simpa [norm_mul, hu] using hsmall
  have hy := ne_zero_of_norm_sub_le y (g * u) ε hs herr
  exact norm_phase _ (div_ne_zero hy hg)

/-- The five observations are evaluations of the original polynomial at the
actual geometric needle points, with their relative rotation labels retained. -/
def probe (a : Coefficients ℚ) (t : ℝ) (u : ℂ) (j : Fin 5) : ℂ :=
  GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle.point
    (fulcrum a) (u * fifthRoot ^ j.val) t

/-- Phase-sensitive complex readings at the five labelled probes. -/
def observations (a : Coefficients ℚ) (t : ℝ) (u : ℂ) : Fin 5 → ℂ :=
  fun j => aeval (probe a t u j) (polynomial a)

/-- Taylor coefficients transported from the same original rational quintic. -/
def coefficients (a : Coefficients ℚ) : Fin 5 → ℂ :=
  centeredCoefficients (complexCoefficients a) (fulcrum a)

/-- The first centered coefficient is the actual derivative calibration. -/
theorem coefficient_first (a : Coefficients ℚ) : coefficients a 0 = gain a := by
  rw [gain_eq]
  rfl

/-- The fourth centered coefficient is the fourth-channel calibration. -/
theorem coefficient_fourth (a : Coefficients ℚ) :
    coefficients a 3 = fourthGain a := rfl

/-- The fifth channel has the fixed monic calibration one. -/
theorem coefficient_fifth (a : Coefficients ℚ) : coefficients a 4 = 1 := rfl

/-- The actual quintic readings agree exactly with the finite Fourier profile.
The root equation is proved by the existing fulcrum construction. -/
theorem observations_eq_samples (a : Coefficients ℚ) (t : ℝ) (u : ℂ) :
    observations a t u = samples fifthRoot (coefficients a) ((t : ℂ) * u) := by
  funext j
  unfold observations probe samples coefficients
  rw [centered_profile, value_complex_eq_aeval, value_complex_eq_aeval,
    fulcrum_is_root, sub_zero]
  simp [GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle.point, mul_assoc]

/-- Every probe has the prescribed distance from the same retained fulcrum. -/
theorem probe_distance (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (hu : ‖u‖ = 1) (j : Fin 5) : ‖probe a t u j - fulcrum a‖ = |t| := by
  apply GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle.norm_point_sub_fulcrum_unit
  simp [norm_pow, hu, norm_fifthRoot]

/-- Admissible signed parameters remain on the corresponding rotated unit needle. -/
theorem probe_mem_needle (a : Coefficients ℚ) (t b : ℝ) (u : ℂ)
    (ht : t ∈ Set.Icc (-b) (1-b)) (j : Fin 5) :
    probe a t u j ∈ GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle.needle
      (fulcrum a) (u * fifthRoot ^ j.val) b :=
  ⟨t, ht, rfl⟩

/-- All five channels of the actual retained-root observations, without a
small-radius hypothesis. Index zero is the first channel and four is the fifth. -/
theorem harmonic_observations (a : Coefficients ℚ) (t : ℝ) (u : ℂ) (k : Fin 5) :
    harmonic fifthRoot k (observations a t u) =
      coefficients a k * ((t : ℂ) * u) ^ (k.val + 1) := by
  rw [observations_eq_samples]
  exact harmonic_samples fifthRoot fifthRoot_isPrimitive _ _ k

/-- Calibration of any individual harmonic at the selected signed radius. -/
def modeGain (a : Coefficients ℚ) (t : ℝ) (k : Fin 5) : ℂ :=
  coefficients a k * (t : ℂ) ^ (k.val + 1)

/-- The extracted mode is its calibrated gain times the corresponding angular power. -/
theorem harmonic_signal (a : Coefficients ℚ) (t : ℝ) (u : ℂ) (k : Fin 5) :
    harmonic fifthRoot k (observations a t u) = modeGain a t k * u ^ (k.val + 1) := by
  rw [harmonic_observations, mul_pow]
  simp [modeGain, mul_assoc]

/-- The first channel is exactly signed displacement times the derivative times orientation. -/
theorem first_harmonic (a : Coefficients ℚ) (t : ℝ) (u : ℂ) :
    harmonic fifthRoot 0 (observations a t u) = ((t : ℂ) * gain a) * u := by
  rw [harmonic_observations]
  simp only [Fin.val_zero, zero_add, pow_one, coefficient_first]
  ring

/-- The fifth channel is exactly the fifth angular power with monic gain. -/
theorem fifth_harmonic (a : Coefficients ℚ) (t : ℝ) (u : ℂ) :
    harmonic fifthRoot 4 (observations a t u) = (t : ℂ)^5 * u^5 := by
  rw [harmonic_observations, coefficient_fifth]
  norm_num [mul_pow]

/-- Every mode inherits the deterministic per-reading noise budget. -/
theorem harmonic_error (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε)
    (k : Fin 5) :
    ‖harmonic fifthRoot k Y - modeGain a t k * u ^ (k.val+1)‖ ≤ ε := by
  rw [← harmonic_signal]
  exact norm_harmonic_sub_le fifthRoot norm_fifthRoot k Y _ ε hY

/-- The estimated unit phase in a selected calibrated channel. -/
def recoveredMode (a : Coefficients ℚ) (t : ℝ) (Y : Fin 5 → ℂ) (k : Fin 5) : ℂ :=
  recover (modeGain a t k) (harmonic fifthRoot k Y)

/-- Sharp wrapped error for every nonvanishing angular channel. -/
theorem recoveredMode_error (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε) (k : Fin 5)
    (hsmall : ε < ‖modeGain a t k‖) :
    angularDist (recoveredMode a t Y k) (u ^ (k.val+1)) ≤
      Real.arcsin (ε / ‖modeGain a t k‖) := by
  exact recover_error _ _ _ ε (by simp [norm_pow, hu]) hε hsmall
    (harmonic_error a t u Y ε hY k)

/-- A channel estimate is a unit phase whenever its error is below its gain. -/
theorem norm_recoveredMode (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε) (k : Fin 5)
    (hsmall : ε < ‖modeGain a t k‖) :
    ‖recoveredMode a t Y k‖ = 1 := by
  exact norm_recover _ _ _ ε (by simp [norm_pow, hu]) hε hsmall
    (harmonic_error a t u Y ε hY k)

/-- The advertised first-harmonic angular recovery bound at the actual fulcrum. -/
theorem first_angular_recovery (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hsmall : ε < |t| * ‖gain a‖)
    (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε) :
    angularDist (recover ((t : ℂ) * gain a) (harmonic fifthRoot 0 Y)) u ≤
      Real.arcsin (ε / (|t| * ‖gain a‖)) := by
  have hg : ‖(t : ℂ) * gain a‖ = |t| * ‖gain a‖ := by
    simp [Complex.norm_real, Real.norm_eq_abs]
  have he : ‖harmonic fifthRoot 0 Y - ((t : ℂ) * gain a) * u‖ ≤ ε := by
    rw [← first_harmonic]
    exact norm_harmonic_sub_le fifthRoot norm_fifthRoot 0 Y _ ε hY
  simpa only [hg] using recover_error ((t : ℂ) * gain a) _ u ε hu hε
    (by simpa only [hg] using hsmall) he

/-- A uniform observation difference bounds orientation separation globally.
This is the co-Lipschitz estimate underlying exact first-channel recovery. -/
theorem orientation_separation_le (a : Coefficients ℚ) (t : ℝ) (u v : ℂ)
    (δ : ℝ) (hY : ∀ j, ‖observations a t u j - observations a t v j‖ ≤ δ) :
    (|t| * ‖gain a‖) * ‖u-v‖ ≤ δ := by
  have h := norm_harmonic_sub_le fifthRoot norm_fifthRoot 0
    (observations a t u) (observations a t v) δ hY
  rw [first_harmonic, first_harmonic, ← mul_sub, norm_mul, norm_mul,
    Complex.norm_real, Real.norm_eq_abs] at h
  exact h

/-- A simple retained root gives exact global observation injectivity at every
nonzero signed radius, without an angular or radial neighborhood restriction. -/
theorem observations_injective (a : Coefficients ℚ) (t : ℝ)
    (ht : t ≠ 0) (hg : gain a ≠ 0) : Function.Injective (observations a t) := by
  intro u v h
  have h' := congrArg (harmonic fifthRoot 0) h
  rw [first_harmonic, first_harmonic] at h'
  exact mul_left_cancel₀ (mul_ne_zero (by exact_mod_cast ht) hg) h'

/-- Irreducibility supplies the nonzero gain hypothesis for the actual quintic. -/
theorem observations_injective_of_irreducible (a : Coefficients ℚ) (t : ℝ)
    (ht : t ≠ 0) (hirr : Irreducible (polynomial a)) :
    Function.Injective (observations a t) :=
  observations_injective a t ht (gain_ne_zero_of_irreducible a hirr)

/-- The complete five-view criterion, including repeated-root cases, on the
actual oriented unit circle. -/
theorem observations_injOn_unit_iff (a : Coefficients ℚ) (t : ℝ) (ht : t ≠ 0) :
    Set.InjOn (observations a t) {u : ℂ | ‖u‖ = 1} ↔
      ∃ k : Fin 4, coefficients a k.castSucc ≠ 0 := by
  have heq : observations a t =
      fun u => samples fifthRoot (coefficients a) ((t : ℂ)*u) := by
    funext u
    exact observations_eq_samples a t u
  rw [heq]
  exact scaled_samples_injOn_unit_iff fifthRoot fifthRoot_isPrimitive
    (coefficients a) (by rw [coefficient_fifth]; norm_num) (t : ℂ) (by exact_mod_cast ht)

/-- The exceptional case is stated using the actual original polynomial,
not an unrelated coefficient array. -/
def PureFifth (a : Coefficients ℚ) : Prop :=
  ∀ w : ℂ, aeval (fulcrum a + w) (polynomial a) = w^5

/-- The actual centered polynomial is a pure fifth power precisely when all
four lower angular coefficients vanish. -/
theorem pureFifth_iff (a : Coefficients ℚ) :
    PureFifth a ↔ ∀ k : Fin 4, coefficients a k.castSucc = 0 := by
  have hprofile (w : ℂ) : profile (coefficients a) w =
      aeval (fulcrum a + w) (polynomial a) := by
    rw [coefficients, centered_profile, value_complex_eq_aeval,
      value_complex_eq_aeval, fulcrum_is_root, sub_zero]
  constructor
  · intro hp
    have hpoly : (∑ i : Fin 5, C (coefficients a i) * X^(i.val+1) : ℂ[X]) = X^5 := by
      apply Polynomial.funext
      intro w
      simpa [profile, Polynomial.eval_finsetSum] using (hprofile w).trans (hp w)
    intro k
    have hc := congrArg (fun p : ℂ[X] => p.coeff (k.val+1)) hpoly
    fin_cases k <;> simpa [Fin.sum_univ_succ] using hc
  · intro hc w
    rw [← hprofile w, profile_of_lower_zero (coefficients a) hc, coefficient_fifth, one_mul]

/-- Exact geometric identifiability fails only for the pure centered fifth
power, with all sampling and original-polynomial connections proved. -/
theorem observations_injOn_unit_iff_not_pureFifth (a : Coefficients ℚ)
    (t : ℝ) (ht : t ≠ 0) :
    Set.InjOn (observations a t) {u : ℂ | ‖u‖ = 1} ↔ ¬ PureFifth a := by
  rw [observations_injOn_unit_iff a t ht, pureFifth_iff]
  simp only [not_forall]

/-- In the exceptional case an actual fifth-turn gives identical data. -/
theorem pureFifth_observations_rotate (a : Coefficients ℚ) (hp : PureFifth a)
    (t : ℝ) (u : ℂ) : observations a t (u*fifthRoot) = observations a t u := by
  rw [observations_eq_samples, observations_eq_samples]
  rw [← mul_assoc]
  exact samples_rotate_of_lower_zero fifthRoot fifthRoot_isPrimitive.pow_eq_one
    (coefficients a) ((pureFifth_iff a).mp hp) _

/-- Complex calibration uncertainty and measurement error add before recovery. -/
theorem recover_error_with_calibration (g ghat y u : ℂ) (ε δ : ℝ)
    (hu : ‖u‖ = 1) (hε : 0 ≤ ε) (hδ : 0 ≤ δ)
    (hgain : ‖g-ghat‖ ≤ δ) (herr : ‖y-g*u‖ ≤ ε)
    (hsmall : ε+δ < ‖ghat‖) :
    angularDist (recover ghat y) u ≤ Real.arcsin ((ε+δ)/‖ghat‖) := by
  apply recover_error ghat y u (ε+δ) hu (add_nonneg hε hδ) hsmall
  have hid : y-ghat*u = (y-g*u)+(g-ghat)*u := by ring
  rw [hid]
  calc
    _ ≤ ‖y-g*u‖ + ‖(g-ghat)*u‖ := norm_add_le _ _
    _ = ‖y-g*u‖ + ‖g-ghat‖ := by rw [norm_mul, hu, mul_one]
    _ ≤ ε+δ := add_le_add herr hgain

/-- A unit complex orientation times its conjugate is one. -/
theorem unit_mul_conj (u : ℂ) (hu : ‖u‖ = 1) : u * star u = 1 := by
  simpa [hu] using Complex.mul_conj' u

/-- Bézout recovery from the second and fifth angular powers. -/
theorem two_five_identity (u : ℂ) (hu : ‖u‖ = 1) :
    u^5 * (star (u^2))^2 = u := by
  calc
    _ = (u * star u)^4 * u := by simp only [star_pow]; ring
    _ = u := by rw [unit_mul_conj u hu]; simp

/-- Bézout recovery from the third and fifth angular powers. -/
theorem three_five_identity (u : ℂ) (hu : ‖u‖ = 1) :
    (u^3)^2 * star (u^5) = u := by
  calc
    _ = (u * star u)^5 * u := by simp only [star_pow]; ring
    _ = u := by rw [unit_mul_conj u hu]; simp

/-- Bézout recovery from the fourth and fifth angular powers. -/
theorem four_five_identity (u : ℂ) (hu : ‖u‖ = 1) :
    u^5 * star (u^4) = u := by
  calc
    _ = (u * star u)^4 * u := by simp only [star_pow]; ring
    _ = u := by rw [unit_mul_conj u hu]; simp

/-- Stability of the second/fifth Bézout formula for arbitrary unit channel estimates. -/
theorem two_five_error (u v2 v5 : ℂ) (δ2 δ5 : ℝ)
    (hu : ‖u‖ = 1) (hv2 : ‖v2‖ = 1) (hv5 : ‖v5‖ = 1)
    (h2 : angularDist v2 (u^2) ≤ δ2) (h5 : angularDist v5 (u^5) ≤ δ5) :
    angularDist (v5 * (star v2)^2) u ≤ δ5 + 2*δ2 := by
  have hu0 : u ≠ 0 := by intro h; simp [h] at hu
  have h20 : v2 ≠ 0 := by intro h; simp [h] at hv2
  have h50 : v5 ≠ 0 := by intro h; simp [h] at hv5
  rw [← two_five_identity u hu]
  have hmul := angularDist_mul_le v5 ((star v2)^2) (u^5) ((star (u^2))^2)
    h50 (pow_ne_zero _ (star_ne_zero.mpr h20)) (pow_ne_zero _ hu0)
    (pow_ne_zero _ (star_ne_zero.mpr (pow_ne_zero _ hu0)))
  have hpow := angularDist_pow_le (star v2) (star (u^2)) 2
  rw [angularDist_conj] at hpow
  norm_num only [Nat.cast_ofNat] at hpow
  linarith

/-- Stability of the third/fifth Bézout formula for arbitrary unit channel estimates. -/
theorem three_five_error (u v3 v5 : ℂ) (δ3 δ5 : ℝ)
    (hu : ‖u‖ = 1) (hv3 : ‖v3‖ = 1) (hv5 : ‖v5‖ = 1)
    (h3 : angularDist v3 (u^3) ≤ δ3) (h5 : angularDist v5 (u^5) ≤ δ5) :
    angularDist (v3^2 * star v5) u ≤ 2*δ3 + δ5 := by
  have hu0 : u ≠ 0 := by intro h; simp [h] at hu
  have h30 : v3 ≠ 0 := by intro h; simp [h] at hv3
  have h50 : v5 ≠ 0 := by intro h; simp [h] at hv5
  rw [← three_five_identity u hu]
  have hmul := angularDist_mul_le (v3^2) (star v5) ((u^3)^2) (star (u^5))
    (pow_ne_zero _ h30) (star_ne_zero.mpr h50)
    (pow_ne_zero _ (pow_ne_zero _ hu0)) (star_ne_zero.mpr (pow_ne_zero _ hu0))
  rw [angularDist_conj] at hmul
  have hpow := angularDist_pow_le v3 (u^3) 2
  norm_num only [Nat.cast_ofNat] at hpow
  linarith

/-- Stability of the fourth/fifth Bézout formula for arbitrary unit channel estimates. -/
theorem four_five_error (u v4 v5 : ℂ) (δ4 δ5 : ℝ)
    (hu : ‖u‖ = 1) (hv4 : ‖v4‖ = 1) (hv5 : ‖v5‖ = 1)
    (h4 : angularDist v4 (u^4) ≤ δ4) (h5 : angularDist v5 (u^5) ≤ δ5) :
    angularDist (v5 * star v4) u ≤ δ5 + δ4 := by
  have hu0 : u ≠ 0 := by intro h; simp [h] at hu
  have h40 : v4 ≠ 0 := by intro h; simp [h] at hv4
  have h50 : v5 ≠ 0 := by intro h; simp [h] at hv5
  rw [← four_five_identity u hu]
  have hmul := angularDist_mul_le v5 (star v4) (u^5) (star (u^4))
    h50 (star_ne_zero.mpr h40) (pow_ne_zero _ hu0)
    (star_ne_zero.mpr (pow_ne_zero _ hu0))
  rw [angularDist_conj] at hmul
  linarith

/-- Oriented decoder using the second and fifth calibrated phases. -/
def recoverTwoFive (a : Coefficients ℚ) (t : ℝ) (Y : Fin 5 → ℂ) : ℂ :=
  recoveredMode a t Y 4 * (star (recoveredMode a t Y 1))^2

/-- Oriented decoder using the third and fifth calibrated phases. -/
def recoverThreeFive (a : Coefficients ℚ) (t : ℝ) (Y : Fin 5 → ℂ) : ℂ :=
  (recoveredMode a t Y 2)^2 * star (recoveredMode a t Y 4)

/-- Oriented decoder using the fourth and fifth calibrated phases. -/
def recoverFourFive (a : Coefficients ℚ) (t : ℝ) (Y : Fin 5 → ℂ) : ℂ :=
  recoveredMode a t Y 4 * star (recoveredMode a t Y 3)

/-- Sharp component bounds combine into stable second/fifth angular recovery.
The first derivative may vanish: the hypotheses concern only the two used modes. -/
theorem two_five_angular_recovery (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε)
    (h2 : ε < ‖modeGain a t 1‖) (h5 : ε < ‖modeGain a t 4‖) :
    angularDist (recoverTwoFive a t Y) u ≤
      Real.arcsin (ε / ‖modeGain a t 4‖) +
        2 * Real.arcsin (ε / ‖modeGain a t 1‖) := by
  exact two_five_error u _ _ _ _ hu
    (norm_recoveredMode a t u Y ε hu hε hY 1 h2)
    (norm_recoveredMode a t u Y ε hu hε hY 4 h5)
    (recoveredMode_error a t u Y ε hu hε hY 1 h2)
    (recoveredMode_error a t u Y ε hu hε hY 4 h5)

/-- Stable third/fifth recovery, including multiple-root cases. -/
theorem three_five_angular_recovery (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε)
    (h3 : ε < ‖modeGain a t 2‖) (h5 : ε < ‖modeGain a t 4‖) :
    angularDist (recoverThreeFive a t Y) u ≤
      2 * Real.arcsin (ε / ‖modeGain a t 2‖) +
        Real.arcsin (ε / ‖modeGain a t 4‖) := by
  exact three_five_error u _ _ _ _ hu
    (norm_recoveredMode a t u Y ε hu hε hY 2 h3)
    (norm_recoveredMode a t u Y ε hu hε hY 4 h5)
    (recoveredMode_error a t u Y ε hu hε hY 2 h3)
    (recoveredMode_error a t u Y ε hu hε hY 4 h5)

/-- Stable fourth/fifth recovery, including multiple-root cases. -/
theorem four_five_angular_recovery (a : Coefficients ℚ) (t : ℝ) (u : ℂ)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hY : ∀ j, ‖Y j - observations a t u j‖ ≤ ε)
    (h4 : ε < ‖modeGain a t 3‖) (h5 : ε < ‖modeGain a t 4‖) :
    angularDist (recoverFourFive a t Y) u ≤
      Real.arcsin (ε / ‖modeGain a t 4‖) +
        Real.arcsin (ε / ‖modeGain a t 3‖) := by
  exact four_five_error u _ _ _ _ hu
    (norm_recoveredMode a t u Y ε hu hε hY 3 h4)
    (norm_recoveredMode a t u Y ε hu hε hY 4 h5)
    (recoveredMode_error a t u Y ε hu hε hY 3 h4)
    (recoveredMode_error a t u Y ε hu hε hY 4 h5)

/-- The radial linear coefficient is the same gain used by the actual-root decoder. -/
theorem radial_gain (a : Coefficients ℚ) :
    QuinticRadialRecovery.linearCoefficient (complexCoefficients a) (fulcrum a) = gain a := by
  rw [gain_eq]
  rfl

/-- Exact six-point derivative extraction for the original rational quintic at its fulcrum. -/
theorem radial_sixPoint_exact (a : Coefficients ℚ) (u : ℂ) (h : ℝ) (hh : h ≠ 0) :
    QuinticRadialRecovery.sixPoint
      (fun s => aeval (fulcrum a + (s : ℂ)*u) (polynomial a)) h = gain a * u := by
  have hprofile : (fun s : ℝ => aeval (fulcrum a + (s : ℂ)*u) (polynomial a)) =
      QuinticRadialRecovery.radialProfile (complexCoefficients a) (fulcrum a) u := by
    funext s
    exact (value_complex_eq_aeval a _).symm
  rw [hprofile, QuinticRadialRecovery.sixPoint_radialProfile _ _ _ _ hh, radial_gain]

/-- Stable stationary-needle recovery from the six bounded samples. -/
theorem radial_angular_recovery (a : Coefficients ℚ) (u : ℂ)
    (f : ℝ → ℂ) (h ε : ℝ) (hh : h ≠ 0) (hu : ‖u‖ = 1) (hε : 0 ≤ ε)
    (hsmall : 11*ε/(6*|h|) < ‖gain a‖)
    (herr : ∀ s ∈ ({h, -h, 2*h, -(2*h), 3*h, -(3*h)} : Finset ℝ),
      ‖f s - aeval (fulcrum a + (s : ℂ)*u) (polynomial a)‖ ≤ ε) :
    angularDist (recover (gain a) (QuinticRadialRecovery.sixPoint f h)) u ≤
      Real.arcsin ((11*ε/(6*|h|))/‖gain a‖) := by
  apply recover_error _ _ _ (11*ε/(6*|h|)) hu (by positivity) hsmall
  rw [← radial_gain]
  apply QuinticRadialRecovery.sixPoint_error_le _ _ _ _ _ _ hh
  all_goals
    simpa only [QuinticRadialRecovery.radialProfile, value_complex_eq_aeval] using
      herr _ (by simp)

/-- Moving the common center changes the derivative calibration by the same
explicit higher-coefficient bound that controls local inversion. -/
theorem derivative_calibration_drift (a : Coefficients ℂ) (r h : ℂ) (d : ℝ)
    (_hd : 0 ≤ d) (hh : ‖h‖ ≤ d) :
    ‖QuinticRadialRecovery.linearCoefficient a (r+h) -
        QuinticRadialRecovery.linearCoefficient a r‖ ≤
      QuinticRadialRecovery.nonlinearBound a r d := by
  let q := QuinticRadialRecovery.quadraticCoefficient a r
  let c := QuinticRadialRecovery.cubicCoefficient a r
  let f := QuinticRadialRecovery.quarticCoefficient a r
  have hid : QuinticRadialRecovery.linearCoefficient a (r+h) -
      QuinticRadialRecovery.linearCoefficient a r =
      2*q*h + 3*c*h^2 + 4*f*h^3 + 5*h^4 := by
    dsimp [q, c, f, QuinticRadialRecovery.linearCoefficient,
      QuinticRadialRecovery.quadraticCoefficient,
      QuinticRadialRecovery.cubicCoefficient, QuinticRadialRecovery.quarticCoefficient]
    ring
  rw [hid]
  calc
    _ ≤ ‖2*q*h‖ + ‖3*c*h^2‖ + ‖4*f*h^3‖ + ‖5*h^4‖ := by
      exact (norm_add_le _ _).trans
        (add_le_add ((norm_add_le _ _).trans
          (add_le_add (norm_add_le _ _) le_rfl)) le_rfl)
    _ = 2*‖q‖*‖h‖ + 3*‖c‖*‖h‖^2 + 4*‖f‖*‖h‖^3 + 5*‖h‖^4 := by
      norm_num [norm_mul, norm_pow]
    _ ≤ 2*‖q‖*d + 3*‖c‖*d^2 + 4*‖f‖*d^3 + 5*d^4 := by gcongr
    _ = QuinticRadialRecovery.nonlinearBound a r d := rfl

/-- The first harmonic at an arbitrary actual center has no constant offset.
This is a direct polynomial identity, so a common pivot error does not mix in
the constant or higher harmonics. -/
theorem first_harmonic_at_center (a : Coefficients ℚ) (s u : ℂ) (t : ℝ) :
    harmonic fifthRoot 0
      (fun j => aeval (s + (t : ℂ)*u*fifthRoot^j.val) (polynomial a)) =
      ((t : ℂ) * QuinticRadialRecovery.linearCoefficient (complexCoefficients a) s) * u := by
  have hv : (fun j : Fin 5 => aeval (s + (t : ℂ)*u*fifthRoot^j.val) (polynomial a)) =
      (fun j => value (complexCoefficients a) (s + ((t : ℂ)*u)*fifthRoot^j.val)) := by
    funext j
    exact (value_complex_eq_aeval a _).symm
  rw [hv, first_harmonic_values fifthRoot fifthRoot_isPrimitive]
  change QuinticRadialRecovery.linearCoefficient (complexCoefficients a) s *
    ((t : ℂ)*u) = _
  ring

/-- End-to-end stability with common pivot error, uncertain derivative
calibration, and bounded phase-sensitive reading errors. -/
theorem angular_recovery_with_pivot_and_calibration_error
    (a : Coefficients ℚ) (s u ahat : ℂ) (t d ε δa : ℝ)
    (Y : Fin 5 → ℂ) (hu : ‖u‖ = 1) (hd : 0 ≤ d) (hε : 0 ≤ ε) (hδa : 0 ≤ δa)
    (hs : ‖s-fulcrum a‖ ≤ d) (ha : ‖gain a-ahat‖ ≤ δa)
    (hY : ∀ j : Fin 5,
      ‖Y j - aeval (s + (t : ℂ)*u*fifthRoot^j.val) (polynomial a)‖ ≤ ε)
    (hsmall : ε + |t| * (QuinticRadialRecovery.nonlinearBound
      (complexCoefficients a) (fulcrum a) d + δa) < |t| * ‖ahat‖) :
    angularDist (recover ((t : ℂ)*ahat) (harmonic fifthRoot 0 Y)) u ≤
      Real.arcsin ((ε + |t| * (QuinticRadialRecovery.nonlinearBound
        (complexCoefficients a) (fulcrum a) d + δa))/(|t| * ‖ahat‖)) := by
  let g := QuinticRadialRecovery.linearCoefficient (complexCoefficients a) s
  let B := QuinticRadialRecovery.nonlinearBound (complexCoefficients a) (fulcrum a) d
  have hB : 0 ≤ B := QuinticRadialRecovery.nonlinearBound_nonneg _ _ _ hd
  have hsg : ‖g-gain a‖ ≤ B := by
    have hh := derivative_calibration_drift (complexCoefficients a) (fulcrum a)
      (s-fulcrum a) d hd hs
    simpa [g, B, add_sub_cancel, radial_gain] using hh
  have hg : ‖g-ahat‖ ≤ B+δa :=
    (norm_sub_le_norm_sub_add_norm_sub g (gain a) ahat).trans (add_le_add hsg ha)
  have hg' : ‖(t : ℂ)*g - (t : ℂ)*ahat‖ ≤ |t| * (B+δa) := by
    rw [← mul_sub, norm_mul, Complex.norm_real, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left hg (abs_nonneg t)
  have he : ‖harmonic fifthRoot 0 Y - ((t : ℂ)*g)*u‖ ≤ ε := by
    rw [← first_harmonic_at_center a s u t]
    exact norm_harmonic_sub_le fifthRoot norm_fifthRoot 0 _ _ ε hY
  have hn : ‖(t : ℂ)*ahat‖ = |t| * ‖ahat‖ := by
    simp [Complex.norm_real, Real.norm_eq_abs]
  have hh := recover_error_with_calibration ((t : ℂ)*g) ((t : ℂ)*ahat)
    (harmonic fifthRoot 0 Y) u ε (|t| * (B+δa)) hu hε
    (mul_nonneg (abs_nonneg t) (add_nonneg hB hδa)) hg' he
    (by simpa [hn, B] using hsmall)
  simpa [hn, B] using hh

/-- The actual four remaining roots of the original quintic certify the
derivative magnitude at its retained fulcrum. -/
theorem gain_norm_ge_root_separation (a : Coefficients ℚ) (Δ : ℝ) (hΔ : 0 ≤ Δ)
    (hsep : ∀ z ∈ QuinticRootConditioning.remainingRoots
      (complexCoefficients a) (fulcrum a), Δ ≤ ‖fulcrum a-z‖) :
    Δ^4 ≤ ‖gain a‖ := by
  have hr : value (complexCoefficients a) (fulcrum a) = 0 := by
    rw [value_complex_eq_aeval]
    exact fulcrum_is_root a
  have h := QuinticRootConditioning.gain_norm_ge_separation
    (complexCoefficients a) (fulcrum a) hr Δ hΔ hsep
  change Δ^4 ≤ ‖coefficients a 0‖ at h
  simpa [coefficient_first] using h

/-- Angular recovery with an explicit actual-root-separation certificate. -/
theorem first_angular_recovery_of_root_separation (a : Coefficients ℚ)
    (t Δ ε : ℝ) (u : ℂ) (Y : Fin 5 → ℂ) (hu : ‖u‖ = 1)
    (hΔ : 0 ≤ Δ) (hε : 0 ≤ ε)
    (hsep : ∀ z ∈ QuinticRootConditioning.remainingRoots
      (complexCoefficients a) (fulcrum a), Δ ≤ ‖fulcrum a-z‖)
    (hsmall : ε < |t| * Δ^4)
    (hY : ∀ j, ‖Y j-observations a t u j‖ ≤ ε) :
    angularDist (recover ((t : ℂ)*gain a) (harmonic fifthRoot 0 Y)) u ≤
      Real.arcsin (ε/(|t| * Δ^4)) := by
  have hg := gain_norm_ge_root_separation a Δ hΔ hsep
  have hden : |t| * Δ^4 ≤ |t| * ‖gain a‖ :=
    mul_le_mul_of_nonneg_left hg (abs_nonneg t)
  apply (first_angular_recovery a t u Y ε hu hε (hsmall.trans_le hden) hY).trans
  apply Real.arcsin_le_arcsin
  exact div_le_div_of_nonneg_left hε (lt_of_le_of_lt hε hsmall) hden

/-- The projected one-reading inverse specialized to the actual retained
root and the derivative calibration of the original rational quintic. -/
def localSolution (a : Coefficients ℚ) (R : ℝ) (hR : 0 ≤ R)
    (hm : QuinticRadialRecovery.nonlinearBound (complexCoefficients a) (fulcrum a) R <
      ‖gain a‖) (y : ℂ) : QuinticLocalInverse.Disk R :=
  QuinticLocalInverse.solution (complexCoefficients a) (fulcrum a) R hR
    (by simpa [radial_gain] using hm) y

/-- The actual noisy local decoder recovers the orientation with the proved
inverse margin. Neither an exact polynomial inverse nor image membership of
the noisy observation is assumed. -/
theorem local_angular_recovery (a : Coefficients ℚ) (R : ℝ) (hR : 0 ≤ R)
    (hm : QuinticRadialRecovery.nonlinearBound (complexCoefficients a) (fulcrum a) R <
      ‖gain a‖) (y u : ℂ) (t ε : ℝ) (hu : ‖u‖ = 1) (ht : t ≠ 0) (htR : |t| ≤ R)
    (he : ‖y-aeval (fulcrum a+(t : ℂ)*u) (polynomial a)‖ ≤ ε)
    (hsmall : ε < (‖gain a‖-QuinticRadialRecovery.nonlinearBound
      (complexCoefficients a) (fulcrum a) R)*|t|) :
    angularDist (phase ((localSolution a R hR hm y : ℂ)/(t : ℂ))) u ≤
      Real.arcsin (ε/((‖gain a‖-QuinticRadialRecovery.nonlinearBound
        (complexCoefficients a) (fulcrum a) R)*|t|)) := by
  have hm' : QuinticRadialRecovery.nonlinearBound (complexCoefficients a) (fulcrum a) R <
      ‖QuinticRadialRecovery.linearCoefficient (complexCoefficients a) (fulcrum a)‖ := by
    simpa [radial_gain] using hm
  have hh := QuinticLocalInverse.solution_angular_error (complexCoefficients a)
    (fulcrum a) R hR hm' y u t ε hu ht htR
    (by simpa [value_complex_eq_aeval] using he)
    (by simpa [radial_gain] using hsmall)
  simpa [localSolution, radial_gain] using hh

end GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery
