/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya
import Mathlib.Topology.MetricSpace.HausdorffDistance
import Mathlib.Tactic

/-!
# Quantitative separation of the four-integer Kakeya regions

The compact encoding is injective but has no height-independent resolution.
This module relates the actual Euclidean Hausdorff distance between ellipses
to the four encoded coordinates and proves the exact minimum separation for
distinct labels of bounded height. The sharp example varies one semiaxis.

The companion explains the resulting reconstruction and signed-readout error
budgets. No arithmetic sign pattern is supplied by the geometric construction.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaSeparation

open FourIntegerKakeya

/-- All four natural coefficients lie in the finite height box. -/
def WithinHeight (H : ℕ) (q : Label) : Prop :=
  q.a ≤ H ∧ q.b ≤ H ∧ q.c ≤ H ∧ q.d ≤ H

private theorem ellipse_nonempty (c : ℂ) (r s : ℝ) : (ellipse c r s).Nonempty := by
  refine ⟨c, ?_⟩
  simp [ellipse]

private theorem near_point {s t : Set ℂ} (hs : IsCompact s) (ht : IsCompact t)
    (hsn : s.Nonempty) (htn : t.Nonempty) {x : ℂ} (hx : x ∈ s) :
    ∃ y ∈ t, dist x y ≤ Metric.hausdorffDist s t := by
  obtain ⟨y, hy, he⟩ := ht.exists_infDist_eq_dist htn x
  refine ⟨y, hy, ?_⟩
  rw [← he]
  exact Metric.infDist_le_hausdorffDist_of_mem hx
    (Metric.hausdorffEDist_ne_top_of_nonempty_of_bounded hsn htn hs.isBounded ht.isBounded)

private theorem max_value_difference {s t : Set ℂ} (hs : IsCompact s) (ht : IsCompact t)
    (f : ℂ → ℝ) (hf : ∀ z w, |f z - f w| ≤ dist z w)
    {u v : ℂ} (hu : u ∈ s) (hv : v ∈ t)
    (hum : ∀ z ∈ s, f z ≤ f u) (hvm : ∀ z ∈ t, f z ≤ f v) :
    |f u - f v| ≤ Metric.hausdorffDist s t := by
  obtain ⟨w, hw, hd⟩ := near_point hs ht ⟨u, hu⟩ ⟨v, hv⟩ hu
  obtain ⟨z, hz, hd'⟩ := near_point ht hs ⟨v, hv⟩ ⟨u, hu⟩ hv
  rw [Metric.hausdorffDist_comm] at hd'
  have hwf := hvm w hw
  have hzf := hum z hz
  have hf1 := (abs_le.mp ((hf u w).trans hd)).2
  have hf2 := (abs_le.mp ((hf v z).trans hd')).2
  exact abs_le.mpr ⟨by linarith, by linarith⟩

private theorem re_difference_le_dist (z w : ℂ) : |z.re - w.re| ≤ dist z w := by
  simpa only [dist_eq_norm, Complex.sub_re] using Complex.abs_re_le_norm (z - w)

private theorem im_difference_le_dist (z w : ℂ) : |z.im - w.im| ≤ dist z w := by
  simpa only [dist_eq_norm, Complex.sub_im] using Complex.abs_im_le_norm (z - w)

/-- Each center coordinate and each positive semiaxis changes by at most
the Hausdorff distance of the actual ellipses. -/
theorem parameter_differences_le_hausdorff {c c' : ℂ} {r s r' s' : ℝ}
    (hr : 0 < r) (hs : 0 < s) (hr' : 0 < r') (hs' : 0 < s') :
    |c.re - c'.re| ≤ Metric.hausdorffDist (ellipse c r s) (ellipse c' r' s') ∧
      |c.im - c'.im| ≤ Metric.hausdorffDist (ellipse c r s) (ellipse c' r' s') ∧
      |r - r'| ≤ Metric.hausdorffDist (ellipse c r s) (ellipse c' r' s') ∧
      |s - s'| ≤ Metric.hausdorffDist (ellipse c r s) (ellipse c' r' s') := by
  have hK := isCompact_ellipse c r s hr hs
  have hK' := isCompact_ellipse c' r' s' hr' hs'
  have hright := max_value_difference hK hK' Complex.re re_difference_le_dist
    (right_mem c r s hr.ne') (right_mem c' r' s' hr'.ne')
    (fun z hz => by simpa using (re_bounds hr hz).2)
    (fun z hz => by simpa using (re_bounds hr' hz).2)
  have hleft := max_value_difference hK hK' (fun z => -z.re)
    (fun z w => by simpa only [neg_sub_neg, abs_sub_comm] using re_difference_le_dist z w)
    (left_mem c r s hr.ne') (left_mem c' r' s' hr'.ne')
    (fun z hz => by simpa using neg_le_neg (re_bounds hr hz).1)
    (fun z hz => by simpa using neg_le_neg (re_bounds hr' hz).1)
  have htop := max_value_difference hK hK' Complex.im im_difference_le_dist
    (top_mem c r s hs.ne') (top_mem c' r' s' hs'.ne')
    (fun z hz => by simpa using (im_bounds hs hz).2)
    (fun z hz => by simpa using (im_bounds hs' hz).2)
  have hbottom := max_value_difference hK hK' (fun z => -z.im)
    (fun z w => by simpa only [neg_sub_neg, abs_sub_comm] using im_difference_le_dist z w)
    (bottom_mem c r s hs.ne') (bottom_mem c' r' s' hs'.ne')
    (fun z hz => by simpa using neg_le_neg (im_bounds hs hz).1)
    (fun z hz => by simpa using neg_le_neg (im_bounds hs' hz).1)
  simp only [Complex.add_re, Complex.sub_re, Complex.ofReal_re] at hright hleft
  simp only [Complex.add_im, Complex.sub_im, Complex.mul_im, Complex.ofReal_re,
    Complex.ofReal_im, Complex.I_re, Complex.I_im, mul_one, mul_zero, add_zero] at htop hbottom
  obtain ⟨hrL, hrU⟩ := abs_le.mp hright
  obtain ⟨hlL, hlU⟩ := abs_le.mp hleft
  obtain ⟨htL, htU⟩ := abs_le.mp htop
  obtain ⟨hbL, hbU⟩ := abs_le.mp hbottom
  refine ⟨abs_le.mpr ⟨?_, ?_⟩, abs_le.mpr ⟨?_, ?_⟩,
    abs_le.mpr ⟨?_, ?_⟩, abs_le.mpr ⟨?_, ?_⟩⟩ <;> linarith

/-- Specialization to the encoded four natural coordinates. -/
theorem coordinate_differences_le_hausdorff (q q' : Label) :
    |centerCoord q.a - centerCoord q'.a| ≤ Metric.hausdorffDist (region q) (region q') ∧
      |centerCoord q.b - centerCoord q'.b| ≤ Metric.hausdorffDist (region q) (region q') ∧
      |axisCoord q.c - axisCoord q'.c| ≤ Metric.hausdorffDist (region q) (region q') ∧
      |axisCoord q.d - axisCoord q'.d| ≤ Metric.hausdorffDist (region q) (region q') := by
  simpa [region, center] using parameter_differences_le_hausdorff (c := center q) (c' := center q')
    (axisCoord_pos q.c) (axisCoord_pos q.d) (axisCoord_pos q'.c) (axisCoord_pos q'.d)

theorem centerCoord_sub (m n : ℕ) :
    centerCoord m - centerCoord n =
      ((m : ℝ) - n) / (((m : ℝ) + 1) * ((n : ℝ) + 1)) := by
  unfold centerCoord
  field_simp
  ring

theorem axisCoord_sub (m n : ℕ) :
    axisCoord m - axisCoord n =
      ((n : ℝ) - m) / (((m : ℝ) + 2) * ((n : ℝ) + 2)) := by
  unfold axisCoord
  field_simp
  ring

private theorem nat_abs_difference_ge_one {m n : ℕ} (h : m ≠ n) :
    1 ≤ |(m : ℝ) - n| := by
  rcases lt_or_gt_of_ne h with hmn | hnm
  · have hh : (m : ℝ) + 1 ≤ n := by exact_mod_cast hmn
    rw [abs_of_nonpos (by linarith)]
    linarith
  · have hh : (n : ℝ) + 1 ≤ m := by exact_mod_cast hnm
    rw [abs_of_nonneg (by linarith)]
    linarith

/-- A common sharp separation scale; axis coordinates attain it. -/
def separation (H : ℕ) : ℝ := 1 / (((H : ℝ) + 1) * ((H : ℝ) + 2))

theorem separation_pos (H : ℕ) : 0 < separation H := by
  unfold separation
  positivity

theorem centerCoord_separation {H m n : ℕ} (hm : m ≤ H) (hn : n ≤ H) (hne : m ≠ n) :
    separation H ≤ |centerCoord m - centerCoord n| := by
  have hmH : (m : ℝ) ≤ H := by exact_mod_cast hm
  have hnH : (n : ℝ) ≤ H := by exact_mod_cast hn
  have hden : ((m : ℝ) + 1) * ((n : ℝ) + 1) ≤ ((H : ℝ) + 1) * ((H : ℝ) + 2) := by
    exact mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
  have hnum := nat_abs_difference_ge_one hne
  rw [centerCoord_sub, abs_div, abs_of_pos (by positivity :
    0 < ((m : ℝ) + 1) * ((n : ℝ) + 1))]
  unfold separation
  apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
  nlinarith [mul_nonneg (sub_nonneg.mpr hnum)
    (le_of_lt (by positivity : 0 < ((H : ℝ) + 1) * ((H : ℝ) + 2)))]

theorem axisCoord_separation {H m n : ℕ} (hm : m ≤ H) (hn : n ≤ H) (hne : m ≠ n) :
    separation H ≤ |axisCoord m - axisCoord n| := by
  have hnum : 1 ≤ |(n : ℝ) - m| := nat_abs_difference_ge_one (Ne.symm hne)
  have hden : ((m : ℝ) + 2) * ((n : ℝ) + 2) ≤ ((H : ℝ) + 1) * ((H : ℝ) + 2) := by
    rcases lt_or_gt_of_ne hne with hmn | hnm
    · have hmH : (m : ℝ) + 1 ≤ H := by exact_mod_cast (Nat.succ_le_of_lt (hmn.trans_le hn))
      have hnH : (n : ℝ) ≤ H := by exact_mod_cast hn
      exact mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
    · have hnH : (n : ℝ) + 1 ≤ H := by exact_mod_cast (Nat.succ_le_of_lt (hnm.trans_le hm))
      have hmH : (m : ℝ) ≤ H := by exact_mod_cast hm
      calc
        ((m : ℝ) + 2) * ((n : ℝ) + 2) = ((n : ℝ) + 2) * ((m : ℝ) + 2) := mul_comm _ _
        _ ≤ ((H : ℝ) + 1) * ((H : ℝ) + 2) :=
          mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
  rw [axisCoord_sub, abs_div, abs_of_pos (by positivity :
    0 < ((m : ℝ) + 2) * ((n : ℝ) + 2))]
  unfold separation
  apply (div_le_div_iff₀ (by positivity) (by positivity)).mpr
  nlinarith [mul_nonneg (sub_nonneg.mpr hnum)
    (le_of_lt (by positivity : 0 < ((H : ℝ) + 1) * ((H : ℝ) + 2)))]

/-- The actual ellipses of distinct bounded-height labels are separated at
the reciprocal quadratic scale. -/
theorem region_separation {H : ℕ} {q q' : Label}
    (hq : WithinHeight H q) (hq' : WithinHeight H q') (hne : q ≠ q') :
    separation H ≤ Metric.hausdorffDist (region q) (region q') := by
  obtain ⟨haH, hbH, hcH, hdH⟩ := hq
  obtain ⟨haH', hbH', hcH', hdH'⟩ := hq'
  obtain ⟨haD, hbD, hcD, hdD⟩ := coordinate_differences_le_hausdorff q q'
  by_cases ha : q.a = q'.a
  · by_cases hb : q.b = q'.b
    · by_cases hc : q.c = q'.c
      · have hd : q.d ≠ q'.d := by
          intro hd
          apply hne
          cases q
          cases q'
          simp_all
        exact (axisCoord_separation hdH hdH' hd).trans hdD
      · exact (axisCoord_separation hcH hcH' hc).trans hcD
    · exact (centerCoord_separation hbH hbH' hb).trans hbD
  · exact (centerCoord_separation haH haH' ha).trans haD

private theorem rescale_first_axis {c z : ℂ} {r r' s : ℝ}
    (hr : 0 < r) (hr' : 0 < r') (hz : z ∈ ellipse c r s) :
    ∃ w ∈ ellipse c r' s, dist z w ≤ |r - r'| := by
  let t : ℝ := (r' - r) * (z.re - c.re) / r
  let w : ℂ := z + (t : ℂ)
  have hnorm : (w.re - c.re) / r' = (z.re - c.re) / r := by
    dsimp [w, t]
    field_simp
    ring
  have hw : w ∈ ellipse c r' s := by
    change ((w.re - c.re) / r') ^ 2 + ((w.im - c.im) / s) ^ 2 ≤ 1
    rw [hnorm]
    simpa [w, ellipse] using hz
  have hxy : |z.re - c.re| ≤ r := by
    obtain ⟨hlo, hup⟩ := re_bounds hr hz
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  have ht : |t| ≤ |r - r'| := by
    dsimp [t]
    rw [abs_div, abs_mul, abs_of_pos hr, abs_sub_comm r' r]
    apply (div_le_iff₀ hr).mpr
    exact mul_le_mul_of_nonneg_left hxy (abs_nonneg (r - r'))
  refine ⟨w, hw, ?_⟩
  simpa [w, dist_eq_norm] using ht

/-- Changing only one positive semiaxis has exactly that Hausdorff cost. -/
theorem hausdorff_same_center_second_axis (c : ℂ) {r r' s : ℝ}
    (hr : 0 < r) (hr' : 0 < r') (hs : 0 < s) :
    Metric.hausdorffDist (ellipse c r s) (ellipse c r' s) = |r - r'| := by
  apply le_antisymm
  · apply Metric.hausdorffDist_le_of_mem_dist (abs_nonneg _)
    · intro z hz
      exact rescale_first_axis hr hr' hz
    · intro z hz
      simpa only [abs_sub_comm r' r] using rescale_first_axis hr' hr hz
  · exact (parameter_differences_le_hausdorff hr hs hr' hs).2.2.1

/-- Explicit neighboring labels attain the lower bound. -/
theorem sharp_neighbor_separation (h : ℕ) :
    Metric.hausdorffDist (region ⟨0, 0, h, 0⟩) (region ⟨0, 0, h + 1, 0⟩) =
      separation (h + 1) := by
  change Metric.hausdorffDist
    (ellipse (center ⟨0, 0, h, 0⟩) (axisCoord h) (axisCoord 0))
    (ellipse (center ⟨0, 0, h + 1, 0⟩) (axisCoord (h + 1)) (axisCoord 0)) = _
  have hc : center ⟨0, 0, h + 1, 0⟩ = center ⟨0, 0, h, 0⟩ := rfl
  rw [hc, hausdorff_same_center_second_axis _ (axisCoord_pos _) (axisCoord_pos _) (axisCoord_pos _),
    axisCoord_sub]
  simp only [Nat.cast_add, Nat.cast_one]
  have hp : 0 < ((h : ℝ) + 2) * ((h : ℝ) + 1 + 2) := by positivity
  rw [abs_div, abs_of_pos hp]
  have hn : (h : ℝ) + 1 - h = 1 := by ring
  rw [hn, abs_one]
  unfold separation
  push_cast
  congr 1
  ring

/-- Exact minimum separation, expressed without an arbitrary choice of a
minimizer or a zero convention for an empty family. -/
theorem minimum_separation (H : ℕ) (hH : 1 ≤ H) :
    (∀ q q', WithinHeight H q → WithinHeight H q' → q ≠ q' →
      separation H ≤ Metric.hausdorffDist (region q) (region q')) ∧
    ∃ q q', WithinHeight H q ∧ WithinHeight H q' ∧ q ≠ q' ∧
      Metric.hausdorffDist (region q) (region q') = separation H := by
  refine ⟨fun _ _ => region_separation, ?_⟩
  obtain ⟨h, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : H ≠ 0)
  refine ⟨⟨0, 0, h, 0⟩, ⟨0, 0, h + 1, 0⟩, ?_, ?_, ?_, sharp_neighbor_separation h⟩
  · simp [WithinHeight]
  · simp [WithinHeight]
  · intro he
    have hc := congrArg Label.c he
    simp only at hc
    omega

/-- Recovering a center index has at most quadratic finite-height cost. -/
theorem centerCoord_inverse_bound {H m n : ℕ} (hm : m ≤ H) (hn : n ≤ H) :
    |(m : ℝ) - n| ≤ ((H : ℝ) + 2) ^ 2 * |centerCoord m - centerCoord n| := by
  have hmH : (m : ℝ) ≤ H := by exact_mod_cast hm
  have hnH : (n : ℝ) ≤ H := by exact_mod_cast hn
  have hden : ((m : ℝ) + 1) * ((n : ℝ) + 1) ≤ ((H : ℝ) + 2) ^ 2 := by
    rw [pow_two]
    exact mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
  calc
    |(m : ℝ) - n| = (((m : ℝ) + 1) * ((n : ℝ) + 1)) *
        |centerCoord m - centerCoord n| := by
      rw [centerCoord_sub, abs_div, abs_of_pos (by positivity :
        0 < ((m : ℝ) + 1) * ((n : ℝ) + 1))]
      field_simp
    _ ≤ ((H : ℝ) + 2) ^ 2 * |centerCoord m - centerCoord n| :=
      mul_le_mul_of_nonneg_right hden (abs_nonneg _)

/-- Recovering an axis index has at most quadratic finite-height cost. -/
theorem axisCoord_inverse_bound {H m n : ℕ} (hm : m ≤ H) (hn : n ≤ H) :
    |(m : ℝ) - n| ≤ ((H : ℝ) + 2) ^ 2 * |axisCoord m - axisCoord n| := by
  have hmH : (m : ℝ) ≤ H := by exact_mod_cast hm
  have hnH : (n : ℝ) ≤ H := by exact_mod_cast hn
  have hden : ((m : ℝ) + 2) * ((n : ℝ) + 2) ≤ ((H : ℝ) + 2) ^ 2 := by
    rw [pow_two]
    exact mul_le_mul (by linarith) (by linarith) (by positivity) (by positivity)
  calc
    |(m : ℝ) - n| = (((m : ℝ) + 2) * ((n : ℝ) + 2)) *
        |axisCoord m - axisCoord n| := by
      rw [axisCoord_sub, abs_div, abs_of_pos (by positivity :
        0 < ((m : ℝ) + 2) * ((n : ℝ) + 2)), abs_sub_comm (n : ℝ) (m : ℝ)]
      field_simp
    _ ≤ ((H : ℝ) + 2) ^ 2 * |axisCoord m - axisCoord n| :=
      mul_le_mul_of_nonneg_right hden (abs_nonneg _)

/-- A quantitative inverse for the actual-set encoding on a finite box. -/
theorem region_inverse_bound {H : ℕ} {q q' : Label}
    (hq : WithinHeight H q) (hq' : WithinHeight H q') :
    |(q.a : ℝ) - q'.a| ≤ ((H : ℝ) + 2) ^ 2 * Metric.hausdorffDist (region q) (region q') ∧
      |(q.b : ℝ) - q'.b| ≤ ((H : ℝ) + 2) ^ 2 * Metric.hausdorffDist (region q) (region q') ∧
      |(q.c : ℝ) - q'.c| ≤ ((H : ℝ) + 2) ^ 2 * Metric.hausdorffDist (region q) (region q') ∧
      |(q.d : ℝ) - q'.d| ≤ ((H : ℝ) + 2) ^ 2 * Metric.hausdorffDist (region q) (region q') := by
  obtain ⟨haH, hbH, hcH, hdH⟩ := hq
  obtain ⟨haH', hbH', hcH', hdH'⟩ := hq'
  obtain ⟨haD, hbD, hcD, hdD⟩ := coordinate_differences_le_hausdorff q q'
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact (centerCoord_inverse_bound haH haH').trans
      (mul_le_mul_of_nonneg_left haD (sq_nonneg _))
  · exact (centerCoord_inverse_bound hbH hbH').trans
      (mul_le_mul_of_nonneg_left hbD (sq_nonneg _))
  · exact (axisCoord_inverse_bound hcH hcH').trans
      (mul_le_mul_of_nonneg_left hcD (sq_nonneg _))
  · exact (axisCoord_inverse_bound hdH hdH').trans
      (mul_le_mul_of_nonneg_left hdD (sq_nonneg _))

/-- Resolution below the exact separation scale determines the label. -/
theorem eq_of_hausdorff_lt_separation {H : ℕ} {q q' : Label}
    (hq : WithinHeight H q) (hq' : WithinHeight H q')
    (hd : Metric.hausdorffDist (region q) (region q') < separation H) : q = q' := by
  by_contra hne
  exact (not_lt_of_ge (region_separation hq hq' hne)) hd

end GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaSeparation
