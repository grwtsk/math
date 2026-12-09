/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Interpolation through one zero between opposite signed errors

This module formalizes the explicitly added affine interpolation between two
opposite signed errors. The discrete continued-fraction errors need not attain
zero: the interpolating real parameter does so exactly once. Reciprocal-chart
claims retain strict side conditions, and no value at the pole is interpreted
using the field convention `0⁻¹ = 0`.

The construction is motivated by the user's request to connect continued-
fraction sign changes with a projective vanishing point. It is a generic
supplier; actual prime-root continued-fraction errors and their geometric
realization are supplied by separate modules. Exact correspondence and the
ordinary proof are recorded in `SignedErrorInterpolation.md`.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.SignedErrorInterpolation

/-- I1. The affine interpolation from signed value `a` to signed value `b`.
Source: the derived interpolation connecting consecutive nonzero error samples. -/
def affine (a b t : ℝ) : ℝ := (1 - t) * a + t * b

/-- I2. The exact zero parameter of a nonconstant affine interpolation.
Its interior location is proved below under the actual opposite-sign premise. -/
def crossingParameter (a b : ℝ) : ℝ := a / (a - b)

/-- I3. Interpolation begins at the first error sample.
Source: substitute parameter zero into I1. -/
@[simp] theorem affine_zero (a b : ℝ) : affine a b 0 = a := by
  simp [affine]

/-- I4. Interpolation ends at the second error sample.
Source: substitute parameter one into I1. -/
@[simp] theorem affine_one (a b : ℝ) : affine a b 1 = b := by
  simp [affine]

/-- I5. The interpolation has constant slope `b-a`.
Source: expansion and collection of the parameter in I1. -/
theorem affine_eq_sub (a b t : ℝ) : affine a b t = a - (a - b) * t := by
  unfold affine
  ring

/-- I6. The interpolating error is continuous for fixed endpoints.
Source: continuity of addition and multiplication of real functions. -/
theorem continuous_affine (a b : ℝ) : Continuous (affine a b) := by
  unfold affine
  exact ((continuous_const.sub continuous_id).mul continuous_const).add
    (continuous_id.mul continuous_const)

/-- I7. Opposite endpoint signs force a nonzero interpolation slope.
Source: equality of the endpoints would make their product a nonnegative square. -/
theorem sub_ne_zero_of_mul_neg (a b : ℝ) (hab : a * b < 0) : a - b ≠ 0 := by
  intro h
  have heq : a = b := sub_eq_zero.mp h
  subst b
  exact (not_lt_of_ge (mul_self_nonneg a)) hab

/-- I8. Opposite endpoint signs place the zero strictly inside the interpolation
interval. Source: elementary division inequalities in the two sign cases. -/
theorem crossingParameter_mem_Ioo (a b : ℝ) (hab : a * b < 0) :
    crossingParameter a b ∈ Set.Ioo 0 1 := by
  unfold crossingParameter
  rcases mul_neg_iff.mp hab with ⟨ha, hb⟩ | ⟨ha, hb⟩
  · have hd : 0 < a - b := by linarith
    exact ⟨div_pos ha hd, (div_lt_one hd).mpr (by linarith)⟩
  · have hd : a - b < 0 := by linarith
    exact ⟨div_pos_of_neg_of_neg ha hd, (div_lt_one_of_neg hd).mpr (by linarith)⟩

/-- I9. Factoring at the exact crossing parameter exposes its signed distance.
Source: I5 and cancellation of the proved nonzero slope. -/
theorem affine_factor (a b t : ℝ) (hab : a * b < 0) :
    affine a b t = (a - b) * (crossingParameter a b - t) := by
  rw [affine_eq_sub]
  unfold crossingParameter
  field_simp [sub_ne_zero_of_mul_neg a b hab]

/-- I10. The interpolating error vanishes at exactly one real parameter.
Source: I9 and the nonzero slope I7; no discrete error sample is declared zero. -/
theorem affine_eq_zero_iff (a b t : ℝ) (hab : a * b < 0) :
    affine a b t = 0 ↔ t = crossingParameter a b := by
  rw [affine_factor a b t hab]
  simp only [mul_eq_zero, sub_ne_zero_of_mul_neg a b hab, false_or,
    sub_eq_zero]
  exact eq_comm

/-- I11. The exact crossing parameter is an actual zero of the interpolation.
Source: specialize the characterization I10. -/
@[simp] theorem affine_crossingParameter (a b : ℝ) (hab : a * b < 0) :
    affine a b (crossingParameter a b) = 0 :=
  (affine_eq_zero_iff a b (crossingParameter a b) hab).mpr rfl

