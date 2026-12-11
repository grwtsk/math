/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticFiniteDecoder

/-! # Rational tests for the frozen derivative and the disk contraction margin -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticConditionCheck
open CenteredQuintic QuinticRadialRecovery QuinticLocalInverse QuinticRationalDisk QuinticFiniteDecoder

def quadratic (a : Coefficients ℚ) (c : Point) :=
  horner [6*a.a4,3*a.a3,a.a2] c (realPoint 10)
def cubic (a : Coefficients ℚ) (c : Point) :=
  horner [4*a.a4,a.a3] c (realPoint 10)
def quartic (a : Coefficients ℚ) (c : Point) :=
  horner [a.a4] c (realPoint 5)

theorem denote_quadratic (a : Coefficients ℚ) (c : Point) :
    denote (quadratic a c)=quadraticCoefficient (lift a) (denote c) := by
  simp [quadratic,horner,quadraticCoefficient,lift]
  ring
theorem denote_cubic (a : Coefficients ℚ) (c : Point) :
    denote (cubic a c)=cubicCoefficient (lift a) (denote c) := by
  simp [cubic,horner,cubicCoefficient,lift]
  ring
theorem denote_quartic (a : Coefficients ℚ) (c : Point) :
    denote (quartic a c)=quarticCoefficient (lift a) (denote c) := by
  simp [quartic,horner,quarticCoefficient,lift]

def lower (a : Coefficients ℚ) (c : Point) (s : ℕ) := upperNorm s (gain a c)-1/(s:ℚ)
def upper (a : Coefficients ℚ) (c : Point) (R : ℚ) (s : ℕ) :=
  2*upperNorm s (quadratic a c)*R + 3*upperNorm s (cubic a c)*R^2 +
  4*upperNorm s (quartic a c)*R^3 + 5*R^4

theorem lower_valid (a : Coefficients ℚ) (c : Point) (s : ℕ) (hs : 0<s) :
    (lower a c s:ℝ) ≤ ‖linearCoefficient (lift a) (denote c)‖ := by
  have h := (upperNorm_spec s hs (gain a c)).2
  rw [denote_gain] at h
  simp only [lower,Rat.cast_sub,Rat.cast_div,Rat.cast_one,Rat.cast_natCast]
  linarith

theorem upper_valid (a : Coefficients ℚ) (c : Point) (R : ℚ) (hR : 0 ≤ R) (s : ℕ) (hs : 0<s) :
    nonlinearBound (lift a) (denote c) R ≤ (upper a c R s:ℝ) := by
  have h2 := (upperNorm_spec s hs (quadratic a c)).1
  have h3 := (upperNorm_spec s hs (cubic a c)).1
  have h4 := (upperNorm_spec s hs (quartic a c)).1
  rw [denote_quadratic] at h2
  rw [denote_cubic] at h3
  rw [denote_quartic] at h4
  have hR' : (0:ℝ)≤R := by exact_mod_cast hR
  simp only [nonlinearBound,upper,Rat.cast_add,Rat.cast_mul,Rat.cast_pow,Rat.cast_ofNat]
  gcongr

def accepts (a : Coefficients ℚ) (c : Point) (R : ℚ) (s e : ℕ) : Bool :=
  decide (2*upper a c R s ≤ lower a c s ∧ (1/2:ℚ)^e ≤ lower a c s-upper a c R s)

theorem accepts_sound (a : Coefficients ℚ) (c : Point) (R : ℚ) (hR : 0≤R)
    (s e : ℕ) (hs : 0<s) (ha : accepts a c R s e = true) :
    let L := nonlinearBound (lift a) (denote c) R
    let D := ‖linearCoefficient (lift a) (denote c)‖
    L < D ∧ (1/2:ℝ)^e ≤ D-L ∧
      (contractionRatio (lift a) (denote c) R (by exact_mod_cast hR) : ℝ) ≤ 1/2 := by
  intro L D
  obtain ⟨hq,hm⟩ := of_decide_eq_true ha
  have hl : L ≤ (upper a c R s:ℝ) := upper_valid a c R hR s hs
  have hd : (lower a c s:ℝ) ≤ D := lower_valid a c s hs
  have hq' : 2*(upper a c R s:ℝ) ≤ (lower a c s:ℝ) := by exact_mod_cast hq
  have hm' : (1/2:ℝ)^e ≤ (lower a c s:ℝ) - (upper a c R s:ℝ) := by
    have hh : (((1/2:ℚ)^e:ℚ):ℝ) ≤ ((lower a c s-upper a c R s:ℚ):ℝ) := Rat.cast_le.mpr hm
    simpa only [Rat.cast_pow,Rat.cast_div,Rat.cast_one,Rat.cast_ofNat,Rat.cast_sub] using hh
  have hpos : 0 < (1/2:ℝ)^e := by positivity
  have hn : 0≤L := nonlinearBound_nonneg _ _ _ (by exact_mod_cast hR)
  refine ⟨by linarith,by linarith,?_⟩
  change L/D ≤ 1/2
  apply (div_le_iff₀ (by linarith : 0<D)).mpr
  linarith

end GRWTSK.FieldTheoryAndPolynomials.QuinticConditionCheck
