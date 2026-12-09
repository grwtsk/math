import GRWTSK.DynamicalSystemsAndErgodicTheory.AxialQuadratic
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# Exact radial escape and Newton trapping certificates

Authors: grwtsk contributors

Direct formalization of finite certificates in Sections 6.1, 10.3 and 12
of `radial_differentiation_across_dimensions.pdf` (7 December 2026).
The consumer is certified classification of individual quadratic parameters
and Newton basin points.  Rational arithmetic is checked by Lean proofs;
there is no numerical-tolerance or finite-survival membership assertion.
-/

namespace GRWTSK.Radial.BoundaryDynamics

noncomputable section

open GRWTSK.Radial.Axial
open Filter

theorem imaginary_unit_orbit_states (n : ℕ) :
    complexOrbit Complex.I n = 0 ∨ complexOrbit Complex.I n = Complex.I ∨
      complexOrbit Complex.I n = -1 + Complex.I ∨
      complexOrbit Complex.I n = -Complex.I := by
  induction n with
  | zero => exact Or.inl rfl
  | succ n ih =>
    rcases ih with h | h | h | h
    · right; left; simp [complexOrbit, h]
    · right; right; left; simp [complexOrbit, h]
    · right; right; right
      rw [complexOrbit, h]
      apply Complex.ext <;> norm_num [pow_two, Complex.mul_re, Complex.mul_im]
    · right; right; left; simp [complexOrbit, h]

theorem imaginary_unit_bounded : ComplexBounded Complex.I := by
  refine ⟨2, fun n => ?_⟩
  rcases imaginary_unit_orbit_states n with h | h | h | h <;>
    rw [h] <;> norm_num [Complex.normSq_apply]

theorem rational_imaginary_seventh_escape :
    7 < Complex.normSq (complexOrbit (ofRealPair 0 (12 / 13)) 7) ∧
      Complex.normSq (complexOrbit (ofRealPair 0 (12 / 13)) 7) < 8 := by
  norm_num [complexOrbit, ofRealPair, Complex.normSq_apply, pow_two,
    Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im]

theorem quadratic_norm_lower (z c : ℂ) :
    ‖z‖ ^ 2 - ‖c‖ ≤ ‖z ^ 2 + c‖ := by
  have ht := norm_sub_le (z ^ 2 + c) c
  simpa [add_sub_cancel_right, norm_pow] using (sub_le_iff_le_add.mpr ht)

theorem escape_linear_growth (c : ℂ) (N : ℕ) (hc : ‖c‖ ≤ 2)
    (hN : 2 < ‖complexOrbit c N‖) (k : ℕ) :
    ‖complexOrbit c N‖ + k * (‖complexOrbit c N‖ - 2) ≤
      ‖complexOrbit c (N + k)‖ := by
  induction k with
  | zero => simp
  | succ k ih =>
    have hd : 0 ≤ ‖complexOrbit c N‖ - 2 := by linarith
    have hr : ‖complexOrbit c N‖ ≤ ‖complexOrbit c (N + k)‖ :=
      le_trans (le_add_of_nonneg_right (mul_nonneg (Nat.cast_nonneg k) hd)) ih
    have hg := quadratic_norm_lower (complexOrbit c (N + k)) c
    have hp := mul_nonneg (norm_nonneg (complexOrbit c (N + k)))
      (show 0 ≤ ‖complexOrbit c (N + k)‖ - 2 by linarith)
    have hstep : ‖complexOrbit c (N + k)‖ + (‖complexOrbit c N‖ - 2) ≤
        ‖complexOrbit c (N + k) ^ 2 + c‖ := by nlinarith
    calc
      _ = (‖complexOrbit c N‖ + (k : ℝ) * (‖complexOrbit c N‖ - 2)) +
          (‖complexOrbit c N‖ - 2) := by push_cast; ring
      _ ≤ ‖complexOrbit c (N + k)‖ + (‖complexOrbit c N‖ - 2) :=
        by linarith
      _ ≤ ‖complexOrbit c (N + (k + 1))‖ := by
        simpa only [Nat.add_succ, complexOrbit] using! hstep

theorem not_complexBounded_of_escape (c : ℂ) (N : ℕ) (hc : ‖c‖ ≤ 2)
    (hN : 2 < ‖complexOrbit c N‖) : ¬ ComplexBounded c := by
  rw [complexBounded_iff_norm_bounded]
  rintro ⟨C, hC⟩
  have hd : 0 < ‖complexOrbit c N‖ - 2 := by linarith
  obtain ⟨k, hk⟩ := exists_nat_gt ((C - ‖complexOrbit c N‖) /
    (‖complexOrbit c N‖ - 2))
  have hk' : C - ‖complexOrbit c N‖ <
      k * (‖complexOrbit c N‖ - 2) := (div_lt_iff₀ hd).mp hk
  have hg := escape_linear_growth c N hc hN k
  have hb := hC (N + k)
  linarith

theorem rational_imaginary_not_bounded :
    ¬ ComplexBounded (ofRealPair 0 (12 / 13)) := by
  apply not_complexBounded_of_escape _ 7
  · have hs : ‖ofRealPair 0 (12 / 13)‖ ^ 2 ≤ (2 : ℝ) ^ 2 := by
      rw [Complex.sq_norm]
      norm_num [ofRealPair, Complex.normSq_apply]
    nlinarith [norm_nonneg (ofRealPair 0 (12 / 13))]
  · have hs := rational_imaginary_seventh_escape.1
    rw [← Complex.sq_norm] at hs
    nlinarith [norm_nonneg (complexOrbit (ofRealPair 0 (12 / 13)) 7)]

def newton (z : ℂ) : ℂ := (2 * z ^ 3 + 1) / (3 * z ^ 2)

theorem newton_error_identity (w : ℂ) (hw : 1 + w ≠ 0) :
    newton (1 + w) - 1 = w ^ 2 * (3 + 2 * w) / (3 * (1 + w) ^ 2) := by
  unfold newton
  field_simp
  ring

theorem newton_error_norm_contraction (w : ℂ) (hw : ‖w‖ ≤ 1 / 4) :
    ‖newton (1 + w) - 1‖ ≤ (14 / 27 : ℝ) * ‖w‖ := by
  have hlo : (3 / 4 : ℝ) ≤ ‖1 + w‖ := by
    have ht := norm_sub_norm_le (1 : ℂ) (-w)
    simp only [norm_one, norm_neg, sub_neg_eq_add] at ht
    linarith
  have hpos : 0 < ‖1 + w‖ := by linarith
  have hnz : 1 + w ≠ 0 := norm_pos_iff.mp hpos
  have hu : ‖(3 : ℂ) + 2 * w‖ ≤ (7 / 2 : ℝ) := by
    have ht := norm_add_le (3 : ℂ) (2 * w)
    norm_num [norm_mul] at ht
    linarith
  rw [newton_error_identity w hnz, norm_div, norm_mul, norm_mul,
    norm_pow, norm_pow]
  norm_num only [Complex.norm_ofNat]
  apply (div_le_iff₀ (by positivity : (0 : ℝ) < 3 * ‖1 + w‖ ^ 2)).mpr
  have hx : 0 ≤ ‖w‖ := norm_nonneg _
  have hy : (9 / 16 : ℝ) ≤ ‖1 + w‖ ^ 2 := by nlinarith
  calc
    ‖w‖ ^ 2 * ‖(3 : ℂ) + 2 * w‖ ≤ ‖w‖ ^ 2 * (7 / 2) :=
      mul_le_mul_of_nonneg_left hu (sq_nonneg _)
    _ ≤ (7 / 8 : ℝ) * ‖w‖ := by nlinarith [mul_nonneg hx (sub_nonneg.mpr hw)]
    _ ≤ (14 / 27 : ℝ) * ‖w‖ * (3 * ‖1 + w‖ ^ 2) := by
      nlinarith [mul_nonneg hx (sub_nonneg.mpr hy)]

def newtonOrbit (z : ℂ) : ℕ → ℂ
  | 0 => z
  | n + 1 => newton (newtonOrbit z n)

theorem newton_geometric_bound (w : ℂ) (hw : ‖w‖ ≤ 1 / 4) (n : ℕ) :
    ‖newtonOrbit (1 + w) n - 1‖ ≤ (14 / 27 : ℝ) ^ n * ‖w‖ ∧
      ‖newtonOrbit (1 + w) n - 1‖ ≤ 1 / 4 := by
  induction n with
  | zero => simpa [newtonOrbit] using And.intro (le_refl ‖w‖) hw
  | succ n ih =>
    have hc := newton_error_norm_contraction (newtonOrbit (1 + w) n - 1) ih.2
    simp only [add_sub_cancel] at hc
    constructor
    · rw [newtonOrbit]
      calc
        _ ≤ (14 / 27 : ℝ) * ‖newtonOrbit (1 + w) n - 1‖ := hc
        _ ≤ (14 / 27 : ℝ) * ((14 / 27 : ℝ) ^ n * ‖w‖) :=
          mul_le_mul_of_nonneg_left ih.1 (by norm_num)
        _ = _ := by rw [pow_succ]; ring
    · rw [newtonOrbit]
      nlinarith [ih.2]

theorem newton_tendsto_one (w : ℂ) (hw : ‖w‖ ≤ 1 / 4) :
    Tendsto (newtonOrbit (1 + w)) atTop (nhds 1) := by
  apply tendsto_iff_norm_sub_tendsto_zero.mpr
  have ht : Tendsto (fun n : ℕ => (14 / 27 : ℝ) ^ n * ‖w‖) atTop (nhds 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one
      (by norm_num : (0 : ℝ) ≤ 14 / 27) (by norm_num : (14 / 27 : ℝ) < 1)).mul_const ‖w‖
  exact squeeze_zero (fun _ => norm_nonneg _)
    (fun n => (newton_geometric_bound w hw n).1) ht

theorem newton_rotation (α z : ℂ) (hα : α ^ 3 = 1) :
    newton (α * z) = α * newton z := by
  have hα0 : α ≠ 0 := by intro h; simp [h] at hα
  by_cases hz : z = 0
  · simp [hz, newton]
  · unfold newton
    field_simp
    linear_combination -hα

theorem newtonOrbit_rotation (α z : ℂ) (hα : α ^ 3 = 1) (n : ℕ) :
    newtonOrbit (α * z) n = α * newtonOrbit z n := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [newtonOrbit, ih, newton_rotation α _ hα]

theorem newton_tendsto_cube_root (α z : ℂ) (hα : α ^ 3 = 1)
    (hz : ‖z - α‖ ≤ 1 / 4) :
    Tendsto (newtonOrbit z) atTop (nhds α) := by
  have hα0 : α ≠ 0 := by intro h; simp [h] at hα
  have hnorm : ‖α‖ = 1 := Complex.norm_eq_one_of_pow_eq_one hα (by decide)
  let w : ℂ := z / α - 1
  have hwform : w = (z - α) / α := by
    dsimp [w]
    field_simp
  have hw : ‖w‖ ≤ 1 / 4 := by simpa [hwform, norm_div, hnorm] using hz
  have hrep : z = α * (1 + w) := by
    dsimp [w]
    field_simp
    ring
  have ht := (newton_tendsto_one w hw).const_mul α
  simpa only [mul_one, ← newtonOrbit_rotation α (1 + w) hα, ← hrep] using ht


end

end GRWTSK.Radial.BoundaryDynamics
