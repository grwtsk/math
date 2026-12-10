/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! Signed Fourier expansion for a pair of bits and the error budget of a
finite frontier in a mixed character computation. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.MixedCharacterFrontier

private def sign (b : Bool) : ℤ := if b then -1 else 1

/-- Summing a coupled pair using four lower-degree phase characters. -/
theorem four_characters (a b c : Bool) :
    (∑ s : Bool, ∑ t : Bool, sign ((s && t) ^^ (s && a) ^^ (t && b) ^^ c)) =
      sign c + sign (c ^^ a) + sign (c ^^ b) - sign (c ^^ a ^^ b) := by
  cases a <;> cases b <;> cases c <;> decide

/-- Arbitrary signed frontier weights, including already coalesced leaves. -/
theorem frontier_error {ι : Type*} (S : Finset ι) (weight exact approx radius : ι → ℝ)
    (h : ∀ i ∈ S, |approx i - exact i| ≤ radius i) :
    |(∑ i ∈ S, weight i * approx i) - (∑ i ∈ S, weight i * exact i)| ≤
      ∑ i ∈ S, |weight i| * radius i := by
  have heq : (∑ i ∈ S, weight i * approx i) - (∑ i ∈ S, weight i * exact i) =
      ∑ i ∈ S, weight i * (approx i - exact i) := by
    simp only [mul_sub, Finset.sum_sub_distrib]
  rw [heq]
  apply (Finset.abs_sum_le_sum_abs _ _).trans
  apply Finset.sum_le_sum
  intro i hi
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (h i hi) (abs_nonneg _)

end GRWTSK.QuantumComputation.MixedCharacterFrontier
