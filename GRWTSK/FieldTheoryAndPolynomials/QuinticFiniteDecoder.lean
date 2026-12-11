/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticRationalDisk

/-! # From the returned rational iterate to wrapped angular error -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticFiniteDecoder
open CenteredQuintic QuinticRadialRecovery QuinticLocalInverse QuinticRationalDisk

def realPoint (a : ℚ) : Point := ⟨a,0⟩

noncomputable def lift (a : Coefficients ℚ) : Coefficients ℂ :=
  ⟨a.a4,a.a3,a.a2,a.a1,a.a0⟩

def horner (a : List ℚ) (z v : Point) : Point :=
  a.foldl (fun b c => add (mul b z) (realPoint c)) v

def eval (a : Coefficients ℚ) (z : Point) : Point :=
  horner [a.a4,a.a3,a.a2,a.a1,a.a0] z (realPoint 1)

def gain (a : Coefficients ℚ) (z : Point) : Point :=
  horner [4*a.a4,3*a.a3,2*a.a2,a.a1] z (realPoint 5)

@[simp] theorem denote_realPoint (a : ℚ) : denote (realPoint a) = (a : ℂ) := by
  apply Complex.ext <;> simp [denote,realPoint]

theorem denote_eval (a : Coefficients ℚ) (z : Point) :
    denote (eval a z) = value (lift a) (denote z) := by
  simp [eval,horner,value,lift]
  ring

theorem denote_gain (a : Coefficients ℚ) (z : Point) :
    denote (gain a z) = linearCoefficient (lift a) (denote z) := by
  simp [gain,horner,linearCoefficient,lift]
  ring

/-- The frozen derivative can be computed once and passed to every iteration. -/
def raw (a : Coefficients ℚ) (c Y g x : Point) : Point :=
  add x (QuinticRationalDisk.div (sub Y (eval a (add c x))) g)

def advance (a : Coefficients ℚ) (c Y g : Point) (R : ℚ) (s : ℕ) (x : Point) : Point :=
  project R s (raw a c Y g x)

def orbit (a : Coefficients ℚ) (c Y g : Point) (R : ℚ) (s : ℕ) : ℕ → Point
  | 0 => origin
  | k+1 => advance a c Y g R s (orbit a c Y g R s k)

theorem orbit_mem (a : Coefficients ℚ) (c Y g : Point) (R : ℚ) (hR : 0 ≤ R)
    (s : ℕ) (hs : 0 < s) (k : ℕ) :
    ‖denote (orbit a c Y g R s k)‖ ≤ (R:ℝ) := by
  cases k with
  | zero => simpa [orbit] using (show (0:ℝ) ≤ R by exact_mod_cast hR)
  | succ k => exact project_mem R hR s hs _

noncomputable def state (a : Coefficients ℚ) (c Y : Point) (R : ℚ) (hR : 0 ≤ R)
    (s : ℕ) (hs : 0 < s) (k : ℕ) : Disk (R:ℝ) :=
  ⟨denote (orbit a c Y (gain a c) R s k),orbit_mem a c Y (gain a c) R hR s hs k⟩

theorem raw_eq (a : Coefficients ℚ) (c Y x : Point)
    (hg : linearCoefficient (lift a) (denote c) ≠ 0) :
    denote (raw a c Y (gain a c) x) =
      (denote Y - value (lift a) (denote c) - nonlinearPart (lift a) (denote c) (denote x)) /
        linearCoefficient (lift a) (denote c) := by
  simp only [raw, denote_add, denote_div, denote_sub, denote_eval, denote_gain, centered_linear_split]
  field_simp
  ring

theorem state_defect (a : Coefficients ℚ) (c Y : Point) (R : ℚ) (hR : 0 ≤ R)
    (s : ℕ) (hs : 0 < s) (hg : linearCoefficient (lift a) (denote c) ≠ 0) (k : ℕ) :
    dist (state a c Y R hR s hs (k+1))
      (step (lift a) (denote c) R (by exact_mod_cast hR) (denote Y) (state a c Y R hR s hs k))
        ≤ 3/(s:ℝ) := by
  let x := orbit a c Y (gain a c) R s k
  rw [Subtype.dist_eq, dist_eq_norm]
  change ‖denote (project R s (raw a c Y (gain a c) x)) - diskProjection R _‖ ≤ _
  simp only [state, Subtype.coe_mk]
  simpa only [raw_eq a c Y x hg] using project_error R hR s hs (raw a c Y (gain a c) x)

theorem orbit_error (a : Coefficients ℚ) (c Y : Point) (R : ℚ) (hR : 0 ≤ R)
    (s : ℕ) (hs : 0 < s) (w : Disk (R:ℝ)) (ε : ℝ)
    (hy : ‖denote Y - value (lift a) (denote c+w)‖ ≤ ε)
    (hm : nonlinearBound (lift a) (denote c) R < ‖linearCoefficient (lift a) (denote c)‖)
    (k : ℕ) :
    let q : ℝ := contractionRatio (lift a) (denote c) R (by exact_mod_cast hR)
    ‖denote (orbit a c Y (gain a c) R s k) - (w:ℂ)‖ ≤
      (3/(s:ℝ))/(1-q)*(1-q^k) + (q^k*‖(w:ℂ)‖ +
      ε/(‖linearCoefficient (lift a) (denote c)‖ - nonlinearBound (lift a) (denote c) R)*(1-q^k)) := by
  have hg := norm_pos_iff.mp (linear_norm_pos _ _ _ (by exact_mod_cast hR) hm)
  have hb := QuinticRoundedInverse.rounded_source _ _ _ (by exact_mod_cast hR) hm _
    (state a c Y R hR s hs) (Subtype.ext denote_origin) _ (state_defect a c Y R hR s hs hg) w ε hy k
  simpa only [Subtype.dist_eq, dist_eq_norm, state, Subtype.coe_mk] using hb

