/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.Positivity

/-!
# Distinct Kakeya ellipses indexed by four whole numbers

This is an explicit geometric encoding. It provides a compact ellipse containing
a centered unit segment in every direction. It does not assert that these
ellipses have small Kakeya area, or that their volume decides arithmetic
cancellation or the boundedness of a quadratic orbit.

The accompanying `FourIntegerKakeya.md` records the mathematical argument,
source correspondence, and actual verification scope.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya

open MeasureTheory

/-- A filled axis-aligned ellipse. Positive axes are hypotheses of the
geometric theorems rather than silently imposed by this total definition. -/
def ellipse (c : ℂ) (r s : ℝ) : Set ℂ :=
  {z | ((z.re - c.re) / r) ^ 2 + ((z.im - c.im) / s) ^ 2 ≤ 1}

theorem norm_sq_eq_coordinates (z : ℂ) :
    ‖z‖ ^ 2 = z.re ^ 2 + z.im ^ 2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  ring

theorem isClosed_ellipse (c : ℂ) (r s : ℝ) : IsClosed (ellipse c r s) := by
  exact isClosed_le (by fun_prop) continuous_const

/-- Every disk whose radius is no greater than either semiaxis lies in the
ellipse. Source: comparison of the two nonnegative normalized squares. -/
theorem closedBall_subset_ellipse (c : ℂ) (r s R : ℝ)
    (hR : 0 < R) (hr : R ≤ r) (hs : R ≤ s) :
    Metric.closedBall c R ⊆ ellipse c r s := by
  intro z hz
  rw [Metric.mem_closedBall, dist_eq_norm] at hz
  have hxy : (z.re - c.re) ^ 2 + (z.im - c.im) ^ 2 ≤ R ^ 2 := by
    have := (sq_le_sq₀ (norm_nonneg (z - c)) hR.le).2 hz
    simpa [norm_sq_eq_coordinates, Complex.sub_re, Complex.sub_im] using this
  have hr2 : R ^ 2 ≤ r ^ 2 := pow_le_pow_left₀ hR.le hr 2
  have hs2 : R ^ 2 ≤ s ^ 2 := pow_le_pow_left₀ hR.le hs 2
  have hx := div_le_div_of_nonneg_left (sq_nonneg (z.re - c.re))
    (sq_pos_of_pos hR) hr2
  have hy := div_le_div_of_nonneg_left (sq_nonneg (z.im - c.im))
    (sq_pos_of_pos hR) hs2
  change ((z.re - c.re) / r) ^ 2 + ((z.im - c.im) / s) ^ 2 ≤ 1
  rw [div_pow, div_pow]
  calc
    (z.re - c.re) ^ 2 / r ^ 2 + (z.im - c.im) ^ 2 / s ^ 2
        ≤ (z.re - c.re) ^ 2 / R ^ 2 + (z.im - c.im) ^ 2 / R ^ 2 :=
      add_le_add hx hy
    _ = ((z.re - c.re) ^ 2 + (z.im - c.im) ^ 2) / R ^ 2 :=
      (add_div _ _ _).symm
    _ ≤ 1 := (div_le_one (sq_pos_of_pos hR)).2 hxy

/-- An ellipse lies in every concentric disk whose radius dominates both
positive semiaxes. Source: the same comparison of normalized squares. -/
theorem ellipse_subset_closedBall (c : ℂ) (r s R : ℝ)
    (hr : 0 < r) (hs : 0 < s) (hrR : r ≤ R) (hsR : s ≤ R) :
    ellipse c r s ⊆ Metric.closedBall c R := by
  intro z hz
  have hR : 0 < R := hr.trans_le hrR
  have hr2 : r ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ hr.le hrR 2
  have hs2 : s ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ hs.le hsR 2
  have hx := div_le_div_of_nonneg_left (sq_nonneg (z.re - c.re))
    (sq_pos_of_pos hr) hr2
  have hy := div_le_div_of_nonneg_left (sq_nonneg (z.im - c.im))
    (sq_pos_of_pos hs) hs2
  change ((z.re - c.re) / r) ^ 2 + ((z.im - c.im) / s) ^ 2 ≤ 1 at hz
  rw [div_pow, div_pow] at hz
  have hxy : ((z.re - c.re) ^ 2 + (z.im - c.im) ^ 2) / R ^ 2 ≤ 1 := by
    rw [add_div]
    exact (add_le_add hx hy).trans hz
  have hn : ‖z - c‖ ^ 2 ≤ R ^ 2 := by
    rw [norm_sq_eq_coordinates, Complex.sub_re, Complex.sub_im]
    exact (div_le_one (sq_pos_of_pos hR)).1 hxy
  rw [Metric.mem_closedBall, dist_eq_norm]
  exact (sq_le_sq₀ (norm_nonneg (z - c)) hR.le).1 hn

