# Exact polynomial reconstruction from typed root data

Authorship: grwtsk contributors. License: MIT, as in the repository root.

## Mathematical consumer and scope

The user asked for decomposed types both inside loops and across the family of
loops, with those types defining the collection of all polynomials. This module
provides the final algebraic interface. It accepts any proved equivalence
between a root-coordinate type and an algebraically closed field. It then
represents every univariate polynomial exactly, including zero, constants,
repeated roots, and arbitrary finite degree.

The geometric consumer may choose a coordinate type built from a distinguished
center, prime-indexed radial shells, and pieces of a circle. None of those
geometric choices is assumed here. In particular, the module does not assume
that circles of radii exactly `sqrt p` cover the complex plane. A consumer must
provide the actual equivalence of its complete coordinate type with the field.

The field is generic in the root-factorization statements. The intended
specialization is the complex field, whose `IsAlgClosed` instance is supplied
by Mathlib's fundamental theorem of algebra. Separate finite coefficient
equivalences cover univariate polynomials over any semiring and multivariate
polynomials over any commutative semiring. The multivariate result is a
coefficient representation, not a factorization into linear root factors.

## Exact data types and equivalences

For a field `K` and a root-coordinate type `A`, the data type is

\[
\operatorname{Data}(K,A)
=\operatorname{Option}\bigl(K^{\ne0}\times\operatorname{Multiset}(A)\bigr),
\qquad K^{\ne0}=\{a\in K:a\ne0\}.
\]

`none` is the sole code for the zero polynomial. A value `some (a, M)`
retains a nonzero scalar and a finite unordered multiset of root labels.
Multisets preserve repetitions: a label occurring twice supplies two factors.
For any function `root : A → K`, define

\[
\operatorname{assemble}(\mathrm{root},a,M)
=a\prod_{r\in M}\bigl(X-\mathrm{root}(r)\bigr).
\]

The product of an empty multiset is one, so `some (a, 0)` represents the
nonzero constant polynomial `C a`. `decode root` maps `none` to zero and maps
`some (a, M)` to this displayed product.

For an algebraically closed field, `rootEquiv` gives

\[
\operatorname{Data}(K,K)\simeq K[X].
\]

For any equivalence `e : A ≃ K`, `typedEquiv e` gives

\[
\boxed{\operatorname{Data}(K,A)\simeq K[X].}
\]

This is an equivalence of underlying types with exact inverse identities. It
is not declared to be a ring equivalence: the option and multiset data does
not come equipped here with an independently defined ring structure. The
explicit multiplication theorem below supplies the relevant operation law.

The construction of the inverse uses Mathlib's actual `leadingCoeff` and
`roots`, not supplied candidate roots or an assumed factorization. The root
multiset of a polynomial and the zero test are noncomputable in this generic
setting. The equivalence makes no claim to a formula by radicals or to an
algorithm for arbitrary complex input.

## Complete ordinary proof

### 1. Reconstructing and recovering a nonzero root product

Every factor `X - C(root r)` is monic. A finite product of monic polynomials
is monic, including the empty product. Multiplication by `C a` consequently
has leading coefficient exactly `a`. If `a ≠ 0`, the reconstructed polynomial
is nonzero, because a polynomial with nonzero leading coefficient cannot be
zero.

The roots of a product of linear factors are the multiset of their roots,
counted with multiplicity. Multiplication by a nonzero constant does not
change that multiset. Thus

\[
\operatorname{roots}(\operatorname{assemble}(\mathrm{root},a,M))
=M.\operatorname{map}(\mathrm{root})\qquad(a\ne0).
\]

Taking `root = id` shows that reconstructing a nonzero data value and then
recording its leading coefficient and roots returns exactly its original
scalar and original multiset. The zero branch also returns exactly. This
direction, `encode_decode`, holds over every field: the constructed
polynomial already has an explicit product of linear factors, so algebraic
closure is unnecessary for it.

### 2. Recovering an arbitrary polynomial

Define `encode p` to be `none` if `p = 0`. Otherwise it is

\[
\operatorname{some}\bigl(\operatorname{leadingCoeff}(p),
                         \operatorname{roots}(p)\bigr).
\]

For a nonzero polynomial, its leading coefficient is nonzero, so this value
meets the subtype condition in `NonzeroCoefficient`.

Over an algebraically closed field, the root multiset has cardinality equal
to the polynomial's natural degree. Mathlib's factorization theorem then
gives the exact identity

\[
C(\operatorname{leadingCoeff}(p))
\prod_{r\in\operatorname{roots}(p)}(X-Cr)=p.
\]

The zero case is handled separately. Therefore decoding the encoded data
recovers every polynomial. Together with the previous direction, this gives
`rootEquiv`. Algebraic closure is used precisely in this direction to ensure
that no positive-degree factor without a root remains.

