/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.PrimeRootContinuedFraction
import GRWTSK.ConvexAndDiscreteGeometry.StereographicCircle
import GRWTSK.ConvexAndDiscreteGeometry.SignedErrorInterpolation
import GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum

/-!
# Prime-square-root continued fractions on complete fulcrum loops

The actual signed continued-fraction error is the local stereographic
coordinate. Its reciprocal is a projective chart with a pole at error zero.
The entire circle is supplied by an explicit continuous periodic loop; the
continued-fraction samples approach one point of that loop from opposite sides.
An explicitly added affine interpolation crosses that point exactly once
between consecutive samples. The finite convergents themselves never attain it.

The radius is `sqrt p`, so its squared distance from the retained fulcrum records
the original prime. This is a scaled radial construction, not an assertion that
the point belongs to a unit-length needle. See `PrimeRootLoops.md` for the
complete argument, source correspondence, and actual verification scope.
-/

set_option autoImplicit false
noncomputable section

namespace GRWTSK.NumberTheory.PrimeRootLoops

open Filter
open scoped Topology
open PrimeRootContinuedFraction
open GRWTSK.ConvexAndDiscreteGeometry

/-- L1. The prime-root radius is nonnegative. Source: `Real.sqrt_nonneg`. -/
theorem radius_nonneg (p : ℕ) : 0 ≤ root p := Real.sqrt_nonneg _

/-- L2. Primality makes the radius strictly positive. -/
theorem radius_pos (p : ℕ) (hp : p.Prime) : 0 < root p := by
  apply Real.sqrt_pos.2
  exact_mod_cast hp.pos

/-- L3. Squared radius recovers the natural-number index exactly. -/
theorem radius_sq (p : ℕ) : (root p) ^ 2 = (p : ℝ) :=
  Real.sq_sqrt (Nat.cast_nonneg p)

/-- L4. A full angular loop around the same fixed fulcrum. -/
def loop (c : ℂ) (p : ℕ) (θ : ℝ) : ℂ :=
  FixedFulcrumNeedle.point c (StereographicCircle.loop θ) (root p)

/-- L5. The finite error chart on the same circle. -/
def position (c : ℂ) (p : ℕ) (e : ℝ) : ℂ :=
  FixedFulcrumNeedle.point c (StereographicCircle.direction e) (root p)

/-- L6. The image of zero error, where the reciprocal chart has its pole. -/
def vanishingPoint (c : ℂ) (p : ℕ) : ℂ := c + (root p : ℂ)

/-- L7. Sample the circle at the actual continued-fraction signed error. -/
def sample (c : ℂ) (p n : ℕ) : ℂ := position c p (signedError p n)

/-- L8. Exact displacement of an error-chart point from the fulcrum. -/
theorem position_sub (c : ℂ) (p : ℕ) (e : ℝ) :
    position c p e - c = (root p : ℂ) * StereographicCircle.direction e :=
  FixedFulcrumNeedle.point_sub_fulcrum c (StereographicCircle.direction e) (root p)

/-- L9. The vertical displacement preserves the signed error-chart ordinate. -/
theorem position_sub_im (c : ℂ) (p : ℕ) (e : ℝ) :
    (position c p e - c).im = root p * (StereographicCircle.direction e).im := by
  rw [position_sub]
  simp

/-- L10. The real displacement gives the second projective chart coordinate. -/
theorem position_sub_re (c : ℂ) (p : ℕ) (e : ℝ) :
    (position c p e - c).re = root p * (StereographicCircle.direction e).re := by
  rw [position_sub]
  simp

/-- L11. Every finite error-chart point has the prescribed exact radius. -/
theorem position_norm (c : ℂ) (p : ℕ) (e : ℝ) :
    ‖position c p e - c‖ = root p := by
  rw [position_sub, norm_mul, StereographicCircle.direction_norm, mul_one,
    Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (radius_nonneg p)]

/-- L12. Every point of the angular loop has the same radius. -/
theorem loop_norm (c : ℂ) (p : ℕ) (θ : ℝ) :
    ‖loop c p θ - c‖ = root p := by
  rw [loop, FixedFulcrumNeedle.norm_point_sub_fulcrum_unit c
    (StereographicCircle.loop θ) (root p) (StereographicCircle.loop_norm θ),
    abs_of_nonneg (radius_nonneg p)]

/-- L13. Zero error is the projective vanishing point in the plane. -/
theorem position_zero (c : ℂ) (p : ℕ) : position c p 0 = vanishingPoint c p := by
  simp [position, vanishingPoint, FixedFulcrumNeedle.point,
    StereographicCircle.direction_zero]

