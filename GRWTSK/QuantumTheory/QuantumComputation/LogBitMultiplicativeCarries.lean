/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Units.Equiv
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! The integer coordinate of a lifted power telescopes to the row sum of
a finite group's carry. These identities require no cyclicity assumption. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.LogBitMultiplicativeCarries

variable {G : Type*} [Group G] [Fintype G]

def Cocycle (c : G → G → ℤ) : Prop :=
  ∀ x y z, c x y + c (x * y) z = c y z + c x (y * z)

def row (c : G → G → ℤ) (x : G) : ℤ := ∑ t : G, c x t

theorem row_product {c : G → G → ℤ} (hc : Cocycle c) (x y : G) :
    row c (x*y) = row c x + row c y - Fintype.card G * c x y := by
  have shift : (∑ t : G, c x (y*t)) = ∑ t : G, c x t :=
    Fintype.sum_equiv (Equiv.mulLeft y) _ _ (fun _ => rfl)
  unfold row
  calc
    (∑ t : G, c (x*y) t) = ∑ t : G, (c y t + c x (y*t) - c x y) := by
      apply Finset.sum_congr rfl
      intro t _
      linarith only [hc x y t]
    _ = _ := by simp [Finset.sum_sub_distrib, Finset.sum_add_distrib, shift, add_comm]

theorem lifted_power {c : G → G → ℤ} (hc : Cocycle c) (x : G) (n : ℕ) :
    (Fintype.card G : ℤ) * (∑ i ∈ Finset.range n, c (x^i) x) =
      (n : ℤ) * row c x + row c 1 - row c (x^n) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, Nat.cast_succ, pow_succ, row_product hc, mul_add, ih]
    ring

end GRWTSK.QuantumComputation.LogBitMultiplicativeCarries
