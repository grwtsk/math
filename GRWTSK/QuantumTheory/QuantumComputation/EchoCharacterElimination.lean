/- Copyright (c) 2026 grwtsk contributors. MIT. -/
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-! Exact character elimination used by the cubic-gap reduction in
`EchoCharacterElimination.md`. The weight may depend arbitrarily on the pivot. -/

namespace GRWTSK.QuantumComputation.EchoCharacterElimination

def character (b : Bool) : ℤ := if b then -1 else 1

/-- Summing a multiplier enforces a fixed value for the pivot bit. -/
theorem two_bit_sum (a : Bool) (weight : Bool → ℤ) :
    (∑ u : Bool, ∑ v : Bool, character (u && (v ^^ a)) * weight v) =
      2 * weight a := by
  cases a <;> simp [character] <;> ring

/-- The enforced bit may be any function of all the other variables. -/
theorem eliminate_pivot {α : Type*} [Fintype α]
    (rhs : α → Bool) (weight : α → Bool → ℤ) :
    (∑ x : α, ∑ u : Bool, ∑ v : Bool, character (u && (v ^^ rhs x)) * weight x v) =
      2 * ∑ x : α, weight x (rhs x) := by
  simp only [two_bit_sum, Finset.mul_sum]

end GRWTSK.QuantumComputation.EchoCharacterElimination
