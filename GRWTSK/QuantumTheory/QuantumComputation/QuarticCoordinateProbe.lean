/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import Mathlib.Algebra.BigOperators.Group.Finset.Powerset
import Mathlib.Algebra.CharP.Two
import Mathlib.Data.ZMod.Basic

/-! # Recovering Boolean phase coefficients from coordinate probes

For squarefree monomials, the value at the indicator of a finite set is the
sum of the coefficients indexed by its subsets. Over the binary field this
subset transform is its own inverse. A bound on monomial size bounds the
coordinate radius required to recover every coefficient about a fixed center.
-/

namespace GRWTSK.QuantumComputation.QuarticCoordinateProbe

open scoped BigOperators

variable {ι : Type*}

/-- Evaluate a squarefree coefficient family at the indicator of `S`. -/
def subsetEval (coeff : Finset ι → ZMod 2) (S : Finset ι) : ZMod 2 :=
  ∑ T ∈ S.powerset, coeff T

/-- Boolean Möbius inversion on every finite coordinate set, including the empty set. -/
theorem coefficient_from_subsets (coeff : Finset ι → ZMod 2) (S : Finset ι) :
    (∑ T ∈ S.powerset, subsetEval coeff T) = coeff S := by
  classical
  induction S using Finset.induction_on generalizing coeff with
  | empty => simp [subsetEval]
  | @insert a S ha ih =>
    rw [Finset.sum_powerset_insert ha]
    have split : ∀ T ∈ S.powerset, subsetEval coeff (insert a T) =
        subsetEval coeff T + subsetEval (fun U => coeff (insert a U)) T := by
      intro T hT
      exact Finset.sum_powerset_insert (fun h => ha (Finset.mem_powerset.mp hT h)) coeff
    rw [Finset.sum_congr rfl split, Finset.sum_add_distrib, ih, ih]
    exact CharTwo.add_cancel_left _ _

/-- In coordinates based at `c`, XOR the phase values at the subsets of `S`
to obtain the coefficient at `S`. Only the indicated evaluations are needed. -/
theorem coefficient_at_center {V : Type*} [AddCommMonoid V] (c : V) (v : ι → V)
    (f : V → ZMod 2) (coeff : Finset ι → ZMod 2) (S : Finset ι)
    (h : ∀ T ∈ S.powerset, f (c + ∑ i ∈ T, v i) = subsetEval coeff T) :
    (∑ T ∈ S.powerset, f (c + ∑ i ∈ T, v i)) = coeff S :=
  (Finset.sum_congr rfl h).trans (coefficient_from_subsets coeff S)

/-- Agreement of Boolean coordinate probes through radius `k` determines every
coefficient of size at most `k`. When all larger coefficients vanish this
determines the entire family. Taking `k = 4` gives the quartic case. -/
theorem coefficients_eq_of_radius {k : ℕ} (a b : Finset ι → ZMod 2)
    (ha : ∀ S, k < S.card → a S = 0) (hb : ∀ S, k < S.card → b S = 0)
    (hprobe : ∀ T, T.card ≤ k → subsetEval a T = subsetEval b T) :
    a = b := by
  funext S
  by_cases hS : S.card ≤ k
  · rw [← coefficient_from_subsets a S, ← coefficient_from_subsets b S]
    exact Finset.sum_congr rfl fun T hT =>
      hprobe T ((Finset.card_le_card (Finset.mem_powerset.mp hT)).trans hS)
  · exact (ha S (Nat.lt_of_not_ge hS)).trans (hb S (Nat.lt_of_not_ge hS)).symm

end GRWTSK.QuantumComputation.QuarticCoordinateProbe
