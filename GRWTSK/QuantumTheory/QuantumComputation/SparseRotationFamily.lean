/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Algebra.Order.Field.GeomSum
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A finite sum and rounding bound for the family in `SparseRotationFamily.md`.
At each of `r` splits, at most two children of the current tail are charged.
The exact Pauli and support hypotheses giving this scalar envelope are
established in the companion argument. -/

namespace GRWTSK.QuantumComputation.SparseRotationFamily

/-- Two tails of initial magnitude at most 17/1000, shrunk by 1/√2 per
split, fit the stated uniform budget even with one upward tick per drop. -/
theorem rounded_charge_lt (r scale : ℕ) (hscale : 12288 * (r + 1) ≤ scale) :
    (∑ j ∈ Finset.range r, (34 : ℝ) / 1000 * (1 / Real.sqrt 2) ^ (j + 1)) +
      2 * r / scale < 83 / 1000 := by
  let q : ℝ := 1 / Real.sqrt 2
  have hsqrt : (140 : ℝ) / 99 ≤ Real.sqrt 2 := by
    rw [← sq_le_sq₀ (by norm_num) (Real.sqrt_nonneg _), Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have hq_pos : 0 < q := by dsimp [q]; positivity
  have hq : q ≤ 99 / 140 := by
    apply (div_le_iff₀ (show (0 : ℝ) < Real.sqrt 2 by positivity)).mpr
    linarith
  have h₁ : q < 1 := by linarith
  have hgeom : (∑ j ∈ Finset.range r, q ^ j) ≤ (1 - q)⁻¹ := by
    simpa [Nat.Ico_zero_eq_range, one_div] using
      geom_sum_Ico_le_of_lt_one (m := 0) (n := r) hq_pos.le h₁
  have hinv : (1 - q)⁻¹ ≤ 140 / 41 := by
    rw [← one_div, div_le_iff₀ (sub_pos.mpr h₁)]
    linarith
  have hmul := mul_le_mul hq (hgeom.trans hinv)
    (Finset.sum_nonneg fun _ _ => pow_nonneg hq_pos.le _) (by norm_num)
  have hbounds : (12288 : ℝ) * (r + 1) ≤ scale := by exact_mod_cast hscale
  have hpos : (0 : ℝ) < scale := by linarith [Nat.cast_nonneg (α := ℝ) r]
  have hround : (2 : ℝ) * r / scale ≤ 1 / 6144 := by
    rw [div_le_iff₀ hpos]
    linarith
  have hsum : (∑ j ∈ Finset.range r, (34 : ℝ) / 1000 * q ^ (j + 1)) =
      34 / 1000 * (q * ∑ j ∈ Finset.range r, q ^ j) := by
    simp_rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by rw [pow_succ]; ring
  change (∑ j ∈ Finset.range r, (34 : ℝ) / 1000 * q ^ (j + 1)) + 2 * r / scale < _
  rw [hsum]
  linarith

end GRWTSK.QuantumComputation.SparseRotationFamily
