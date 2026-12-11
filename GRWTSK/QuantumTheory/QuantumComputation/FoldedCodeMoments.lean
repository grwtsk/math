import Mathlib.Tactic.Ring

/-!
# Weight-enumerator difference for a tensor family of folded gates

The two signed local polynomials use the exponent `weight / 4`. The global
formula is doubled to keep coefficients integral over any commutative ring.
-/

namespace GRWTSK.QuantumTheory.QuantumComputation.FoldedCodeMoments

variable {R : Type*} [CommRing R]

def positive (x : R) : R := 1 - 2*x^3 + 3*x^4 - 2*x^5
def negative (x : R) : R := 1 + 2*x^3 - 5*x^4 + 2*x^5
def residual (x : R) : R := 1 + x + x^2 - x^3 + 2*x^4

theorem positive_factor (x : R) : positive x = (1-x)*residual x := by
  unfold positive residual
  ring

theorem local_difference (x : R) : positive x - negative x = -4*x^3*(1-x)^2 := by
  unfold positive negative
  ring

/-- There are `n+1` blocks. The common ordinary weight enumerator is `w`.
Even and odd global parity contribute the factors `1+x` and `1-x`. -/
theorem doubled_difference (x w : R) (n : ℕ) :
    ((1+x)*w + (1-x)*(positive x)^(n+1)) -
      ((1+x)*w + (1-x)*(positive x)^n * negative x) =
      -4*x^3*(1-x)^(n+3)*(residual x)^n := by
  calc
    _ = (1-x)*(positive x)^n*(positive x-negative x) := by rw [pow_succ]; ring
    _ = _ := by rw [local_difference, positive_factor, mul_pow, pow_add]; ring

/-- At one the remaining factor after removing the displayed power is nonzero. -/
theorem residual_at_one (n : ℕ) :
    -4*(1:ℤ)^3*(residual (1:ℤ))^n = -4*4^n := by
  norm_num [residual]

/-- The alternating evaluation detects the opposite signs. -/
theorem signed_local_values :
    positive (-1:ℤ) = 8 ∧ negative (-1:ℤ) = -8 := by
  norm_num [positive, negative]

end GRWTSK.QuantumTheory.QuantumComputation.FoldedCodeMoments
