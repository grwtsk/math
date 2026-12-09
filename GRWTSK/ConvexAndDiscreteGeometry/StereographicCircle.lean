/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Signed errors as directions on a complete circle

The stereographic parameter is a signed real error. Its direction lies on
the unit circle, its imaginary part has the same sign, and error negation
is complex conjugation. The reciprocal chart is asserted only away from
its zero denominator. The missing point of the finite chart is included
by a separate continuous periodic loop, whose complete image is proved.

These constructions do not assert that continued-fraction convergents
repeat or close after a finite index. Their arithmetic interpretation and
the distinction between vanishing error and chart infinity are recorded
in `StereographicCircle.md`.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.StereographicCircle

open Complex
open scoped ComplexConjugate

/-- S1. The signed error parameter mapped to a complex unit direction.
Source: the elementary rational parameterization of a circle. -/
def direction (e : ℝ) : ℂ :=
  ⟨(1 - e ^ 2) / (1 + e ^ 2), 2 * e / (1 + e ^ 2)⟩

/-- S2. The finite chart's denominator is strictly positive everywhere. -/
theorem denominator_pos (e : ℝ) : 0 < 1 + e ^ 2 := by positivity

/-- S3. Real coordinate of the exact stereographic direction. -/
@[simp] theorem direction_re (e : ℝ) :
    (direction e).re = (1 - e ^ 2) / (1 + e ^ 2) := rfl

/-- S4. Imaginary coordinate of the exact stereographic direction. -/
@[simp] theorem direction_im (e : ℝ) :
    (direction e).im = 2 * e / (1 + e ^ 2) := rfl

/-- S5. The squared norm is one by a polynomial identity after clearing
the denominator whose nonvanishing was proved in S2. -/
theorem direction_normSq (e : ℝ) : Complex.normSq (direction e) = 1 := by
  rw [Complex.normSq_apply]
  dsimp [direction]
  field_simp [ne_of_gt (denominator_pos e)]
  ring

/-- S6. Every error parameter gives a unit direction. -/
theorem direction_norm (e : ℝ) : ‖direction e‖ = 1 := by
  have h := direction_normSq e
  rw [Complex.normSq_eq_norm_sq] at h
  nlinarith [norm_nonneg (direction e)]

/-- S7. A vanishing error corresponds to the ordinary circle point `1`. -/
@[simp] theorem direction_zero : direction 0 = 1 := by
  apply Complex.ext <;> norm_num [direction]

/-- S8. Reversing the error sign reflects the direction by conjugation. -/
theorem direction_neg_conj (e : ℝ) : direction (-e) = conj (direction e) := by
  apply Complex.ext <;> simp [direction, neg_div]

/-- S9. Positive error gives exactly the upper open semicircle. -/
theorem direction_im_pos_iff (e : ℝ) : 0 < (direction e).im ↔ 0 < e := by
  rw [direction_im, div_pos_iff_of_pos_right (denominator_pos e)]
  constructor <;> intro h <;> linarith

/-- S10. Negative error gives exactly the lower open semicircle. -/
theorem direction_im_neg_iff (e : ℝ) : (direction e).im < 0 ↔ e < 0 := by
  rw [direction_im, div_lt_iff₀ (denominator_pos e)]
  constructor <;> intro h <;> linarith

/-- S11. The imaginary coordinate vanishes precisely at zero error. -/
theorem direction_im_eq_zero_iff (e : ℝ) : (direction e).im = 0 ↔ e = 0 := by
  simp [direction_im, ne_of_gt (denominator_pos e)]

/-- S12. The inverse finite chart has its own strictly positive denominator. -/
theorem one_add_direction_re (e : ℝ) :
    1 + (direction e).re = 2 / (1 + e ^ 2) := by
  rw [direction_re]
  field_simp [ne_of_gt (denominator_pos e)]
  ring

/-- S13. No finite real error parameter represents the omitted point `-1`. -/
theorem direction_ne_neg_one (e : ℝ) : direction e ≠ -1 := by
  have hp : 0 < 1 + (direction e).re := by
    rw [one_add_direction_re]
    exact div_pos (by norm_num) (denominator_pos e)
  intro h
  simp [h] at hp

/-- S14. The ordinary inverse chart recovers every finite error exactly. -/
theorem recover_parameter (e : ℝ) :
    (direction e).im / (1 + (direction e).re) = e := by
  rw [direction_im, one_add_direction_re]
  field_simp [ne_of_gt (denominator_pos e)]

/-- S15. The error-to-direction map is injective. -/
theorem direction_injective : Function.Injective direction := by
  intro e f h
  have hc := congrArg (fun z : ℂ => z.im / (1 + z.re)) h
  simpa only [recover_parameter] using hc

/-- S16. The point `1` occurs exactly at vanishing error. -/
theorem direction_eq_one_iff (e : ℝ) : direction e = 1 ↔ e = 0 := by
  rw [← direction_zero, direction_injective.eq_iff]

/-- S17. The reciprocal projective chart is `1/e` only when `e` is nonzero.
No real value is assigned here to its vanishing denominator. -/
theorem reciprocal_chart (e : ℝ) (he : e ≠ 0) :
    (1 + (direction e).re) / (direction e).im = 1 / e := by
  rw [direction_im, one_add_direction_re]
  field_simp [ne_of_gt (denominator_pos e), he]

/-- S18. The finite stereographic map is continuous at every real error,
including zero, because its actual denominator never vanishes. -/
theorem continuous_direction : Continuous direction := by
  change Continuous (fun e : ℝ => Complex.equivRealProdCLM.symm
    ((1 - e ^ 2) / (1 + e ^ 2), 2 * e / (1 + e ^ 2)))
  apply Complex.equivRealProdCLM.symm.continuous.comp
  have hd : Continuous (fun e : ℝ => 1 + e ^ 2) :=
    continuous_const.add (continuous_id.pow 2)
  have hne : ∀ e : ℝ, 1 + e ^ 2 ≠ 0 := fun e => ne_of_gt (denominator_pos e)
  exact ((continuous_const.sub (continuous_id.pow 2)).div hd hne).prodMk
    ((continuous_const.mul continuous_id).div hd hne)

/-- S19. Every unit circle point other than `-1` is recovered by the exact
inverse chart. The norm equation supplies the required algebraic identity. -/
theorem direction_inverseChart (z : ℂ) (hz : ‖z‖ = 1) (hne : z ≠ -1) :
    direction (z.im / (1 + z.re)) = z := by
  have hs : z.re ^ 2 + z.im ^ 2 = 1 := by
    have h := Complex.normSq_eq_norm_sq z
    rw [hz, one_pow, Complex.normSq_apply] at h
    simpa only [pow_two] using h
  have hd : 1 + z.re ≠ 0 := by
    intro h
    have hr : z.re = -1 := by linarith
    have hi : z.im = 0 := by nlinarith [sq_nonneg z.im]
    apply hne
    apply Complex.ext <;> simp [hr, hi]
  have he : 1 + (z.im / (1 + z.re)) ^ 2 = 2 / (1 + z.re) := by
    field_simp [hd]
    nlinarith [hs]
  apply Complex.ext
  · change (1 - (z.im / (1 + z.re)) ^ 2) /
        (1 + (z.im / (1 + z.re)) ^ 2) = z.re
    rw [he]
    field_simp [hd]
    nlinarith [hs]
  · change (2 * (z.im / (1 + z.re))) /
        (1 + (z.im / (1 + z.re)) ^ 2) = z.im
    rw [he]
    field_simp [hd]

/-- S20. The finite chart together with its omitted point is exactly the
whole unit circle. This is a coverage statement, not closure of convergents. -/
theorem circle_cover : Set.range direction ∪ {(-1 : ℂ)} = {z : ℂ | ‖z‖ = 1} := by
  ext z
  constructor
  · rintro (⟨e, rfl⟩ | h)
    · exact direction_norm e
    · simpa only [Set.mem_singleton_iff] using h ▸ (by norm_num : ‖(-1 : ℂ)‖ = 1)
  · intro hz
    by_cases hne : z = -1
    · exact Or.inr hne
    · exact Or.inl ⟨z.im / (1 + z.re), direction_inverseChart z hz hne⟩

/-- S21. A complete circle traversal, using Mathlib's continuous circle
exponential rather than attempting to close a finite list of convergents. -/
def loop (θ : ℝ) : ℂ := (Circle.exp θ : ℂ)

/-- S22. The complete traversal is continuous through every point. -/
theorem continuous_loop : Continuous loop :=
  continuous_subtype_val.comp Circle.exp.continuous

/-- S23. Every point of the traversal is a unit direction. -/
theorem loop_norm (θ : ℝ) : ‖loop θ‖ = 1 := Circle.norm_coe _

/-- S24. The full traversal closes after `2π`. -/
theorem loop_periodic : Function.Periodic loop (2 * Real.pi) := by
  intro θ
  exact congrArg (fun z : Circle => (z : ℂ)) (Circle.periodic_exp θ)

/-- S25. The traversal starts at the vanishing-error point. -/
@[simp] theorem loop_zero : loop 0 = 1 := by simp [loop]

/-- S26. The traversal includes the finite chart's omitted point at `π`. -/
@[simp] theorem loop_pi : loop Real.pi = -1 := by
  simp [loop, Circle.coe_exp, Complex.exp_pi_mul_I]

/-- S27. At `2π`, the traversal returns exactly to its starting point. -/
@[simp] theorem loop_two_pi : loop (2 * Real.pi) = 1 := by
  simp [loop, Circle.exp_two_pi]

/-- S28. The continuous traversal covers every unit direction. -/
theorem range_loop : Set.range loop = {z : ℂ | ‖z‖ = 1} := by
  ext z
  constructor
  · rintro ⟨θ, rfl⟩
    exact loop_norm θ
  · intro hz
    let w : Circle := ⟨z, mem_sphere_zero_iff_norm.mpr hz⟩
    obtain ⟨θ, hθ⟩ := Circle.exp_surjective w
    exact ⟨θ, congrArg (fun u : Circle => (u : ℂ)) hθ⟩

/-- S29. One closed interval of length `2π` already traverses the whole
circle, including both the vanishing-error point and the finite-chart pole. -/
theorem loop_image_Icc :
    loop '' Set.Icc 0 (2 * Real.pi) = {z : ℂ | ‖z‖ = 1} := by
  rw [← range_loop]
  simpa only [zero_add] using loop_periodic.image_Icc Real.two_pi_pos 0

/-- S30. Away from the omitted point, the trigonometric traversal agrees
with the finite stereographic coordinate `sin θ / (1 + cos θ)`. -/
theorem direction_trigChart (θ : ℝ) (hθ : Real.cos θ ≠ -1) :
    direction (Real.sin θ / (1 + Real.cos θ)) = loop θ := by
  have hne : loop θ ≠ -1 := by
    intro h
    apply hθ
    have hr := congrArg Complex.re h
    simpa [loop, Circle.coe_exp] using hr
  simpa [loop, Circle.coe_exp] using direction_inverseChart (loop θ) (loop_norm θ) hne

end GRWTSK.ConvexAndDiscreteGeometry.StereographicCircle
