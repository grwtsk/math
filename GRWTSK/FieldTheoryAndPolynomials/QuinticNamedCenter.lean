/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticFiniteDecoder

/-! # A named root, two rational decoder runs, and a signed output ray -/
set_option autoImplicit false
namespace GRWTSK.FieldTheoryAndPolynomials.QuinticNamedCenter
open CenteredQuintic QuinticRadialRecovery QuinticLocalInverse QuinticRationalDisk QuinticFiniteDecoder

/-- Refinement is the zero-reading inverse at the rational seed. -/
def refine (a : Coefficients ℚ) (seed : Point) (S : ℚ) (e v : ℕ) : Point :=
  add seed (decode a seed origin S e v)

theorem refine_error (a : Coefficients ℚ) (seed : Point) (r : ℂ) (S : ℚ) (e v : ℕ)
    (hS : 0 ≤ S) (hsize : (S:ℝ) ≤ 2^e) (hr : value (lift a) r = 0)
    (hin : ‖r-denote seed‖ ≤ S)
    (hm : nonlinearBound (lift a) (denote seed) S < ‖linearCoefficient (lift a) (denote seed)‖)
    (hq : (contractionRatio (lift a) (denote seed) S (by exact_mod_cast hS) : ℝ) ≤ 1/2) :
    ‖denote (refine a seed S e v)-r‖ ≤ (1/2:ℝ)^v := by
  let w : Disk (S:ℝ) := ⟨r-denote seed,hin⟩
  have hzero : ‖denote origin - value (lift a) (denote seed+(w:ℂ))‖ ≤ 0 := by
    simp [w,hr]
  have h := decode_error a seed origin S hS e v hsize w 0 hzero hm hq
  simpa [refine,w,sub_sub_eq_add_sub,add_comm] using h

/-- The decoded ray starts with exact rational calibration by the signed probe. -/
def calibrated (z : Point) (t : ℚ) : Point := scale t⁻¹ z

@[simp] theorem denote_calibrated (z : Point) (t : ℚ) :
    denote (calibrated z t) = denote z/(t:ℂ) := by
  simp [calibrated, Complex.real_smul, div_eq_mul_inv, mul_comm]

/-- Use a scale-free normalization. After prescaling, a nonzero vector has
    norm at least one. The output has the same phase and rational coordinates. -/
def prescale (z : Point) : Point := scale (max |z.x| |z.y|)⁻¹ z
def unitRepresentative (s : ℕ) (z : Point) : Point :=
  let v := prescale z
  scale (upperNorm s v)⁻¹ v

private theorem max_pos (z : Point) (hz : denote z ≠ 0) : 0 < max |z.x| |z.y| := by
  by_contra! h
  obtain ⟨hx,hy⟩ := max_le_iff.mp h
  have hx' := abs_eq_zero.mp (le_antisymm hx (abs_nonneg _))
  have hy' := abs_eq_zero.mp (le_antisymm hy (abs_nonneg _))
  exact hz (by apply Complex.ext <;> simp [denote,hx',hy'])

theorem prescale_norm (z : Point) (hz : denote z ≠ 0) : 1 ≤ ‖denote (prescale z)‖ := by
  let m := max |z.x| |z.y|
  have hm : (0:ℝ) < (m:ℝ) := by exact_mod_cast max_pos z hz
  have hx := Complex.abs_re_le_norm (denote z)
  have hy := Complex.abs_im_le_norm (denote z)
  have hmle : (m:ℝ) ≤ ‖denote z‖ := by
    simpa [m,denote] using max_le hx hy
  simp only [prescale,denote_scale,Rat.cast_inv]
  change 1 ≤ ‖(m:ℝ)⁻¹ • denote z‖
  rw [norm_smul,Real.norm_eq_abs,abs_of_pos (inv_pos.mpr hm),inv_mul_eq_div,
    one_le_div hm]
  exact hmle

theorem unitRepresentative_norm (z : Point) (hz : denote z ≠ 0) (s : ℕ) (hs : 0 < s) :
    |‖denote (unitRepresentative s z)‖-1| ≤ 1/(s:ℝ) := by
  let v := prescale z
  let U : ℝ := upperNorm s v
  obtain ⟨hl,hh⟩ := upperNorm_spec s hs v
  change ‖denote v‖ ≤ U at hl
  change U ≤ ‖denote v‖ + 1/(s:ℝ) at hh
  have h1 : 1 ≤ U := (prescale_norm z hz).trans hl
  have hU : 0 < U := by linarith
  change |‖denote (scale (upperNorm s v)⁻¹ v)‖-1| ≤ _
  rw [denote_scale, Rat.cast_inv, norm_smul, Real.norm_eq_abs]
  change abs (abs (U⁻¹) * ‖denote v‖ - 1) ≤ _
  rw [abs_of_pos (inv_pos.mpr hU), inv_mul_eq_div, abs_of_nonpos (sub_nonpos.mpr ((div_le_one hU).mpr hl))]
  have h := (div_le_div_of_nonneg_right (show U - ‖denote v‖ ≤ 1/(s:ℝ) by linarith) hU.le)
  have h' : (1/(s:ℝ))/U ≤ 1/(s:ℝ) :=
    (div_le_iff₀ hU).mpr (le_mul_of_one_le_right (by positivity) h1)
  rw [sub_div,div_self hU.ne'] at h
  linarith

open GRWTSK.FunctionsOfAComplexVariable.AngularRecovery

theorem unitRepresentative_angle (z : Point) (hz : denote z ≠ 0) (s : ℕ) (hs : 0 < s) (u : ℂ) :
    angularDist (denote (unitRepresentative s z)) u = angularDist (phase (denote z)) u := by
  have hm : (0:ℝ) < (max |z.x| |z.y|:ℚ) := by exact_mod_cast max_pos z hz
  have hn : 0 < (upperNorm s (prescale z):ℝ) :=
    lt_of_lt_of_le zero_lt_one ((prescale_norm z hz).trans (upperNorm_spec s hs _).1)
  unfold angularDist
  rw [arg_phase]
  unfold unitRepresentative
  rw [denote_scale,Rat.cast_inv,Complex.real_smul,Complex.arg_real_mul _ (inv_pos.mpr hn)]
  rw [prescale,denote_scale,Rat.cast_inv,Complex.real_smul,Complex.arg_real_mul _ (inv_pos.mpr hm)]

/-- A computable absolute Lipschitz majorant for evaluations on |z| ≤ M. -/
def valueLip (a : Coefficients ℚ) (M : ℚ) : ℚ :=
  5*M^4 + |a.a4| *(4*M^3) + |a.a3| *(3*M^2) + |a.a2| *(2*M) + |a.a1|

theorem value_lipschitz (a : Coefficients ℚ) (M : ℚ) (hM : 0 ≤ M) (z v : ℂ)
    (hz : ‖z‖ ≤ M) (hv : ‖v‖ ≤ M) :
    ‖value (lift a) z - value (lift a) v‖ ≤ (valueLip a M:ℝ)*‖z-v‖ := by
  have hM' : (0:ℝ) ≤ M := by exact_mod_cast hM
  have hpow := norm_pow_sub_pow_le z v M hM' hz hv
  let A := lift a
  have hsplit : value A z - value A v =
      (z^5-v^5) + A.a4*(z^4-v^4) + A.a3*(z^3-v^3) + A.a2*(z^2-v^2) + A.a1*(z-v) := by
    unfold value
    ring
  rw [hsplit]
  calc
    _ ≤ (‖z^5-v^5‖ + ‖A.a4*(z^4-v^4)‖ + ‖A.a3*(z^3-v^3)‖ + ‖A.a2*(z^2-v^2)‖ + ‖A.a1*(z-v)‖) := by
      apply (norm_add_le _ _).trans
      apply add_le_add _ le_rfl
      apply (norm_add_le _ _).trans
      apply add_le_add _ le_rfl
      apply (norm_add_le _ _).trans
      exact add_le_add (norm_add_le _ _) le_rfl
    _ ≤ _ := by
      simp only [norm_mul]
      have h5 := hpow 4
      have h4 := mul_le_mul_of_nonneg_left (hpow 3) (norm_nonneg A.a4)
      have h3 := mul_le_mul_of_nonneg_left (hpow 2) (norm_nonneg A.a3)
      have h2 := mul_le_mul_of_nonneg_left (hpow 1) (norm_nonneg A.a2)
      have hb := add_le_add (add_le_add (add_le_add h5 h4) h3) h2
      norm_num [A,lift, Complex.norm_ratCast] at hb
      simp [valueLip,A,lift,Complex.norm_ratCast]
      linarith

/-- Use v=p+2e+2 center bits when K ≤ 2^e and 2^-e ≤ the final inverse margin. -/
def namedDecode (a : Coefficients ℚ) (seed Y : Point) (S R : ℚ) (e p : ℕ) : Point :=
  decode a (refine a seed S e (p+2*e+2)) Y R e (p+1)

/-- End-to-end perturbation estimate. The seed names r by membership and the root
    equation; K is computed from a disk containing both evaluation points. -/
theorem named_error (a : Coefficients ℚ) (seed Y : Point) (S R M : ℚ) (e p : ℕ)
    (r : ℂ) (ε : ℝ) (w : Disk (R:ℝ))
    (hS : 0 ≤ S) (hR : 0 ≤ R) (hM : 0 ≤ M)
    (hsz : (S:ℝ) ≤ 2^e) (hrz : (R:ℝ) ≤ 2^e) (hr : value (lift a) r = 0)
    (hin : ‖r-denote seed‖ ≤ S)
    (hseed : nonlinearBound (lift a) (denote seed) S < ‖linearCoefficient (lift a) (denote seed)‖)
    (hseedq : (contractionRatio (lift a) (denote seed) S (by exact_mod_cast hS) : ℝ) ≤ 1/2)
    (hball : ‖denote seed‖ + S + R ≤ M) (hK : (valueLip a M:ℝ) ≤ 2^e)
    (hy : ‖denote Y-value (lift a) (r+w)‖ ≤ ε) :
    let c := refine a seed S e (p+2*e+2)
    let m := ‖linearCoefficient (lift a) (denote c)‖-nonlinearBound (lift a) (denote c) R
    (1/2:ℝ)^e ≤ m →
    (contractionRatio (lift a) (denote c) R (by exact_mod_cast hR) : ℝ) ≤ 1/2 →
    ‖denote (namedDecode a seed Y S R e p) - (w:ℂ)‖ ≤ (1/2:ℝ)^p + ε/m := by
  intro c m hmargin hq
  let v := p+2*e+2
  have hc := refine_error a seed r S e v hS hsz hr hin hseed hseedq
  have hcn : ‖denote c‖ ≤ ‖denote seed‖ + S := by
    dsimp only [c,refine]
    rw [denote_add]
    apply (norm_add_le _ _).trans
    exact add_le_add le_rfl (orbit_mem _ _ _ _ S hS _ (by positivity) _)
  have hrn : ‖r‖ ≤ ‖denote seed‖+S := by
    calc
      _ = ‖denote seed+(r-denote seed)‖ := by rw [add_sub_cancel]
      _ ≤ _ := (norm_add_le _ _).trans (add_le_add le_rfl hin)
  have hz (z : ℂ) (h : ‖z‖ ≤ ‖denote seed‖+S) : ‖z+(w:ℂ)‖ ≤ M :=
    (norm_add_le _ _).trans ((add_le_add h w.property).trans hball)
  have hl := value_lipschitz a M hM (r+w) (denote c+w) (hz r hrn) (hz _ hcn)
  rw [add_sub_add_right_eq_sub, norm_sub_rev r (denote c)] at hl
  let K : ℝ := valueLip a M
  have hK0 : 0 ≤ K := by dsimp [K,valueLip]; positivity
  have hnoise : ‖denote Y - value (lift a) (denote c+w)‖ ≤ ε + 2^e*(1/2:ℝ)^v := by
    apply (norm_sub_le_norm_sub_add_norm_sub _ (value (lift a) (r+w)) _).trans
    exact add_le_add hy (hl.trans (mul_le_mul hK hc (norm_nonneg _) (by positivity)))
  have hm : 0 < m := lt_of_lt_of_le (by positivity : 0 < (1/2:ℝ)^e) hmargin
  have hstep := decode_error a c Y R hR e (p+1) hrz w _ hnoise (sub_pos.mp hm) hq
  have budget : (2:ℝ)^e*(1/2:ℝ)^v/m ≤ (1/2:ℝ)^(p+1) := by
    apply (div_le_iff₀ hm).mpr
    apply le_trans _ (mul_le_mul_of_nonneg_left hmargin (by positivity))
    calc
      _ = (1/2:ℝ)^(p+1) * (1/2:ℝ)^e * (1/2) := by
        dsimp [v]
        rw [show p+2*e+2=(p+1)+e+e+1 by omega]
        simp only [pow_add, pow_one, one_div_pow]
        field_simp
      _ ≤ _ := by nlinarith [show (0:ℝ) ≤ (1/2:ℝ)^(p+1) * (1/2:ℝ)^e by positivity]
  change ‖denote (namedDecode a seed Y S R e p) - (w:ℂ)‖ ≤ (1/2:ℝ)^(p+1) +
    (ε+2^e*(1/2:ℝ)^v)/m at hstep
  rw [add_div] at hstep
  rw [pow_succ (1/2:ℝ) p] at budget hstep
  linarith

def direction (a : Coefficients ℚ) (seed Y : Point) (S R t : ℚ) (e p : ℕ) : Point :=
  unitRepresentative (2^(p+1)) (calibrated (namedDecode a seed Y S R e p) t)

theorem output_angle (x : Point) (t : ℚ) (s : ℕ) (hs : 0 < s) (E : ℝ) (u : ℂ)
    (ht : t ≠ 0) (hu : ‖u‖ = 1) (hE : E < |(t:ℝ)|)
    (hx : ‖denote x - (t:ℂ)*u‖ ≤ E) :
    angularDist (denote (unitRepresentative s (calibrated x t))) u ≤ Real.arcsin (E / |(t:ℝ)|) := by
  have hn : denote x ≠ 0 := by
    intro h
    simp [h,hu,Complex.norm_ratCast] at hx
    linarith
  have ht' : (t:ℂ) ≠ 0 := by exact_mod_cast ht
  have hz : denote (calibrated x t) ≠ 0 := by simpa using div_ne_zero hn ht'
  rw [unitRepresentative_angle _ hz s hs,denote_calibrated]
  exact_mod_cast QuinticRoundedInverse.rounded_angle (denote x) u (t:ℝ) E hu
    (by exact_mod_cast ht) ((norm_nonneg _).trans hx) hE (by simpa using hx)

/-- The returned finite rational direction compared with the physical unit orientation
    at the supplied named root. The two decoding runs are part of the conclusion. -/
theorem direction_correct (a : Coefficients ℚ) (seed Y : Point) (S R M t : ℚ) (e p : ℕ)
    (r u : ℂ) (ε : ℝ) (ht : t≠0) (hu : ‖u‖=1) (htR : |(t:ℝ)| ≤ R)
    (hS : 0 ≤ S) (hR : 0 ≤ R) (hM : 0 ≤ M)
    (hsz : (S:ℝ) ≤ 2^e) (hrz : (R:ℝ) ≤ 2^e) (hr : value (lift a) r = 0)
    (hin : ‖r-denote seed‖ ≤ S)
    (hseed : nonlinearBound (lift a) (denote seed) S < ‖linearCoefficient (lift a) (denote seed)‖)
    (hseedq : (contractionRatio (lift a) (denote seed) S (by exact_mod_cast hS) : ℝ) ≤ 1/2)
    (hball : ‖denote seed‖ + S + R ≤ M) (hK : (valueLip a M:ℝ) ≤ 2^e)
    (hy : ‖denote Y-value (lift a) (r+(t:ℂ)*u)‖ ≤ ε) :
    let c := refine a seed S e (p+2*e+2)
    let m := ‖linearCoefficient (lift a) (denote c)‖-nonlinearBound (lift a) (denote c) R
    let E := (1/2:ℝ)^p+ε/m
    (1/2:ℝ)^e ≤ m →
    (contractionRatio (lift a) (denote c) R (by exact_mod_cast hR) : ℝ) ≤ 1/2 →
    E < |(t:ℝ)| →
    angularDist (denote (direction a seed Y S R t e p)) u ≤ Real.arcsin (E/|(t:ℝ)|) := by
  intro c m E hm hq hsmall
  let w : Disk (R:ℝ) := ⟨(t:ℂ)*u, by simpa [norm_mul,hu,Complex.norm_ratCast] using htR⟩
  have he := named_error a seed Y S R M e p r ε w hS hR hM hsz hrz hr hin hseed hseedq hball hK hy hm hq
  exact output_angle _ _ _ (by positivity) E u ht hu hsmall he

end GRWTSK.FieldTheoryAndPolynomials.QuinticNamedCenter
