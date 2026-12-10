/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Algebra.Field.ZMod
import Mathlib.RingTheory.RootsOfUnity.PrimitiveRoots

/-! # The unique exponent and its queried bits in a prime-order residue subgroup -/

namespace GRWTSK.QuantumComputation.PrimeOrderLogBit

variable {p q : ℕ} {g h : ZMod p}

/-- The two modular power tests and the exclusion of the identity generator give one
canonical exponent, even when the supplied target is the identity. -/
theorem uniqueLog [Fact p.Prime] [Fact q.Prime] (hg : g ^ q = 1) (hg1 : g ≠ 1) (hh : h ^ q = 1) :
    ∃! x : Fin q, g ^ (x : ℕ) = h := by
  let : NeZero q := ⟨(Fact.out : q.Prime).ne_zero⟩
  have prim : IsPrimitiveRoot g q := IsPrimitiveRoot.iff_orderOf.mpr (orderOf_eq_prime hg hg1)
  obtain ⟨x, hx, heq⟩ := prim.eq_pow_of_pow_eq_one hh
  refine ⟨⟨x, hx⟩, heq, ?_⟩
  intro y hy
  exact Fin.ext (prim.pow_inj y.isLt hx (hy.trans heq.symm))

/-- The algebraic bit predicate after validation of the string and index. -/
def bitWitness (g h : ZMod p) (q i : ℕ) : Prop :=
  ∃ x : Fin q, g ^ (x : ℕ) = h ∧ (x : ℕ).testBit i = true

/-- Each bit query returns the corresponding bit of the canonical logarithm. -/
theorem bitWitness_iff [Fact q.Prime] (hg : g ^ q = 1) (hg1 : g ≠ 1)
    (x : Fin q) (hx : g ^ (x : ℕ) = h) (i : ℕ) :
    bitWitness g h q i ↔ (x : ℕ).testBit i = true := by
  have prim : IsPrimitiveRoot g q := IsPrimitiveRoot.iff_orderOf.mpr (orderOf_eq_prime hg hg1)
  constructor
  · rintro ⟨y, hy, hb⟩
    have eq : (y : ℕ) = x := prim.pow_inj y.isLt x.isLt (hy.trans hx.symm)
    simpa only [eq] using hb
  · exact fun hb => ⟨x, hx, hb⟩

/-- The preselected low-bit queries determine the search output whenever `q ≤ 2 ^ width`.
A candidate can be any width-bit answer assembled from the replies. -/
theorem recover_from_queries [Fact p.Prime] [Fact q.Prime]
    (hg : g ^ q = 1) (hg1 : g ≠ 1) (hh : h ^ q = 1)
    {width candidate : ℕ} (hwidth : q ≤ 2 ^ width) (hfit : candidate < 2 ^ width)
    (answers : ∀ i < width, candidate.testBit i = true ↔ bitWitness g h q i) :
    candidate < q ∧ g ^ candidate = h := by
  obtain ⟨x, hx, _⟩ := uniqueLog hg hg1 hh
  have eq : candidate = (x : ℕ) := by
    apply Nat.eq_of_testBit_eq
    intro i
    by_cases hi : i < width
    · exact Bool.eq_iff_iff.mpr ((answers i hi).trans (bitWitness_iff hg hg1 x hx i))
    · have power : 2 ^ width ≤ 2 ^ i := Nat.pow_le_pow_right Nat.zero_lt_two (Nat.le_of_not_lt hi)
      rw [Nat.testBit_lt_two_pow (hfit.trans_le power),
        Nat.testBit_lt_two_pow ((x.isLt.trans_le hwidth).trans_le power)]
  exact eq ▸ ⟨x.isLt, hx⟩

end GRWTSK.QuantumComputation.PrimeOrderLogBit