/-- p counts absolute displacement bits; e bounds the disk radius by 2^e.
    Both loop and grid are determined before reading any iterate. -/
def decode (a : Coefficients ℚ) (c Y : Point) (R : ℚ) (e p : ℕ) : Point :=
  orbit a c Y (gain a c) R (2^(p+4)) (p+e+1)

theorem scheduling (p e : ℕ) (R : ℝ) (hR : R ≤ 2^e) :
    (1/2:ℝ)^(p+e+1)*R ≤ (1/2:ℝ)^p/2 ∧
    2*(3/((2:ℝ)^(p+4))) ≤ (1/2:ℝ)^p/2 := by
  constructor
  · calc
      _ ≤ (1/2:ℝ)^(p+e+1)*2^e := mul_le_mul_of_nonneg_left hR (by positivity)
      _ = _ := by rw [pow_succ, pow_add, one_div_pow, one_div_pow]; field_simp
  · rw [one_div_pow, pow_add]
    field_simp
    norm_num

theorem decode_error (a : Coefficients ℚ) (c Y : Point) (R : ℚ) (hR : 0 ≤ R)
    (e p : ℕ) (hsize : (R:ℝ) ≤ 2^e) (w : Disk (R:ℝ)) (ε : ℝ)
    (hy : ‖denote Y - value (lift a) (denote c+w)‖ ≤ ε)
    (hm : nonlinearBound (lift a) (denote c) R < ‖linearCoefficient (lift a) (denote c)‖)
    (hq : (contractionRatio (lift a) (denote c) R (by exact_mod_cast hR) : ℝ) ≤ 1/2) :
    ‖denote (decode a c Y R e p) - (w:ℂ)‖ ≤
      (1/2:ℝ)^p + ε/(‖linearCoefficient (lift a) (denote c)‖ - nonlinearBound (lift a) (denote c) R) := by
  let q : ℝ := contractionRatio (lift a) (denote c) R (by exact_mod_cast hR)
  let k := p+e+1
  let g := ‖linearCoefficient (lift a) (denote c)‖ - nonlinearBound (lift a) (denote c) R
  let δ := 3/((2:ℝ)^(p+4))
  have hδ : 0 ≤ δ := by dsimp [δ]; positivity
  have hq0 : 0 ≤ q := (contractionRatio _ _ _ (by exact_mod_cast hR)).property
  have he : 0 ≤ ε/g := div_nonneg ((norm_nonneg _).trans hy) (sub_pos.mpr hm).le
  have hs := scheduling p e R hsize
  have qpow := pow_le_pow_left₀ hq0 hq k
  have qk0 := pow_nonneg hq0 k
  have hden : (0:ℝ) < 1-q := by change q ≤ 1/2 at hq; linarith
  have hfloor : δ/(1-q) ≤ 2*δ := by
    apply (div_le_iff₀ hden).mpr
    change q ≤ 1/2 at hq
    nlinarith [mul_nonneg hδ (sub_nonneg.mpr hq)]
  have h1 := mul_le_mul_of_nonneg_left (show 1-q^k ≤ 1 by linarith) (div_nonneg hδ hden.le)
  have h2 := mul_le_mul_of_nonneg_left (show 1-q^k ≤ 1 by linarith) he
  have h3 := mul_le_mul qpow w.property (norm_nonneg _) (by positivity)
  have h := orbit_error a c Y R hR (2^(p+4)) (by positivity) w ε hy hm k
  push_cast at h
  change ‖denote (decode a c Y R e p) - (w:ℂ)‖ ≤ δ/(1-q)*(1-q^k) +
    (q^k*‖(w:ℂ)‖ + ε/g*(1-q^k)) at h
  change ‖denote (decode a c Y R e p) - (w:ℂ)‖ ≤ (1/2:ℝ)^p + ε/g
  have h4 : (1/2:ℝ)^k*R ≤ (1/2:ℝ)^p/2 := hs.1
  have h5 : 2*δ ≤ (1/2:ℝ)^p/2 := hs.2
  linarith

theorem decode_angle (a : Coefficients ℚ) (c Y : Point) (R : ℚ) (hR : 0 ≤ R)
    (e p : ℕ) (hsize : (R:ℝ) ≤ 2^e) (t ε : ℝ) (u : ℂ) (hu : ‖u‖ = 1)
    (ht : t ≠ 0) (hw : |t| ≤ R) (hy : ‖denote Y - value (lift a) (denote c+(t:ℂ)*u)‖ ≤ ε)
    (hm : nonlinearBound (lift a) (denote c) R < ‖linearCoefficient (lift a) (denote c)‖)
    (hq : (contractionRatio (lift a) (denote c) R (by exact_mod_cast hR) : ℝ) ≤ 1/2)
    (hsmall : (1/2:ℝ)^p + ε/(‖linearCoefficient (lift a) (denote c)‖ -
      nonlinearBound (lift a) (denote c) R) < |t|) :
    GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.angularDist
      (GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.phase ((denote (decode a c Y R e p))/(t:ℂ))) u ≤
      Real.arcsin (((1/2:ℝ)^p + ε/(‖linearCoefficient (lift a) (denote c)‖ -
        nonlinearBound (lift a) (denote c) R))/|t|) := by
  let w : Disk (R:ℝ) := ⟨(t:ℂ)*u, by simpa [norm_mul,hu] using hw⟩
  have herr := decode_error a c Y R hR e p hsize w ε hy hm hq
  exact QuinticRoundedInverse.rounded_angle _ _ _ _ hu ht ((norm_nonneg _).trans herr) hsmall herr

end GRWTSK.FieldTheoryAndPolynomials.QuinticFiniteDecoder
