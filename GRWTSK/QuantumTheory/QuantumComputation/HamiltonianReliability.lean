/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.MvPolynomial.Eval
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.GroupTheory.Perm.Cycle.Basic

/-!
# Hamiltonian reliability with independent complementary witnesses

The edge readout sums over full Bernoulli rows. For each directed spanning cycle
the record readout selects a code and its complement from two independent words.
An injective record encoding makes these events disjoint. Giving all record
coordinates the same bias specializes the sum to a scalar times the directed
Hamiltonian cycle polynomial. The weights can belong to any commutative ring,
so the identities also hold with formal polynomial weights.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.HamiltonianReliability

variable {R : Type*} [CommRing R]

/-- The Bernoulli weight of a specified bit. -/
def bitWeight (p : R) (b : Bool) : R := if b then p else 1 - p

/-- Sum over all row samples, requiring that the bit in column `s` is true. -/
noncomputable def rowMass {n : ℕ} (p : Fin n → R) (s : Fin n) : R :=
  ∑ x : Fin n → Bool, ∏ j,
    if j = s ∧ x j = false then 0 else bitWeight (p j) (x j)

theorem rowMass_eq {n : ℕ} (p : Fin n → R) (s : Fin n) : rowMass p s = p s := by
  unfold rowMass
  rw [← Fintype.prod_sum (fun (j : Fin n) (b : Bool) ↦
    if j = s ∧ b = false then (0 : R) else bitWeight (p j) b)]
  have single (j : Fin n) :
      (∑ b : Bool, if j = s ∧ b = false then (0 : R) else bitWeight (p j) b) =
        if j = s then p j else 1 := by
    by_cases h : j = s <;> simp [h, bitWeight, add_sub_cancel]
  simp_rw [single]
  simp

/-- Independent words whose sampled values must equal the code and its complement. -/
noncomputable def recordMass {m : ℕ} (p q : Fin m → R) (code : Fin m → Bool) : R :=
  ∑ u : Fin m → Bool, if u = code then
    ∑ v : Fin m → Bool, if v = (fun i ↦ !(code i)) then
      ∏ i, bitWeight (p i) (u i) * bitWeight (q i) (v i)
    else 0
  else 0

theorem recordMass_eq {m : ℕ} (p q : Fin m → R) (code : Fin m → Bool) :
    recordMass p q code =
      ∏ i, bitWeight (p i) (code i) * bitWeight (q i) (!(code i)) := by
  classical
  simp [recordMass]

theorem recordMass_common {m : ℕ} (c : R) (code : Fin m → Bool) :
    recordMass (fun _ ↦ c) (fun _ ↦ c) code = (c * (1 - c)) ^ m := by
  rw [recordMass_eq]
  have pair (b : Bool) : bitWeight c b * bitWeight c (!b) = c * (1 - c) := by
    cases b <;> simp [bitWeight, mul_comm]
  simp_rw [pair]
  simp

/-- Directed single cycles, including the one-vertex loop and excluding the empty graph.
This is the `spanningCycles` convention of OpenAI family 379, Hamiltonian.lean. -/
noncomputable def spanningCycles (n : ℕ) : Finset (Equiv.Perm (Fin n)) := by
  classical
  exact Finset.univ.filter (fun π ↦ 0 < n ∧ π.IsCycleOn Set.univ)

/-- Evaluate a directed Hamiltonian cycle sum at edge weights `x`. -/
noncomputable def cycleSum {n : ℕ} (x : Fin n → Fin n → R) : R :=
  ∑ π ∈ spanningCycles n, ∏ i, x i (π i)

/-- The readout after dividing valid tableaus into events indexed by their named cycles.
The supplied code contains all paired witness and deterministic auxiliary bits. -/
noncomputable def reliability {m n : ℕ} (code : Equiv.Perm (Fin n) → Fin m → Bool)
    (w : R) (x : Fin n → Fin n → R) (p q : Fin m → R) : R :=
  w * ∑ π ∈ spanningCycles n, recordMass p q (code π) * ∏ i, rowMass (x i) (π i)

theorem reliability_common {m n : ℕ} (code : Equiv.Perm (Fin n) → Fin m → Bool)
    (w c : R) (x : Fin n → Fin n → R) :
    reliability code w x (fun _ ↦ c) (fun _ ↦ c) =
      w * (c * (1 - c)) ^ m * cycleSum x := by
  simp only [reliability, recordMass_common, rowMass_eq, cycleSum, Finset.mul_sum, mul_assoc]

/-- The unpaired output coordinate cancels the common nonzero weight of a record. -/
theorem reliability_projection {K : Type*} [Field K] {m n : ℕ}
    (code : Equiv.Perm (Fin n) → Fin m → Bool) (c : K) (hc0 : c ≠ 0) (hc1 : c ≠ 1)
    (x : Fin n → Fin n → K) :
    reliability code ((c * (1 - c)) ^ m)⁻¹ x (fun _ ↦ c) (fun _ ↦ c) = cycleSum x := by
  rw [reliability_common]
  have h : (c * (1 - c)) ^ m ≠ 0 := pow_ne_zero _ (mul_ne_zero hc0 (sub_ne_zero.mpr hc1.symm))
  rw [inv_mul_cancel₀ h, one_mul]

/-- A formal polynomial identity over the base field, including finite fields.
The edge variables remain indeterminates after specialization. -/
theorem reliability_formal_projection {K : Type*} [Field K] {m n : ℕ}
    (code : Equiv.Perm (Fin n) → Fin m → Bool) (c : K) (hc0 : c ≠ 0) (hc1 : c ≠ 1) :
    reliability code (MvPolynomial.C (((c * (1 - c)) ^ m)⁻¹))
      (fun i j ↦ MvPolynomial.X (i, j))
      (fun _ ↦ MvPolynomial.C c) (fun _ ↦ MvPolynomial.C c) =
      cycleSum (fun i j : Fin n ↦ MvPolynomial.X (R := K) (i, j)) := by
  have h : (c * (1 - c)) ^ m ≠ 0 := pow_ne_zero _ (mul_ne_zero hc0 (sub_ne_zero.mpr hc1.symm))
  have cancel := congrArg (MvPolynomial.C (σ := Fin n × Fin n)) (inv_mul_cancel₀ h)
  simp only [map_mul, map_pow, map_sub, map_one] at cancel
  rw [reliability_common, cancel, one_mul]

/-- With a new formal bias T on every paired coordinate, the coefficient of T^m
is the cycle sum itself, over a ring of arbitrary characteristic. -/
theorem reliability_bias_coeff {m n : ℕ} (code : Equiv.Perm (Fin n) → Fin m → Bool)
    (x : Fin n → Fin n → R) :
    (reliability code 1 (fun i j ↦ Polynomial.C (x i j))
      (fun _ ↦ Polynomial.X) (fun _ ↦ Polynomial.X)).coeff m = cycleSum x := by
  have lift : cycleSum (fun i j ↦ Polynomial.C (x i j)) = Polynomial.C (cycleSum x) := by
    simp [cycleSum]
  rw [reliability_common, one_mul, lift, mul_pow, mul_assoc, Polynomial.coeff_X_pow_mul']
  simp only [le_refl, ite_true, Nat.sub_self]
  change Polynomial.constantCoeff ((1 - Polynomial.X) ^ m * Polynomial.C (cycleSum x)) = _
  rw [map_mul, map_pow, map_sub, map_one]
  simp

/-- The input coordinates of the multivariate probability polynomial. -/
inductive Coordinate (m n : ℕ) where
  | output
  | edge (i j : Fin n)
  | witness (i : Fin m)
  | complement (i : Fin m)

/-- The polynomial with an indeterminate for every physical input bias. -/
noncomputable def reliabilityPolynomial (R : Type*) [CommRing R] {m n : ℕ}
    (code : Equiv.Perm (Fin n) → Fin m → Bool) : MvPolynomial (Coordinate m n) R :=
  reliability code (MvPolynomial.X .output) (fun i j ↦ MvPolynomial.X (.edge i j))
    (fun i ↦ MvPolynomial.X (.witness i)) (fun i ↦ MvPolynomial.X (.complement i))

theorem map_reliability {S : Type*} [CommRing S] (f : R →+* S) {m n : ℕ}
    (code : Equiv.Perm (Fin n) → Fin m → Bool) (w : R) (x : Fin n → Fin n → R)
    (p q : Fin m → R) :
    f (reliability code w x p q) = reliability code (f w) (fun i j ↦ f (x i j))
      (fun i ↦ f (p i)) (fun i ↦ f (q i)) := by
  simp only [reliability, recordMass_eq, rowMass_eq, bitWeight,
    map_mul, map_sum, map_prod, apply_ite f, map_sub, map_one]

/-- The substitution sends each source coordinate to an edge variable or a field constant. -/
noncomputable def projection {K : Type*} [Field K] (m n : ℕ) (c : K) :
    Coordinate m n → MvPolynomial (Fin n × Fin n) K
  | .output => MvPolynomial.C (((c * (1 - c)) ^ m)⁻¹)
  | .edge i j => MvPolynomial.X (i, j)
  | .witness _ | .complement _ => MvPolynomial.C c

theorem eval₂_projection {K : Type*} [Field K] {m n : ℕ}
    (code : Equiv.Perm (Fin n) → Fin m → Bool) (c : K) (hc0 : c ≠ 0) (hc1 : c ≠ 1) :
    MvPolynomial.eval₂Hom MvPolynomial.C (projection m n c) (reliabilityPolynomial K code) =
      cycleSum (fun i j : Fin n ↦ MvPolynomial.X (R := K) (i, j)) := by
  simp only [reliabilityPolynomial, map_reliability, MvPolynomial.eval₂Hom_X', projection]
  exact reliability_formal_projection code c hc0 hc1

end GRWTSK.QuantumComputation.HamiltonianReliability
