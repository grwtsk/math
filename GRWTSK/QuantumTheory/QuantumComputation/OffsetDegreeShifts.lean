/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.Group.Defs
import Mathlib.Tactic.Abel

/-! Iterated differences and the additivity used in binary period recovery. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.OffsetDegreeShifts

variable {V A : Type*} [AddCommGroup V] [AddCommGroup A]

/-- Iterated differences indexed by a list of directions, in additive notation. -/
def cube (f : V → A) : List V → V → A
  | [], x => f x
  | u :: us, x => cube f us (x + u) - cube f us x

/-- A difference in an additional direction commutes with the entire cube. -/
theorem cube_difference (f : V → A) (s : V) (us : List V) (x : V) :
    cube (fun v => f (v + s) - f v) us x = cube f us (x + s) - cube f us x := by
  induction us generalizing x with
  | nil => rfl
  | cons u us ih =>
    simp only [cube, ih]
    rw [show x + u + s = x + s + u by abel]
    abel

/-- If the cube derivative in direction t is constant, the sampled constraint
is additive for s+t. The degree bound in the algorithm supplies this hypothesis. -/
theorem sampled_constraint_add (f : V → A) (us : List V) (s t : V)
    (ht : ∀ x, cube (fun v => f (v + t) - f v) us x =
      cube (fun v => f (v + t) - f v) us 0) :
    cube (fun v => f (v + (s + t)) - f v) us 0 =
      cube (fun v => f (v + s) - f v) us 0 +
      cube (fun v => f (v + t) - f v) us 0 := by
  have h := ht s
  simp only [cube_difference, zero_add] at h ⊢
  rw [← h]
  abel

end GRWTSK.QuantumComputation.OffsetDegreeShifts