theorem isCompact_ellipse (c : ℂ) (r s : ℝ) (hr : 0 < r) (hs : 0 < s) :
    IsCompact (ellipse c r s) := by
  exact (isCompact_closedBall c (max r s)).of_isClosed_subset
    (isClosed_ellipse c r s)
    (ellipse_subset_closedBall c r s (max r s) hr hs (le_max_left _ _) (le_max_right _ _))

theorem re_bounds {c z : ℂ} {r s : ℝ} (hr : 0 < r)
    (hz : z ∈ ellipse c r s) : c.re - r ≤ z.re ∧ z.re ≤ c.re + r := by
  have h : ((z.re - c.re) / r) ^ 2 ≤ 1 := by
    have := sq_nonneg ((z.im - c.im) / s)
    exact le_trans (le_add_of_nonneg_right this) hz
  have ha := (sq_le_one_iff_abs_le_one _).1 h
  rw [abs_div, abs_of_pos hr] at ha
  have hb := abs_le.mp ((div_le_one hr).1 ha)
  constructor <;> linarith [hb.1, hb.2]

theorem im_bounds {c z : ℂ} {r s : ℝ} (hs : 0 < s)
    (hz : z ∈ ellipse c r s) : c.im - s ≤ z.im ∧ z.im ≤ c.im + s := by
  have h : ((z.im - c.im) / s) ^ 2 ≤ 1 := by
    have := sq_nonneg ((z.re - c.re) / r)
    exact le_trans (le_add_of_nonneg_left this) hz
  have ha := (sq_le_one_iff_abs_le_one _).1 h
  rw [abs_div, abs_of_pos hs] at ha
  have hb := abs_le.mp ((div_le_one hs).1 ha)
  constructor <;> linarith [hb.1, hb.2]

theorem right_mem (c : ℂ) (r s : ℝ) (hr : r ≠ 0) :
    c + (r : ℂ) ∈ ellipse c r s := by
  simp [ellipse, hr]

theorem left_mem (c : ℂ) (r s : ℝ) (hr : r ≠ 0) :
    c - (r : ℂ) ∈ ellipse c r s := by
  simp [ellipse, hr]

theorem top_mem (c : ℂ) (r s : ℝ) (hs : s ≠ 0) :
    c + (s : ℂ) * Complex.I ∈ ellipse c r s := by
  simp [ellipse, hs]

theorem bottom_mem (c : ℂ) (r s : ℝ) (hs : s ≠ 0) :
    c - (s : ℂ) * Complex.I ∈ ellipse c r s := by
  simp [ellipse, hs]

/-- Equality as subsets of the fixed coordinate plane recovers the center and
both positive semiaxes. Source: the four coordinate extrema. -/
theorem parameters_eq_of_ellipse_eq {c c' : ℂ} {r s r' s' : ℝ}
    (hr : 0 < r) (hs : 0 < s) (hr' : 0 < r') (hs' : 0 < s')
    (h : ellipse c r s = ellipse c' r' s') :
    c = c' ∧ r = r' ∧ s = s' := by
  have hright := (re_bounds hr' (h ▸ right_mem c r s hr.ne')).2
  have hleft := (re_bounds hr' (h ▸ left_mem c r s hr.ne')).1
  have hright' := (re_bounds hr (h.symm ▸ right_mem c' r' s' hr'.ne')).2
  have hleft' := (re_bounds hr (h.symm ▸ left_mem c' r' s' hr'.ne')).1
  have htop := (im_bounds hs' (h ▸ top_mem c r s hs.ne')).2
  have hbottom := (im_bounds hs' (h ▸ bottom_mem c r s hs.ne')).1
  have htop' := (im_bounds hs (h.symm ▸ top_mem c' r' s' hs'.ne')).2
  have hbottom' := (im_bounds hs (h.symm ▸ bottom_mem c' r' s' hs'.ne')).1
  simp only [Complex.add_re, Complex.sub_re, Complex.ofReal_re] at hright hleft hright' hleft'
  simp only [Complex.add_im, Complex.sub_im, Complex.mul_im, Complex.ofReal_re,
    Complex.ofReal_im, Complex.I_re, Complex.I_im, mul_one, mul_zero, add_zero] at htop hbottom htop' hbottom'
  have hcRe : c.re = c'.re := by linarith
  have hcIm : c.im = c'.im := by linarith
  exact ⟨Complex.ext hcRe hcIm, by linarith, by linarith⟩

