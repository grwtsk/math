/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle
import GRWTSK.FunctionsOfAComplexVariable.AngularRecovery

/-!
# Angular recovery from observed needle positions

The signed parameter and the labels of the two endpoints are retained as data.
The one-point decoder explicitly accounts for error in the pivot; subtracting
the two labeled endpoints cancels the pivot entirely. These statements consume
the actual point function from `FixedFulcrumNeedle` and the wrapped-angle bound
from `AngularRecovery`.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumAngularRecovery

open FixedFulcrumNeedle
open GRWTSK.FunctionsOfAComplexVariable.AngularRecovery

/-- Decode a marked point using the observed pivot and known signed parameter.
Division by `t` retains the sign, so both arms recover the same orientation. -/
def pointDirection (observedPoint observedPivot : ℂ) (t : ℝ) : ℂ :=
  phase ((observedPoint-observedPivot) / (t : ℂ))

/-- Decode the unit orientation from the ordered endpoint difference. -/
def endpointDirection (observedPlus observedMinus : ℂ) : ℂ :=
  phase (observedPlus-observedMinus)

/-- The marked-point decoder is exact on the existing needle parameterization. -/
theorem pointDirection_exact (c u : ℂ) (t : ℝ)
    (hu : ‖u‖ = 1) (ht : t ≠ 0) :
    pointDirection (point c u t) c t = u := by
  rw [pointDirection, point_sub_fulcrum]
  have htC : (t : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr ht
  have h : (t : ℂ)*u/(t : ℂ) = u := by field_simp
  rw [h, phase_of_norm_one u hu]

/-- The errors in point and pivot positions add before division by the
signed radial parameter. -/
theorem point_direction_error (c u zhat chat : ℂ) (t εz εc : ℝ)
    (ht : t ≠ 0) (hz : ‖zhat-point c u t‖ ≤ εz) (hc : ‖chat-c‖ ≤ εc) :
    ‖(zhat-chat)/(t : ℂ)-u‖ ≤ (εz+εc)/|t| := by
  have htC : (t : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr ht
  have heq : (zhat-chat)/(t : ℂ)-u =
      ((zhat-point c u t)-(chat-c))/(t : ℂ) := by
    unfold point
    field_simp
    ring
  rw [heq, norm_div, Complex.norm_real, Real.norm_eq_abs]
  apply div_le_div_of_nonneg_right _ (abs_nonneg t)
  exact (norm_sub_le _ _).trans (add_le_add hz hc)

/-- A noisy point and pivot yield a unit recovered direction when their
combined error is strictly smaller than the radial distance. -/
theorem pointDirection_norm_one (c u zhat chat : ℂ) (t εz εc : ℝ)
    (hu : ‖u‖ = 1) (hεz : 0 ≤ εz) (hεc : 0 ≤ εc)
    (hsmall : εz+εc < |t|)
    (hz : ‖zhat-point c u t‖ ≤ εz) (hc : ‖chat-c‖ ≤ εc) :
    ‖pointDirection zhat chat t‖ = 1 := by
  have htpos : 0 < |t| := lt_of_le_of_lt (add_nonneg hεz hεc) hsmall
  have ht : t ≠ 0 := abs_pos.mp htpos
  apply norm_phase
  apply ne_zero_of_norm_sub_le _ u ((εz+εc)/|t|)
  · rw [hu]
    exact (div_lt_one htpos).2 hsmall
  · exact point_direction_error c u zhat chat t εz εc ht hz hc

/-- Sharp wrapped angular error for a noisy marked point and a noisy pivot. -/
theorem pointDirection_angular_error (c u zhat chat : ℂ) (t εz εc : ℝ)
    (hu : ‖u‖ = 1) (hεz : 0 ≤ εz) (hεc : 0 ≤ εc)
    (hsmall : εz+εc < |t|)
    (hz : ‖zhat-point c u t‖ ≤ εz) (hc : ‖chat-c‖ ≤ εc) :
    angularDist (pointDirection zhat chat t) u ≤
      Real.arcsin ((εz+εc)/|t|) := by
  have htpos : 0 < |t| := lt_of_le_of_lt (add_nonneg hεz hεc) hsmall
  have ht : t ≠ 0 := abs_pos.mp htpos
  apply unit_phase_angularDist_le_arcsin _ u _ hu
  · exact div_nonneg (add_nonneg hεz hεc) htpos.le
  · exact (div_lt_one htpos).2 hsmall
  · exact point_direction_error c u zhat chat t εz εc ht hz hc

/-- Subtracting the actual ordered endpoints of the unit-parameter needle
cancels its pivot and its relative fulcrum position. -/
theorem endpoint_difference (c u : ℂ) (b : ℝ) :
    point c u (1-b)-point c u (-b) = u := by
  simp only [point, Complex.ofReal_sub, Complex.ofReal_one, Complex.ofReal_neg]
  ring

/-- Exact labeled endpoints recover the orientation without knowing the pivot. -/
theorem endpointDirection_exact (c u : ℂ) (b : ℝ) (hu : ‖u‖ = 1) :
    endpointDirection (point c u (1-b)) (point c u (-b)) = u := by
  rw [endpointDirection, endpoint_difference, phase_of_norm_one u hu]

/-- The ordered endpoint difference has error at most the sum of the two
coordinate error bounds. -/
theorem endpoint_direction_error (c u zplus zminus : ℂ) (b εplus εminus : ℝ)
    (hplus : ‖zplus-point c u (1-b)‖ ≤ εplus)
    (hminus : ‖zminus-point c u (-b)‖ ≤ εminus) :
    ‖(zplus-zminus)-u‖ ≤ εplus+εminus := by
  have heq : (zplus-zminus)-u =
      (zplus-point c u (1-b))-(zminus-point c u (-b)) := by
    calc
      (zplus-zminus)-u =
          (zplus-zminus)-(point c u (1-b)-point c u (-b)) := by
        rw [endpoint_difference]
      _ = _ := by ring
  rw [heq]
  exact (norm_sub_le _ _).trans (add_le_add hplus hminus)

/-- Endpoint observations with total error less than the unit length
produce a unit recovered orientation. -/
theorem endpointDirection_norm_one (c u zplus zminus : ℂ) (b εplus εminus : ℝ)
    (hu : ‖u‖ = 1) (hsmall : εplus+εminus < 1)
    (hplus : ‖zplus-point c u (1-b)‖ ≤ εplus)
    (hminus : ‖zminus-point c u (-b)‖ ≤ εminus) :
    ‖endpointDirection zplus zminus‖ = 1 := by
  apply norm_phase
  apply ne_zero_of_norm_sub_le _ u (εplus+εminus)
  · simpa [hu] using hsmall
  · exact endpoint_direction_error c u zplus zminus b εplus εminus hplus hminus

/-- Sharp wrapped angular error for labeled endpoint observations.
The bound contains no pivot or fulcrum-position uncertainty. -/
theorem endpointDirection_angular_error (c u zplus zminus : ℂ) (b εplus εminus : ℝ)
    (hu : ‖u‖ = 1) (hεplus : 0 ≤ εplus) (hεminus : 0 ≤ εminus)
    (hsmall : εplus+εminus < 1)
    (hplus : ‖zplus-point c u (1-b)‖ ≤ εplus)
    (hminus : ‖zminus-point c u (-b)‖ ≤ εminus) :
    angularDist (endpointDirection zplus zminus) u ≤ Real.arcsin (εplus+εminus) := by
  apply unit_phase_angularDist_le_arcsin _ u _ hu
  · exact add_nonneg hεplus hεminus
  · exact hsmall
  · exact endpoint_direction_error c u zplus zminus b εplus εminus hplus hminus

/-- A unit needle always has an arm at least one half in length. -/
theorem longer_arm_ge_half (b : ℝ) : (1/2 : ℝ) ≤ max b (1-b) := by
  have h₁ := le_max_left b (1-b)
  have h₂ := le_max_right b (1-b)
  linarith

/-- With the fulcrum on the needle, neither arm exceeds unit length. -/
theorem longer_arm_le_one (b : ℝ) (hb0 : 0 ≤ b) (hb1 : b ≤ 1) :
    max b (1-b) ≤ 1 := by
  exact max_le hb1 (by linarith)

/-- An endpoint on the longer arm is an admissible signed probe with radial
distance at least one half. This supplies the radius choice in the decoder. -/
theorem exists_longer_arm_parameter (b : ℝ) (hb0 : 0 ≤ b) (hb1 : b ≤ 1) :
    ∃ t ∈ Set.Icc (-b) (1-b), |t| = max b (1-b) ∧ (1/2 : ℝ) ≤ |t| := by
  by_cases hside : b ≤ 1-b
  · refine ⟨1-b, ⟨by linarith, le_rfl⟩, ?_, ?_⟩
    · rw [abs_of_nonneg (by linarith), max_eq_right hside]
    · simpa [max_eq_right hside, abs_of_nonneg (show 0 ≤ 1-b by linarith)] using
        longer_arm_ge_half b
  · have hside' : 1-b ≤ b := (lt_of_not_ge hside).le
    refine ⟨-b, ⟨le_rfl, by linarith⟩, ?_, ?_⟩
    · rw [abs_neg, abs_of_nonneg hb0, max_eq_left hside']
    · simpa [max_eq_left hside', abs_neg, abs_of_nonneg hb0] using longer_arm_ge_half b

/-- A symmetric radius bound places every sample of the exact six-point
derivative stencil on the original unit-parameter needle. -/
theorem sixPoint_parameter_mem_interval (b h s : ℝ) (hh : 0 ≤ h)
    (hspan : 3*h ≤ min b (1-b))
    (hs : s ∈ ({h, -h, 2*h, -(2*h), 3*h, -(3*h)} : Finset ℝ)) :
    s ∈ Set.Icc (-b) (1-b) := by
  have hleft : 3*h ≤ b := hspan.trans (min_le_left _ _)
  have hright : 3*h ≤ 1-b := hspan.trans (min_le_right _ _)
  simp only [Finset.mem_insert, Finset.mem_singleton] at hs
  rcases hs with rfl | rfl | rfl | rfl | rfl | rfl <;>
    constructor <;> linarith

/-- The stationary six-point readings are actual points of the given needle
when its symmetric stencil fits on the two arms. -/
theorem sixPoint_mem_needle (c u : ℂ) (b h s : ℝ) (hh : 0 ≤ h)
    (hspan : 3*h ≤ min b (1-b))
    (hs : s ∈ ({h, -h, 2*h, -(2*h), 3*h, -(3*h)} : Finset ℝ)) :
    point c u s ∈ needle c u b :=
  ⟨s, sixPoint_parameter_mem_interval b h s hh hspan hs, rfl⟩

end GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumAngularRecovery
