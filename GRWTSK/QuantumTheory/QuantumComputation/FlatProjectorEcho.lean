/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.GCongr

/-! Pulling a permutation test back through an injective, flatly parameterized support. -/
namespace GRWTSK.FlatProjectorEcho
open Finset

/-- Equality of full labels singles out the decoded parameter and its clean workspace. -/
theorem pullback_row {V W L : Type*} [Fintype V] [DecidableEq L] [DecidableEq W]
    (labels : V × W ≃ L) (clean : W) (target : L) (phase : V → ℝ) :
    (∑ v, if labels (v, clean) = target then phase v else 0) =
      if (labels.symm target).2 = clean then phase (labels.symm target).1 else 0 := by
  classical
  obtain ⟨⟨a, b⟩, rfl⟩ := labels.surjective target
  by_cases h : clean = b
  · subst b
    simp
  · simp [h, Ne.symm h]

/-- A coherent sum of branches incurs at most the square of its coefficient mass
times the largest error in any folded pair. -/
theorem pair_error {I : Type*} [Fintype I] (a : I → ℝ) (e : I → I → ℝ)
    {δ : ℝ} (herr : ∀ i j, |e i j| ≤ δ) :
    |∑ i, ∑ j, a i * a j * e i j| ≤ (∑ i, |a i|)^2 * δ := by
  calc
    _ ≤ ∑ i, |∑ j, a i * a j * e i j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, ∑ j, |a i * a j * e i j| := by
      apply Finset.sum_le_sum
      intro i _
      exact Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, ∑ j, |a i| * |a j| * δ := by
      gcongr with i hi j hj
      simpa only [abs_mul] using
        (mul_le_mul_of_nonneg_left (herr i j) (mul_nonneg (abs_nonneg _) (abs_nonneg _)))
    _ = _ := by
      simp_rw [← Finset.sum_mul, ← Finset.mul_sum]
      rw [← Finset.sum_mul, sq]

end GRWTSK.FlatProjectorEcho
