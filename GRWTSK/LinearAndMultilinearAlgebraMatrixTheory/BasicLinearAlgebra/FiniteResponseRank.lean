/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.StrongRankCondition

/-!
# A dimension obstruction for exact common-space linear responses

Local source attribution: grwtsk contributors.

A finite family of vectors with linear readouts equal to the Kronecker delta
admits a concrete synthesis map from its coefficient space. The readouts form
a left inverse to synthesis, so the coefficient space injects linearly into
the common state space. Its dimension is therefore at least the number of
independently readable basis states.

The exponential corollary assumes all `2 ^ n` exact basis-state responses in
one finite-dimensional linear space. It is not a lower bound for nonlinear
encodings, adaptive computations, approximate responses, general algorithms,
or BQP, and does not assert that a geometric model has these readouts.
-/

namespace GRWTSK.FiniteResponseRank

open scoped BigOperators

variable {k V ι : Type*} [Field k] [AddCommGroup V] [Module k V]
variable [Fintype ι] [DecidableEq ι]

/-- Assemble a vector from its finite list of coefficients. -/
def synthesis (vectors : ι → V) : (ι → k) →ₗ[k] V where
  toFun coefficients := ∑ i, coefficients i • vectors i
  map_add' first second := by
    simp [Pi.add_apply, add_smul, Finset.sum_add_distrib]
  map_smul' scalar coefficients := by
    simp [Pi.smul_apply, Finset.smul_sum, smul_smul]

/-- Evaluate all linear readouts in the same common state space. -/
def readout (responses : ι → V →ₗ[k] k) : V →ₗ[k] (ι → k) :=
  LinearMap.pi responses

/-- Exact basis-state responses recover each coefficient of every linear combination. -/
theorem readout_synthesis_apply (vectors : ι → V) (responses : ι → V →ₗ[k] k)
    (hexact : ∀ i j, responses j (vectors i) = if i = j then 1 else 0)
    (coefficients : ι → k) (j : ι) :
    responses j (synthesis vectors coefficients) = coefficients j := by
  change responses j (∑ i, coefficients i • vectors i) = coefficients j
  simp only [map_sum, map_smul, hexact, smul_eq_mul, mul_ite, mul_one, mul_zero]
  simp

/-- The vector of readouts is a left inverse to the synthesis map. -/
theorem readout_synthesis (vectors : ι → V) (responses : ι → V →ₗ[k] k)
    (hexact : ∀ i j, responses j (vectors i) = if i = j then 1 else 0)
    (coefficients : ι → k) :
    readout responses (synthesis vectors coefficients) = coefficients := by
  funext j
  exact readout_synthesis_apply vectors responses hexact coefficients j

/-- No two coefficient vectors collapse under a synthesis with exact linear readouts. -/
theorem synthesis_injective (vectors : ι → V) (responses : ι → V →ₗ[k] k)
    (hexact : ∀ i j, responses j (vectors i) = if i = j then 1 else 0) :
    Function.Injective (synthesis (k := k) vectors) :=
  (show Function.LeftInverse (readout responses) (synthesis vectors) from
    readout_synthesis vectors responses hexact).injective

/-- A common finite-dimensional linear space has room for at most its dimension many states. -/
theorem cardinality_le_finrank [Module.Finite k V]
    (vectors : ι → V) (responses : ι → V →ₗ[k] k)
    (hexact : ∀ i j, responses j (vectors i) = if i = j then 1 else 0) :
    Fintype.card ι ≤ Module.finrank k V := by
  simpa using LinearMap.finrank_le_finrank_of_injective
    (synthesis_injective vectors responses hexact)

/-- Full exact readout of all `2 ^ n` basis states requires exponential common-space dimension. -/
theorem exponential_common_space_bound [Module.Finite k V] (n : ℕ)
    (vectors : Fin (2 ^ n) → V) (responses : Fin (2 ^ n) → V →ₗ[k] k)
    (hexact : ∀ i j, responses j (vectors i) = if i = j then 1 else 0) :
    2 ^ n ≤ Module.finrank k V := by
  simpa using cardinality_le_finrank vectors responses hexact

/-- A smaller common linear space cannot carry the full exact basis-response family. -/
theorem no_full_response_below [Module.Finite k V] (n : ℕ)
    (hsmall : Module.finrank k V < 2 ^ n) :
    ¬∃ (vectors : Fin (2 ^ n) → V) (responses : Fin (2 ^ n) → V →ₗ[k] k),
      ∀ i j, responses j (vectors i) = if i = j then 1 else 0 := by
  rintro ⟨vectors, responses, hexact⟩
  exact (not_le_of_gt hsmall) (exponential_common_space_bound n vectors responses hexact)

end GRWTSK.FiniteResponseRank
