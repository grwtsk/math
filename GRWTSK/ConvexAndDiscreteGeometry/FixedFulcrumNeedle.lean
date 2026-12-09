/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# A unit needle with a fixed fulcrum

The user's clarification identifies the retained center as the needle's
fulcrum. We model the plane by `ℂ`; the fulcrum `c` can remain an arbitrary,
unevaluated complex number. The parameter `a ∈ [0,1]` specifies the position
of the fulcrum along a unit segment.

The sweep is explicitly the union over **all oriented unit directions**.
With the fulcrum fixed, this union is the closed disk of radius
`max a (1-a)`. This is a fixed-pivot geometry identity, not a claim about
moving-pivot needle problems or area minimization. No Kakeya result is used.

Source correspondence, the direct geometric argument, and exact verification
scope are recorded in `FixedFulcrumNeedle.md`.
-/

set_option autoImplicit false

namespace GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle

/-- Position at signed displacement `t` from the retained fulcrum in direction
`u`. Source: the user's fulcrum clarification, implemented as plane translation. -/
def point (c u : ℂ) (t : ℝ) : ℂ := c + (t : ℂ) * u

/-- A unit-parameter segment whose fulcrum occurs at parameter zero. When
`0 ≤ a ≤ 1` and `‖u‖=1`, its endpoint distances from the fulcrum are `a` and `1-a`. -/
def needle (c u : ℂ) (a : ℝ) : Set ℂ :=
  {z | ∃ t ∈ Set.Icc (-a) (1-a), z = point c u t}

/-- The union over every oriented unit direction, with the fulcrum and its
relative position fixed. This definition imposes no motion or minimization claim. -/
def sweep (c : ℂ) (a : ℝ) : Set ℂ :=
  {z | ∃ u : ℂ, ‖u‖ = 1 ∧ z ∈ needle c u a}

/-- Parameter zero is the fixed fulcrum, independently of direction.
Source: direct substitution in the derived geometric model. -/
@[simp] theorem point_zero (c u : ℂ) : point c u 0 = c := by
  simp [point]

/-- Reversing both direction and signed displacement preserves the point.
Source: multiplication of the two negative signs. -/
@[simp] theorem point_neg_direction_neg_parameter (c u : ℂ) (t : ℝ) :
    point c (-u) (-t) = point c u t := by
  simp [point]

/-- Exact displacement from the fixed fulcrum.
Source: cancellation of the common translation in `point`. -/
theorem point_sub_fulcrum (c u : ℂ) (t : ℝ) :
    point c u t - c = (t : ℂ) * u := by
  simp [point]

/-- The displacement norm is the signed parameter's absolute value times
the direction norm. Source: multiplicativity of the complex norm. -/
theorem norm_point_sub_fulcrum (c u : ℂ) (t : ℝ) :
    ‖point c u t - c‖ = |t| * ‖u‖ := by
  rw [point_sub_fulcrum, norm_mul, Complex.norm_real, Real.norm_eq_abs]

/-- Unit directions make the parameter's absolute value the exact radial
distance. Source: specialize `norm_point_sub_fulcrum` to norm one. -/
theorem norm_point_sub_fulcrum_unit (c u : ℂ) (t : ℝ) (hu : ‖u‖ = 1) :
    ‖point c u t - c‖ = |t| := by
  rw [norm_point_sub_fulcrum, hu, mul_one]

/-- The fulcrum lies on the needle when its relative position lies in `[0,1]`.
Source: parameter zero belongs to the specified closed interval. -/
theorem fulcrum_mem_needle (c u : ℂ) (a : ℝ) (ha0 : 0 ≤ a) (ha1 : a ≤ 1) :
    c ∈ needle c u a := by
  refine ⟨0, ⟨by linarith, by linarith⟩, ?_⟩
  simp

/-- The sweep contains its fixed fulcrum under the same position hypotheses.
Source: the unit direction `1` supplies one needle containing it. -/
theorem fulcrum_mem_sweep (c : ℂ) (a : ℝ) (ha0 : 0 ≤ a) (ha1 : a ≤ 1) :
    c ∈ sweep c a := by
  exact ⟨1, by simp, fulcrum_mem_needle c 1 a ha0 ha1⟩

/-- Distances on a fixed needle are scaled parameter distances.
Source: subtract the two translated points and use the complex norm law. -/
theorem dist_point_point (c u : ℂ) (s t : ℝ) :
    dist (point c u s) (point c u t) = |s - t| * ‖u‖ := by
  rw [dist_eq_norm]
  have h : point c u s - point c u t = ((s - t : ℝ) : ℂ) * u := by
    simp only [point, Complex.ofReal_sub]
    ring
  rw [h, norm_mul, Complex.norm_real, Real.norm_eq_abs]

/-- The needle's endpoints have distance exactly one in every unit direction.
Source: the parameter interval has length one, independently of `a`. -/
theorem endpoint_dist_eq_one (c u : ℂ) (a : ℝ) (hu : ‖u‖ = 1) :
    dist (point c u (-a)) (point c u (1-a)) = 1 := by
  rw [dist_point_point, hu, mul_one]
  have h : -a - (1-a) = (-1 : ℝ) := by ring
  rw [h]
  norm_num

/-- Exact full-direction sweep for a unit needle with fixed fulcrum.
Source: the derived fixed-pivot geometry model. Forward direction bounds the
signed displacement. Reverse direction normalizes the displacement and uses
whichever side of the fulcrum is longer. Both position hypotheses are retained. -/
theorem sweep_eq_closedBall (c : ℂ) (a : ℝ) (ha0 : 0 ≤ a) (ha1 : a ≤ 1) :
    sweep c a = Metric.closedBall c (max a (1-a)) := by
  ext z
  constructor
  · rintro ⟨u, hu, t, ht, rfl⟩
    rw [Metric.mem_closedBall, dist_eq_norm, norm_point_sub_fulcrum_unit c u t hu]
    apply abs_le.mpr
    constructor
    · have hmax := le_max_left a (1-a)
      linarith [ht.1]
    · exact ht.2.trans (le_max_right a (1-a))
  · intro hz
    rw [Metric.mem_closedBall, dist_eq_norm] at hz
    by_cases hzc : z = c
    · rw [hzc]
      exact fulcrum_mem_sweep c a ha0 ha1
    · let u := NormedSpace.normalize (z - c)
      have hu : ‖u‖ = 1 := NormedSpace.norm_normalize (sub_ne_zero.mpr hzc)
      have hp : z = point c u ‖z - c‖ := by
        dsimp [point, u]
        rw [← Complex.real_smul, NormedSpace.norm_smul_normalize]
        ring
      rcases le_total a (1-a) with hside | hside
      · refine ⟨u, hu, ‖z-c‖, ⟨?_, ?_⟩, hp⟩
        · linarith [norm_nonneg (z-c)]
        · simpa only [max_eq_right hside] using hz
      · refine ⟨-u, ?_, -‖z-c‖, ⟨?_, ?_⟩, ?_⟩
        · simpa only [norm_neg] using hu
        · have hr : ‖z-c‖ ≤ a := by simpa only [max_eq_left hside] using hz
          linarith
        · linarith [norm_nonneg (z-c)]
        · simpa only [point_neg_direction_neg_parameter] using hp

/-- A midpoint fulcrum sweeps the closed disk of radius one half.
Source: specialize the complete all-direction sweep theorem to `a=1/2`. -/
theorem sweep_midpoint (c : ℂ) :
    sweep c (1/2) = Metric.closedBall c (1/2) := by
  convert sweep_eq_closedBall c (1/2) (by norm_num) (by norm_num) using 1
  norm_num

/-- A fulcrum at the first endpoint sweeps the closed unit disk.
Source: specialize the same theorem to `a=0`. -/
theorem sweep_zero (c : ℂ) : sweep c 0 = Metric.closedBall c 1 := by
  simpa using sweep_eq_closedBall c 0 (by norm_num) (by norm_num)

/-- A fulcrum at the second endpoint also sweeps the closed unit disk.
Source: specialize the same theorem to `a=1`; orientations include both signs. -/
theorem sweep_one (c : ℂ) : sweep c 1 = Metric.closedBall c 1 := by
  simpa using sweep_eq_closedBall c 1 (by norm_num) (by norm_num)

end GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle
