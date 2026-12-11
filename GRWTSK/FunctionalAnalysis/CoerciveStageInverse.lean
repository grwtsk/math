/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.CompactResolventConvergence
import Mathlib.Analysis.InnerProductSpace.Positive

/-!
# Actual inverses of bounded semibounded symmetric stages

For a bounded symmetric operator with quadratic lower bound `-B`, every shift
`s > B` is invertible. Its ring inverse is the unique minimizer of the actual
shifted quadratic functional. These facts construct finite-stage resolvents;
they are not assumed through an abstract minimizing map.
-/

noncomputable section

open scoped Topology ComplexInnerProductSpace NNReal

namespace GRWTSK.FunctionalAnalysis.CoerciveStageInverse

open CompactResolventConvergence MonotoneFormFloor

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

private theorem re_inner_swap (x y : E) : (inner ℂ x y).re = (inner ℂ y x).re := by
  simpa only [RCLike.re_eq_complex_re] using (inner_re_symm (𝕜 := ℂ) x y)

/-- The real quadratic form of an actual bounded operator. -/
def quadratic (A : E →L[ℂ] E) (x : E) : ℝ := (inner ℂ x (A x)).re

/-- The bounded stage shifted by a real scalar multiple of the identity. -/
def shifted (A : E →L[ℂ] E) (s : ℝ) : E →L[ℂ] E :=
  A + (s : ℂ) • ContinuousLinearMap.id ℂ E

/-- The actual bounded inverse, once coercivity establishes invertibility. -/
def inverse (A : E →L[ℂ] E) (s : ℝ) : E →L[ℂ] E := Ring.inverse (shifted A s)

theorem continuous_quadratic (A : E →L[ℂ] E) : Continuous (quadratic A) :=
  Complex.continuous_re.comp (continuous_id.inner A.continuous)

@[simp]
theorem quadratic_zero (A : E →L[ℂ] E) : quadratic A 0 = 0 := by
  simp [quadratic]

theorem quadratic_shifted (A : E →L[ℂ] E) (s : ℝ) (x : E) :
    quadratic (shifted A s) x = quadratic A x + s * ‖x‖ ^ 2 := by
  change (inner ℂ x (A x + (s : ℂ) • x)).re = _
  rw [inner_add_right, inner_smul_right, inner_self_eq_norm_sq_to_K]
  change (inner ℂ x (A x) + (s : ℂ) * (‖x‖ : ℂ) ^ 2).re = _
  rw [← Complex.ofReal_pow, ← Complex.ofReal_mul, Complex.add_re, Complex.ofReal_re]
  rfl

theorem shifted_symmetric {A : E →L[ℂ] E} (hA : A.IsSymmetric) (s : ℝ) :
    (shifted A s).IsSymmetric := by
  intro x y
  change inner ℂ (A x + (s : ℂ) • x) y = inner ℂ x (A y + (s : ℂ) • y)
  rw [inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, hA.apply_clm]
  simp

variable [CompleteSpace E]

/-- The real lower quadratic estimate makes the chosen shift an actual unit
in the bounded-operator algebra. -/
theorem shifted_isUnit {A : E →L[ℂ] E} {B s : ℝ} (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) : IsUnit (shifted A s) := by
  let c : ℝ≥0 := ⟨s - B, (sub_pos.mpr hs).le⟩
  apply ContinuousLinearMap.isUnit_of_forall_le_norm_inner_map (shifted A s)
    (c := c) (by exact sub_pos.mpr hs)
  intro x
  have hl : (s - B) * ‖x‖ ^ 2 ≤ quadratic (shifted A s) x := by
    rw [quadratic_shifted]
    linarith [hlower x]
  have hr : quadratic (shifted A s) x ≤ ‖inner ℂ ((shifted A s) x) x‖ := by
    unfold quadratic
    rw [re_inner_swap]
    exact (le_abs_self _).trans (Complex.abs_re_le_norm _)
  calc
    ‖x‖ ^ 2 * (c : ℝ) = (s - B) * ‖x‖ ^ 2 := by change ‖x‖ ^ 2 * (s - B) = _; ring
    _ ≤ quadratic (shifted A s) x := hl
    _ ≤ ‖inner ℂ ((shifted A s) x) x‖ := hr

/-- The inverse solves the shifted equation on every right-hand side. -/
theorem shifted_inverse_apply {A : E →L[ℂ] E} {B s : ℝ} (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h : E) :
    shifted A s (inverse A s h) = h := by
  have he := congrArg (fun T : E →L[ℂ] E => T h)
    (Ring.mul_inverse_cancel (shifted A s) (shifted_isUnit hs hlower))
  simpa only [mul_apply_eq_comp, one_apply_eq_self, inverse] using he

/-- The inverse is also a left inverse of the shifted stage. -/
theorem inverse_shifted_apply {A : E →L[ℂ] E} {B s : ℝ} (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h : E) :
    inverse A s (shifted A s h) = h := by
  have he := congrArg (fun T : E →L[ℂ] E => T h)
    (Ring.inverse_mul_cancel (shifted A s) (shifted_isUnit hs hlower))
  simpa only [mul_apply_eq_comp, one_apply_eq_self, inverse] using he

/-- Inversion preserves the symmetry of these coercive bounded stages. -/
theorem inverse_symmetric {A : E →L[ℂ] E} {B s : ℝ}
    (hA : A.IsSymmetric) (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) :
    (inverse A s).IsSymmetric := by
  intro x y
  have he := shifted_symmetric hA s (inverse A s x) (inverse A s y)
  change inner ℂ (shifted A s (inverse A s x)) (inverse A s y) =
    inner ℂ (inverse A s x) (shifted A s (inverse A s y)) at he
  rw [shifted_inverse_apply hs hlower, shifted_inverse_apply hs hlower] at he
  exact he.symm

/-- Completion of the square for the actual inverse of a symmetric stage. -/
theorem inverse_energy_identity {A : E →L[ℂ] E} {B s : ℝ}
    (hA : A.IsSymmetric) (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h v : E) :
    quadratic A v + resolventPerturbation (𝕜 := ℂ) s h v =
      - (inner ℂ h (inverse A s h)).re +
        quadratic (shifted A s) (v - inverse A s h) := by
  let H := shifted A s
  let u := inverse A s h
  have hHu : H u = h := shifted_inverse_apply hs hlower h
  have hcross : (inner ℂ u (H v)).re = (inner ℂ h v).re := by
    have he : inner ℂ (H u) v = inner ℂ u (H v) :=
      (shifted_symmetric hA s).apply_clm u v
    rw [← he, hHu]
  have hvh : (inner ℂ v h).re = (inner ℂ h v).re := re_inner_swap _ _
  have hexpand : quadratic H (v - u) =
      quadratic H v - 2 * (inner ℂ h v).re + (inner ℂ h u).re := by
    simp only [quadratic, map_sub, inner_sub_left, inner_sub_right, Complex.sub_re]
    rw [hHu, hcross, hvh, re_inner_swap u h]
    ring
  rw [hexpand]
  change quadratic A v + resolventPerturbation (𝕜 := ℂ) s h v =
    -(inner ℂ h u).re + (quadratic (shifted A s) v - 2 * (inner ℂ h v).re +
      (inner ℂ h u).re)
  rw [quadratic_shifted]
  unfold resolventPerturbation
  simp only [RCLike.re_eq_complex_re]
  ring

/-- The shifted inverse is the unique minimizer, with a quantitative gap. -/
theorem inverse_energy_gap {A : E →L[ℂ] E} {B s : ℝ}
    (hA : A.IsSymmetric) (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h v : E) :
    (s - B) * ‖v - inverse A s h‖ ^ 2 ≤
      quadratic A v + resolventPerturbation (𝕜 := ℂ) s h v +
        (inner ℂ h (inverse A s h)).re := by
  rw [inverse_energy_identity hA hs hlower, quadratic_shifted]
  linarith [hlower (v - inverse A s h)]

theorem inverse_energy_value {A : E →L[ℂ] E} {B s : ℝ}
    (hA : A.IsSymmetric) (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h : E) :
    quadratic A (inverse A s h) + resolventPerturbation (𝕜 := ℂ) s h (inverse A s h) =
      -(inner ℂ h (inverse A s h)).re := by
  rw [inverse_energy_identity hA hs hlower]
  simp

/-- Finite-stage minimizers are constructed from the operator inverse. -/
theorem inverse_isUniqueMinimizer {A : E →L[ℂ] E} {B s : ℝ}
    (hA : A.IsSymmetric) (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h : E) :
    IsUniqueMinimizer (fun v => quadratic A v + resolventPerturbation (𝕜 := ℂ) s h v)
      Set.univ (inverse A s h) := by
  refine ⟨Set.mem_univ _, ?_, ?_⟩
  · intro v _
    rw [inverse_energy_value hA hs hlower]
    have hg := inverse_energy_gap hA hs hlower h v
    have hnonneg := mul_nonneg (sub_pos.mpr hs).le (sq_nonneg ‖v - inverse A s h‖)
    linarith
  · intro v _ hv
    rw [inverse_energy_value hA hs hlower] at hv
    have hg := inverse_energy_gap hA hs hlower h v
    have hn : ‖v - inverse A s h‖ ^ 2 ≤ 0 := by
      have hg0 : (s - B) * ‖v - inverse A s h‖ ^ 2 ≤ (s - B) * 0 := by linarith
      exact (mul_le_mul_iff_right₀ (sub_pos.mpr hs)).mp hg0
    have hz : ‖v - inverse A s h‖ = 0 := by nlinarith [norm_nonneg (v - inverse A s h)]
    exact sub_eq_zero.mp (norm_eq_zero.mp hz)

/-- Coercivity gives the quantitative pointwise inverse bound. -/
theorem inverse_norm_bound {A : E →L[ℂ] E} {B s : ℝ} (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) (h : E) :
    ‖inverse A s h‖ ≤ (s - B)⁻¹ * ‖h‖ := by
  let u := inverse A s h
  have hq : quadratic (shifted A s) u = (inner ℂ h u).re := by
    unfold quadratic
    rw [shifted_inverse_apply hs hlower, re_inner_swap]
  have hh : (s - B) * ‖u‖ ^ 2 ≤ ‖h‖ * ‖u‖ := by
    have hl := hlower u
    rw [quadratic_shifted] at hq
    have hc : (inner ℂ h u).re ≤ ‖h‖ * ‖u‖ := by
      simpa only [RCLike.re_eq_complex_re] using (re_inner_le_norm (𝕜 := ℂ) h u)
    linarith
  have hlinear : (s - B) * ‖u‖ ≤ ‖h‖ := by
    by_cases hz : ‖u‖ = 0
    · simp [hz]
    have hp : 0 < ‖u‖ := lt_of_le_of_ne (norm_nonneg u) (Ne.symm hz)
    by_contra! hbad
    have hc := mul_lt_mul_of_pos_right hbad hp
    nlinarith
  have hg := sub_pos.mpr hs
  exact (le_div_iff₀ hg).mpr (by nlinarith [hlinear]) |>.trans_eq (by ring)

/-- Uniform norm control of the actual bounded inverse. -/
theorem inverse_opNorm_bound {A : E →L[ℂ] E} {B s : ℝ} (hs : B < s)
    (hlower : ∀ x, -B * ‖x‖ ^ 2 ≤ quadratic A x) :
    ‖inverse A s‖ ≤ (s - B)⁻¹ :=
  ContinuousLinearMap.opNorm_le_bound _ (inv_nonneg.mpr (sub_pos.mpr hs).le)
    (inverse_norm_bound hs hlower)

end GRWTSK.FunctionalAnalysis.CoerciveStageInverse