/-- L14. The vanishing point has no other finite error coordinate. -/
theorem position_eq_vanishing_iff (c : ℂ) (p : ℕ) (hp : p.Prime) (e : ℝ) :
    position c p e = vanishingPoint c p ↔ e = 0 := by
  have hr : (root p : ℂ) ≠ 0 := by
    exact_mod_cast (ne_of_gt (radius_pos p hp))
  constructor
  · intro h
    have hm : (root p : ℂ) * StereographicCircle.direction e = (root p : ℂ) * 1 := by
      simpa [position, vanishingPoint, FixedFulcrumNeedle.point] using h
    exact (StereographicCircle.direction_eq_one_iff e).mp (mul_left_cancel₀ hr hm)
  · rintro rfl
    exact position_zero c p

/-- L15. The finite error chart is continuous through zero error. -/
theorem continuous_position (c : ℂ) (p : ℕ) : Continuous (position c p) := by
  exact continuous_const.add (continuous_const.mul StereographicCircle.continuous_direction)

/-- L16. The angular parameter describes a continuous loop. -/
theorem continuous_loop (c : ℂ) (p : ℕ) : Continuous (loop c p) := by
  exact continuous_const.add (continuous_const.mul StereographicCircle.continuous_loop)

/-- L17. A full angular turn returns to the same point. -/
theorem loop_periodic (c : ℂ) (p : ℕ) : Function.Periodic (loop c p) (2 * Real.pi) := by
  intro θ
  simp only [loop, StereographicCircle.loop_periodic θ]

/-- L18. The start of the angular loop is the vanishing point of the reciprocal chart. -/
theorem loop_zero (c : ℂ) (p : ℕ) : loop c p 0 = vanishingPoint c p := by
  simp [loop, vanishingPoint, FixedFulcrumNeedle.point, StereographicCircle.loop_zero]

/-- L19. The endpoint of one full turn equals the start. -/
theorem loop_two_pi (c : ℂ) (p : ℕ) : loop c p (2 * Real.pi) = vanishingPoint c p := by
  simpa only [zero_add, loop_zero] using loop_periodic c p 0

/-- L20. One complete turn covers the entire circle, including both chart poles. -/
theorem loop_image_Icc (c : ℂ) (p : ℕ) (hp : p.Prime) :
    loop c p '' Set.Icc 0 (2 * Real.pi) = Metric.sphere c (root p) := by
  ext z
  constructor
  · rintro ⟨θ, _, rfl⟩
    rw [Metric.mem_sphere, dist_eq_norm]
    exact loop_norm c p θ
  · intro hz
    have hr := radius_pos p hp
    have hrC : (root p : ℂ) ≠ 0 := by exact_mod_cast (ne_of_gt hr)
    have hn : ‖z - c‖ = root p := by simpa only [Metric.mem_sphere, dist_eq_norm] using hz
    let u : ℂ := (z - c) / (root p : ℂ)
    have hu : ‖u‖ = 1 := by
      simp only [u, norm_div, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hr, hn]
      exact div_self (ne_of_gt hr)
    have huI : u ∈ StereographicCircle.loop '' Set.Icc 0 (2 * Real.pi) := by
      rw [StereographicCircle.loop_image_Icc]
      exact hu
    obtain ⟨θ, hθ, heq⟩ := huI
    refine ⟨θ, hθ, ?_⟩
    dsimp [loop, FixedFulcrumNeedle.point]
    rw [heq]
    dsimp [u]
    field_simp
    ring

/-- L21. Different natural-number indices give disjoint circles about the same fulcrum. -/
theorem loop_ranges_disjoint (c : ℂ) {p q : ℕ} (hpq : p ≠ q) :
    Disjoint (Set.range (loop c p)) (Set.range (loop c q)) := by
  apply Set.disjoint_left.2
  rintro z ⟨θ, hθ⟩ ⟨φ, hφ⟩
  have hr : root p = root q := by
    calc
      root p = ‖z - c‖ := by rw [← hθ, loop_norm]
      _ = root q := by rw [← hφ, loop_norm]
  have hs : (p : ℝ) = (q : ℝ) := by rw [← radius_sq p, ← radius_sq q, hr]
  exact hpq (by exact_mod_cast hs)

/-- L22. Every actual continued-fraction sample lies on one complete traversal. -/
theorem sample_mem_loop (c : ℂ) (p : ℕ) (hp : p.Prime) (n : ℕ) :
    sample c p n ∈ loop c p '' Set.Icc 0 (2 * Real.pi) := by
  rw [loop_image_Icc c p hp, Metric.mem_sphere, dist_eq_norm]
  exact position_norm c p (signedError p n)

/-- L23. The sample sequence converges to the same geometric chart pole. -/
theorem sample_tendsto_vanishingPoint (c : ℂ) (p : ℕ) :
    Tendsto (sample c p) atTop (𝓝 (vanishingPoint c p)) := by
  have h := (continuous_position c p).continuousAt.tendsto.comp (signedError_tendsto_zero p)
  change Tendsto (fun n => position c p (signedError p n)) atTop (𝓝 (vanishingPoint c p))
  simpa only [position_zero, Function.comp_def] using h

/-- L24. No finite prime-root continued-fraction sample is the vanishing point. -/
theorem sample_ne_vanishingPoint (c : ℂ) (p : ℕ) (hp : p.Prime) (n : ℕ) :
    sample c p n ≠ vanishingPoint c p := by
  intro h
  exact signedError_ne_zero p hp n ((position_eq_vanishing_iff c p hp _).mp h)

/-- L25. Consecutive samples lie on opposite sides of the horizontal diameter. -/
theorem sample_im_alternates (c : ℂ) (p : ℕ) (hp : p.Prime) (n : ℕ) :
    (sample c p n - c).im * (sample c p (n+1) - c).im < 0 := by
  have h : (StereographicCircle.direction (signedError p n)).im *
      (StereographicCircle.direction (signedError p (n+1))).im < 0 := by
    rcases mul_neg_iff.mp (signedError_alternates p hp n) with h | h
    · exact mul_neg_of_pos_of_neg
        ((StereographicCircle.direction_im_pos_iff _).mpr h.1)
        ((StereographicCircle.direction_im_neg_iff _).mpr h.2)
    · exact mul_neg_of_neg_of_pos
        ((StereographicCircle.direction_im_neg_iff _).mpr h.1)
        ((StereographicCircle.direction_im_pos_iff _).mpr h.2)
  simp only [sample, position_sub_im]
  have heq : (root p * (StereographicCircle.direction (signedError p n)).im) *
      (root p * (StereographicCircle.direction (signedError p (n+1))).im) =
      (root p)^2 * ((StereographicCircle.direction (signedError p n)).im *
        (StereographicCircle.direction (signedError p (n+1))).im) := by ring
  rw [heq]
  exact mul_neg_of_pos_of_neg (sq_pos_of_pos (radius_pos p hp)) h

/-- L26. The geometric reciprocal coordinate is exactly the reciprocal signed error.
The nonzero-error premise keeps this statement inside the chart's domain. -/
theorem position_reciprocal_chart (c : ℂ) (p : ℕ) (hp : p.Prime) (e : ℝ) (he : e ≠ 0) :
    (root p + (position c p e - c).re) / (position c p e - c).im = e⁻¹ := by
  rw [position_sub_re, position_sub_im]
  have hr := ne_of_gt (radius_pos p hp)
  have hnum : root p + root p * (StereographicCircle.direction e).re =
      root p * (1 + (StereographicCircle.direction e).re) := by ring
  rw [hnum]
  rw [mul_div_mul_left _ _ hr]
  simpa only [one_div] using StereographicCircle.reciprocal_chart e he

/-- L27. The exact zero-crossing parameter between consecutive arithmetic samples. -/
def crossingParameter (p n : ℕ) : ℝ :=
  SignedErrorInterpolation.crossingParameter (signedError p n) (signedError p (n+1))

/-- L28. An explicitly added continuous interpolation of consecutive error samples. -/
def crossingPath (c : ℂ) (p n : ℕ) (t : ℝ) : ℂ :=
  position c p (SignedErrorInterpolation.affine (signedError p n) (signedError p (n+1)) t)

/-- L29. Alternating arithmetic errors put the crossing strictly between the samples. -/
theorem crossingParameter_mem_Ioo (p : ℕ) (hp : p.Prime) (n : ℕ) :
    crossingParameter p n ∈ Set.Ioo 0 1 :=
  SignedErrorInterpolation.crossingParameter_mem_Ioo _ _ (signedError_alternates p hp n)

/-- L30. The interpolation remains continuous at the reciprocal-chart pole. -/
theorem continuous_crossingPath (c : ℂ) (p n : ℕ) : Continuous (crossingPath c p n) :=
  (continuous_position c p).comp (SignedErrorInterpolation.continuous_affine _ _)

/-- L31. The interpolated path starts at the original convergent sample. -/
theorem crossingPath_zero (c : ℂ) (p n : ℕ) : crossingPath c p n 0 = sample c p n := by
  simp only [crossingPath, SignedErrorInterpolation.affine_zero, sample]

/-- L32. The interpolated path ends at the next convergent sample. -/
theorem crossingPath_one (c : ℂ) (p n : ℕ) : crossingPath c p n 1 = sample c p (n+1) := by
  simp only [crossingPath, SignedErrorInterpolation.affine_one, sample]

/-- L33. The interpolation reaches the vanishing point exactly once. -/
theorem crossingPath_eq_vanishing_iff (c : ℂ) (p : ℕ) (hp : p.Prime) (n : ℕ) (t : ℝ) :
    crossingPath c p n t = vanishingPoint c p ↔ t = crossingParameter p n := by
  rw [crossingPath, position_eq_vanishing_iff c p hp]
  exact SignedErrorInterpolation.affine_eq_zero_iff _ _ _ (signedError_alternates p hp n)

/-- L34. Prime-root samples use the same retained quintic fulcrum and exact factorization. -/
theorem retained_root_factorization
    (a : GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic.Coefficients ℚ) (p n : ℕ) :
    Polynomial.aeval
      (sample (GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum.fulcrum a) p n)
      (GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic.polynomial a) =
    ((root p : ℂ) * StereographicCircle.direction (signedError p n)) *
      (GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic.centeredQuartic
        (GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum.complexCoefficients a)
        (GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum.fulcrum a)).eval
      ((root p : ℂ) * StereographicCircle.direction (signedError p n)) :=
  GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum.directional_factorization a
    (StereographicCircle.direction (signedError p n)) (root p)

/-- L35. In the finite stereographic chart, the geometric denominator
vanishes exactly when the arithmetic error does. -/
theorem position_denominator_zero_iff (c : ℂ) (p : ℕ) (hp : p.Prime) (e : ℝ) :
    (position c p e - c).im = 0 ↔ e = 0 := by
  rw [position_sub_im, mul_eq_zero]
  simp only [ne_of_gt (radius_pos p hp), false_or,
    StereographicCircle.direction_im_eq_zero_iff]

/-- L36. The geometric reciprocal coordinate at an actual sample is its
arithmetic reciprocal error; finite nonvanishing is supplied by primality. -/
theorem sample_reciprocal_chart (c : ℂ) (p : ℕ) (hp : p.Prime) (n : ℕ) :
    (root p + (sample c p n - c).re) / (sample c p n - c).im =
      reciprocalError p n :=
  position_reciprocal_chart c p hp (signedError p n) (signedError_ne_zero p hp n)

/-- L37. The actual geometric chart coordinates grow unbounded in magnitude
as the arithmetic samples converge to the finite point of the complete loop. -/
theorem sample_reciprocal_norm_tendsto_atTop (c : ℂ) (p : ℕ) (hp : p.Prime) :
    Tendsto (fun n => ‖(root p + (sample c p n - c).re) /
      (sample c p n - c).im‖) atTop atTop := by
  simpa only [sample_reciprocal_chart c p hp] using reciprocalError_norm_tendsto_atTop p hp

/-- L38. The interpolated geometric denominator has precisely the same
unique zero as the interpolated arithmetic error. -/
theorem crossingPath_denominator_zero_iff (c : ℂ) (p : ℕ) (hp : p.Prime)
    (n : ℕ) (t : ℝ) :
    (crossingPath c p n t - c).im = 0 ↔ t = crossingParameter p n := by
  rw [crossingPath, position_denominator_zero_iff c p hp]
  exact SignedErrorInterpolation.affine_eq_zero_iff _ _ _ (signedError_alternates p hp n)

/-- L39. Actual geometric reciprocal coordinates have opposite signs on
opposite sides of the unique interpolated pole. Both strict inequalities
exclude the pole, so no totalized division-by-zero value is used. -/
theorem crossingPath_reciprocal_alternates (c : ℂ) (p : ℕ) (hp : p.Prime)
    (n : ℕ) (s t : ℝ) (hs : s < crossingParameter p n) (ht : crossingParameter p n < t) :
    ((root p + (crossingPath c p n s - c).re) / (crossingPath c p n s - c).im) *
      ((root p + (crossingPath c p n t - c).re) / (crossingPath c p n t - c).im) < 0 := by
  have hab := signedError_alternates p hp n
  have hs0 : SignedErrorInterpolation.affine (signedError p n) (signedError p (n+1)) s ≠ 0 := by
    intro h
    exact (ne_of_lt hs) ((SignedErrorInterpolation.affine_eq_zero_iff _ _ _ hab).mp h)
  have ht0 : SignedErrorInterpolation.affine (signedError p n) (signedError p (n+1)) t ≠ 0 := by
    intro h
    exact (ne_of_gt ht) ((SignedErrorInterpolation.affine_eq_zero_iff _ _ _ hab).mp h)
  simp only [crossingPath]
  rw [position_reciprocal_chart c p hp _ hs0, position_reciprocal_chart c p hp _ ht0]
  exact SignedErrorInterpolation.reciprocal_mul_neg_across _ _ _ _ hab hs ht

end GRWTSK.NumberTheory.PrimeRootLoops