### 3. Transporting a typed decomposition of roots

An equivalence `e : A ≃ K` maps finite multisets of `A` to finite multisets
of `K`. Mapping by `e.symm` reverses that operation, because both pointwise
composites are the identity. Scalar values and the option tag are unchanged.
The resulting `dataEquiv e` composed with `rootEquiv` is `typedEquiv e`.

Its forward map is exactly `decode e`. Its inverse maps a nonzero polynomial
to its leading coefficient and its root multiset relabeled by `e.symm`; zero
maps to `none`. The two inverse identities prove both injectivity and
surjectivity. Thus the root-coordinate decomposition neither merges distinct
polynomial data nor omits a polynomial.

On the nonzero branch, the roots are `M.map e`, the leading coefficient is
`a`, and the degree is `M.card`. The last identity follows by applying the
algebraically closed-field root-count theorem and observing that mapping a
multiset preserves its cardinality.

### 4. Multiplication and binary partition

Finite products respect multiset addition. Therefore, for all scalars
`a, b`, all root multisets `M, N`, and any root-label function,

\[
\operatorname{assemble}(\mathrm{root},ab,M+N)
=\operatorname{assemble}(\mathrm{root},a,M)
 \operatorname{assemble}(\mathrm{root},b,N).
\]

This follows by distributing the multiset map over addition, separating the
finite product, using `C(ab) = C(a)C(b)`, and commuting the scalar factors.
No algebraic closure or injectivity of the root-label function is needed for
this identity. `typedEquiv_mul` specializes it to nonzero typed data, where
`ab ≠ 0` follows from the field property.

For a predicate `P` with decidable membership, every occurrence in a multiset
belongs either to `P` or its complement, and cannot belong to both. Hence

\[
M=M_P+M_{\neg P},
\quad M_P=M.\operatorname{filter}(P).
\]

Applying the multiplication identity with scalars `a` and `1` gives

\[
\operatorname{assemble}(\mathrm{root},a,M)
=\operatorname{assemble}(\mathrm{root},a,M_P)
 \operatorname{assemble}(\mathrm{root},1,M_{\neg P}).
\]

The original scalar is retained exactly once. Filtering preserves each
multiplicity within the branch containing its root label. A geometric
consumer can instantiate `P` by a loop piece, a shell label, the distinguished
center, or another proved property. The operation law concerns polynomial
multiplication; functional substitution of one polynomial into another is a
different operation and is not identified with multiset addition.

### 5. Coefficient restrictions

For any semiring homomorphism `f : R →+* K`, a reconstructed polynomial is
the coefficient-wise image of a polynomial over `R` if and only if each of
its coefficients lies in the range subsemiring of `f`:

\[
\bigl(\exists q\in R[X],\;\operatorname{map}(f,q)=\operatorname{decode}(e,d)\bigr)
\iff
\forall n,\;[X^n]\operatorname{decode}(e,d)\in\operatorname{range}(f).
\]

The forward direction follows directly by reading coefficients of the mapped
polynomial. In the reverse direction there are only finitely many nonzero
coefficients, so preimages of those coefficients form a polynomial over `R`.
The formal proof specializes Mathlib's `Polynomial.mem_map_rangeS` theorem.
No injectivity of `f` is assumed for this existence criterion. When `f` is
the standard embedding of the integers or rationals into the complex field,
it precisely selects the corresponding coefficient subclass of the complex
typed polynomial data.

### 6. Finite coefficient representations

For any semiring `R`, a univariate polynomial is equivalently a function
`v : ℕ →₀ R` with finite support. The coefficient at exponent `n` is exactly
`v n`. The inverse constructs the polynomial with those coefficients. The
formal equivalence composes Mathlib's polynomial/additive-monoid-algebra
equivalence with its underlying finite-coefficient equivalence.

Addition is componentwise. Multiplication is finite convolution:

\[
[X^n](pq)=\sum_{i+j=n}[X^i]p\,[X^j]q.
\]

A monomial `a X^n` is the finitely supported function that is `a` at `n` and
zero elsewhere. These statements hold without field or splitting hypotheses.

For a commutative semiring and an arbitrary variable type `σ`, a monomial is
represented by a finite exponent vector `m : σ →₀ ℕ`. A multivariate
polynomial is then equivalently a finitely supported function on those
vectors:

\[
R[X_i:i\in\sigma]\simeq(\sigma\to_0\mathbb N)\to_0 R.
\]

The multivariate coefficient equivalence again retains every coefficient,
preserves addition, and represents multiplication by convolution over pairs
of exponent vectors whose sum is the requested exponent vector. Its displayed
convolution theorem assumes `DecidableEq σ` to use the explicit finite
antidiagonal. The equivalence itself has no such assumption.

## Declaration-level provenance

All primary library sources below refer to Mathlib commit
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with Lean `4.34.1`.
The numbered comments in the Lean source correspond one-for-one to these
entries. Local definitions and combinations are project constructions; the
underlying root-factorization and finite-support theorems are attributed to
Mathlib rather than claimed as new proofs of their foundational results.

Primary repository links (Mathlib contributors; upstream source bylines and
Apache licensing remain with the imported files):

- [Polynomial roots and linear-factor products](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Roots.lean):
  `roots_C_mul`, `roots_multiset_prod_X_sub_C`,
  `C_leadingCoeff_mul_prod_multiset_X_sub_C`.
- [Algebraically closed fields](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/FieldTheory/IsAlgClosed/Basic.lean):
  `IsAlgClosed.card_roots_eq_natDegree`.
- [Univariate polynomial finite-support representation](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Basic.lean):
  `Polynomial.toFinsuppIso`, coefficient definitions, and monomials.
- [Coefficient-map range](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Eval/Subring.lean):
  `Polynomial.mem_map_rangeS`.
- [Multivariate polynomial coefficients](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/MvPolynomial/Basic.lean):
  the actual finite exponent-vector representation and `MvPolynomial.coeff_mul`.
- [Multiset partition](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Multiset/Filter.lean):
  `Multiset.filter_add_not`.

| ID | Declaration | Source and proof role |
| --- | --- | --- |
| P1 | `NonzeroCoefficient` | Local subtype definition retaining the scalar nonvanishing condition. |
| P2 | `Data` | Local option/product/multiset definition with zero separated. |
| P3 | `assemble` | Local explicit scalar-times-linear-factor product. |
| P4 | `linearProduct_monic` | `Polynomial.monic_multiset_prod_of_monic` and `monic_X_sub_C`. |
| P5 | `leadingCoeff_assemble` | P4 and `Polynomial.Monic.leadingCoeff_C_mul`. |
| P6 | `assemble_ne_zero` | P5 and `Polynomial.leadingCoeff_ne_zero`. |
| P7 | `roots_assemble` | `Polynomial.roots_C_mul`, `roots_multiset_prod_X_sub_C`, and multiset map composition. |
| P8 | `assemble_zero` | Empty multiset map/product identities and multiplication by one. |
| P9 | `assemble_mul` | `Multiset.map_add`, `Multiset.prod_add`, `Polynomial.C` multiplicativity, and commutative ring normalization. |
| P10 | `roots_partition` | `Multiset.filter_add_not`; each occurrence is assigned to one branch. |
| P11 | `assemble_partition` | P9 specialized to scalars `a,1`, then P10. |
| P12 | `decode` | Local case distinction on the zero/nonzero data type. |
| P13 | `decode_none` | Definitional zero case of P12. |
| P14 | `decode_some` | Definitional nonzero case of P12. |
| P15 | `decode_some_ne_zero` | P6 with the scalar's stored proof of nonvanishing. |
| P16 | `encode` | Local zero test and the actual polynomial invariants; `leadingCoeff_ne_zero` supplies the subtype proof. |
| P17 | `encode_zero` | Simplification of P16 at zero. |
| P18 | `encode_of_ne_zero` | Simplification of P16 using the supplied nonzero hypothesis. |
| P19 | `encode_decode` | P15, P18, P5, P7, and `Multiset.map_id`; no algebraic closure. |
| P20 | `decode_encode` | `IsAlgClosed.card_roots_eq_natDegree` and `Polynomial.C_leadingCoeff_mul_prod_multiset_X_sub_C`, with a separate zero case. |
| P21 | `rootEquiv` | Equivalence assembled from P19 and P20. |
| P22 | `multisetEquiv` | Local multiset map equivalence; the two inverse equations follow from the pointwise equivalence identities. |
| P23 | `dataEquiv` | `Equiv.optionCongr`, `Equiv.prodCongr`, and P22; preserves the scalar and zero tag. |
| P24 | `typedEquiv` | Composition of P23 and P21. |
| P25 | `typedEquiv_apply` | Definitional expansion and `Multiset.map_map`. |
| P26 | `typed_decode_encode` | P25 and `Equiv.apply_symm_apply`. |
| P27 | `typed_encode_decode` | P25 and `Equiv.symm_apply_apply`. |
| P28 | `decode_injective` | Injectivity of P24 and P25. |
| P29 | `decode_surjective` | Witness from the inverse of P24 and P26. |
| P30 | `typedEquiv_mul` | P9 and P25; `mul_ne_zero` constructs the product scalar's subtype proof. |
| P31 | `typedEquiv_roots` | P25 and P7. |
| P32 | `typedEquiv_leadingCoeff` | P25 and P5. |
| P33 | `typedEquiv_natDegree` | `IsAlgClosed.card_roots_eq_natDegree`, P31, and `Multiset.card_map`. |
| P34 | `typed_coefficient_range` | `Polynomial.mem_map_rangeS` specialized to the reconstructed polynomial. |
| P35 | `coefficientEquiv` | `Polynomial.toFinsuppIso` composed with `AddMonoidAlgebra.coeffEquiv`. |
| P36 | `coefficientEquiv_apply` | Definitional equality with actual `Polynomial.coeff`. |
| P37 | `coefficientEquiv_symm_coeff` | Definitional equality for the inverse coefficient representation. |
| P38 | `coefficientEquiv_add` | Coefficient extensionality and `Polynomial.coeff_add`. |
| P39 | `coefficientEquiv_mul` | `Polynomial.coeff_mul`; explicit finite antidiagonal sum. |
| P40 | `coefficientEquiv_monomial` | `Polynomial.coeff_monomial` and `Finsupp.single_apply`. |
| P41 | `mvCoefficientEquiv` | `AddMonoidAlgebra.coeffEquiv`, using Mathlib's definition of `MvPolynomial`. |
| P42 | `mvCoefficientEquiv_apply` | Definitional equality with actual multivariate coefficients. |
| P43 | `mvCoefficientEquiv_symm_coeff` | Definitional equality for the inverse multivariate representation. |
| P44 | `mvCoefficientEquiv_add` | `AddMonoidAlgebra.coeff_add`. |
| P45 | `mvCoefficientEquiv_mul` | `MvPolynomial.coeff_mul`; finite exponent-vector antidiagonal. |

