/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticLocalInverse
import GRWTSK.FieldTheoryAndPolynomials.QuinticRootConditioning

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.QuinticRoundedInverse

open CenteredQuintic QuinticRadialRecovery QuinticLocalInverse
open scoped NNReal

/-- Closed form for the forward-error recurrence, including q = 0. -/
theorem accumulated (e : ℕ → ℝ) (q δ : ℝ) (hq : 0 ≤ q) (hq1 : q < 1)
    (h0 : e 0 ≤ 0) (hs : ∀ n, e (n+1) ≤ q * e n + δ) (k : ℕ) :
    e k ≤ δ / (1-q) * (1-q^k) := by
  have hid : δ / (1-q) * (1-q) = δ := by
    field_simp [ne_of_gt (sub_pos.mpr hq1)]
  induction k with
  | zero => simpa using h0
  | succ n ih =>
    calc
      e (n+1) ≤ q * e n + δ := hs n
      _ ≤ q * (δ / (1-q) * (1-q^n)) + δ :=
        add_le_add (mul_le_mul_of_nonneg_left ih hq) (le_refl δ)
      _ = q * (δ / (1-q) * (1-q^n)) + δ / (1-q) * (1-q) :=
        congrArg (fun z : ℝ => q * (δ / (1-q) * (1-q^n)) + z) hid.symm
      _ = δ / (1-q) * (1-q^(n+1)) := by rw [pow_succ]; ring

/-- Comparison to the repository's actual exact orbit. Every computed state
    carries its disk membership. The one-step defect is in displacement units. -/
theorem rounded_vs_iterate (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ)
    (x : ℕ → Disk R) (hx : x 0 = zeroDisk R hR) (δ : ℝ)
    (hs : ∀ n, dist (x (n+1)) (step a r R hR y (x n)) ≤ δ) (k : ℕ) :
    dist (x k) (iterate a r R hR y k) ≤
      δ / (1-(contractionRatio a r R hR : ℝ)) * (1-(contractionRatio a r R hR : ℝ)^k) := by
  let q : ℝ := contractionRatio a r R hR
  have hq1 : q < 1 := by
    exact_mod_cast (contractionRatio_lt_one a r R hR hm)
  apply accumulated (fun n => dist (x n) (iterate a r R hR y n)) q δ
    (contractionRatio a r R hR).property hq1
  · simp [hx, iterate]
  · intro n
    have hit : iterate a r R hR y (n+1) = step a r R hR y (iterate a r R hR y n) :=
      Function.iterate_succ_apply' _ _ _
    change dist (x (n+1)) (iterate a r R hR y (n+1)) ≤
      q * dist (x n) (iterate a r R hR y n) + δ
    rw [hit]
    exact (dist_triangle _ (step a r R hR y (x n)) _).trans
      ((add_le_add (hs n) ((step_contracting a r R hR hm y).dist_le_mul _ _)).trans_eq
        (add_comm δ _))

/-- Add the implementation budget to the checked exact observation theorem. -/
theorem rounded_source (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ)
    (x : ℕ → Disk R) (hx : x 0 = zeroDisk R hR) (δ : ℝ)
    (hs : ∀ n, dist (x (n+1)) (step a r R hR y (x n)) ≤ δ)
    (w : Disk R) (ε : ℝ) (hy : ‖y - value a (r + w)‖ ≤ ε) (k : ℕ) :
    dist (x k) w ≤
      δ / (1-(contractionRatio a r R hR : ℝ)) * (1-(contractionRatio a r R hR : ℝ)^k) +
      ((contractionRatio a r R hR : ℝ)^k * ‖(w : ℂ)‖ +
       ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) *
       (1-(contractionRatio a r R hR : ℝ)^k)) :=
  (dist_triangle _ (iterate a r R hR y k) _).trans
    (add_le_add (rounded_vs_iterate a r R hR hm y x hx δ hs k)
      (iterate_error_bound a r R hR hm y w ε hy k))

/-- Transfer any certified rounded displacement enclosure to wrapped angle. -/
theorem rounded_angle (x u : ℂ) (t E : ℝ) (hu : ‖u‖ = 1) (ht : t ≠ 0)
    (hE : 0 ≤ E) (hsmall : E < |t|) (herr : ‖x - (t : ℂ)*u‖ ≤ E) :
    GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.angularDist
      (GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.phase (x/(t : ℂ))) u
        ≤ Real.arcsin (E / |t|) := by
  have htC : (t : ℂ) ≠ 0 := by exact_mod_cast ht
  apply GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.unit_phase_angularDist_le_arcsin
    _ _ _ hu (div_nonneg hE (abs_nonneg _)) ((div_lt_one (abs_pos.mpr ht)).mpr hsmall)
  have heq : x / (t : ℂ) - u = (x - (t : ℂ)*u) / (t : ℂ) := by
    field_simp [htC]
  rw [heq, norm_div, Complex.norm_real, Real.norm_eq_abs]
  exact div_le_div_of_nonneg_right herr (abs_nonneg t)

/-- A computed inward approximation to the projection may be composed with
    any certified approximation to the unprojected quotient. -/
theorem projection_budget (R : ℝ) (hR : 0 ≤ R) (x approx raw : ℂ) (a b : ℝ)
    (hx : ‖x - diskProjection R approx‖ ≤ a) (hy : ‖approx - raw‖ ≤ b) :
    ‖x - diskProjection R raw‖ ≤ a + b := by
  calc
    _ ≤ ‖x - diskProjection R approx‖ + ‖diskProjection R approx - diskProjection R raw‖ := by
      simpa only [dist_eq_norm] using
        (dist_triangle x (diskProjection R approx) (diskProjection R raw))
    _ ≤ a + b := add_le_add hx ((diskProjection_nonexpansive R hR _ _).trans hy)

/-- The rational representative before the final coordinate truncations. -/
def capUpper (R U : ℝ) (v : ℂ) : ℂ :=
  if ‖v‖ ≤ R then v else (R / U) • v

theorem capUpper_mem (R U : ℝ) (v : ℂ) (hR : 0 ≤ R) (hU : ‖v‖ ≤ U) :
    ‖capUpper R U v‖ ≤ R := by
  by_cases h : ‖v‖ ≤ R
  · simp [capUpper, h]
  · have hu : 0 < U := lt_of_lt_of_le (hR.trans_lt (lt_of_not_ge h)) hU
    rw [capUpper, ite_eq_right h, norm_smul, Real.norm_eq_abs, abs_of_nonneg (div_nonneg hR hu.le)]
    calc
      _ ≤ R / U * U := mul_le_mul_of_nonneg_left hU (div_nonneg hR hu.le)
      _ = R := div_mul_cancel₀ _ hu.ne'

theorem capUpper_error (R U h : ℝ) (v : ℂ) (hR : 0 ≤ R) (hh : 0 ≤ h)
    (hlo : ‖v‖ ≤ U) (hhi : U ≤ ‖v‖ + h) :
    ‖capUpper R U v - diskProjection R v‖ ≤ h := by
  by_cases hv : ‖v‖ ≤ R
  · simpa [capUpper, diskProjection, hv] using hh
  · have hn : 0 < ‖v‖ := hR.trans_lt (lt_of_not_ge hv)
    have hu : 0 < U := hn.trans_le hlo
    have hrat : R / U ≤ R / ‖v‖ := div_le_div_of_nonneg_left hR hn hlo
    simp only [capUpper, diskProjection, ite_eq_right hv]
    rw [← sub_smul, norm_smul, Real.norm_eq_abs,
      abs_of_nonpos (sub_nonpos.mpr hrat)]
    calc
      _ = R/U * (U - ‖v‖) := by field_simp; ring
      _ ≤ 1 * (U - ‖v‖) := mul_le_mul_of_nonneg_right
        ((div_le_one hu).mpr ((lt_of_not_ge hv).le.trans hlo)) (sub_nonneg.mpr hlo)
      _ ≤ h := by linarith

/-- Stability of complex division with independent positive lower bounds for
    the exact and approximate gains. N is the approximate numerator. -/
theorem quotient_error (N A D d : ℂ) (g en ed M : ℝ) (hg : 0 < g)
    (hd : g ≤ ‖d‖) (hD : g ≤ ‖D‖) (he : ‖N-A‖ ≤ en)
    (hde : ‖D-d‖ ≤ ed) (hM : ‖N‖ ≤ M) :
    ‖N/d - A/D‖ ≤ en/g + M*ed/(g*g) := by
  have hd0 : d ≠ 0 := norm_pos_iff.mp (hg.trans_le hd)
  have hD0 : D ≠ 0 := norm_pos_iff.mp (hg.trans_le hD)
  have hid : N/d - A/D = (N-A)/D + N*(D-d)/(d*D) := by
    field_simp
    ring
  rw [hid]
  apply (norm_add_le _ _).trans
  rw [norm_div, norm_div, norm_mul, norm_mul]
  apply add_le_add
  · exact div_le_div₀ (le_trans (norm_nonneg _) he) he hg hD
  · have hnum := mul_le_mul hM hde (norm_nonneg _) ((norm_nonneg _).trans hM)
    exact div_le_div₀ ((mul_nonneg (norm_nonneg _) (norm_nonneg _)).trans hnum) hnum
      (mul_pos hg hg) (mul_le_mul hd hD hg.le ((norm_nonneg _)))

/-- Numerical stopping budget for the disk of an accepted certificate. -/
theorem stopping_budget (Q R η δ : ℝ) (k : ℕ) (hQ : Q ≤ 1/2)
    (hδ : δ ≤ η / 4) (hη : 0 ≤ η) (hk : R * (1/2 : ℝ)^k ≤ η/2) :
    R * (1/2 : ℝ)^k + δ/(1-Q) ≤ η := by
  have hpos : 0 < 1-Q := by linarith
  have hh : η / 2 * (1/2) ≤ η / 2 * (1-Q) :=
    mul_le_mul_of_nonneg_left (by linarith) (by linarith)
  have hd : δ/(1-Q) ≤ η/2 := (div_le_iff₀ hpos).mpr (by linarith)
  linarith

/-- Instantiate the orbit contraction factor using the actual separated roots. -/
theorem separated_ratio (a : Coefficients ℂ) (r : ℂ) (hr : value a r = 0)
    (Δ R : ℝ) (hΔ : 0 < Δ) (hR : 0 ≤ R) (hsmall : R ≤ Δ / 20)
    (hsep : ∀ z ∈ QuinticRootConditioning.remainingRoots a r, Δ ≤ ‖r-z‖) :
    (contractionRatio a r R hR : ℝ) ≤ 2861/6400 := by
  have hl := QuinticRootConditioning.nonlinearBound_le_of_radius a r hr Δ R hΔ hR hsmall hsep
  have hd := QuinticRootConditioning.gain_ne_zero_of_separation a r hr Δ hΔ hsep
  rw [QuinticRootConditioning.gain_eq_linearCoefficient] at hl hd
  exact (div_le_iff₀ (norm_pos_iff.mpr hd)).mpr hl

theorem separation_rounding_multiplier :
    1 / (1-(2861/6400 : ℝ)) = 6400/3539 := by norm_num

end GRWTSK.FieldTheoryAndPolynomials.QuinticRoundedInverse