/-- I12. There is exactly one zero in the open unit parameter interval.
Source: combine interior membership I8 with the global uniqueness I10. -/
theorem existsUnique_zero_in_Ioo (a b : ℝ) (hab : a * b < 0) :
    ∃! t : ℝ, t ∈ Set.Ioo 0 1 ∧ affine a b t = 0 := by
  refine ⟨crossingParameter a b,
    ⟨crossingParameter_mem_Ioo a b hab, affine_crossingParameter a b hab⟩, ?_⟩
  intro t ht
  exact (affine_eq_zero_iff a b t hab).mp ht.2

/-- I13. Before the crossing, the interpolation has the first endpoint's
strict sign. Source: I9; `(a-b)*a = a²-ab` is positive. -/
theorem affine_mul_left_pos (a b t : ℝ) (hab : a * b < 0)
    (ht : t < crossingParameter a b) : 0 < affine a b t * a := by
  have hs : 0 < (a - b) * a := by nlinarith [sq_nonneg a]
  calc
    0 < ((a - b) * a) * (crossingParameter a b - t) :=
      mul_pos hs (sub_pos.mpr ht)
    _ = affine a b t * a := by rw [affine_factor a b t hab]; ring

/-- I14. After the crossing, the interpolation has the second endpoint's
strict sign. Source: I9; `(b-a)*b = b²-ab` is positive. -/
theorem affine_mul_right_pos (a b t : ℝ) (hab : a * b < 0)
    (ht : crossingParameter a b < t) : 0 < affine a b t * b := by
  have hs : 0 < (b - a) * b := by nlinarith [sq_nonneg b]
  calc
    0 < ((b - a) * b) * (t - crossingParameter a b) :=
      mul_pos hs (sub_pos.mpr ht)
    _ = affine a b t * b := by rw [affine_factor a b t hab]; ring

/-- I15. Values on opposite sides of the unique crossing have opposite signs.
Source: factor both values by I9, leaving a positive square and a negative product. -/
theorem affine_mul_neg_across (a b s t : ℝ) (hab : a * b < 0)
    (hs : s < crossingParameter a b) (ht : crossingParameter a b < t) :
    affine a b s * affine a b t < 0 := by
  have hd : 0 < (a - b) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero_of_mul_neg a b hab)
  have hst : (crossingParameter a b - s) * (crossingParameter a b - t) < 0 :=
    mul_neg_of_pos_of_neg (sub_pos.mpr hs) (sub_neg.mpr ht)
  calc
    affine a b s * affine a b t =
        (a - b) ^ 2 *
          ((crossingParameter a b - s) * (crossingParameter a b - t)) := by
      rw [affine_factor a b s hab, affine_factor a b t hab]
      ring
    _ < 0 := mul_neg_of_pos_of_neg hd hst

/-- I16. The reciprocal coordinate before the crossing has the first
endpoint's sign. Its strict premise excludes the denominator-zero parameter. -/
theorem reciprocal_mul_left_pos (a b t : ℝ) (hab : a * b < 0)
    (ht : t < crossingParameter a b) : 0 < (affine a b t)⁻¹ * a := by
  rcases mul_pos_iff.mp (affine_mul_left_pos a b t hab ht) with hpos | hneg
  · exact mul_pos (inv_pos.mpr hpos.1) hpos.2
  · exact mul_pos_of_neg_of_neg (inv_lt_zero.mpr hneg.1) hneg.2

/-- I17. The reciprocal coordinate after the crossing has the second
endpoint's sign. Its strict premise excludes the denominator-zero parameter. -/
theorem reciprocal_mul_right_pos (a b t : ℝ) (hab : a * b < 0)
    (ht : crossingParameter a b < t) : 0 < (affine a b t)⁻¹ * b := by
  rcases mul_pos_iff.mp (affine_mul_right_pos a b t hab ht) with hpos | hneg
  · exact mul_pos (inv_pos.mpr hpos.1) hpos.2
  · exact mul_pos_of_neg_of_neg (inv_lt_zero.mpr hneg.1) hneg.2

/-- I18. Reciprocal coordinates on opposite punctured sides have opposite
signs. Source: inversion preserves the strict sign of the nonzero product I15. -/
theorem reciprocal_mul_neg_across (a b s t : ℝ) (hab : a * b < 0)
    (hs : s < crossingParameter a b) (ht : crossingParameter a b < t) :
    (affine a b s)⁻¹ * (affine a b t)⁻¹ < 0 := by
  rw [← mul_inv]
  exact inv_lt_zero.mpr (affine_mul_neg_across a b s t hab hs ht)

/-- I19. The reciprocal chart is continuous at every parameter other than
the unique crossing. Source: I6, I10, and continuity of inversion away from zero. -/
theorem continuousAt_reciprocal (a b t : ℝ) (hab : a * b < 0)
    (ht : t ≠ crossingParameter a b) :
    ContinuousAt (fun s => (affine a b s)⁻¹) t := by
  apply (continuous_affine a b).continuousAt.inv₀
  exact fun hz => ht ((affine_eq_zero_iff a b t hab).mp hz)

end GRWTSK.ConvexAndDiscreteGeometry.SignedErrorInterpolation
