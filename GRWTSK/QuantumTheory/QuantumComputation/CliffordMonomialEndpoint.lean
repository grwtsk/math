/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! Quantitative steps in the endpoint selector for two Clifford frames and a
monomial core. The group/circuit representation is developed in the companion note. -/
set_option autoImplicit false

namespace GRWTSK.QuantumComputation.CliffordMonomialEndpoint

/-- The squared Frobenius budget of a two-transposition perturbation allows
at most six columns of norm at least 13/12. -/
theorem large_columns {ι : Type*} [Fintype ι] (E : Finset ι) (cost : ι → ℝ)
    (nonneg : ∀ i, 0 ≤ cost i) (total : ∑ i, cost i ≤ 8)
    (large : ∀ i ∈ E, (13 / 12 : ℝ)^2 ≤ cost i) : E.card ≤ 6 := by
  have lo := Finset.sum_le_sum large
  have hi : ∑ i ∈ E, cost i ≤ ∑ i, cost i :=
    Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ E) (fun i _ _ => nonneg i)
  simp only [Finset.sum_const, nsmul_eq_mul] at lo
  by_contra! h
  have h₇ : (7 : ℝ) ≤ E.card := by exact_mod_cast h
  linarith

/-- Outside the strong-defect labels, at most 9/320 of the flat negative
state's probability mass can remain. -/
theorem outside_weight {mass : ℝ} (h : (20/9 : ℝ)*mass ≤ (1/4 : ℝ)^2) :
    mass ≤ 9/320 := by linarith

/-- A flat state carrying at least 311/320 of its mass on six labels has
support of size at most four if the support size is a power of two. -/
theorem flat_rank {k : ℕ} (h : (311 / 320 : ℝ) * 2^k ≤ 6) : k ≤ 2 := by
  by_contra! hk
  have hp : (2 : ℝ)^3 ≤ 2^k := by
    exact pow_le_pow_right₀ (by norm_num) hk
  linarith

/-- A diffuse Clifford column has Euclidean distance greater than 3/4 from
a unit computational-basis vector, even after optimizing its phase. -/
theorem diffuse_gap : (3/4 : ℝ)^2 < 2 - Real.sqrt 2 := by
  nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num), Real.sqrt_nonneg 2]

/-- If an orbit of a stabilizer-code projector has length at least four,
a nearby diagonal phase on it has positive real part. -/
theorem orbit_diagonal {L r : ℝ} (length : 4 ≤ L)
    (near : 1 - 2/L - 1/4 ≤ r) : 1/4 ≤ r := by
  have div : 2/L ≤ 1/2 := (div_le_iff₀ (by linarith)).2 (by linarith)
  linarith

end GRWTSK.QuantumComputation.CliffordMonomialEndpoint
