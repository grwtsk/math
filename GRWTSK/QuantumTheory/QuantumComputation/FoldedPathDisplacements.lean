/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.Group.End
import Mathlib.Algebra.Group.Equiv.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
import Mathlib.Tactic.Linarith

/-! Pair-displacement reindexing and the exact character cancellation test. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.FoldedPathDisplacements

variable {V W : Type*} [Fintype V] [AddCommGroup V] [AddCommGroup W] [DecidableEq W]

/-- Resolve equality of the two path outputs into a condition on their difference. -/
theorem folded_pairs (A : V →+ W) (s : V → ℤ) (weight : W → ℤ) :
    (∑ x, ∑ y, if A x = A y then weight (A x) * s x * s y else 0) =
      ∑ v, if A v = 0 then ∑ x, weight (A x) * s x * s (x + v) else 0 := by
  classical
  calc
    _ = ∑ x, ∑ v, if A x = A (x + v) then weight (A x) * s x * s (x + v) else 0 := by
      apply Finset.sum_congr rfl
      intro x _
      exact (Equiv.sum_comp (Equiv.addLeft x)
        (fun y => if A x = A y then weight (A x) * s x * s y else 0)).symm
    _ = ∑ x, ∑ v, if A v = 0 then weight (A x) * s x * s (x + v) else 0 := by simp
    _ = _ := by
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro v _
      by_cases hv : A v = 0 <;> simp [hv]

/-- A translation reversing the sign of every summand cancels the whole sum. -/
theorem sum_eq_zero_of_sign_reversal (f : V → ℤ) (w : V)
    (h : ∀ x, f (x + w) = -f x) : (∑ x, f x) = 0 := by
  have ht : (∑ x, f (x + w)) = ∑ x, f x := Equiv.sum_comp (Equiv.addRight w) f
  simp only [h, Finset.sum_neg_distrib] at ht
  linarith

end GRWTSK.QuantumComputation.FoldedPathDisplacements
