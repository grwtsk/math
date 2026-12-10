/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticAngularHarmonics
import GRWTSK.FieldTheoryAndPolynomials.QuinticRadialRecovery
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic.Positivity

/-!
# Actual quintic roots certify the angular signal strength

The roots in this file are the actual multiset of complex roots of the
original polynomial. Algebraic closure supplies splitting and the count;
the derivative product is deduced rather than assumed. Erasing the retained
root removes exactly one occurrence and retains all other multiplicities.

This is the quantitative source for the nonzero first-harmonic amplitude.
See the adjacent provenance record for the primary argument and scope.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.QuinticRootConditioning

open Polynomial CenteredQuintic QuinticAngularHarmonics QuinticRadialRecovery

/-- The actual linear coefficient of the original quintic centered at `r`. -/
def gain (a : Coefficients ℂ) (r : ℂ) : ℂ := centeredCoefficients a r 0

/-- The linear harmonic coefficient is the actual polynomial derivative evaluated at the center. -/
theorem gain_eq_derivative (a : Coefficients ℂ) (r : ℂ) :
    gain a r = (polynomial a).derivative.eval r := by
  simp [gain, centeredCoefficients, polynomial, Polynomial.derivative_add,
    Polynomial.derivative_mul, Polynomial.derivative_pow]
  ring

/-- Agreement with the linear coefficient used by the local radial inverse. -/
theorem gain_eq_linearCoefficient (a : Coefficients ℂ) (r : ℂ) :
    gain a r = linearCoefficient a r := rfl

/-- Remove one occurrence of the retained root from the actual root multiset. -/
def remainingRoots (a : Coefficients ℂ) (r : ℂ) : Multiset ℂ :=
  (polynomial a).roots.erase r

/-- The retained root equation gives membership in the original polynomial's roots. -/
theorem retained_mem_roots (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0) :
    r ∈ (polynomial a).roots := by
  apply (Polynomial.mem_roots (polynomial_monic a).ne_zero).mpr
  simpa [Polynomial.IsRoot] using hr

/-- Algebraic closure gives exactly four remaining roots, counting multiplicities. -/
theorem remainingRoots_card (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0) :
    (remainingRoots a r).card = 4 := by
  rw [remainingRoots, Multiset.card_erase_of_mem (retained_mem_roots a r hr)]
  rw [← (IsAlgClosed.splits (polynomial a)).natDegree_eq_card_roots,
    polynomial_natDegree]
  rfl

/-- The derivative product is deduced from actual splitting of the original monic quintic. -/
theorem gain_eq_prod_remaining (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0) :
    gain a r = ((remainingRoots a r).map (fun z => r - z)).prod := by
  rw [gain_eq_derivative]
  exact (IsAlgClosed.splits (polynomial a)).eval_root_derivative
    (polynomial_monic a) (retained_mem_roots a r hr)

/-- A nonnegative lower bound on every factor gives the corresponding product lower bound. -/
theorem norm_prod_sub_ge_pow (s : Multiset ℂ) (r : ℂ) (Δ : ℝ) (hΔ : 0 ≤ Δ)
    (hsep : ∀ z ∈ s, Δ ≤ ‖r - z‖) :
    Δ ^ s.card ≤ ‖(s.map (fun z => r - z)).prod‖ := by
  induction s using Multiset.induction_on with
  | empty => simp
  | @cons z s ih =>
    have hz : Δ ≤ ‖r - z‖ := hsep z (by simp)
    have hs : Δ ^ s.card ≤ ‖(s.map (fun x => r - x)).prod‖ :=
      ih (fun x hx => hsep x (by simp [hx]))
    simp only [Multiset.card_cons, Multiset.map_cons, Multiset.prod_cons, norm_mul]
    calc
      Δ ^ (s.card + 1) = Δ * Δ ^ s.card := by rw [pow_succ]; ring
      _ ≤ ‖r - z‖ * ‖(s.map (fun x => r - x)).prod‖ :=
        mul_le_mul hz hs (pow_nonneg hΔ _) (norm_nonneg _)

/-- Actual separation from the four remaining roots certifies the first-harmonic gain. -/
theorem gain_norm_ge_separation (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (Δ : ℝ) (hΔ : 0 ≤ Δ)
    (hsep : ∀ z ∈ remainingRoots a r, Δ ≤ ‖r - z‖) :
    Δ ^ 4 ≤ ‖gain a r‖ := by
  rw [gain_eq_prod_remaining a r hr]
  simpa only [remainingRoots_card a r hr] using
    norm_prod_sub_ge_pow (remainingRoots a r) r Δ hΔ hsep

/-- Positive actual separation also certifies that the first harmonic is nonzero. -/
theorem gain_ne_zero_of_separation (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (Δ : ℝ) (hΔ : 0 < Δ)
    (hsep : ∀ z ∈ remainingRoots a r, Δ ≤ ‖r - z‖) : gain a r ≠ 0 := by
  apply norm_pos_iff.mp
  exact (pow_pos hΔ 4).trans_le (gain_norm_ge_separation a r hr Δ hΔ.le hsep)

/-- Simplicity excludes another occurrence of the retained root after erasing one occurrence. -/
theorem retained_not_mem_remaining (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (hsimple : gain a r ≠ 0) : r ∉ remainingRoots a r := by
  intro hmem
  apply hsimple
  rw [gain_eq_prod_remaining a r hr]
  apply Multiset.prod_eq_zero_iff.mpr
  exact Multiset.mem_map.mpr ⟨r, hmem, sub_self r⟩

/-- The usual distinct-root separation condition suffices when the retained root is simple. -/
theorem gain_norm_ge_distinct_root_separation (a : Coefficients ℂ) (r : ℂ)
    (hr : value a r = 0) (hsimple : gain a r ≠ 0) (Δ : ℝ) (hΔ : 0 ≤ Δ)
    (hsep : ∀ z ∈ (polynomial a).roots, z ≠ r → Δ ≤ ‖r - z‖) :
    Δ ^ 4 ≤ ‖gain a r‖ := by
  apply gain_norm_ge_separation a r hr Δ hΔ
  intro z hz
  apply hsep z (Multiset.mem_of_mem_erase hz)
  intro hzr
  subst z
  exact retained_not_mem_remaining a r hr hsimple hz

/-- The actual four-root product can be displayed as four explicit factors. -/
theorem exists_four_remaining_roots (a : Coefficients ℂ) (r : ℂ)
    (hr : value a r = 0) :
    ∃ z₁ z₂ z₃ z₄ : ℂ,
      remainingRoots a r = {z₁, z₂, z₃, z₄} ∧
      gain a r = (r - z₁) * (r - z₂) * (r - z₃) * (r - z₄) := by
  obtain ⟨z₁, z₂, z₃, z₄, hz⟩ := Multiset.card_eq_four.mp (remainingRoots_card a r hr)
  refine ⟨z₁, z₂, z₃, z₄, hz, ?_⟩
  rw [gain_eq_prod_remaining a r hr, hz]
  simp
  ring

/-- The actual centered evaluation factors over the four remaining roots. -/
theorem value_eq_remaining_product (a : Coefficients ℂ) (r : ℂ)
    (hr : value a r = 0) (w : ℂ) :
    value a (r + w) = w *
      ((remainingRoots a r).map (fun z => r + w - z)).prod := by
  have h := (IsAlgClosed.splits (polynomial a)).eval_eq_prod_roots_of_monic
    (polynomial_monic a) (r + w)
  have hroots : (polynomial a).roots = r ::ₘ remainingRoots a r :=
    (Multiset.cons_erase (retained_mem_roots a r hr)).symm
  rw [hroots] at h
  simpa using h

/-- Comparing coefficients of the actual split quintic gives the elementary symmetric sums. -/
theorem coefficients_of_remaining_four (a : Coefficients ℂ) (r : ℂ)
    (hr : value a r = 0) (z₁ z₂ z₃ z₄ : ℂ)
    (hz : remainingRoots a r = {z₁, z₂, z₃, z₄}) :
    quadraticCoefficient a r =
        (r-z₁)*(r-z₂)*(r-z₃) + (r-z₁)*(r-z₂)*(r-z₄) +
        (r-z₁)*(r-z₃)*(r-z₄) + (r-z₂)*(r-z₃)*(r-z₄) ∧
    cubicCoefficient a r =
        (r-z₁)*(r-z₂) + (r-z₁)*(r-z₃) + (r-z₁)*(r-z₄) +
        (r-z₂)*(r-z₃) + (r-z₂)*(r-z₄) + (r-z₃)*(r-z₄) ∧
    quarticCoefficient a r = (r-z₁) + (r-z₂) + (r-z₃) + (r-z₄) := by
  have heval (w : ℂ) :
      linearCoefficient a r * w + quadraticCoefficient a r * w^2 +
        cubicCoefficient a r * w^3 + quarticCoefficient a r * w^4 + w^5 =
      w * (w + (r-z₁)) * (w + (r-z₂)) * (w + (r-z₃)) * (w + (r-z₄)) := by
    calc
      _ = value a (r+w) := by rw [centered_linear_split, hr]; unfold nonlinearPart; ring
      _ = _ := by rw [value_eq_remaining_product a r hr w, hz]; simp; ring
  have hp :
      (C (linearCoefficient a r) * X + C (quadraticCoefficient a r) * X^2 +
        C (cubicCoefficient a r) * X^3 + C (quarticCoefficient a r) * X^4 + X^5 : ℂ[X]) =
      X * (X + C (r-z₁)) * (X + C (r-z₂)) * (X + C (r-z₃)) * (X + C (r-z₄)) := by
    apply Polynomial.funext
    intro w
    simpa using heval w
  have hexpand :
      (X * (X + C (r-z₁)) * (X + C (r-z₂)) * (X + C (r-z₃)) * (X + C (r-z₄)) : ℂ[X]) =
      C ((r-z₁)*(r-z₂)*(r-z₃)*(r-z₄)) * X +
      C ((r-z₁)*(r-z₂)*(r-z₃) + (r-z₁)*(r-z₂)*(r-z₄) +
        (r-z₁)*(r-z₃)*(r-z₄) + (r-z₂)*(r-z₃)*(r-z₄)) * X^2 +
      C ((r-z₁)*(r-z₂) + (r-z₁)*(r-z₃) + (r-z₁)*(r-z₄) +
        (r-z₂)*(r-z₃) + (r-z₂)*(r-z₄) + (r-z₃)*(r-z₄)) * X^3 +
      C ((r-z₁)+(r-z₂)+(r-z₃)+(r-z₄)) * X^4 + X^5 := by
    simp only [map_add, map_mul]
    ring
  rw [hexpand] at hp
  have h₂ := congrArg (fun p : ℂ[X] => p.coeff 2) hp
  have h₃ := congrArg (fun p : ℂ[X] => p.coeff 3) hp
  have h₄ := congrArg (fun p : ℂ[X] => p.coeff 4) hp
  simp only [coeff_add, coeff_C_mul, coeff_X_pow, coeff_X] at h₂ h₃ h₄
  norm_num at h₂ h₃ h₄
  exact ⟨h₂, h₃, h₄⟩

/-- Four nonnegative separated factors bound their elementary symmetric sums. -/
theorem separated_symmetric_bounds (Δ A B C D : ℝ) (hΔ : 0 ≤ Δ)
    (hA : Δ ≤ A) (hB : Δ ≤ B) (hC : Δ ≤ C) (hD : Δ ≤ D) :
    Δ * (A*B*C + A*B*D + A*C*D + B*C*D) ≤ 4*(A*B*C*D) ∧
    Δ^2 * (A*B + A*C + A*D + B*C + B*D + C*D) ≤ 6*(A*B*C*D) ∧
    Δ^3 * (A+B+C+D) ≤ 4*(A*B*C*D) := by
  have nA := hΔ.trans hA
  have nB := hΔ.trans hB
  have nC := hΔ.trans hC
  have nD := hΔ.trans hD
  have pair (X Y : ℝ) (hX : Δ ≤ X) (hY : Δ ≤ Y) : Δ^2 ≤ X*Y := by
    simpa only [pow_two] using mul_le_mul hX hY hΔ (hΔ.trans hX)
  have triple (X Y Z : ℝ) (hX : Δ ≤ X) (hY : Δ ≤ Y) (hZ : Δ ≤ Z) :
      Δ^3 ≤ X*Y*Z := by
    have h := mul_le_mul (pair X Y hX hY) hZ hΔ
      (mul_nonneg (hΔ.trans hX) (hΔ.trans hY))
    simpa only [pow_succ] using h
  have tABC := mul_le_mul_of_nonneg_right hD (mul_nonneg (mul_nonneg nA nB) nC)
  have tABD := mul_le_mul_of_nonneg_right hC (mul_nonneg (mul_nonneg nA nB) nD)
  have tACD := mul_le_mul_of_nonneg_right hB (mul_nonneg (mul_nonneg nA nC) nD)
  have tBCD := mul_le_mul_of_nonneg_right hA (mul_nonneg (mul_nonneg nB nC) nD)
  have tAB := mul_le_mul_of_nonneg_right (pair C D hC hD) (mul_nonneg nA nB)
  have tAC := mul_le_mul_of_nonneg_right (pair B D hB hD) (mul_nonneg nA nC)
  have tAD := mul_le_mul_of_nonneg_right (pair B C hB hC) (mul_nonneg nA nD)
  have tBC := mul_le_mul_of_nonneg_right (pair A D hA hD) (mul_nonneg nB nC)
  have tBD := mul_le_mul_of_nonneg_right (pair A C hA hC) (mul_nonneg nB nD)
  have tCD := mul_le_mul_of_nonneg_right (pair A B hA hB) (mul_nonneg nC nD)
  have tA := mul_le_mul_of_nonneg_right (triple B C D hB hC hD) nA
  have tB := mul_le_mul_of_nonneg_right (triple A C D hA hC hD) nB
  have tC := mul_le_mul_of_nonneg_right (triple A B D hA hB hD) nC
  have tD := mul_le_mul_of_nonneg_right (triple A B C hA hB hC) nD
  constructor
  · nlinarith only [tABC, tABD, tACD, tBCD]
  constructor
  · nlinarith only [tAB, tAC, tAD, tBC, tBD, tCD]
  · nlinarith only [tA, tB, tC, tD]

/-- Root separation bounds the actual nonlinear Taylor coefficients by the actual derivative gain. -/
theorem coefficient_norm_bounds (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (Δ : ℝ) (hΔ : 0 ≤ Δ)
    (hsep : ∀ z ∈ remainingRoots a r, Δ ≤ ‖r-z‖) :
    Δ * ‖quadraticCoefficient a r‖ ≤ 4 * ‖gain a r‖ ∧
    Δ^2 * ‖cubicCoefficient a r‖ ≤ 6 * ‖gain a r‖ ∧
    Δ^3 * ‖quarticCoefficient a r‖ ≤ 4 * ‖gain a r‖ := by
  obtain ⟨z₁, z₂, z₃, z₄, hz, hg⟩ := exists_four_remaining_roots a r hr
  have h₁ := hsep z₁ (by rw [hz]; simp)
  have h₂ := hsep z₂ (by rw [hz]; simp)
  have h₃ := hsep z₃ (by rw [hz]; simp)
  have h₄ := hsep z₄ (by rw [hz]; simp)
  obtain ⟨hq, hc, hd⟩ := coefficients_of_remaining_four a r hr z₁ z₂ z₃ z₄ hz
  have hnq : ‖quadraticCoefficient a r‖ ≤
      ‖r-z₁‖*‖r-z₂‖*‖r-z₃‖ + ‖r-z₁‖*‖r-z₂‖*‖r-z₄‖ +
      ‖r-z₁‖*‖r-z₃‖*‖r-z₄‖ + ‖r-z₂‖*‖r-z₃‖*‖r-z₄‖ := by
    rw [hq]
    simpa only [norm_mul] using
      norm_add_le_of_le (norm_add_le_of_le (norm_add_le ((r-z₁)*(r-z₂)*(r-z₃)) ((r-z₁)*(r-z₂)*(r-z₄))) (le_refl ‖(r-z₁)*(r-z₃)*(r-z₄)‖))
        (le_refl ‖(r-z₂)*(r-z₃)*(r-z₄)‖)
  have hnc : ‖cubicCoefficient a r‖ ≤
      ‖r-z₁‖*‖r-z₂‖ + ‖r-z₁‖*‖r-z₃‖ + ‖r-z₁‖*‖r-z₄‖ +
      ‖r-z₂‖*‖r-z₃‖ + ‖r-z₂‖*‖r-z₄‖ + ‖r-z₃‖*‖r-z₄‖ := by
    rw [hc]
    simpa only [norm_mul] using
      norm_add_le_of_le (norm_add_le_of_le (norm_add_le_of_le
        (norm_add_le_of_le (norm_add_le ((r-z₁)*(r-z₂)) ((r-z₁)*(r-z₃))) (le_refl ‖(r-z₁)*(r-z₄)‖))
          (le_refl ‖(r-z₂)*(r-z₃)‖)) (le_refl ‖(r-z₂)*(r-z₄)‖))
            (le_refl ‖(r-z₃)*(r-z₄)‖)
  have hnd : ‖quarticCoefficient a r‖ ≤ ‖r-z₁‖+‖r-z₂‖+‖r-z₃‖+‖r-z₄‖ := by
    rw [hd]
    exact norm_add_le_of_le (norm_add_le_of_le (norm_add_le _ _) (le_refl ‖r-z₃‖))
      (le_refl ‖r-z₄‖)
  have hs := separated_symmetric_bounds Δ ‖r-z₁‖ ‖r-z₂‖ ‖r-z₃‖ ‖r-z₄‖ hΔ h₁ h₂ h₃ h₄
  have hgn : ‖gain a r‖ = ‖r-z₁‖*‖r-z₂‖*‖r-z₃‖*‖r-z₄‖ := by
    simp only [hg, norm_mul]
  rw [hgn]
  exact ⟨(mul_le_mul_of_nonneg_left hnq hΔ).trans hs.1,
    (mul_le_mul_of_nonneg_left hnc (sq_nonneg Δ)).trans hs.2.1,
    (mul_le_mul_of_nonneg_left hnd (pow_nonneg hΔ 3)).trans hs.2.2⟩

/-- A radius at most one twentieth of actual root separation yields the stated exact nonlinear bound. -/
theorem nonlinearBound_le_of_radius (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (Δ R : ℝ) (hΔ : 0 < Δ) (hR : 0 ≤ R) (hsmall : R ≤ Δ / 20)
    (hsep : ∀ z ∈ remainingRoots a r, Δ ≤ ‖r-z‖) :
    nonlinearBound a r R ≤ (2861 / 6400 : ℝ) * ‖gain a r‖ := by
  obtain ⟨hc₂, hc₃, hc₄⟩ := coefficient_norm_bounds a r hr Δ hΔ.le hsep
  have hc₅ := gain_norm_ge_separation a r hr Δ hΔ.le hsep
  have h20 : 20*R ≤ Δ := by linarith
  have hpow2 : (20*R)^2 ≤ Δ^2 := by gcongr
  have hpow3 : (20*R)^3 ≤ Δ^3 := by gcongr
  have hpow4 : (20*R)^4 ≤ Δ^4 := by gcongr
  have h₂ := (mul_le_mul_of_nonneg_right h20 (norm_nonneg (quadraticCoefficient a r))).trans hc₂
  have h₃ := (mul_le_mul_of_nonneg_right hpow2 (norm_nonneg (cubicCoefficient a r))).trans hc₃
  have h₄ := (mul_le_mul_of_nonneg_right hpow3 (norm_nonneg (quarticCoefficient a r))).trans hc₄
  have h₅ := hpow4.trans hc₅
  unfold nonlinearBound
  nlinarith only [h₂, h₃, h₄, h₅]

/-- The same certified radius gives a strict contraction margin greater than half the gain. -/
theorem nonlinearBound_lt_half_gain (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (Δ R : ℝ) (hΔ : 0 < Δ) (hR : 0 ≤ R) (hsmall : R ≤ Δ / 20)
    (hsep : ∀ z ∈ remainingRoots a r, Δ ≤ ‖r-z‖) :
    nonlinearBound a r R < ‖gain a r‖ / 2 := by
  have hbound := nonlinearBound_le_of_radius a r hr Δ R hΔ hR hsmall hsep
  have hpos : 0 < ‖gain a r‖ := norm_pos_iff.mpr (gain_ne_zero_of_separation a r hr Δ hΔ hsep)
  nlinarith

end GRWTSK.FieldTheoryAndPolynomials.QuinticRootConditioning
