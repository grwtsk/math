/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Abel

/-! The translation cocycle and the tagged period used to reduce zero testing
to the final-rank decision of a Simon measurement. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.SimonPolynomialPeriods

def difference {V A : Type*} [AddCommGroup V] [AddCommGroup A]
    (f : V → A) (s x : V) : A := f (x + s) - f x

theorem difference_add {V A : Type*} [AddCommGroup V] [AddCommGroup A]
    (f : V → A) (s t x : V) :
    difference f (s + t) x = difference f s (x + t) + difference f t x := by
  simp only [difference]
  rw [show x + (s + t) = x + t + s by abel]
  abel

/-- For a preserved input tag, the first component forces zero input shift. -/
theorem tagged_period_iff {V R : Type*} [AddCommGroup V] [Ring R]
    (P : V → R) (s : V) (u : R) :
    (∀ x t, (x + s, (t + u) * P (x + s)) = (x, t * P x)) ↔
      s = 0 ∧ ∀ x, u * P x = 0 := by
  constructor
  · intro h
    have hs := congrArg Prod.fst (h 0 0)
    have hs' : s = 0 := by simpa using hs
    refine ⟨hs', ?_⟩
    intro x
    simpa [hs'] using congrArg Prod.snd (h x 0)
  · rintro ⟨rfl, h⟩ x t
    simp [add_mul, h]

/-- The unit translation in the tag is a period precisely at the zero function. -/
theorem unit_tag_period_iff {V R : Type*} [AddCommGroup V] [Ring R] (P : V → R) :
    (∀ x t, (x, (t + 1) * P x) = (x, t * P x)) ↔ ∀ x, P x = 0 := by
  simpa using tagged_period_iff P 0 1

end GRWTSK.QuantumComputation.SimonPolynomialPeriods
