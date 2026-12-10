/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! Finite-register character contraction for the nonlinear substitutions in
`QuadraticPivotObstruction.md`. The right-hand side of the enforced
constraint is arbitrary, as is the signed weight of the surviving label. -/

namespace GRWTSK.QuantumComputation.QuadraticPivotBlock

def factor (s t a : Bool) : ℤ := if s && (t ^^ a) then -1 else 1

private theorem bit_sum (t a : Bool) :
    (∑ s : Bool, factor s t a) = if t = a then 2 else 0 := by
  cases t <;> cases a <;> decide

theorem register_delta {ι : Type*} [Fintype ι] [DecidableEq ι] (t a : ι → Bool) :
    (∑ s : ι → Bool, ∏ i, factor (s i) (t i) (a i)) =
      if t = a then 2 ^ Fintype.card ι else 0 := by
  classical
  calc
    _ = ∏ i, ∑ b : Bool, factor b (t i) (a i) := by
      simpa only [Fintype.piFinset_univ] using
        (Finset.prod_univ_sum (fun _ : ι => (Finset.univ : Finset Bool))
          (fun i b => factor b (t i) (a i))).symm
    _ = _ := by
      simp only [bit_sum]
      by_cases h : t = a
      · subst t
        simp
      · simp only [h, ↓reduceIte]
        obtain ⟨i, hi⟩ : ∃ i, t i ≠ a i := Function.ne_iff.mp h
        exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [hi])

theorem block_substitution {ι α : Type*} [Fintype ι] [DecidableEq ι] [Fintype α]
    (rhs : α → ι → Bool) (weight : α → (ι → Bool) → ℤ) :
    (∑ x : α, ∑ t : ι → Bool, ∑ s : ι → Bool,
      (∏ i, factor (s i) (t i) (rhs x i)) * weight x t) =
      2 ^ Fintype.card ι * ∑ x : α, weight x (rhs x) := by
  classical
  simp only [← Finset.sum_mul, register_delta]
  simp [ite_mul, Finset.mul_sum]

end GRWTSK.QuantumComputation.QuadraticPivotBlock
