# Quartic reduction at the constructed retained root

Authorship: grwtsk contributors. License: MIT, as in the repository root.

## Mathematical consumer and source correspondence

This module supplies the explicit connection between `RetainedRootField.lean`
and `CenteredQuintic.lean`. It starts with an actual rational quintic coefficient
record, constructs its quotient root algebra, transports the coefficients into
that algebra, derives the root equation, and applies both quartic reduction
identities. The consumer therefore receives a factorization at a constructed
root, without supplying a root equation as a fresh premise.

The controlling conversation source is the user's clarification **“one unkown
root”**, following the proposal about composition, decomposition, and a retained
center. The quotient construction and coefficient transport are the precise
mathematical implementation chosen here. The user did not specify this Lean
construction or a particular numerical quintic. The synthetic and centered
identities are standard polynomial consequences, with no novelty claim.

## Exact construction and hypotheses

Let `a` be the five nonleading rational coefficients of

\[
P(X)=X^5+a_4X^4+a_3X^3+a_2X^2+a_1X+a_0.
\]

The existing coefficient-record constructor gives a monic polynomial of degree
five over `ℚ`. Define

\[
A=\mathbb Q[X]/(P),\qquad r=[X],\qquad
\iota:\mathbb Q\longrightarrow A.
\]

The lifted coefficient record is `(ι(a₄), …, ι(a₀))`. Its polynomial is exactly
`P.map ι`; this equality is proved, not presumed. Evaluation of that lifted
polynomial at an element `x` is `aeval x P`. At the constructed element `r`, this
is the quotient image of `P`, hence zero.

Synthetic division over the commutative algebra `A` gives

\[
P_A(X)=(X-r)Q_r(X)+P_A(r).
\]

The derived equality `P_A(r)=0` removes the remainder. Thus
`synthetic_factorization` proves an equality of actual polynomials over `A`:

\[
P_A(X)=(X-r)Q_r(X).
\]

The same derived root equation supplies the displacement identity

\[
P(r+t)=t\widetilde Q_r(t)
\]

for every `t ∈ A`. Here the left side is Lean's evaluation of the original
rational polynomial in `A`; `centered_factorization` is an evaluation identity,
while `synthetic_factorization` is a polynomial identity.

These factorization identities need no irreducibility premise. Where field
structure is asserted, `Irreducible P` is explicit. Under that premise Mathlib's
quotient field instance supplies nontriviality, so the monic synthetic and
centered quotients have exact degree four. The degree-four declarations use
irreducibility as a sufficient hypothesis; they do not claim it is necessary
for degree four in every quotient algebra.

Neither factorization evaluates the retained root numerically or expresses it
by radicals over `ℚ`. The coefficients of both quartics belong to the constructed
algebra. The file does not claim that the remaining roots already belong to
that algebra or that the construction selects a particular complex embedding.

## Complete primary argument and comparison

Coefficient transport commutes with each sum, product, constant, and power in
the displayed quintic. This proves the mapped-polynomial identity term by term.
Evaluation then commutes with the same scalar transport. By the defining ideal
of the quotient, the image of `P` vanishes. Substituting this proved zero into
the synthetic and binomial identities leaves exactly the two factorization
statements above. Finally, irreducibility makes `(P)` maximal; in the resulting
nontrivial field the displayed leading coefficient one is nonzero, so both
quotients have degree four.

This argument checks the boundary between the two existing constructions:
the rational polynomial being evaluated is the same polynomial used to form
the quotient. It does not substitute an arbitrary root assumption or a chosen
coefficient for the quotient generator. The polynomial-division argument and
the implementation through the existing coefficient-record theorems are two
presentations of the same algebra; they are not independent foundational proofs.

## Per-declaration correspondence

All declarations have namespace
`GRWTSK.FieldTheoryAndPolynomials.RetainedRootReduction`.