/-- Four whole numbers with separate center and axis coordinates. -/
structure Label where
  a : ℕ
  b : ℕ
  c : ℕ
  d : ℕ
  deriving DecidableEq

/-- The bounded injective center coordinate. -/
def centerCoord (n : ℕ) : ℝ := (n : ℝ) / ((n : ℝ) + 1)

/-- The bounded injective semiaxis coordinate. -/
def axisCoord (n : ℕ) : ℝ := 2 + 1 / ((n : ℝ) + 2)

def center (q : Label) : ℂ := (centerCoord q.a : ℂ) + (centerCoord q.b : ℂ) * Complex.I

def region (q : Label) : Set ℂ := ellipse (center q) (axisCoord q.c) (axisCoord q.d)

theorem centerCoord_nonneg (n : ℕ) : 0 ≤ centerCoord n := by
  unfold centerCoord
  positivity

theorem centerCoord_lt_one (n : ℕ) : centerCoord n < 1 := by
  unfold centerCoord
  apply (div_lt_one (by positivity : 0 < (n : ℝ) + 1)).2
  linarith

theorem axisCoord_gt_two (n : ℕ) : 2 < axisCoord n := by
  unfold axisCoord
  have : 0 < 1 / ((n : ℝ) + 2) := by positivity
  linarith

theorem axisCoord_pos (n : ℕ) : 0 < axisCoord n := by
  linarith [axisCoord_gt_two n]

theorem axisCoord_le_five_halves (n : ℕ) : axisCoord n ≤ 5 / 2 := by
  have h := one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 2)
    (by linarith [Nat.cast_nonneg (α := ℝ) n] : (2 : ℝ) ≤ (n : ℝ) + 2)
  unfold axisCoord
  linarith

theorem centerCoord_injective : Function.Injective centerCoord := by
  intro m n h
  have hm : (m : ℝ) + 1 ≠ 0 := by positivity
  have hn : (n : ℝ) + 1 ≠ 0 := by positivity
  unfold centerCoord at h
  rw [div_eq_div_iff hm hn] at h
  have : (m : ℝ) = (n : ℝ) := by nlinarith
  exact_mod_cast this

theorem axisCoord_injective : Function.Injective axisCoord := by
  intro m n h
  have hm : (m : ℝ) + 2 ≠ 0 := by positivity
  have hn : (n : ℝ) + 2 ≠ 0 := by positivity
  have he : (1 : ℝ) / ((m : ℝ) + 2) = 1 / ((n : ℝ) + 2) := by
    simpa only [axisCoord, add_right_inj] using h
  rw [div_eq_div_iff hm hn] at he
  have : (m : ℝ) = (n : ℝ) := by linarith
  exact_mod_cast this

/-- Distinct input tuples give distinct actual sets in the fixed plane. -/
theorem region_injective : Function.Injective region := by
  intro q q' h
  obtain ⟨hc, hr, hs⟩ := parameters_eq_of_ellipse_eq
    (axisCoord_pos q.c) (axisCoord_pos q.d)
    (axisCoord_pos q'.c) (axisCoord_pos q'.d) h
  have ha : q.a = q'.a := centerCoord_injective (by
    have := congrArg Complex.re hc
    simpa [center] using this)
  have hb : q.b = q'.b := centerCoord_injective (by
    have := congrArg Complex.im hc
    simpa [center] using this)
  have hc' : q.c = q'.c := axisCoord_injective hr
  have hd : q.d = q'.d := axisCoord_injective hs
  cases q
  cases q'
  simp_all

theorem inner_disk_subset (q : Label) : Metric.closedBall (center q) 2 ⊆ region q := by
  exact closedBall_subset_ellipse _ _ _ _ (by norm_num)
    (axisCoord_gt_two q.c).le (axisCoord_gt_two q.d).le

theorem subset_outer_disk (q : Label) : region q ⊆ Metric.closedBall (center q) (5 / 2) := by
  exact ellipse_subset_closedBall _ _ _ _ (axisCoord_pos q.c) (axisCoord_pos q.d)
    (axisCoord_le_five_halves q.c) (axisCoord_le_five_halves q.d)

theorem isCompact_region (q : Label) : IsCompact (region q) := by
  exact isCompact_ellipse _ _ _ (axisCoord_pos q.c) (axisCoord_pos q.d)

/-- Every oriented unit direction has its full centered unit needle in the
region. This is the precise Kakeya property used here. -/
theorem centered_unit_needle_subset (q : Label) (u : ℂ) (hu : ‖u‖ = 1) :
    FixedFulcrumNeedle.needle (center q) u (1 / 2) ⊆ region q := by
  intro z hz
  apply inner_disk_subset q
  have hs : z ∈ FixedFulcrumNeedle.sweep (center q) (1 / 2) := ⟨u, hu, hz⟩
  rw [FixedFulcrumNeedle.sweep_midpoint] at hs
  exact Metric.closedBall_subset_closedBall (by norm_num : (1 / 2 : ℝ) ≤ 2) hs

/-- Uniform Lebesgue area bound, obtained from a genuine enclosing disk. -/
theorem volume_region_le (q : Label) :
    volume (region q) ≤ ENNReal.ofReal (25 * Real.pi / 4) := by
  calc
    volume (region q) ≤ volume (Metric.closedBall (center q) (5 / 2)) :=
      measure_mono (subset_outer_disk q)
    _ = ENNReal.ofReal (25 * Real.pi / 4) := by
      rw [Complex.volume_closedBall]
      rw [← ENNReal.ofReal_pow (by norm_num : (0 : ℝ) ≤ 5 / 2)]
      rw [← ENNReal.ofReal_coe_nnreal, NNReal.coe_real_pi,
        ← ENNReal.ofReal_mul (by positivity : (0 : ℝ) ≤ (5 / 2) ^ 2)]
      congr 1
      ring

theorem norm_center_le (q : Label) : ‖center q‖ ≤ 3 / 2 := by
  have ha0 := centerCoord_nonneg q.a
  have ha1 := (centerCoord_lt_one q.a).le
  have hb0 := centerCoord_nonneg q.b
  have hb1 := (centerCoord_lt_one q.b).le
  have ha2 : centerCoord q.a ^ 2 ≤ 1 := by nlinarith
  have hb2 : centerCoord q.b ^ 2 ≤ 1 := by nlinarith
  have hn : ‖center q‖ ^ 2 = centerCoord q.a ^ 2 + centerCoord q.b ^ 2 := by
    simp [norm_sq_eq_coordinates, center]
  nlinarith [norm_nonneg (center q)]

/-- All labels share a single compact ambient disk. This convenient enclosing
disk is larger than the rounded-square enclosure of the analytic construction. -/
theorem region_subset_common_disk (q : Label) : region q ⊆ Metric.closedBall (0 : ℂ) 4 := by
  intro z hz
  have hz' := subset_outer_disk q hz
  rw [Metric.mem_closedBall, dist_eq_norm] at hz'
  rw [Metric.mem_closedBall, dist_zero_right]
  calc
    ‖z‖ = ‖(z - center q) + center q‖ := by rw [sub_add_cancel]
    _ ≤ ‖z - center q‖ + ‖center q‖ := norm_add_le _ _
    _ ≤ 4 := by linarith [norm_center_le q]

/-- Closing the union adds no points outside the common compact enclosure. -/
theorem closure_union_subset_common_disk :
    closure (⋃ q : Label, region q) ⊆ Metric.closedBall (0 : ℂ) 4 := by
  exact closure_minimal (Set.iUnion_subset fun q => region_subset_common_disk q)
    Metric.isClosed_closedBall

theorem isCompact_closure_union : IsCompact (closure (⋃ q : Label, region q)) := by
  exact (isCompact_closedBall (0 : ℂ) 4).of_isClosed_subset isClosed_closure
    closure_union_subset_common_disk

/-- A formal uniform bound for the entire closed planar family. The sharper
rounded-square area formula is not part of this declaration. -/
theorem volume_closure_union_le :
    volume (closure (⋃ q : Label, region q)) ≤ ENNReal.ofReal (16 * Real.pi) := by
  calc
    volume (closure (⋃ q : Label, region q)) ≤ volume (Metric.closedBall (0 : ℂ) 4) :=
      measure_mono closure_union_subset_common_disk
    _ = ENNReal.ofReal (16 * Real.pi) := by
      rw [Complex.volume_closedBall]
      rw [← ENNReal.ofReal_pow (by norm_num : (0 : ℝ) ≤ 4)]
      rw [← ENNReal.ofReal_coe_nnreal, NNReal.coe_real_pi,
        ← ENNReal.ofReal_mul (by positivity : (0 : ℝ) ≤ 4 ^ 2)]
      congr 1
      ring

end GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya
