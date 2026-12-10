/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Units.Equiv
import Mathlib.Data.Fintype.BigOperators

/-! The finite ratio substitution that bounds a multiplicatively twisted
additive Fourier coefficient using untwisted subgroup character sums. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.LogBitResidueWindows

theorem twisted_ratio_sum {G A : Type*} [Group G] [Fintype G] [CommSemiring A]
    (χ : G →* A) (left right : G → A) :
    (∑ x : G, χ x * left x) * (∑ y : G, χ y⁻¹ * right y) =
      ∑ y : G, ∑ t : G, χ t * left (t * y) * right y := by
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  rw [Finset.sum_mul]
  apply Fintype.sum_equiv (Equiv.mulRight y⁻¹) _ _
  intro x
  simp only [Equiv.coe_mulRight, inv_mul_cancel_right, map_mul]
  ac_rfl

end GRWTSK.QuantumComputation.LogBitResidueWindows