## Retained hypotheses and boundaries

The root-product section assumes a field. Algebraic closure is explicitly
required for the all-polynomial equivalence and results derived from that
equivalence. The root-coordinate map must be a genuine equivalence for the
typed equivalence: an arbitrary collection of loops or a surjective map with
duplicate codes is insufficient to prove the two exact inverse identities.

The reconstruction of a supplied root multiset, its root and leading
coefficient identities, and its binary product partition use no algebraic
closure. An arbitrary root-label function is allowed in those earlier
statements; injectivity is not claimed for it. Nonzero scalar hypotheses are
retained wherever root recovery or the nonzero branch requires them.

No degree bound is present. In particular, quintics and higher degrees are
included in the algebraically closed-field equivalence. Their inclusion does
not assert solvability by radicals, nor does failure of such solvability imply
transcendence. The result is an exact mathematical representation using roots,
not an independent determination of an unknown root's value.

Finite coefficient support does not imply that arbitrary complex
coefficients admit finite integer encodings. Integer and rational coefficient
polynomials admit such discrete coefficient descriptions; the complex
coefficient representation retains complex data. No cardinality compression
or countable enumeration of all complex polynomials is asserted.

No Kakeya measure, dimension, or smoothness result is used in this module.
Any geometric regularity result belongs to the separate construction that
supplies a root-coordinate equivalence, and is not an algebraic splitting
hypothesis.

## Verification evidence

The file contains 45 labeled declarations: 11 definitions/abbreviations and
34 theorems. There are no `sorry` terms, new axioms, or admitted root or
factorization hypotheses.

On the pinned workspace, the following checks completed successfully:

- `lake env lean GRWTSK/FieldTheoryAndPolynomials/TypedPolynomialDecomposition.lean`:
  exit 0 with no diagnostics.
- `lake build --wfail GRWTSK.FieldTheoryAndPolynomials.TypedPolynomialDecomposition`:
  exit 0, 1983 build jobs, with warnings treated as failures.

The ordinary argument and declaration table above give the complete source-to-statement comparison.

Source SHA256: `e9f8507140901214e0ca244d4b63a91934444a00cb940096a1638e1d1304869f`.

- Integrated warning-as-error build: **PASS**, 3002 jobs, for
  `GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`.
- Fresh kernel replay: **PASS**, exit 0, for the entire imported closure of that
  consumer, using `lake env leanchecker --fresh -v
  GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`. This module's exact
  frozen source is included in the replayed closure.
- Transitive axiom audit: **PASS**, exact coverage of all 147 named declarations
  across the four new modules. Dependencies are confined to `propext`,
  `Classical.choice`, and `Quot.sound`; no `sorryAx` or additional axiom occurs.
- Separate-agent analytic/source review: **PASS**, with complete ordinary proofs,
  actual hypotheses, endpoint cases, multiplicities, coverage, and scope compared.
- External peer review and independent external kernel implementation:
  **NOT_PERFORMED**.

The integrated source has 147 declarations, including 98 theorems. These checks
have separate meanings: a successful build is not used as a substitute for fresh
replay, transitive axiom inspection, or analytic review. Publication and exact
remote readback are recorded in [issue #1873](https://github.com/grwtsk/math/issues/1873).
Operational audit programs and logs are not maintained mathematical source.
