/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticRoundedInverse
import Mathlib.Data.Nat.Sqrt

/-! # Executable inward projection of a Gaussian rational onto a disk -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticRationalDisk

structure Point where
  x : ℚ
  y : ℚ
  deriving Repr, DecidableEq

def origin : Point := ⟨0, 0⟩
def add (z w : Point) : Point := ⟨z.x + w.x, z.y + w.y⟩
def sub (z w : Point) : Point := ⟨z.x - w.x, z.y - w.y⟩
def mul (z w : Point) : Point := ⟨z.x*w.x-z.y*w.y, z.x*w.y+z.y*w.x⟩
def scale (a : ℚ) (z : Point) : Point := ⟨a*z.x, a*z.y⟩
def square (z : Point) : ℚ := z.x^2 + z.y^2
def div (z w : Point) : Point :=
  ⟨(z.x*w.x + z.y*w.y)/square w, (z.y*w.x-z.x*w.y)/square w⟩

noncomputable def denote (z : Point) : ℂ := ⟨z.x, z.y⟩
@[simp] theorem denote_origin : denote origin = 0 := by apply Complex.ext <;> simp [denote, origin]
@[simp] theorem denote_add (z w : Point) : denote (add z w) = denote z + denote w := by
  apply Complex.ext <;> simp [denote, add]
@[simp] theorem denote_sub (z w : Point) : denote (sub z w) = denote z - denote w := by
  apply Complex.ext <;> simp [denote, sub]
@[simp] theorem denote_mul (z w : Point) : denote (mul z w) = denote z * denote w := by
  apply Complex.ext <;> simp [denote, mul, Complex.mul_re, Complex.mul_im]
@[simp] theorem denote_scale (a : ℚ) (z : Point) :
    denote (scale a z) = (a : ℝ) • denote z := by
  apply Complex.ext <;> simp [denote, scale, Complex.real_smul]
@[simp] theorem denote_div (z w : Point) : denote (div z w) = denote z / denote w := by
  apply Complex.ext <;> simp [denote, div, square, Complex.div_re, Complex.div_im, Complex.normSq_apply,
    pow_two, add_div, sub_div]
theorem square_eq (z : Point) : (square z : ℝ) = ‖denote z‖ ^ 2 := by
  rw [Complex.sq_norm]
  simp [square, Complex.normSq_apply, denote, pow_two]

/-- The scale is a positive integer. Coordinates of the rounded output are multiples of 1/s. -/
def quantPos (s : ℕ) (a : ℚ) : ℚ := (⌊a*s⌋₊ : ℚ) / s
def quant (s : ℕ) (a : ℚ) : ℚ := if a < 0 then -quantPos s (-a) else quantPos s a
def snap (s : ℕ) (z : Point) : Point := ⟨quant s z.x, quant s z.y⟩

