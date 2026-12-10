/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace GRWTSK.QuantumComputation.LogBitWindowConstruction

def paritySign (e : ℕ) : ℤ := if e % 2 = 0 then 1 else -1

def window (L e : ℕ) : ℤ := if e < L then paritySign e else 0

private theorem sign_square (e : ℕ) : paritySign e * paritySign e = 1 := by
  unfold paritySign
  split <;> decide

/-- The full numerator of the parity correlation for an interval of length L. -/
theorem window_agreement_sum (q L : ℕ) :
    ∑ e ∈ Finset.range q, window L e * paritySign e = (min q L : ℕ) := by
  induction q with
  | zero => simp
  | succ q ih =>
    rw [Finset.sum_range_succ, ih]
    by_cases h : q < L
    · have hnext : q + 1 ≤ L := by omega
      simp [window, h, sign_square, Nat.min_eq_left (Nat.le_of_lt h),
        Nat.min_eq_left hnext]
    · have hprev : L ≤ q := by omega
      have hnext : L ≤ q + 1 := by omega
      simp [window, h, Nat.min_eq_right hprev, Nat.min_eq_right hnext]

end GRWTSK.QuantumComputation.LogBitWindowConstruction
