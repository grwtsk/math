/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Complex
import Mathlib.Analysis.Real.Cardinality
import Mathlib.Tactic

/-! # The three-atom filter for sparse Weil probes

One shifted bracket is the unnormalized Laplace transform of three positive
atoms. Multiplying the reflected brackets removes specified quartets. See
`WeilCenteredSparseFrequencyProbes.md`, section on isolating a quartet.
-/
noncomputable section

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.ThreeAtomFilter

/-- The real value `-c` is taken by cosh precisely at the indicated points on
the imaginary axis when `0 < c < 1`. -/
theorem bracket_zero_iff {c : ℝ} (hc : 0 < c) (hc' : c < 1) (z : ℂ) :
    (c : ℂ) + Complex.cosh z = 0 ↔ z.re = 0 ∧ Real.cos z.im = -c := by
  have hcoords : Complex.cosh z =
      (Real.cosh z.re : ℂ) * (Real.cos z.im : ℂ) +
      (Real.sinh z.re : ℂ) * (Real.sin z.im : ℂ) * Complex.I := by
    conv_lhs => rw [← Complex.re_add_im z]
    rw [Complex.cosh_add, Complex.cosh_mul_I, Complex.sinh_mul_I]
    simp only [Complex.ofReal_cosh, Complex.ofReal_cos, Complex.ofReal_sinh,
      Complex.ofReal_sin, mul_assoc]
  rw [hcoords, Complex.ext_iff]
  simp only [Complex.add_re, Complex.add_im, Complex.ofReal_re, Complex.ofReal_im,
    Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im, Complex.zero_re,
    Complex.zero_im, mul_zero, zero_mul, add_zero, zero_add, sub_zero, mul_one]
  constructor
  · rintro ⟨hre, him⟩
    have hx : z.re = 0 := by
      rcases mul_eq_zero.mp him with h | h
      · exact Real.sinh_eq_zero.mp h
      · rcases Real.sin_eq_zero_iff_cos_eq.mp h with hy | hy <;> rw [hy] at hre <;>
          linarith [Real.one_le_cosh z.re]
    exact ⟨hx, by simpa [hx] using (eq_neg_of_add_eq_zero_right hre)⟩
  · rintro ⟨hx, hy⟩
    simp [hx, hy]

/-- The three exponential summands are the Laplace readings at displacements
`-h`, `0`, and `h`, with the corresponding real exponential tilts. -/
theorem tilted_bracket_atoms (c h d : ℝ) (z : ℂ) :
    (c : ℂ) + Complex.cosh ((h : ℂ) * (z - d)) =
      (Real.exp (h * d) / 2 : ℝ) * Complex.exp (-(h : ℂ) * z) + c +
        (Real.exp (-(h * d)) / 2 : ℝ) * Complex.exp ((h : ℂ) * z) := by
  rw [Complex.cosh, mul_sub, neg_sub]
  simp only [sub_eq_add_neg, Complex.exp_add, Complex.ofReal_div, Complex.ofReal_exp,
    Complex.ofReal_neg, Complex.ofReal_mul, Complex.ofReal_ofNat, neg_mul]
  ring

/-- Normalized product of the two reflected three-atom transforms. -/
def pairedFactor (c h d : ℝ) (z : ℂ) : ℂ :=
  ((c + Complex.cosh ((h : ℂ) * (z - d))) * (c + Complex.cosh ((h : ℂ) * (z + d)))) /
    ((c + Real.cosh (h * d) : ℝ) : ℂ) ^ 2

private theorem normalizer_ne_zero {c : ℝ} (hc : 0 < c) (h d : ℝ) :
    ((c + Real.cosh (h * d) : ℝ) : ℂ) ≠ 0 := by
  exact_mod_cast (show 0 < c + Real.cosh (h * d) by linarith [Real.one_le_cosh (h*d)]).ne'

/-- The reflected product has mass one. -/
@[simp] theorem pairedFactor_zero {c : ℝ} (hc : 0 < c) (h d : ℝ) :
    pairedFactor c h d 0 = 1 := by
  have hden := pow_ne_zero 2 (normalizer_ne_zero hc h d)
  apply (div_eq_iff hden).2
  simp [pow_two, Complex.ofReal_cosh, mul_neg]

/-- Reflection of the argument exchanges the two atom transforms. -/
@[simp] theorem pairedFactor_neg (c h d : ℝ) (z : ℂ) :
    pairedFactor c h d (-z) = pairedFactor c h d z := by
  have hminus : -z - (d : ℂ) = -(z + d) := by ring
  have hplus : -z + (d : ℂ) = -(z - d) := by ring
  simp only [pairedFactor, hminus, hplus, mul_neg, Complex.cosh_neg]
  rw [mul_comm ((c : ℂ) + Complex.cosh ((h : ℂ) * (z + d)))]

/-- The factor vanishes exactly on its two chosen vertical lines at the
specified cosine readings. The statement also covers `d = 0`. -/
theorem pairedFactor_eq_zero_iff {c h : ℝ} (hc : 0 < c) (hc' : c < 1) (hh : 0 < h)
    (d : ℝ) (z : ℂ) : pairedFactor c h d z = 0 ↔
      (z.re = d ∨ z.re = -d) ∧ Real.cos (h * z.im) = -c := by
  rw [pairedFactor, div_eq_zero_iff, or_iff_left (pow_ne_zero 2 (normalizer_ne_zero hc h d)),
    mul_eq_zero, bracket_zero_iff hc hc', bracket_zero_iff hc hc']
  simp only [Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
    Complex.add_re, Complex.sub_re, Complex.add_im, Complex.sub_im, zero_mul, sub_zero,
    add_zero, mul_eq_zero, or_iff_right hh.ne', sub_eq_zero, add_eq_zero_iff_eq_neg]
  tauto

/-- On the same vertical line one can tune the step to preserve any other
positive ordinate, even when the two ordinates have rational ratio. -/
theorem exists_separating_step {γ η : ℝ} (hγ : 0 < γ) (hη : 0 < η) (hne : γ ≠ η) :
    ∃ h ∈ Set.Ioo (Real.pi / (2 * γ)) (Real.pi / γ),
      0 < -Real.cos (h * γ) ∧ -Real.cos (h * γ) < 1 ∧
      Real.cos (h * η) ≠ Real.cos (h * γ) := by
  suffices ∃ h ∈ Set.Ioo (Real.pi / (2 * γ)) (Real.pi / γ),
      Real.cos (h * η) ≠ Real.cos (h * γ) by
    obtain ⟨h, hin, hdiff⟩ := this
    have hleft := (div_lt_iff₀ (show 0 < 2 * γ by positivity)).mp hin.1
    have hright := (lt_div_iff₀ hγ).mp hin.2
    have hmid : Real.pi / 2 < h * γ := by linarith only [hleft]
    have hcos := Real.cos_neg_of_pi_div_two_lt_of_lt hmid (by linarith [Real.pi_pos])
    have hlow := Real.cos_lt_cos_of_nonneg_of_le_pi
      (show 0 ≤ h * γ by linarith [Real.pi_pos]) le_rfl hright
    rw [Real.cos_pi] at hlow
    exact ⟨h, hin, by linarith, by linarith, hdiff⟩
  let f := fun n : ℤ => 2 * (n : ℝ) * Real.pi / (γ - η)
  let g := fun n : ℤ => 2 * (n : ℝ) * Real.pi / (γ + η)
  have hcount := (Set.countable_range f).union (Set.countable_range g)
  have hbad (h : ℝ) (heq : Real.cos (h * η) = Real.cos (h * γ)) :
      h ∈ Set.range f ∪ Set.range g := by
    obtain ⟨n, h₁ | h₂⟩ := Real.cos_eq_cos_iff.mp heq
    · left
      refine ⟨n, ((eq_div_iff (sub_ne_zero.mpr hne)).2 ?_).symm⟩
      linarith only [h₁]
    · right
      refine ⟨n, ((eq_div_iff (add_pos hγ hη).ne').2 ?_).symm⟩
      linarith only [h₂]
  by_contra! hnone
  have hc : (Set.Ioo (Real.pi / (2 * γ)) (Real.pi / γ)).Countable :=
    hcount.mono (fun h hh => hbad h (hnone h hh))
  have hlt : Real.pi / (2 * γ) < Real.pi / γ :=
    div_lt_div_of_pos_left Real.pi_pos hγ (by linarith)
  exact hlt.not_ge (Cardinal.Real.Ioo_countable_iff.mp hc)

end GRWTSK.NumberTheory.WeilCenteredArithmetic.ThreeAtomFilter
