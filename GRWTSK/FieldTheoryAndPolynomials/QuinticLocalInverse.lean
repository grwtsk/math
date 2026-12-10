/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FieldTheoryAndPolynomials.QuinticRadialRecovery
import GRWTSK.FunctionsOfAComplexVariable.AngularRecovery
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.MetricSpace.Contracting

/-!
# A projected local inverse for a centered quintic

The disk projection is constructed explicitly. A quantitative coefficient
margin makes the actual noisy inverse iteration a contraction for every
complex observation, including observations outside the polynomial image.
The adjacent provenance record gives the complete analytic argument.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.FieldTheoryAndPolynomials.QuinticLocalInverse

open CenteredQuintic QuinticRadialRecovery
open scoped Topology NNReal

/-- The actual radial projection onto the closed disk of radius R. -/
def diskProjection (R : ℝ) (z : ℂ) : ℂ :=
  if ‖z‖ ≤ R then z else (R / ‖z‖) • z

/-- Projection fixes every point already in the disk. -/
theorem diskProjection_eq_self (R : ℝ) (z : ℂ) (hz : ‖z‖ ≤ R) :
    diskProjection R z = z := by simp [diskProjection, hz]

/-- Every projected point lies in the specified nonnegative-radius disk. -/
theorem norm_diskProjection_le (R : ℝ) (hR : 0 ≤ R) (z : ℂ) :
    ‖diskProjection R z‖ ≤ R := by
  by_cases hz : ‖z‖ ≤ R
  · simp [diskProjection, hz]
  · have hn : 0 < ‖z‖ := lt_of_le_of_lt hR (lt_of_not_ge hz)
    simp only [diskProjection, ite_eq_right hz, norm_smul, Real.norm_eq_abs,
      abs_of_nonneg (div_nonneg hR (norm_nonneg z)), div_mul_cancel₀ _ (ne_of_gt hn)]
    exact le_rfl

/-- The radial projection satisfies the variational characterization of the
nearest point in a closed convex disk. -/
theorem diskProjection_inner_le_zero (R : ℝ) (hR : 0 ≤ R) (z w : ℂ)
    (hw : ‖w‖ ≤ R) :
    inner ℝ (z - diskProjection R z) (w - diskProjection R z) ≤ 0 := by
  by_cases hz : ‖z‖ ≤ R
  · simp [diskProjection, hz]
  · have hn : 0 < ‖z‖ := lt_of_le_of_lt hR (lt_of_not_ge hz)
    have hk0 : 0 ≤ R / ‖z‖ := div_nonneg hR (norm_nonneg z)
    have hk1 : R / ‖z‖ ≤ 1 := (div_le_one hn).mpr (le_of_not_ge hz)
    have hi : inner ℝ z w ≤ ‖z‖ * R :=
      (real_inner_le_norm z w).trans (mul_le_mul_of_nonneg_left hw (norm_nonneg z))
    have hm : R / ‖z‖ * ‖z‖ ^ 2 = ‖z‖ * R := by
      field_simp
    simp only [diskProjection, ite_eq_right hz, inner_sub_left, inner_sub_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq,
      norm_smul, Real.norm_eq_abs, abs_of_nonneg hk0]
    calc
      _ = (1 - R / ‖z‖) * (inner ℝ z w - R / ‖z‖ * ‖z‖ ^ 2) := by ring
      _ = (1 - R / ‖z‖) * (inner ℝ z w - ‖z‖ * R) := by rw [hm]
      _ ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hk1) (sub_nonpos.mpr hi)

/-- The explicit radial projection is nonexpansive in the complex plane. -/
theorem diskProjection_nonexpansive (R : ℝ) (hR : 0 ≤ R) (z w : ℂ) :
    ‖diskProjection R z - diskProjection R w‖ ≤ ‖z - w‖ := by
  let p := diskProjection R z
  let q := diskProjection R w
  have hp := diskProjection_inner_le_zero R hR z q (norm_diskProjection_le R hR w)
  have hq := diskProjection_inner_le_zero R hR w p (norm_diskProjection_le R hR z)
  change inner ℝ (z - p) (q - p) ≤ 0 at hp
  change inner ℝ (w - q) (p - q) ≤ 0 at hq
  have hid : inner ℝ (z - w) (p - q) - ‖p - q‖ ^ 2 =
      -(inner ℝ (z - p) (q - p)) - inner ℝ (w - q) (p - q) := by
    rw [← real_inner_self_eq_norm_sq]
    simp only [inner_sub_left, inner_sub_right]
    ring
  have hcs := real_inner_le_norm (z - w) (p - q)
  change ‖p - q‖ ≤ ‖z - w‖
  nlinarith [norm_nonneg (p - q), norm_nonneg (z - w)]

/-- The complete metric space on which the inverse iteration runs. -/
abbrev Disk (R : ℝ) := {z : ℂ // ‖z‖ ≤ R}

instance diskCompleteSpace (R : ℝ) : CompleteSpace (Disk R) :=
  (isClosed_le continuous_norm continuous_const).isComplete.completeSpace_coe

/-- The initial zero displacement in any nonnegative-radius disk. -/
def zeroDisk (R : ℝ) (hR : 0 ≤ R) : Disk R := ⟨0, by simpa using hR⟩

/-- The coefficient-based contraction factor. -/
def contractionRatio (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R) : ℝ≥0 :=
  ⟨nonlinearBound a r R / ‖linearCoefficient a r‖,
    div_nonneg (nonlinearBound_nonneg a r R hR) (norm_nonneg _)⟩

/-- The stated positive inverse margin supplies a nonzero linear coefficient. -/
theorem linear_norm_pos (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) :
    0 < ‖linearCoefficient a r‖ :=
  (nonlinearBound_nonneg a r R hR).trans_lt hm

/-- The same margin makes the actual contraction factor strictly less than one. -/
theorem contractionRatio_lt_one (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) :
    contractionRatio a r R hR < 1 := by
  change nonlinearBound a r R / ‖linearCoefficient a r‖ < (1 : ℝ)
  exact (div_lt_one (linear_norm_pos a r R hR hm)).mpr hm

/-- One actual projected inverse step. The subtraction of P(r) makes this
definition valid for an arbitrary center; at the retained root P(r)=0. -/
def step (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (y : ℂ) (w : Disk R) : Disk R :=
  ⟨diskProjection R ((y - value a r - nonlinearPart a r w) / linearCoefficient a r),
    norm_diskProjection_le R hR _⟩

/-- The constructed step is a contraction for every complex reading y. -/
theorem step_contracting (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ) :
    ContractingWith (contractionRatio a r R hR) (step a r R hR y) := by
  refine ⟨contractionRatio_lt_one a r R hR hm, LipschitzWith.of_dist_le_mul ?_⟩
  intro w v
  change dist (diskProjection R ((y - value a r - nonlinearPart a r w) /
      linearCoefficient a r)) (diskProjection R ((y - value a r - nonlinearPart a r v) /
      linearCoefficient a r)) ≤
    (nonlinearBound a r R / ‖linearCoefficient a r‖) * dist (w : ℂ) (v : ℂ)
  simp only [dist_eq_norm]
  have hid : (y - value a r - nonlinearPart a r w) / linearCoefficient a r -
      (y - value a r - nonlinearPart a r v) / linearCoefficient a r =
      (nonlinearPart a r v - nonlinearPart a r w) / linearCoefficient a r := by ring
  calc
    _ ≤ ‖(y - value a r - nonlinearPart a r w) / linearCoefficient a r -
        (y - value a r - nonlinearPart a r v) / linearCoefficient a r‖ :=
      diskProjection_nonexpansive R hR _ _
    _ = ‖nonlinearPart a r w - nonlinearPart a r v‖ / ‖linearCoefficient a r‖ := by
      rw [hid, norm_div, norm_sub_rev]
    _ ≤ (nonlinearBound a r R * ‖(w : ℂ) - (v : ℂ)‖) / ‖linearCoefficient a r‖ :=
      div_le_div_of_nonneg_right (nonlinearPart_sub_le a r w v R hR w.property v.property)
        (norm_nonneg _)
    _ = _ := by ring

/-- A noise-free reading fixes its actual source displacement. -/
theorem step_exact (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (w : Disk R) :
    step a r R hR (value a (r + w)) w = w := by
  have ha : linearCoefficient a r ≠ 0 := norm_pos_iff.mp (linear_norm_pos a r R hR hm)
  apply Subtype.ext
  change diskProjection R ((value a (r + w) - value a r - nonlinearPart a r w) /
    linearCoefficient a r) = w
  rw [centered_linear_split]
  have heq : (value a r + linearCoefficient a r * (w : ℂ) + nonlinearPart a r w -
      value a r - nonlinearPart a r w) / linearCoefficient a r = w := by
    field_simp
    ring
  rw [heq]
  exact diskProjection_eq_self R w w.property

/-- Sensitivity of a single step at the true source point. -/
theorem step_noise_at (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖)
    (y : ℂ) (w : Disk R) (ε : ℝ) (he : ‖y - value a (r + w)‖ ≤ ε) :
    dist (step a r R hR y w) w ≤ ε / ‖linearCoefficient a r‖ := by
  have ha : linearCoefficient a r ≠ 0 := norm_pos_iff.mp (linear_norm_pos a r R hR hm)
  change dist (diskProjection R ((y - value a r - nonlinearPart a r w) /
      linearCoefficient a r)) (w : ℂ) ≤ _
  rw [dist_eq_norm]
  have hid : (y - value a r - nonlinearPart a r w) / linearCoefficient a r - (w : ℂ) =
      (y - value a (r + w)) / linearCoefficient a r := by
    rw [centered_linear_split]
    field_simp
    ring
  calc
    _ = ‖diskProjection R ((y - value a r - nonlinearPart a r w) /
        linearCoefficient a r) - diskProjection R w‖ := by
      rw [diskProjection_eq_self R w w.property]
    _ ≤ ‖(y - value a r - nonlinearPart a r w) / linearCoefficient a r - (w : ℂ)‖ :=
      diskProjection_nonexpansive R hR _ _
    _ = ‖y - value a (r + w)‖ / ‖linearCoefficient a r‖ := by rw [hid, norm_div]
    _ ≤ ε / ‖linearCoefficient a r‖ :=
      div_le_div_of_nonneg_right he (norm_nonneg _)

/-- The actual fixed-point decoder, defined for every complex reading. -/
def solution (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ) : Disk R := by
  let : Nonempty (Disk R) := ⟨zeroDisk R hR⟩
  exact (step_contracting a r R hR hm y).fixedPoint (step a r R hR y)

/-- The decoder is a fixed point of its explicitly constructed iteration. -/
theorem solution_fixed (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ) :
    step a r R hR y (solution a r R hR hm y) = solution a r R hR hm y := by
  let : Nonempty (Disk R) := ⟨zeroDisk R hR⟩
  exact (step_contracting a r R hR hm y).fixedPoint_isFixedPt

/-- No other fixed point in the disk can be returned by the same iteration. -/
theorem solution_unique (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ) (w : Disk R)
    (hw : step a r R hR y w = w) : w = solution a r R hR hm y := by
  let : Nonempty (Disk R) := ⟨zeroDisk R hR⟩
  exact (step_contracting a r R hR hm y).fixedPoint_unique hw

/-- On an exact observation the constructed decoder returns its actual source. -/
theorem solution_exact (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (w : Disk R) :
    solution a r R hR hm (value a (r + w)) = w :=
  (solution_unique a r R hR hm (value a (r + w)) w (step_exact a r R hR hm w)).symm

/-- The projected decoder has complex displacement error at most epsilon/margin.
The noisy reading is not assumed to lie in the polynomial image. -/
theorem solution_error (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖)
    (y : ℂ) (w : Disk R) (ε : ℝ) (he : ‖y - value a (r + w)‖ ≤ ε) :
    ‖(solution a r R hR hm y : ℂ) - w‖ ≤
      ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) := by
  have hc := step_contracting a r R hR hm y
  have hres := step_noise_at a r R hR hm y w ε he
  have hd := hc.dist_le_of_fixedPoint w (solution_fixed a r R hR hm y)
  have ha := linear_norm_pos a r R hR hm
  have hmpos : 0 < ‖linearCoefficient a r‖ - nonlinearBound a r R := sub_pos.mpr hm
  have hratio : 0 < 1 - nonlinearBound a r R / ‖linearCoefficient a r‖ := by
    exact sub_pos.mpr ((div_lt_one ha).mpr hm)
  change dist w (solution a r R hR hm y) ≤
    dist w (step a r R hR y w) /
      (1 - nonlinearBound a r R / ‖linearCoefficient a r‖) at hd
  rw [dist_comm w (step a r R hR y w)] at hd
  have hb := hd.trans (div_le_div_of_nonneg_right hres hratio.le)
  change dist (w : ℂ) (solution a r R hR hm y : ℂ) ≤ _ at hb
  rw [dist_eq_norm, norm_sub_rev] at hb
  convert hb using 1
  field_simp

/-- The finite iterates start at the zero displacement and use only the actual step. -/
def iterate (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (y : ℂ) (n : ℕ) : Disk R := (step a r R hR y)^[n] (zeroDisk R hR)

/-- One contraction step propagates the current displacement error and adds
the divided observation error. -/
theorem step_error_recurrence (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖)
    (y : ℂ) (z w : Disk R) (ε : ℝ) (he : ‖y - value a (r + w)‖ ≤ ε) :
    dist (step a r R hR y z) w ≤
      (contractionRatio a r R hR : ℝ) * dist z w + ε / ‖linearCoefficient a r‖ := by
  calc
    _ ≤ dist (step a r R hR y z) (step a r R hR y w) +
        dist (step a r R hR y w) w := dist_triangle _ _ _
    _ ≤ _ := add_le_add ((step_contracting a r R hR hm y).dist_le_mul z w)
      (step_noise_at a r R hR hm y w ε he)

/-- Explicit finite-iteration error, including the geometric decay of the
initial displacement and the exact accumulated noise floor. -/
theorem iterate_error_bound (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖)
    (y : ℂ) (w : Disk R) (ε : ℝ) (he : ‖y - value a (r + w)‖ ≤ ε) (n : ℕ) :
    dist (iterate a r R hR y n) w ≤
      (contractionRatio a r R hR : ℝ) ^ n * ‖(w : ℂ)‖ +
      ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) *
        (1 - (contractionRatio a r R hR : ℝ) ^ n) := by
  let q : ℝ := contractionRatio a r R hR
  have hq : 0 ≤ q := (contractionRatio a r R hR).property
  have ha := linear_norm_pos a r R hR hm
  have hmpos : 0 < ‖linearCoefficient a r‖ - nonlinearBound a r R := sub_pos.mpr hm
  have heq : ε / ‖linearCoefficient a r‖ =
      ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) * (1 - q) := by
    change ε / ‖linearCoefficient a r‖ =
      ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) *
        (1 - nonlinearBound a r R / ‖linearCoefficient a r‖)
    field_simp
  change dist (iterate a r R hR y n) w ≤ q ^ n * ‖(w : ℂ)‖ +
    ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) * (1 - q ^ n)
  induction n with
  | zero => simp [iterate, zeroDisk, Subtype.dist_eq, dist_eq_norm]
  | succ n ih =>
      have hit : iterate a r R hR y (n + 1) = step a r R hR y (iterate a r R hR y n) := by
        exact Function.iterate_succ_apply' _ _ _
      rw [hit]
      calc
        _ ≤ q * dist (iterate a r R hR y n) w + ε / ‖linearCoefficient a r‖ :=
          step_error_recurrence a r R hR hm y _ w ε he
        _ ≤ q * (q ^ n * ‖(w : ℂ)‖ +
            ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) * (1 - q ^ n)) +
            ε / ‖linearCoefficient a r‖ := by gcongr
        _ = q ^ (n + 1) * ‖(w : ℂ)‖ +
            ε / (‖linearCoefficient a r‖ - nonlinearBound a r R) * (1 - q ^ (n + 1)) := by
          rw [heq, pow_succ]
          ring

/-- The constructed iterates converge to the same unique noisy decoder. -/
theorem iterate_tendsto_solution (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖) (y : ℂ) :
    Filter.Tendsto (fun n => iterate a r R hR y n) Filter.atTop
      (𝓝 (solution a r R hR hm y)) := by
  let : Nonempty (Disk R) := ⟨zeroDisk R hR⟩
  exact (step_contracting a r R hR hm y).tendsto_iterate_fixedPoint (zeroDisk R hR)

/-- Dividing the actual recovered displacement by the known signed probe
parameter yields a controlled perturbation of the unit direction. -/
theorem solution_direction_error (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖)
    (y u : ℂ) (t ε : ℝ) (hu : ‖u‖ = 1) (ht : t ≠ 0) (htR : |t| ≤ R)
    (he : ‖y - value a (r + (t : ℂ) * u)‖ ≤ ε) :
    ‖(solution a r R hR hm y : ℂ) / (t : ℂ) - u‖ ≤
      ε / ((‖linearCoefficient a r‖ - nonlinearBound a r R) * |t|) := by
  let w : Disk R := ⟨(t : ℂ) * u, by simpa [norm_mul, hu] using htR⟩
  have hw := solution_error a r R hR hm y w ε he
  have htC : (t : ℂ) ≠ 0 := by exact_mod_cast ht
  have hid : (solution a r R hR hm y : ℂ) / (t : ℂ) - u =
      ((solution a r R hR hm y : ℂ) - (t : ℂ) * u) / (t : ℂ) := by
    field_simp
  rw [hid, norm_div, Complex.norm_real, Real.norm_eq_abs]
  calc
    _ ≤ (ε / (‖linearCoefficient a r‖ - nonlinearBound a r R)) / |t| :=
      div_le_div_of_nonneg_right hw (abs_nonneg t)
    _ = _ := by rw [div_div]

/-- Wrapped angular error for the constructed single-reading projected
decoder. This is the epsilon/margin displacement guarantee followed by the
proved sharp normalization theorem, with the signed parameter retained. -/
theorem solution_angular_error (a : Coefficients ℂ) (r : ℂ) (R : ℝ) (hR : 0 ≤ R)
    (hm : nonlinearBound a r R < ‖linearCoefficient a r‖)
    (y u : ℂ) (t ε : ℝ) (hu : ‖u‖ = 1) (ht : t ≠ 0) (htR : |t| ≤ R)
    (he : ‖y - value a (r + (t : ℂ) * u)‖ ≤ ε)
    (hsmall : ε < (‖linearCoefficient a r‖ - nonlinearBound a r R) * |t|) :
    GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.angularDist
      (GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.phase
        ((solution a r R hR hm y : ℂ) / (t : ℂ))) u ≤
      Real.arcsin (ε / ((‖linearCoefficient a r‖ - nonlinearBound a r R) * |t|)) := by
  have hε : 0 ≤ ε := (norm_nonneg _).trans he
  have hden : 0 < (‖linearCoefficient a r‖ - nonlinearBound a r R) * |t| :=
    mul_pos (sub_pos.mpr hm) (abs_pos.mpr ht)
  exact GRWTSK.FunctionsOfAComplexVariable.AngularRecovery.unit_phase_angularDist_le_arcsin
    _ u _ hu (div_nonneg hε hden.le) ((div_lt_one hden).mpr hsmall)
    (solution_direction_error a r R hR hm y u t ε hu ht htR he)

end GRWTSK.FieldTheoryAndPolynomials.QuinticLocalInverse
