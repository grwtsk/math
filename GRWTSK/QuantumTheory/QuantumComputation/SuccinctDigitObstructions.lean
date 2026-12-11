/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.HasseDeriv
import Mathlib.Algebra.Polynomial.Eval.Coeff

/-! Coefficient isolation in the cumulative digit query, and the relation of
an indexed coefficient to a Hasse derivative at zero. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.SuccinctDigitObstructions

open Polynomial
open scoped BigOperators

variable {K : Type*} [CommSemiring K]

theorem hasse_at_zero (f : K[X]) (t : ℕ) :
    (hasseDeriv t f).eval 0 = f.coeff t := by
  rw [← coeff_zero_eq_eval_zero, hasseDeriv_coeff]
  simp

/-- Multiplying by 1+X cancels all interior terms of the cumulative sum. -/
theorem cumulative_one_add_X [CharP K 2] (f : K[X]) (t : ℕ) :
    ∑ j ∈ Finset.range (t + 1), (f * (1 + X)).coeff j = f.coeff t := by
  induction t with
  | zero => simp [mul_add]
  | succ t ih =>
    rw [Finset.sum_range_succ, ih, mul_add, mul_one, coeff_add, coeff_mul_X,
      add_left_comm, CharTwo.add_self_eq_zero, add_zero]

/-- A known power of X aligns any desired coefficient with a cutoff. -/
theorem shifted_cumulative [CharP K 2] (f : K[X]) (t shift : ℕ) :
    ∑ j ∈ Finset.range (t + shift + 1), (f * X ^ shift * (1 + X)).coeff j =
      f.coeff t := by
  rw [cumulative_one_add_X, coeff_mul_X_pow]

end GRWTSK.QuantumComputation.SuccinctDigitObstructions