| Declaration | Exact source and proof role | Additional hypothesis |
| --- | --- | --- |
| `RootAlgebra` | Specialize `AdjoinRoot` to the polynomial of the actual rational coefficient record. | None. |
| `retainedRoot` | Use the canonical quotient generator `AdjoinRoot.root`. | None. |
| `liftedCoefficients` | Transport all five rational coefficients through the canonical algebra map. | None. |
| `map_polynomial` | Polynomial mapping preserves the operations defining the coefficient record's polynomial. | None. |
| `value_lifted_eq_aeval` | Combine `map_polynomial`, `eval_polynomial`, and `eval_map_algebraMap`. | None. |
| `retainedRoot_is_root` | Apply `RetainedRootField.root_relation` to this exact rational polynomial. | None; the root equation is a conclusion. |
| `synthetic_factorization` | Instantiate `CenteredQuintic.factor_of_root` with the derived root equation. | None. |
| `centered_factorization` | Instantiate `CenteredQuintic.centered_factor_of_root` and transfer evaluation back to the original rational polynomial. | None. |
| `rootAlgebra_isField` | Instantiate `RetainedRootField.quotient_isField`. | `Irreducible (polynomial a)`. |
| `synthetic_quartic_monic` | Instantiate `CenteredQuintic.syntheticQuartic_monic`. | None. |
| `synthetic_quartic_natDegree` | Use the irreducible quotient field instance, then the existing exact synthetic degree theorem. | `Irreducible (polynomial a)`. |
| `centered_quartic_natDegree` | Use the same field instance and the existing exact centered degree theorem. | `Irreducible (polynomial a)`. |

## Pinned sources

- Repository baseline: `grwtsk/math` commit
  `f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783`.
- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib revision: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Local construction and theorem provenance:
  [RetainedRootField.md](RetainedRootField.md) and
  [CenteredQuintic.md](CenteredQuintic.md).
- Inspected upstream APIs:
  [polynomial mapping and evaluation](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Eval/Defs.lean),
  [evaluation after scalar extension](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/AlgebraMap.lean),
  and [the irreducible quotient field instance](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/RingTheory/AdjoinRoot.lean).

## Verification status

Local checks were performed on 2026-12-09. The Lean source SHA-256 is
`00c94eec1edf187f0bed212dc21f962747cb7cf15b07c5e343a93dead327bdc3`.
The file contains 12 named declarations, including nine theorems.

- Pinned API inspection: **PERFORMED**.
- Direct module elaboration: **PASS**, exit code 0 and no diagnostics, with
  `lake env lean GRWTSK/FieldTheoryAndPolynomials/RetainedRootReduction.lean`.
- Source re-elaboration at trust level zero: **PASS**, exit code 0, with
  `lake env lean --trust=0 ../tmp/RetainedRootReductionAxiomAudit.lean`.
- Transitive axiom audit: **PASS** for all 12 named declarations. The replay
  file began with the exact final source, followed by each declaration's
  `#print axioms` command. Every declaration was present in order. Dependencies
  were empty or drawn only from `propext`, `Classical.choice`, and `Quot.sound`;
  no `sorryAx` appeared.
- Separate-agent analytic review: **PERFORMED** for the exact source bytes; no correctness blocker identified. This is internal AI-assisted review, not external peer review.

The replay log SHA-256 is
`167bb2cfb496d531afa20cb0f6d4af195c28699256139fa1d915452862546277`.
The first elaboration exposed that the polynomial map identities needed to be
listed explicitly for simplification, plus two local-instance style warnings.
Those were corrected without changing any statement or adding hypotheses.

Successful local elaboration and replay are evidence for these exact source
bytes and dependencies. They do not by themselves constitute independent
analytic review or the repository's mathematical-acceptance decision.

The separate Galois-action module uses an embedded field `F(r)`. This file does not itself prove an isomorphism from the abstract quotient realization to that embedded realization; it proves the scalar-extension and quartic-reduction connection stated above.

Final aggregate verification: **PASS** for warning-as-error build, fresh imported-environment kernel replay, and the complete named-declaration axiom audit. Exact final source hashes, commands and evidence boundaries are recorded in [RetainedRoot.md](RetainedRoot.md).
