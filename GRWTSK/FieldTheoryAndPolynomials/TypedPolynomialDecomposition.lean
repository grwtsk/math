/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Algebra.Polynomial.Eval.Subring
import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Logic.Equiv.Option

/-!
# Exact polynomial data from typed root decompositions

Over an algebraically closed field, every univariate polynomial is represented
exactly by either a zero tag or a nonzero leading coefficient and a finite
multiset of roots. Any equivalence between a root-coordinate type and the field
transports this representation without losing multiplicities. Multiplication
concatenates the root multisets, and a predicate partitions the roots into two
factors. Finite coefficient data separately represents polynomials over an
arbitrary semiring, including a multivariate version over a commutative semiring.

These are noncomputable equivalences, not formulas by radicals or assertions
that a countable family of fixed-radius circles contains every complex root.
See `TypedPolynomialDecomposition.md` for the complete argument, declaration
provenance, retained hypotheses, and actual verification status.
-/

set_option autoImplicit false
noncomputable section

universe u v w

namespace GRWTSK.FieldTheoryAndPolynomials.TypedPolynomialDecomposition

open Polynomial

/-- P1. A nonzero coefficient retains exactly the scalar needed in a root product. -/
abbrev NonzeroCoefficient (K : Type u) [Zero K] := {a : K // a ≠ 0}

/-- P2. `none` is the zero polynomial; `some (a, M)` retains scalar and multiplicities. -/
abbrev Data (K : Type u) [Zero K] (A : Type v) :=
  Option (NonzeroCoefficient K × Multiset A)

section RootProducts

variable {K : Type u} [Field K] {A : Type v} {B : Type w}

/-- P3. Reconstruct a scalar times a finite product of typed linear factors. -/
def assemble (root : A → K) (a : K) (M : Multiset A) : K[X] :=
  C a * (M.map fun r => X - C (root r)).prod

/-- P4. The product without its scalar is monic. Source: Mathlib's monic multiset product. -/
theorem linearProduct_monic (root : A → K) (M : Multiset A) :
    Monic (M.map fun r => X - C (root r)).prod :=
  monic_multiset_prod_of_monic M _ fun r _ => monic_X_sub_C (root r)

/-- P5. Reconstruction retains the scalar as its leading coefficient, even at zero. -/
@[simp] theorem leadingCoeff_assemble (root : A → K) (a : K) (M : Multiset A) :
    (assemble root a M).leadingCoeff = a :=
  (linearProduct_monic root M).leadingCoeff_C_mul a

/-- P6. A nonzero scalar makes the reconstructed polynomial nonzero. -/
theorem assemble_ne_zero (root : A → K) {a : K} (ha : a ≠ 0) (M : Multiset A) :
    assemble root a M ≠ 0 := by
  apply leadingCoeff_ne_zero.mp
  simpa only [leadingCoeff_assemble] using ha

/-- P7. Every root occurrence, including repetitions, is recovered after reconstruction. -/
@[simp] theorem roots_assemble (root : A → K) {a : K} (ha : a ≠ 0) (M : Multiset A) :
    (assemble root a M).roots = M.map root := by
  rw [assemble, roots_C_mul _ ha]
  simpa only [Multiset.map_map, Function.comp_def] using
    roots_multiset_prod_X_sub_C (M.map root)

/-- P8. Empty root data represents a constant polynomial. -/
@[simp] theorem assemble_zero (root : A → K) (a : K) :
    assemble root a 0 = C a := by
  simp [assemble]

/-- P9. Multiplication multiplies scalars and adds root multisets. -/
theorem assemble_mul (root : A → K) (a b : K) (M N : Multiset A) :
    assemble root (a * b) (M + N) = assemble root a M * assemble root b N := by
  simp only [assemble, map_mul, Multiset.map_add, Multiset.prod_add]
  ring

/-- P10. Predicate and complement preserve every occurrence in the root multiset. -/
theorem roots_partition (P : A → Prop) [DecidablePred P] (M : Multiset A) :
    M.filter P + M.filter (fun r => ¬P r) = M :=
  Multiset.filter_add_not P M

/-- P11. A binary root partition gives two exact factors, with the scalar retained once. -/
theorem assemble_partition (root : A → K) (a : K) (P : A → Prop)
    [DecidablePred P] (M : Multiset A) :
    assemble root a M =
      assemble root a (M.filter P) * assemble root 1 (M.filter (fun r => ¬P r)) := by
  simpa only [mul_one, roots_partition] using
    assemble_mul root a 1 (M.filter P) (M.filter (fun r => ¬P r))

/-- P12. Decode the zero tag or nonzero typed product. -/
def decode (root : A → K) : Data K A → K[X]
  | none => 0
  | some (a, M) => assemble root a M

/-- P13. Decode maps the zero tag to the zero polynomial. -/
@[simp] theorem decode_none (root : A → K) : decode root none = 0 := rfl

/-- P14. Decode exposes the explicitly retained product on the nonzero branch. -/
@[simp] theorem decode_some (root : A → K) (a : NonzeroCoefficient K) (M : Multiset A) :
    decode root (some (a, M)) = assemble root a M := rfl

/-- P15. Nonzero data never decodes to zero. -/
theorem decode_some_ne_zero (root : A → K) (a : NonzeroCoefficient K) (M : Multiset A) :
    decode root (some (a, M)) ≠ 0 :=
  assemble_ne_zero root a.property M

/-- P16. Encode a polynomial using its actual leading coefficient and actual root multiset. -/
def encode (p : K[X]) : Data K K := by
  classical
  exact if hp : p = 0 then none else
    some (⟨p.leadingCoeff, leadingCoeff_ne_zero.mpr hp⟩, p.roots)

/-- P17. The zero polynomial has exactly the zero code. -/
@[simp] theorem encode_zero : encode (0 : K[X]) = none := by simp [encode]

/-- P18. Nonzero encoding records the actual polynomial invariants. -/
theorem encode_of_ne_zero (p : K[X]) (hp : p ≠ 0) :
    encode p = some (⟨p.leadingCoeff, leadingCoeff_ne_zero.mpr hp⟩, p.roots) := by
  simp [encode, hp]

/-- P19. Reconstructing and re-encoding arbitrary root data is exact over every field. -/
@[simp] theorem encode_decode (d : Data K K) : encode (decode id d) = d := by
  rcases d with _ | ⟨a, M⟩
  · simp
  · rw [encode_of_ne_zero _ (decode_some_ne_zero id a M)]
    simp only [decode_some, leadingCoeff_assemble, roots_assemble id a.property,
      Multiset.map_id]

/-- P20. Algebraic closure supplies the reverse reconstruction for every polynomial. -/
@[simp] theorem decode_encode [IsAlgClosed K] (p : K[X]) : decode id (encode p) = p := by
  by_cases hp : p = 0
  · simp [hp]
  · rw [encode_of_ne_zero p hp]
    exact C_leadingCoeff_mul_prod_multiset_X_sub_C IsAlgClosed.card_roots_eq_natDegree

/-- P21. All univariate polynomials over an algebraically closed field have exact root data. -/
def rootEquiv [IsAlgClosed K] : Data K K ≃ K[X] where
  toFun := decode id
  invFun := encode
  left_inv := encode_decode
  right_inv := decode_encode

/-- P22. An equivalence of root types preserves finite multisets and their repetitions. -/
def multisetEquiv (e : A ≃ B) : Multiset A ≃ Multiset B where
  toFun := Multiset.map e
  invFun := Multiset.map e.symm
  left_inv M := by simp
  right_inv M := by simp

/-- P23. Transport only the root labels, retaining the scalar and the zero branch. -/
def dataEquiv (e : A ≃ B) : Data K A ≃ Data K B :=
  Equiv.optionCongr (Equiv.prodCongr (Equiv.refl _) (multisetEquiv e))

/-- P24. Any exact root-coordinate type gives an exact type of all univariate polynomials. -/
def typedEquiv [IsAlgClosed K] (e : A ≃ K) : Data K A ≃ K[X] :=
  (dataEquiv e).trans rootEquiv

/-- P25. Typed polynomial equivalence reconstructs by the explicit root product. -/
@[simp] theorem typedEquiv_apply [IsAlgClosed K] (e : A ≃ K) (d : Data K A) :
    typedEquiv e d = decode e d := by
  rcases d with _ | ⟨a, M⟩
  · rfl
  · change C (a : K) * ((M.map e).map fun r : K => X - C r).prod =
      C (a : K) * (M.map fun r => X - C (e r)).prod
    simp only [Multiset.map_map, Function.comp_def]

/-- P26. Decoding after the inverse typed equivalence recovers the original polynomial. -/
theorem typed_decode_encode [IsAlgClosed K] (e : A ≃ K) (p : K[X]) :
    decode e ((typedEquiv e).symm p) = p := by
  rw [← typedEquiv_apply, Equiv.apply_symm_apply]

/-- P27. Encoding a reconstructed typed polynomial recovers exactly its original data. -/
theorem typed_encode_decode [IsAlgClosed K] (e : A ≃ K) (d : Data K A) :
    (typedEquiv e).symm (decode e d) = d := by
  rw [← typedEquiv_apply, Equiv.symm_apply_apply]

/-- P28. Distinct typed polynomial data cannot decode to the same polynomial. -/
theorem decode_injective [IsAlgClosed K] (e : A ≃ K) : Function.Injective (decode e) := by
  intro d d' h
  apply (typedEquiv e).injective
  simpa only [typedEquiv_apply] using h

/-- P29. Every polynomial is reconstructed by some typed data. -/
theorem decode_surjective [IsAlgClosed K] (e : A ≃ K) : Function.Surjective (decode e) := by
  intro p
  exact ⟨(typedEquiv e).symm p, typed_decode_encode e p⟩

/-- P30. Nonzero typed multiplication concatenates root multisets without dropping multiplicities. -/
theorem typedEquiv_mul [IsAlgClosed K] (e : A ≃ K)
    (a b : NonzeroCoefficient K) (M N : Multiset A) :
    typedEquiv e (some (⟨a * b, mul_ne_zero a.property b.property⟩, M + N)) =
      typedEquiv e (some (a, M)) * typedEquiv e (some (b, N)) := by
  simpa only [typedEquiv_apply, decode_some] using assemble_mul e a b M N

/-- P31. The roots of a nonzero typed polynomial are precisely its decoded root multiset. -/
@[simp] theorem typedEquiv_roots [IsAlgClosed K] (e : A ≃ K)
    (a : NonzeroCoefficient K) (M : Multiset A) :
    (typedEquiv e (some (a, M))).roots = M.map e := by
  simp only [typedEquiv_apply, decode_some, roots_assemble e a.property]

/-- P32. The leading coefficient is retained independently of root types. -/
@[simp] theorem typedEquiv_leadingCoeff [IsAlgClosed K] (e : A ≃ K)
    (a : NonzeroCoefficient K) (M : Multiset A) :
    (typedEquiv e (some (a, M))).leadingCoeff = a := by
  simp only [typedEquiv_apply, decode_some, leadingCoeff_assemble]

/-- P33. The root multiset cardinality is the exact degree on the nonzero branch. -/
@[simp] theorem typedEquiv_natDegree [IsAlgClosed K] (e : A ≃ K)
    (a : NonzeroCoefficient K) (M : Multiset A) :
    (typedEquiv e (some (a, M))).natDegree = M.card := by
  rw [← IsAlgClosed.card_roots_eq_natDegree, typedEquiv_roots, Multiset.card_map]

/-- P34. Membership in a coefficient subsemiring is an exact condition on typed data. -/
theorem typed_coefficient_range [IsAlgClosed K] {R : Type*} [Semiring R]
    (f : R →+* K) (e : A ≃ K) (d : Data K A) :
    (∃ p : R[X], p.map f = typedEquiv e d) ↔
      ∀ n : ℕ, (typedEquiv e d).coeff n ∈ f.rangeS := by
  exact Polynomial.mem_map_rangeS f

end RootProducts

section Coefficients

variable (R : Type u) [Semiring R]

/-- P35. Every univariate polynomial is exactly a finitely supported coefficient function. -/
def coefficientEquiv : R[X] ≃ (ℕ →₀ R) :=
  (Polynomial.toFinsuppIso R).toEquiv.trans AddMonoidAlgebra.coeffEquiv

/-- P36. Coefficient encoding gives the actual polynomial coefficient at every exponent. -/
@[simp] theorem coefficientEquiv_apply (p : R[X]) (n : ℕ) :
    coefficientEquiv R p n = p.coeff n := rfl

/-- P37. The inverse coefficient encoding reconstructs each coefficient exactly. -/
@[simp] theorem coefficientEquiv_symm_coeff (v : ℕ →₀ R) (n : ℕ) :
    ((coefficientEquiv R).symm v).coeff n = v n := rfl

/-- P38. Finite coefficient data retains addition. -/
@[simp] theorem coefficientEquiv_add (p q : R[X]) :
    coefficientEquiv R (p + q) = coefficientEquiv R p + coefficientEquiv R q := by
  ext n
  exact Polynomial.coeff_add p q n

/-- P39. Polynomial multiplication becomes finite convolution, not pointwise multiplication. -/
theorem coefficientEquiv_mul (p q : R[X]) (n : ℕ) :
    coefficientEquiv R (p * q) n =
      ∑ ij ∈ Finset.antidiagonal n, coefficientEquiv R p ij.1 * coefficientEquiv R q ij.2 :=
  Polynomial.coeff_mul p q n

/-- P40. A monomial has exactly its specified finitely supported coefficient. -/
@[simp] theorem coefficientEquiv_monomial (n : ℕ) (a : R) :
    coefficientEquiv R (monomial n a) = Finsupp.single n a := by
  ext m
  simpa only [coefficientEquiv_apply, Finsupp.single_apply] using
    (Polynomial.coeff_monomial (R := R) (n := n) (a := a) (m := m))

end Coefficients

section MultivariateCoefficients

variable (σ : Type u) (R : Type v) [CommSemiring R]

/-- P41. Multivariate polynomials use finite coefficient support on finite exponent vectors. -/
def mvCoefficientEquiv : MvPolynomial σ R ≃ ((σ →₀ ℕ) →₀ R) :=
  AddMonoidAlgebra.coeffEquiv

/-- P42. Multivariate encoding retains the actual coefficient of every exponent vector. -/
@[simp] theorem mvCoefficientEquiv_apply (p : MvPolynomial σ R) (n : σ →₀ ℕ) :
    mvCoefficientEquiv σ R p n = p.coeff n := rfl

/-- P43. The inverse multivariate encoding reconstructs each coefficient exactly. -/
@[simp] theorem mvCoefficientEquiv_symm_coeff (v : (σ →₀ ℕ) →₀ R) (n : σ →₀ ℕ) :
    ((mvCoefficientEquiv σ R).symm v).coeff n = v n := rfl

/-- P44. Multivariate coefficient data preserves addition. -/
@[simp] theorem mvCoefficientEquiv_add (p q : MvPolynomial σ R) :
    mvCoefficientEquiv σ R (p + q) = mvCoefficientEquiv σ R p + mvCoefficientEquiv σ R q :=
  AddMonoidAlgebra.coeff_add p q

/-- P45. Multivariate multiplication is finite convolution of exponent vectors. -/
theorem mvCoefficientEquiv_mul [DecidableEq σ] (p q : MvPolynomial σ R) (n : σ →₀ ℕ) :
    mvCoefficientEquiv σ R (p * q) n =
      ∑ ij ∈ Finset.antidiagonal n,
        mvCoefficientEquiv σ R p ij.1 * mvCoefficientEquiv σ R q ij.2 :=
  MvPolynomial.coeff_mul p q n

end MultivariateCoefficients

end GRWTSK.FieldTheoryAndPolynomials.TypedPolynomialDecomposition