theorem quantPos_spec (s : ℕ) (hs : 0 < s) (a : ℚ) (ha : 0 ≤ a) :
    0 ≤ quantPos s a ∧ quantPos s a ≤ a ∧ a - quantPos s a ≤ 1/(s : ℚ) := by
  have hs' : (0:ℚ) < s := by exact_mod_cast hs
  have hfloor := Nat.floor_le (mul_nonneg ha hs'.le)
  have hupper := Nat.lt_floor_add_one (a*(s:ℚ))
  unfold quantPos
  refine ⟨by positivity, (div_le_iff₀ hs').mpr hfloor, ?_⟩
  rw [sub_div' hs'.ne', div_le_div_iff_of_pos_right hs']
  linarith

theorem quant_spec (s : ℕ) (hs : 0 < s) (a : ℚ) :
    |quant s a| ≤ |a| ∧ |quant s a-a| ≤ 1/(s:ℚ) := by
  by_cases h : a < 0
  · obtain ⟨h0,h1,h2⟩ := quantPos_spec s hs (-a) (by linarith)
    simp only [quant, ite_eq_left h, abs_neg, abs_of_nonneg h0, abs_of_neg h]
    rw [abs_of_nonneg (by linarith : 0 ≤ -quantPos s (-a) - a)]
    exact ⟨h1, by linarith⟩
  · obtain ⟨h0,h1,h2⟩ := quantPos_spec s hs a (le_of_not_gt h)
    simp only [quant, ite_eq_right h, abs_of_nonneg h0, abs_of_nonneg (le_of_not_gt h),
      abs_of_nonpos (sub_nonpos.mpr h1)]
    exact ⟨h1, by linarith⟩

theorem snap_norm (s : ℕ) (hs : 0 < s) (z : Point) : ‖denote (snap s z)‖ ≤ ‖denote z‖ := by
  apply (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [← square_eq, ← square_eq]
  have hx := (quant_spec s hs z.x).1
  have hy := (quant_spec s hs z.y).1
  have hx2 := (sq_le_sq).mpr hx
  have hy2 := (sq_le_sq).mpr hy
  exact_mod_cast (add_le_add hx2 hy2)

theorem snap_error (s : ℕ) (hs : 0 < s) (z : Point) :
    ‖denote (snap s z) - denote z‖ ≤ 2/(s : ℝ) := by
  apply (Complex.norm_le_abs_re_add_abs_im _).trans
  have hx := (quant_spec s hs z.x).2
  have hy := (quant_spec s hs z.y).2
  change |(quant s z.x : ℝ) - z.x| + |(quant s z.y : ℝ) - z.y| ≤ _
  have hx' : |(quant s z.x : ℝ) - z.x| ≤ (1:ℝ) / s := by
    simpa only [Rat.cast_abs, Rat.cast_sub, Rat.cast_div, Rat.cast_one, Rat.cast_natCast] using
      (Rat.cast_le (K := ℝ)).mpr hx
  have hy' : |(quant s z.y : ℝ) - z.y| ≤ (1:ℝ) / s := by
    simpa only [Rat.cast_abs, Rat.cast_sub, Rat.cast_div, Rat.cast_one, Rat.cast_natCast] using
      (Rat.cast_le (K := ℝ)).mpr hy
  calc
    _ ≤ _ := add_le_add hx' hy'
    _ = _ := by ring

def upperNorm (s : ℕ) (z : Point) : ℚ :=
  ((Nat.sqrt ⌊square z * (s:ℚ)^2⌋₊ + 1 : ℕ) : ℚ) / s

theorem upperNorm_spec (s : ℕ) (hs : 0 < s) (z : Point) :
    ‖denote z‖ ≤ (upperNorm s z : ℝ) ∧ (upperNorm s z : ℝ) ≤ ‖denote z‖ + 1/(s:ℝ) := by
  let v := square z * (s:ℚ)^2
  let m := ⌊v⌋₊
  let j := m.sqrt
  have hv : 0 ≤ v := mul_nonneg (add_nonneg (sq_nonneg _) (sq_nonneg _)) (sq_nonneg _)
  have h1 : (j:ℚ)^2 ≤ v :=
    (by exact_mod_cast Nat.sqrt_le' m : (j:ℚ)^2 ≤ (m:ℚ)).trans (Nat.floor_le hv)
  have h2 : v ≤ ((j:ℚ)+1)^2 :=
    (Nat.lt_floor_add_one v).le.trans (by exact_mod_cast Nat.succ_le_of_lt (Nat.lt_succ_sqrt' m))
  have hv' : (v:ℝ) = (‖denote z‖*(s:ℝ))^2 := by simp [v, square_eq, mul_pow]
  have h1' : (j:ℝ)^2 ≤ (v:ℝ) := by exact_mod_cast h1
  have h2' : (v:ℝ) ≤ ((j:ℝ)+1)^2 := by exact_mod_cast h2
  rw [hv'] at h1' h2'
  have hlo := (sq_le_sq₀ (by positivity) (by positivity)).mp h1'
  have hhi := (sq_le_sq₀ (by positivity) (by positivity)).mp h2'
  have hs' : (0:ℝ) < s := by exact_mod_cast hs
  have hu : (upperNorm s z : ℝ) = ((j:ℝ)+1)/s := by simp [upperNorm,j,m,v]
  rw [hu]
  constructor
  · exact (le_div_iff₀ hs').mpr hhi
  · apply (div_le_iff₀ hs').mpr
    rw [add_mul, div_mul_cancel₀ _ hs'.ne']
    linarith

def clip (R : ℚ) (s : ℕ) (z : Point) : Point :=
  if square z ≤ R^2 then z else scale (R / upperNorm s z) z

theorem denote_clip (R : ℚ) (hR : 0 ≤ R) (s : ℕ) (z : Point) :
    denote (clip R s z) = QuinticRoundedInverse.capUpper R (upperNorm s z) (denote z) := by
  have hR' : 0 ≤ (R:ℝ) := by exact_mod_cast hR
  have hiff : square z ≤ R^2 ↔ ‖denote z‖ ≤ (R:ℝ) := by
    rw [← sq_le_sq₀ (norm_nonneg _) hR', ← square_eq]
    exact_mod_cast Iff.rfl
  by_cases h : square z ≤ R^2
  · simp [clip, h, QuinticRoundedInverse.capUpper, hiff.mp h]
  · have hn := mt hiff.mpr h
    simp [clip, h, QuinticRoundedInverse.capUpper, hn]

def project (R : ℚ) (s : ℕ) (z : Point) : Point := snap s (clip R s z)

theorem project_mem (R : ℚ) (hR : 0 ≤ R) (s : ℕ) (hs : 0 < s) (z : Point) :
    ‖denote (project R s z)‖ ≤ (R:ℝ) := by
  apply (snap_norm s hs _).trans
  rw [denote_clip R hR]
  exact QuinticRoundedInverse.capUpper_mem _ _ _ (by exact_mod_cast hR) (upperNorm_spec s hs z).1

theorem project_error (R : ℚ) (hR : 0 ≤ R) (s : ℕ) (hs : 0 < s) (z : Point) :
    ‖denote (project R s z) - QuinticLocalInverse.diskProjection R (denote z)‖ ≤ 3/(s:ℝ) := by
  have hc := QuinticRoundedInverse.capUpper_error (R:ℝ) (upperNorm s z) (1/(s:ℝ))
    (denote z) (by exact_mod_cast hR) (by positivity) (upperNorm_spec s hs z).1 (upperNorm_spec s hs z).2
  rw [← denote_clip R hR] at hc
  calc
    _ ≤ ‖denote (project R s z)-denote (clip R s z)‖ +
        ‖denote (clip R s z)-QuinticLocalInverse.diskProjection R (denote z)‖ := by
      simpa only [dist_eq_norm] using dist_triangle (denote (project R s z)) (denote (clip R s z))
        (QuinticLocalInverse.diskProjection R (denote z))
    _ ≤ 2/(s:ℝ) + 1/(s:ℝ) := add_le_add (snap_error s hs _) hc
    _ = _ := by ring

end GRWTSK.FieldTheoryAndPolynomials.QuinticRationalDisk
