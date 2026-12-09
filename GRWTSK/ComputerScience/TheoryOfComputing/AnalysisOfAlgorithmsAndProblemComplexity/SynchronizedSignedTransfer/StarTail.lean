/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Lean.Elab.Tactic.Omega
import Mathlib.Tactic.Ring

/-!
# A single scalar truncation defect at the eighth completed block

For a real scalar `q` satisfying `q ^ 2 = 1 / 2`, the first omitted residual is
`q ^ 8 / 2 = 1 / 32`. Later residuals are exact transports of that same defect.
There is only one fresh injection in the recurrence.

This module proves scalar identities and bounds at the displayed block index.
It does not derive a density matrix from a quantum circuit or prove the
trace-distance contraction needed between primitive quantum operations.
-/

namespace GRWTSK.SynchronizedSignedTransfer.StarTail

/-- The scalar is a contraction; no choice of sign is needed for this conclusion. -/
theorem abs_q_le_one {q : ℝ} (hq : q ^ 2 = (1 / 2 : ℝ)) : |q| ≤ 1 := by
  rw [abs_le]
  constructor
  · nlinarith [sq_nonneg (q + 1)]
  · nlinarith [sq_nonneg (q - 1)]

/-- The threshold certificate is exact rational arithmetic. -/
theorem eighth_power_half {q : ℝ} (hq : q ^ 2 = (1 / 2 : ℝ)) :
    q ^ 8 / 2 = (1 / 32 : ℝ) := by
  have hp : q ^ 8 = (q ^ 2) ^ 4 := by ring
  rw [hp, hq]
  norm_num

/-- Repeated multiplication by a scalar of absolute value at most one cannot
increase the absolute value of an already existing residual. -/
theorem abs_power_mul_le {q : ℝ} (hq : |q| ≤ 1) (r : ℝ) (n : ℕ) :
    |q ^ n * r| ≤ |r| := by
  induction n with
  | zero => simp
  | succ n ih =>
    calc
      |q ^ (n + 1) * r| = |q| * |q ^ n * r| := by
        rw [pow_succ]
        rw [show q ^ n * q * r = q * (q ^ n * r) by ring]
        rw [abs_mul]
      _ ≤ 1 * |r| := mul_le_mul hq ih (abs_nonneg _) (by norm_num)
      _ = |r| := one_mul _

/-- Every completed-block tail after the threshold satisfies the same total budget. -/
theorem tail_after_eight {q : ℝ} (hq : q ^ 2 = (1 / 2 : ℝ)) (n : ℕ) :
    |q ^ (8 + n) / 2| ≤ (1 / 32 : ℝ) := by
  have hfactor : q ^ (8 + n) / 2 = q ^ n * (q ^ 8 / 2) := by
    rw [pow_add]
    ring
  rw [hfactor]
  have hb := abs_power_mul_le (abs_q_le_one hq) (q ^ 8 / 2) n
  simpa only [eighth_power_half hq, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 32)]
    using hb

/-- Before the threshold the scalar is retained exactly. At and after the
threshold it is carried as the current signed omitted residual. -/
noncomputable def signedResidual (q : ℝ) (k : ℕ) : ℝ :=
  if k < 8 then 0 else q ^ k / 2

/-- The exact recurrence contains one fresh defect, at step eight, and transports
that defect at all later steps. -/
theorem signedResidual_succ {q : ℝ} (hq : q ^ 2 = (1 / 2 : ℝ)) (k : ℕ) :
    signedResidual q (k + 1) =
      q * signedResidual q k + (if k + 1 = 8 then (1 / 32 : ℝ) else 0) := by
  by_cases hlt : k < 7
  · have hk : k < 8 := by omega
    have hnext : k + 1 < 8 := by omega
    have hne : k + 1 ≠ 8 := by omega
    simp [signedResidual, hk, hnext, hne]
  · by_cases heq : k = 7
    · subst k
      simp [signedResidual, eighth_power_half hq]
    · have hk : ¬ k < 8 := by omega
      have hnext : ¬ k + 1 < 8 := by omega
      have hne : k + 1 ≠ 8 := by omega
      simp only [signedResidual, ite_eq_right hk, ite_eq_right hnext,
        ite_eq_right hne, add_zero]
      rw [pow_succ]
      ring

/-- Every scalar residual in the threshold policy lies within radius `1/32`. -/
theorem signedResidual_bound {q : ℝ} (hq : q ^ 2 = (1 / 2 : ℝ)) (k : ℕ) :
    |signedResidual q k| ≤ (1 / 32 : ℝ) := by
  by_cases hk : k < 8
  · simp [signedResidual, hk]
  · have hrepr : k = 8 + (k - 8) := by omega
    simp only [signedResidual, ite_eq_right hk]
    rw [hrepr]
    exact tail_after_eight hq (k - 8)

end GRWTSK.SynchronizedSignedTransfer.StarTail
