/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# Exact five-view harmonic observations of a centered quintic

The observation consists of five labelled complex values at known relative
rotations. The retained root from #1870 supplies the vanishing constant term.
The five modes are indexed by `Fin 5`: index `k` means degree `k.val + 1`,
so index four is the fifth harmonic, represented by the ordinary average.

This file proves the finite Fourier selector from a primitive fifth root and
constructs that root explicitly. Neither the selector nor its norm estimate is
an added hypothesis. See the adjacent provenance record for the analytic proof.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.QuinticAngularHarmonics

open scoped BigOperators
open CenteredQuintic

/-- The prescribed counterclockwise fifth-turn multiplier. -/
def fifthRoot : ℂ := Complex.exp (2 * (Real.pi : ℂ) * Complex.I / 5)

/-- The prescribed rotation is a primitive fifth root, by the complex exponential theorem. -/
theorem fifthRoot_isPrimitive : IsPrimitiveRoot fifthRoot 5 :=
  Complex.isPrimitiveRoot_exp 5 (by norm_num)

/-- Every prescribed relative rotation preserves the needle length. -/
theorem norm_fifthRoot : ‖fifthRoot‖ = 1 :=
  fifthRoot_isPrimitive.norm'_eq_one (by norm_num)

/-- A degree-at-most-five centered polynomial, with its zero constant term explicit. -/
def profile (c : Fin 5 → ℂ) (w : ℂ) : ℂ :=
  ∑ i : Fin 5, c i * w ^ (i.val + 1)

/-- Five labelled relative-rotation observations of the same profile. -/
def samples (ω : ℂ) (c : Fin 5 → ℂ) (w : ℂ) : Fin 5 → ℂ :=
  fun j => profile c (w * ω ^ j.val)

/-- Degree `k.val+1` Fourier channel; `ω^(4-k)` is the inverse weight for a fifth root. -/
def harmonic (ω : ℂ) (k : Fin 5) (Y : Fin 5 → ℂ) : ℂ :=
  (∑ j : Fin 5, ω ^ ((4 - k.val) * j.val) * Y j) / 5

/-- The geometric sum vanishes unless the frequency is divisible by five. -/
theorem sum_power (ω : ℂ) (hω : IsPrimitiveRoot ω 5) (n : ℕ) :
    (∑ j : Fin 5, ω ^ (n * j.val)) = if 5 ∣ n then (5 : ℂ) else 0 := by
  simp_rw [pow_mul]
  rw [Fin.sum_univ_eq_sum_range]
  by_cases hn : 5 ∣ n
  · simp [hn, (hω.pow_eq_one_iff_dvd n).mpr hn]
  · rw [ite_eq_right hn, geom_sum_eq ((hω.pow_eq_one_iff_dvd n).not.mpr hn)]
    have hp : (ω ^ n) ^ 5 = 1 := by
      rw [← pow_mul, Nat.mul_comm n 5, pow_mul, hω.pow_eq_one, one_pow]
    rw [hp, sub_self, zero_div]

/-- Exact orthogonality of the five distinct positive-degree channels. -/
theorem orthogonality (ω : ℂ) (hω : IsPrimitiveRoot ω 5) (i k : Fin 5) :
    (∑ j : Fin 5,
      ω ^ ((4 - k.val) * j.val) * ω ^ (j.val * (i.val + 1))) / 5 =
        if i = k then 1 else 0 := by
  have hterm (j : Fin 5) :
      ω ^ ((4 - k.val) * j.val) * ω ^ (j.val * (i.val + 1)) =
        ω ^ (((4 - k.val) + (i.val + 1)) * j.val) := by
    rw [← pow_add]
    congr 1
    ring
  simp_rw [hterm]
  rw [sum_power ω hω]
  fin_cases i <;> fin_cases k <;> norm_num

/-- Exact Fourier recovery of every centered coefficient times its angular power. -/
theorem harmonic_samples (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (c : Fin 5 → ℂ) (w : ℂ) (k : Fin 5) :
    harmonic ω k (samples ω c w) = c k * w ^ (k.val + 1) := by
  unfold harmonic samples profile
  simp only [mul_pow, ← pow_mul, Finset.mul_sum]
  rw [Finset.sum_comm, div_eq_mul_inv, Finset.sum_mul]
  simp_rw [← div_eq_mul_inv]
  calc
    ∑ i : Fin 5,
        (∑ j : Fin 5,
          ω ^ ((4 - k.val) * j.val) *
            (c i * (w ^ (i.val + 1) * ω ^ (j.val * (i.val + 1))))) / 5 =
        ∑ i : Fin 5, (c i * w ^ (i.val + 1)) *
          ((∑ j : Fin 5,
            ω ^ ((4 - k.val) * j.val) * ω ^ (j.val * (i.val + 1))) / 5) := by
      apply Finset.sum_congr rfl
      intro i _
      rw [← mul_div_assoc, Finset.mul_sum]
      congr 1
      apply Finset.sum_congr rfl
      intro j _
      ring
    _ = c k * w ^ (k.val + 1) := by
      simp_rw [orthogonality ω hω]
      simp

/-- The Fourier channel is additive under subtraction of complete observation arrays. -/
theorem harmonic_sub (ω : ℂ) (k : Fin 5) (Y Z : Fin 5 → ℂ) :
    harmonic ω k (fun j => Y j - Z j) = harmonic ω k Y - harmonic ω k Z := by
  simp [harmonic, mul_sub, Finset.sum_sub_distrib, sub_div]

/-- Addition of complete observation arrays commutes with harmonic extraction. -/
theorem harmonic_add (ω : ℂ) (k : Fin 5) (Y Z : Fin 5 → ℂ) :
    harmonic ω k (fun j => Y j + Z j) = harmonic ω k Y + harmonic ω k Z := by
  simp [harmonic, mul_add, Finset.sum_add_distrib, add_div]

/-- A constant reading contributes only to the fifth/DC channel. -/
theorem harmonic_constant (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (k : Fin 5) (z : ℂ) :
    harmonic ω k (fun _ => z) = if k = 4 then z else 0 := by
  simp only [harmonic, ← Finset.sum_mul]
  rw [sum_power ω hω]
  fin_cases k <;> norm_num

/-- Each Fourier channel has operator norm at most one for the sample sup norm. -/
theorem norm_harmonic_le (ω : ℂ) (hω : ‖ω‖ = 1) (k : Fin 5)
    (Y : Fin 5 → ℂ) (ε : ℝ) (hY : ∀ j, ‖Y j‖ ≤ ε) :
    ‖harmonic ω k Y‖ ≤ ε := by
  unfold harmonic
  rw [norm_div]
  norm_num only [Complex.norm_ofNat]
  apply (div_le_iff₀ (by norm_num : (0 : ℝ) < 5)).mpr
  calc
    ‖∑ j : Fin 5, ω ^ ((4 - k.val) * j.val) * Y j‖ ≤
        ∑ j : Fin 5, ‖ω ^ ((4 - k.val) * j.val) * Y j‖ := norm_sum_le _ _
    _ ≤ ∑ _j : Fin 5, ε := by
      apply Finset.sum_le_sum
      intro j _
      simpa only [norm_mul, norm_pow, hω, one_pow, one_mul] using hY j
    _ = ε * 5 := by simp; ring

/-- Deterministic per-reading errors remain bounded by the same error in every channel. -/
theorem norm_harmonic_sub_le (ω : ℂ) (hω : ‖ω‖ = 1) (k : Fin 5)
    (Y Z : Fin 5 → ℂ) (ε : ℝ) (hYZ : ∀ j, ‖Y j - Z j‖ ≤ ε) :
    ‖harmonic ω k Y - harmonic ω k Z‖ ≤ ε := by
  rw [← harmonic_sub]
  exact norm_harmonic_le ω hω k (fun j => Y j - Z j) ε hYZ

/-- The fifth harmonic is the ordinary average, with no complex weight. -/
theorem harmonic_fifth (ω : ℂ) (Y : Fin 5 → ℂ) :
    harmonic ω 4 Y = (∑ j : Fin 5, Y j) / 5 := by
  simp [harmonic]

/-- The exact centered Taylor coefficients already supplied by the retained-root expansion. -/
def centeredCoefficients (a : Coefficients ℂ) (r : ℂ) : Fin 5 → ℂ :=
  ![5 * r ^ 4 + 4 * a.a4 * r ^ 3 + 3 * a.a3 * r ^ 2 + 2 * a.a2 * r + a.a1,
    10 * r ^ 3 + 6 * a.a4 * r ^ 2 + 3 * a.a3 * r + a.a2,
    10 * r ^ 2 + 4 * a.a4 * r + a.a3,
    5 * r + a.a4,
    1]

/-- The Fourier profile is exactly the translated original quintic with its constant removed. -/
theorem centered_profile (a : Coefficients ℂ) (r w : ℂ) :
    profile (centeredCoefficients a r) w = value a (r + w) - value a r := by
  simp [profile, centeredCoefficients, Fin.sum_univ_succ, value]
  ring

/-- At the retained root, these are observations of the actual original quintic. -/
theorem samples_eq_values (ω : ℂ) (a : Coefficients ℂ) (r : ℂ)
    (hr : value a r = 0) (w : ℂ) :
    samples ω (centeredCoefficients a r) w =
      fun j => value a (r + w * ω ^ j.val) := by
  funext j
  simp [samples, centered_profile, hr]

/-- All five harmonics recover the actual centered coefficients of the original quintic. -/
theorem harmonic_values (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0) (w : ℂ) (k : Fin 5) :
    harmonic ω k (fun j => value a (r + w * ω ^ j.val)) =
      centeredCoefficients a r k * w ^ (k.val + 1) := by
  rw [← samples_eq_values ω a r hr w]
  exact harmonic_samples ω hω (centeredCoefficients a r) w k

/-- The same extraction at an arbitrary center has exactly the expected DC offset. -/
theorem harmonic_values_at_center (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (a : Coefficients ℂ) (r w : ℂ) (k : Fin 5) :
    harmonic ω k (fun j => value a (r + w * ω ^ j.val)) =
      centeredCoefficients a r k * w ^ (k.val + 1) +
        if k = 4 then value a r else 0 := by
  have hvalues : (fun j : Fin 5 => value a (r + w * ω ^ j.val)) =
      (fun j => samples ω (centeredCoefficients a r) w j + value a r) := by
    funext j
    simp [samples, centered_profile]
  rw [hvalues, harmonic_add, harmonic_samples ω hω, harmonic_constant ω hω]

/-- The first channel has no constant-term contamination, even off the exact root. -/
theorem first_harmonic_values (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (a : Coefficients ℂ) (r w : ℂ) :
    harmonic ω 0 (fun j => value a (r + w * ω ^ j.val)) =
      centeredCoefficients a r 0 * w := by
  simpa using harmonic_values_at_center ω hω a r w 0

/-- The monic fifth channel is the fifth displacement power at a retained root. -/
theorem fifth_harmonic_values (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0) (w : ℂ) :
    harmonic ω 4 (fun j => value a (r + w * ω ^ j.val)) = w ^ 5 := by
  simpa [centeredCoefficients] using harmonic_values ω hω a r hr w 4

/-- Observed harmonics of the actual quintic inherit the deterministic sample error bound. -/
theorem harmonic_values_error (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0) (w : ℂ)
    (k : Fin 5) (Y : Fin 5 → ℂ) (ε : ℝ)
    (hY : ∀ j, ‖Y j - value a (r + w * ω ^ j.val)‖ ≤ ε) :
    ‖harmonic ω k Y - centeredCoefficients a r k * w ^ (k.val + 1)‖ ≤ ε := by
  rw [← harmonic_values ω hω a r hr w k]
  exact norm_harmonic_sub_le ω (hω.norm'_eq_one (by norm_num)) k Y _ ε hY

/-- The second and fifth powers recover the number by the identity `5-2*2=1`. -/
theorem recover_from_two_five (u : ℂ) : u ^ 5 / (u ^ 2) ^ 2 = u := by
  by_cases hu : u = 0
  · simp [hu]
  · field_simp

/-- The third and fifth powers recover the number by the identity `2*3-5=1`. -/
theorem recover_from_three_five (u : ℂ) : (u ^ 3) ^ 2 / u ^ 5 = u := by
  by_cases hu : u = 0
  · simp [hu]
  · field_simp

/-- The fourth and fifth powers recover the number by the identity `5-4=1`. -/
theorem recover_from_four_five (u : ℂ) : u ^ 5 / u ^ 4 = u := by
  by_cases hu : u = 0
  · simp [hu]
  · field_simp

/-- On unit directions the second/fifth recovery can use conjugation without division. -/
theorem unit_recover_two_five (u : ℂ) (hu : ‖u‖ = 1) :
    u ^ 5 * (star (u ^ 2)) ^ 2 = u := by
  change u ^ 5 * ((starRingEnd ℂ) (u ^ 2)) ^ 2 = u
  rw [← Complex.inv_eq_conj (show ‖u ^ 2‖ = 1 by simp [norm_pow, hu])]
  simpa [div_eq_mul_inv, inv_pow] using recover_from_two_five u

/-- On unit directions the third/fifth recovery can use conjugation without division. -/
theorem unit_recover_three_five (u : ℂ) (hu : ‖u‖ = 1) :
    (u ^ 3) ^ 2 * star (u ^ 5) = u := by
  change (u ^ 3) ^ 2 * (starRingEnd ℂ) (u ^ 5) = u
  rw [← Complex.inv_eq_conj (show ‖u ^ 5‖ = 1 by simp [norm_pow, hu])]
  simpa [div_eq_mul_inv] using recover_from_three_five u

/-- On unit directions the fourth/fifth recovery can use conjugation without division. -/
theorem unit_recover_four_five (u : ℂ) (hu : ‖u‖ = 1) :
    u ^ 5 * star (u ^ 4) = u := by
  change u ^ 5 * (starRingEnd ℂ) (u ^ 4) = u
  rw [← Complex.inv_eq_conj (show ‖u ^ 4‖ = 1 by simp [norm_pow, hu])]
  simpa [div_eq_mul_inv] using recover_from_four_five u

/-- Equality of both selected powers determines the underlying number. -/
theorem eq_of_two_five (u v : ℂ) (h₂ : u ^ 2 = v ^ 2) (h₅ : u ^ 5 = v ^ 5) :
    u = v := by
  calc
    u = u ^ 5 / (u ^ 2) ^ 2 := (recover_from_two_five u).symm
    _ = v ^ 5 / (v ^ 2) ^ 2 := by rw [h₂, h₅]
    _ = v := recover_from_two_five v

/-- Equality of the third and fifth powers determines the underlying number. -/
theorem eq_of_three_five (u v : ℂ) (h₃ : u ^ 3 = v ^ 3) (h₅ : u ^ 5 = v ^ 5) :
    u = v := by
  calc
    u = (u ^ 3) ^ 2 / u ^ 5 := (recover_from_three_five u).symm
    _ = (v ^ 3) ^ 2 / v ^ 5 := by rw [h₃, h₅]
    _ = v := recover_from_three_five v

/-- Equality of the fourth and fifth powers determines the underlying number. -/
theorem eq_of_four_five (u v : ℂ) (h₄ : u ^ 4 = v ^ 4) (h₅ : u ^ 5 = v ^ 5) :
    u = v := by
  calc
    u = u ^ 5 / u ^ 4 := (recover_from_four_five u).symm
    _ = v ^ 5 / v ^ 4 := by rw [h₄, h₅]
    _ = v := recover_from_four_five v

/-- Equal five-view observations have equal powers in every nonzero coefficient channel. -/
theorem powers_eq_of_samples_eq (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (c : Fin 5 → ℂ) (k : Fin 5) (hc : c k ≠ 0) (u v : ℂ)
    (h : samples ω c u = samples ω c v) : u ^ (k.val + 1) = v ^ (k.val + 1) := by
  have hh := congrArg (harmonic ω k) h
  rw [harmonic_samples ω hω, harmonic_samples ω hω] at hh
  exact mul_left_cancel₀ hc hh

/-- A nonzero fifth coefficient and any nonzero lower coefficient give exact global recovery. -/
theorem samples_injective_of_lower_mode (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (c : Fin 5 → ℂ) (hc₅ : c 4 ≠ 0) (k : Fin 4) (hk : c k.castSucc ≠ 0) :
    Function.Injective (samples ω c) := by
  intro u v huv
  have h₅ : u ^ 5 = v ^ 5 := by
    simpa using powers_eq_of_samples_eq ω hω c 4 hc₅ u v huv
  have hkpow := powers_eq_of_samples_eq ω hω c k.castSucc hk u v huv
  fin_cases k
  · simpa using hkpow
  · exact eq_of_two_five u v hkpow h₅
  · exact eq_of_three_five u v hkpow h₅
  · exact eq_of_four_five u v hkpow h₅

/-- Vanishing of every lower coefficient leaves exactly the pure fifth-power profile. -/
theorem profile_of_lower_zero (c : Fin 5 → ℂ)
    (hc : ∀ k : Fin 4, c k.castSucc = 0) (w : ℂ) :
    profile c w = c 4 * w ^ 5 := by
  have h₀ : c 0 = 0 := hc 0
  have h₁ : c 1 = 0 := hc 1
  have h₂ : c 2 = 0 := hc 2
  have h₃ : c 3 = 0 := hc 3
  simp [profile, Fin.sum_univ_succ, h₀, h₁, h₂, h₃]

/-- A pure fifth-power profile has identical readings after a fifth-turn rotation. -/
theorem samples_rotate_of_lower_zero (ω : ℂ) (hω : ω ^ 5 = 1)
    (c : Fin 5 → ℂ) (hc : ∀ k : Fin 4, c k.castSucc = 0) (w : ℂ) :
    samples ω c (w * ω) = samples ω c w := by
  funext j
  simp [samples, profile_of_lower_zero c hc, mul_pow, hω]

/-- The exact lower-mode criterion for global injectivity of the five-view map. -/
theorem samples_injective_iff (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (c : Fin 5 → ℂ) (hc₅ : c 4 ≠ 0) :
    Function.Injective (samples ω c) ↔ ∃ k : Fin 4, c k.castSucc ≠ 0 := by
  constructor
  · intro hi
    by_contra hn
    have hc : ∀ k : Fin 4, c k.castSucc = 0 := by
      simpa only [not_exists, not_not] using hn
    have hs : samples ω c ω = samples ω c 1 := by
      simpa using samples_rotate_of_lower_zero ω hω.pow_eq_one c hc 1
    exact hω.ne_one (by norm_num) (hi hs)
  · rintro ⟨k, hk⟩
    exact samples_injective_of_lower_mode ω hω c hc₅ k hk

/-- The same criterion holds specifically for oriented unit directions at any nonzero radius. -/
theorem scaled_samples_injOn_unit_iff (ω : ℂ) (hω : IsPrimitiveRoot ω 5)
    (c : Fin 5 → ℂ) (hc₅ : c 4 ≠ 0) (t : ℂ) (ht : t ≠ 0) :
    Set.InjOn (fun u => samples ω c (t * u)) {u : ℂ | ‖u‖ = 1} ↔
      ∃ k : Fin 4, c k.castSucc ≠ 0 := by
  constructor
  · intro hi
    by_contra hn
    have hc : ∀ k : Fin 4, c k.castSucc = 0 := by
      simpa only [not_exists, not_not] using hn
    have hs : samples ω c (t * ω) = samples ω c (t * 1) := by
      simpa using samples_rotate_of_lower_zero ω hω.pow_eq_one c hc t
    have heq : ω = 1 := hi (hω.norm'_eq_one (by norm_num)) (by simp) hs
    exact hω.ne_one (by norm_num) heq
  · rintro ⟨k, hk⟩ u _ v _ huv
    exact mul_left_cancel₀ ht (samples_injective_of_lower_mode ω hω c hc₅ k hk huv)

end GRWTSK.FieldTheoryAndPolynomials.QuinticAngularHarmonics
