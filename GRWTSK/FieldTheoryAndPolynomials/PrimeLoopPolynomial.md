# Polynomials as exact typed inventories of loop pieces

Local authorship: grwtsk contributors.

## Mathematical consumer and result

The conversation requests a decomposition of both individual loops and the family
of loops, with distinct types that can represent polynomials. This module is the
explicit consumer joining the three preceding layers. It also connects their
types to the actual prime-root continued-fraction samples already in the repository.

Fix any complex fulcrum `c`. The direction type has two open signed branches and
two separate boundary constructors. A noncentral root retains its exact positive
radius inside the fiber of the least prime at least its squared radius, together
with the complete direction code. A separate constructor represents `c` itself.
The resulting `rootEquiv c` is an actual equivalence with the whole complex plane.

For every univariate complex polynomial there is then exactly one datum of the form

\[
\mathsf{Zero}\quad\text{or}\quad
(a,M),\qquad a\in\mathbb C\setminus\{0\},\quad
M\in\operatorname{Multiset}(\mathsf{RootCode}).
\]

The scalar is the leading coefficient. The multiset is the polynomial's complete
root multiset transported through the inverse root-coordinate equivalence.
Repeated roots are retained as repeated occurrences. The zero polynomial and
nonzero constants are separate, unambiguous cases.

The further result `decomposedEquiv c` replaces that multiset by an exact nested
inventory. It retains the center multiplicity, finitely many occupied prime
shells, finitely many occupied exact radii in each shell, and finitely supported
counts on each open branch and on the two distinct boundaries of each loop.
Both reconstruction identities are proved, including preservation of every
inventory entry. This gives a precise meaning to a collection of polynomials
defined by decomposed types.

## Exact source identities and attribution

- Repository starting revision: `15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`.
- Coordinating issue: [grwtsk/math#1873](https://github.com/grwtsk/math/issues/1873),
  continuing the actual loops and signed-error bridge in #1872.
- Lean: `leanprover/lean4:v4.34.1`; release source commit
  `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Conversation locator C4: the request to bifurcate both loops and their set, then
  define all polynomials using the decomposed types. The construction below is
  the chosen mathematical model, not a claim that the informal wording determines
  a unique representation.
- Local dependencies supplied in the same change:
  [TypedCircleDecomposition](../ConvexAndDiscreteGeometry/TypedCircleDecomposition.lean),
  [PrimeShellDecomposition](../ConvexAndDiscreteGeometry/PrimeShellDecomposition.lean),
  and [TypedPolynomialDecomposition](TypedPolynomialDecomposition.lean), each with
  its own complete argument and declaration-level provenance.
- Exact preceding arithmetic/geometric source:
  [PrimeRootContinuedFraction](../NumberTheory/PrimeRootContinuedFraction.lean) and
  [PrimeRootLoops](../NumberTheory/PrimeRootLoops.lean) at the starting revision.
  These provide the actual signed errors, strict alternation, original loop
  position, vanishing point, and reciprocal chart identity. No new continued
  fraction sequence or unproved sign assumption is substituted.
- Mathlib contributors, [Data/Finsupp/Multiset.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Finsupp/Multiset.lean):
  `Multiset.toFinsupp`, the additive equivalence between finite multisets and
  finitely supported natural multiplicities. File byline: Johannes Hoelzl
  (spelled Hölzl in the upstream source).
- Mathlib contributors, [Data/Finsupp/Option.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Finsupp/Option.lean):
  `Finsupp.optionEquiv`, separating the center count from noncentral counts.
- Mathlib contributors, [Data/Finsupp/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Finsupp/Basic.lean):
  `Finsupp.sumFinsuppAddEquivProdFinsupp` and `Finsupp.curryAddEquiv`, for exact
  branch separation and exact radius/direction currying.
- Mathlib contributors, [Data/Finsupp/ToDFinsupp.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Finsupp/ToDFinsupp.lean):
  `sigmaFinsuppEquivDFinsupp`, grouping counts by their dependent prime-shell type.
- Mathlib contributors, [Algebra/Group/Finsupp.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Group/Finsupp.lean)
  and [Data/DFinsupp/Defs.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/DFinsupp/Defs.lean):
  `Finsupp.mapRange.addEquiv` and `DFinsupp.mapRange.addEquiv`, transporting
  zero-preserving additive equivalences through finite-support families.
- Mathlib contributors, [Algebra/Polynomial/Roots.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Roots.lean)
  and [FieldTheory/IsAlgClosed/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/FieldTheory/IsAlgClosed/Basic.lean):
  the underlying leading-coefficient/root-product reconstruction and the equality
  between root count and degree in an algebraically closed field, used through
  the adjacent typed polynomial module.

All these are adaptations/compositions of the named existing mathematics with
locally authored proofs and interfaces. No new fundamental theorem of algebra,
prime infinitude theorem, or prior-art novelty is claimed. The code imports the
upstream modules rather than copying their source or altering upstream licensing.

## Complete analytic argument

### A1. From a typed loop to every complex root

The circle-piece source proves an equivalence from

\[
\mathsf{Piece}=(\mathbb R_{>0}\sqcup\mathbb R_{<0})
\sqcup\{\mathsf{vanishing},\mathsf{antipode}\}
\]

to the unit circle. A finite signed parameter decodes by

\[
U(e)=\frac{1-e^2}{1+e^2}+i\frac{2e}{1+e^2},
\]

while the two boundary points decode to `1` and `-1`. It explicitly proves
both inverse laws, so the parameter and boundary identity are never lost.

The prime-shell source uses

\[
\pi(r)=\min\{p:p\text{ is prime and }r^2\le p\},\quad r>0.
\]

Prime infinitude proves existence. The shell `S_p` retains the full positive
radius and the proof `pi(r)=p`. Thus a root code is either the center or
`(p,r,d)` with `r` in `S_p` and `d` a direction piece. Decode by

\[
z(c;\mathsf{center})=c,\qquad
z(c;p,r,d)=c+r\,\operatorname{decode}(d).
\]

For `z` different from `c`, the inverse recovers `r=|z-c|>0`, the normalized
unit direction `(z-c)/r`, its unique piece, and the unique prime label of `r`.
For `z=c`, it returns the center constructor. The composed proven equivalences
therefore yield `RootCode` equivalent to `Complex`, for every fixed `c`.

The same argument covers roots at arbitrary radii, including all radii between
successive square roots of primes. The earlier radius-sqrt-prime loops occur at
the upper boundary of their respective shells and keep their exact labels.

### A2. From the complete root type to every complex polynomial

The adjacent polynomial source proves the following for any algebraically closed
field `K`: every nonzero univariate polynomial is its nonzero leading coefficient
times the product of its linear factors, with its full root multiset including
multiplicity. The zero polynomial is represented separately. Transporting the
roots through the equivalence in A1 gives

\[
D_c(a,M)=a\prod_{k\in M}(X-z(c;k)).
\]

The empty product is one, so an empty multiset with scalar `a` yields the
nonzero constant `a`. A product of the displayed monic linear factors is monic;
therefore its product with nonzero `a` is nonzero and has leading coefficient
`a`. Its roots are exactly the decoded multiset, with repetitions retained.
Consequently decoding and then encoding recovers both `a` and `M`.

Conversely, encode a nonzero polynomial using its actual leading coefficient
and actual root multiset, then decode the transported roots. Algebraic closure
and the root-product reconstruction identity recover the exact original
polynomial. The zero case is immediate. These two identities prove
`polynomialEquiv c`. Its nonzero degree is the cardinality of `M`.

The multiset, rather than a set or an ordered list, matters: a set forgets
repeated roots, and an ordered list would give multiple orderings of the same
polynomial. Neither defect is present in the proved equivalence.

### A3. Decomposing the entire finite collection of occupied loops

A finite multiset on any type is equivalent to a finitely supported function
from that type to natural numbers, by assigning each element its multiplicity.
Reconstruction repeats each element its stored number of times. This preserves
zero counts, all positive counts, and the sum of multiplicities.

Apply that fact to the root code, then reorganize the indices in four reversible
steps:

1. An optional-root index separates the natural count of the center from the
   finitely supported counts of noncentral codes.
2. A dependent prime index groups the noncentral counts into a finitely supported
   dependent family of shells. The radius type depends on that actual prime.
3. Within each shell, curry the radius/direction pair. This gives finitely many
   occupied exact radii, each carrying its finite direction counts.
4. Split the direction sum into positive parameters, negative parameters, and
   the two distinct boundary values. This separates counts without identifying
   any parameters or endpoints.

Using `FinSupp(A,B)` for finitely supported functions, the resulting types are

\[
\begin{aligned}
\mathsf{PieceInventory}
&=\bigl(\operatorname{FinSupp}(\mathbb R_{>0},\mathbb N)
\times\operatorname{FinSupp}(\mathbb R_{<0},\mathbb N)\bigr)
\times\operatorname{FinSupp}(\mathsf{BoundaryPoint},\mathbb N),\\
\mathsf{ShellInventory}(p)
&=\operatorname{FinSupp}(S_p,\mathsf{PieceInventory}),\\
\mathsf{Inventory}
&=\mathbb N\times\bigoplus_{p\text{ prime}}\mathsf{ShellInventory}(p).
\end{aligned}
\]

The dependent direct sum in the last line means finite support across the prime
indices. Finiteness appears at every level where a polynomial can occupy only
finitely many values; it does not make the underlying set of real radii or real
arc coordinates finite or countable.

Each step is a named upstream equivalence. The maps applied inside finite-support
structures are additive equivalences, hence send zero to zero, preserving finite
support. Their composition is `inventoryEquiv`. Its central, positive, negative,
and boundary count theorems reduce to the original multiset count at precisely
the same typed root. Both inverse laws then reassemble every multiplicity and
recover the original inventory from any permitted finite inventory.

Finally retain the zero-polynomial case and nonzero scalar and replace the root
multiset in A2 by this inventory. Composing the equivalences gives

\[
\boxed{\quad
\mathbb C[X]\simeq
\{\mathsf{zero}\}\sqcup
\bigl((\mathbb C\setminus\{0\})\times\mathsf{Inventory}\bigr).
\quad}
\]

This is `decomposedEquiv c`, with both directions proved on all inputs. It has no
polynomial-degree bound and does not depend on the center being numerically known.

### A4. Return to the original prime-root continued fractions

For a prime `p`, place the finite error coordinate on the upper boundary radius
`sqrt(p)` of its shell. This is `primeErrorCode p e`. Expanding the decoder gives
exactly `c+sqrt(p)*U(e)`, the existing `PrimeRootLoops.position`; the equality is
proved, rather than inferred from a visual similarity.

Set `e` to the actual error of the `n`th continued-fraction convergent to
`sqrt(p)`. The resulting `sampleCode` decodes exactly to the existing sample.
The arithmetic source proves every such finite error nonzero and the product of
consecutive errors negative. The circle-piece sign theorems therefore give
an open branch tag on every finite sample and opposite tags on consecutive
samples. This uses only sign alternation; it does not assert equal magnitudes or
that consecutive points are complex conjugates.

The exact sample equality also transfers the earlier chart identity:

\[
\frac{\sqrt p+\operatorname{Re}(z_n-c)}{\operatorname{Im}(z_n-c)}
=\frac1{e_n}.
\]

Thus the typed samples preserve the connection between approximation-error sign
and reciprocal/projective-coordinate sign. At `e=0`, decoding gives the existing
vanishing point `c+sqrt(p)`. This is an ordinary loop point, distinct from the
fulcrum, and retains the vanishing boundary constructor. No finite actual sample
is claimed to attain it. The original interpolation and punctured-limit results
remain in the imported earlier source.

### A5. Binary decomposition gives genuine polynomial factors

Let `P` be any decidable predicate on the complete root code. It may select a
branch within a loop, an entire loop radius, a prime shell, or any combination
of these. Filtering a finite root multiset by `P` and its complement partitions
every occurrence exactly once:

\[
M=M_P+M_{\neg P}.
\]

The product of factors over a multiset sum equals the product of the separate
products. Retaining scalar `a` on the first factor and scalar one on the second
therefore gives

\[
D_c(a,M)=D_c(a,M_P)D_c(1,M_{\neg P}).
\]

This is the concrete `polynomial_partition` theorem. Applying it again to either
result refines the decomposition further. Conversely, `polynomialEquiv_mul`
multiplies scalars and joins root multisets exactly. These identities justify
composition and decomposition of the represented polynomials, in addition to
the underlying type classification.

The factors here lie in `Complex[X]`. A geometric partition need not preserve a
smaller coefficient field. For example, with `c=0`, the upper/lower root partition of
`X^2+1` yields `X-i` and `X+i`, whose coefficients are not rational. The generic
`typed_coefficient_range` theorem in the polynomial source separately states the
exact coefficient-range restriction. No claim bypasses Galois constraints over
the rationals.

## Per-declaration correspondence

All names below belong to
`GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`. Labels match source
docstrings. Each reference names the exact local or pinned upstream result
described above; no unproved conclusion is assumed as a hypothesis.

| Label | Declaration | Actual domain or hypotheses | Source, argument, and consumer |
| --- | --- | --- | --- |
| P1 | `RootCode` | Typed direction and prime-shell root type | A1; specialization of `PrimeShellDecomposition.RootCode`. |
| P2 | `rootEquiv` | Arbitrary `c : Complex` | A1; prime-shell equivalence applied to the proved circle-piece equivalence. |
| P3 | `Data` | Nonzero complex scalar and finite multiset, or zero | A2; `TypedPolynomialDecomposition.Data`. |
| P4 | `polynomialEquiv` | Arbitrary `c : Complex` | A2; `TypedPolynomialDecomposition.typedEquiv` using actual complex algebraic closure. |
| P5 | `polynomial_decode_encode` | Any complex polynomial | A2; composed equivalence's `apply_symm_apply`. |
| P6 | `polynomial_encode_decode` | Any permitted `Data` | A2; composed equivalence's `symm_apply_apply`. |
| P7 | `polynomialEquiv_some` | Nonzero scalar, finite root multiset | A2; `typedEquiv_apply`, `decode_some`, and explicit `assemble`. |
| P8 | `polynomialEquiv_none` | Arbitrary center | A2; explicit zero branch. |
| P9 | `polynomialEquiv_constant` | Nonzero scalar, empty multiset | A2; empty product and `assemble_zero`. |
| P10 | `polynomialEquiv_natDegree` | Nonzero scalar, finite multiset | A2; exact `typedEquiv_natDegree`. |
| P11 | `PieceInventory` | Finite counts over each signed subtype and both boundaries | A3; retains every parameter and endpoint separately. |
| P12 | `pieceInventoryEquiv` | Natural finite counts on `Code` | A3; two uses of `sumFinsuppAddEquivProdFinsupp` and product congruence. |
| P13 | `ShellInventory` | One actual prime subtype | A3; finite support on that prime's retained-radius fiber. |
| P14 | `shellInventoryEquiv` | A prime-indexed radius/piece finite count map | A3; `curryAddEquiv` then zero-preserving `Finsupp.mapRange.addEquiv`. |
| P15 | `Inventory` | Center count and finite dependent shell counts | A3; natural center multiplicity and `DFinsupp` over primes. |
| P16 | `inventoryEquiv` | Any finite multiset of root codes | A3; `Multiset.toFinsupp`, `optionEquiv`, `sigmaFinsuppEquivDFinsupp`, and dependent additive transport. |
| P16a | `rootMultiplicity` | Root multiset and exact root code | A3; actual `Multiset.count`, with classical equality decisions. |
| P17 | `inventory_center_count` | Any finite root multiset | A3; the center entry definitionally equals the actual center count. |
| P18 | `inventory_upper_count` | Prime, radius in its fiber, positive parameter | A3; positive branch entry equals the count of that exact code. |
| P19 | `inventory_lower_count` | Prime, radius in its fiber, negative parameter | A3; negative branch entry equals the count of that exact code. |
| P20 | `inventory_boundary_count` | Prime, radius in its fiber, either boundary | A3; separate boundary entry equals the count of that exact code. |
| P21 | `inventory_reconstruct` | Any finite root multiset | A3; full composite inverse law, preserving multiplicities. |
| P22 | `inventory_roundtrip` | Any permitted nested finite inventory | A3; reverse inverse law, excluding redundant representations. |
| P23 | `DecomposedData` | Zero or nonzero scalar and inventory | A3; retains the polynomial's outer zero distinction. |
| P24 | `dataInventoryEquiv` | Every permitted decomposed datum | A3; option/product congruence with inverse inventory equivalence. |
| P25 | `decomposedEquiv` | Arbitrary complex center | A2–A3; composition covers all complex univariate polynomials. |
| P26 | `decomposed_decode_encode` | Any complex polynomial | A3; polynomial reconstruction after full typed decomposition. |
| P27 | `decomposed_encode_decode` | Any permitted decomposed polynomial datum | A3; exact inventory and scalar reconstruction. |
| P28 | `primeErrorCode` | Actual prime subtype, any real error | A4; `primeBoundary` and `finiteCode`. |
| P29 | `primeErrorCode_decode` | Center, prime, any real error | A4; `rootEquiv_primeBoundary`, `decode_finiteCode`, and the definitions of the earlier `position`/`point`/`root`. |
| P30 | `sampleCode` | Actual prime subtype, natural convergent index | A4; uses the existing actual `signedError`. |
| P31 | `sampleCode_decode` | Center, prime, convergent index | A4; P29 at the actual error, giving the original sample exactly. |
| P32 | `sample_branch_ne_none` | Prime, finite convergent index | A4; `signedError_ne_zero` and `branch_finiteCode_none_iff`. |
| P33 | `sample_branch_alternates` | Prime, consecutive convergent indices | A4; actual `signedError_alternates`, `mul_neg_iff`, and strict-sign branch equivalences. |
| P34 | `primeErrorCode_zero` | Center, prime, zero error | A4; P29 and the existing `position_zero`. |
| P35 | `sampleCode_reciprocal_chart` | Center, prime, finite convergent index | A4; exact P31 substitution into the existing `sample_reciprocal_chart`. |
| P36 | `polynomialEquiv_mul` | Two nonzero scalars and two finite root multisets | A5; `typedEquiv_mul`, retaining nonzero scalar proof and all occurrences. |
| P37 | `polynomial_partition` | Nonzero scalar, finite multiset, decidable root predicate | A5; `assemble_partition`, scalar retained exactly once. |

## Scope, comparison, and counterexamples

- The full `decomposedEquiv` applies to every degree in `Complex[X]`. The generic
  coefficient source separately covers `R[X]` for any semiring and multivariate
  polynomials for any commutative semiring. It does not assert that arbitrary
  multivariate polynomials factor into linear terms indexed by complex points.
- The root classification is an equivalence of types. There is no topology on
  the disjoint type, and no claim that unglued pieces already form a topological
  circle. Prime shell labels are a specified indexing choice, not intrinsic
  arithmetic invariants of the polynomial.
- Full radii and full signed parameters remain present. For example, radius one
  belongs to shell two, even though it is not the square root of a prime. Dropping
  that radius would prevent coverage of the complex plane. Retaining only a sign
  would identify infinitely many distinct roots. Retaining only a set of roots
  would identify polynomials with different repeated-root multiplicities.
- The zero polynomial has its own outer constructor; its algebraic zero set is
  not misrepresented as a finite multiset. Mathlib's finite roots convention at
  zero is never used as a replacement for that full zero set.
- The center root and the vanishing boundary of each positive-radius loop are
  different types and different points. Center multiplicity is not inferred from
  the boundary count.
- These classical, noncomputable equivalences do not imply a finite integer or
  finite-bit description of arbitrary real or complex coordinates, an efficient
  numerical decoder, a radical formula, transcendence, or a dynamical bifurcation.
- Geometric polynomial partition is over the complex field. The rational
  counterexample in A5 shows why it cannot establish rational factorization
  without separate coefficient constraints.
- The coefficient-side representation supplies another exact way to describe
  all polynomials without using their roots. It is a useful independent check on
  scope and operations; it is not an independent proof of algebraic closure or a
  second proof of the root-coordinate equivalence.
- Separate-agent analytic review is internal to this task. It is distinct from
  source elaboration, fresh kernel replay, transitive axiom inspection, external
  mathematical peer review, and an independent kernel implementation.

## Verification and exact source digest

Source SHA256:
`e247cbd83e39c2da945be8602d127142f55948a556e9e54fb1b5c0fd53b2085e`.

This module contains 38 named source declarations, including 22 theorems. The
complete four-module change contains 147 declarations, including 98 theorems.

- Pinned source/API inspection: **PERFORMED**.
- Combined warning-as-error build: **PASS**, exit 0, 3002 jobs, using
  `lake build --wfail GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`.
- Complete analytic argument A1–A5: **DOCUMENTED**.
- Separate-agent source analytic review: **PASS**, covering exact inventory
  entries and inverse laws, zero/constants/multiplicities, actual sample equality,
  strict-sign alternation, reciprocal chart, and field scope of binary factors.
- Separate-agent companion analytic review: **PASS** after making the center
  `c=0` explicit in the rational-factor counterexample. The source is unchanged.
- Fresh kernel replay of the final imported closure: **PASS**, exit 0, using
  `lake env leanchecker --fresh -v GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`.
- Transitive axiom audit of all 147 named source declarations: **PASS**, exact
  declaration coverage; the only reported dependencies are `propext`,
  `Classical.choice`, and `Quot.sound`. No `sorryAx` or added axiom occurs.
- External peer review and independent external kernel implementation: **NOT_PERFORMED**.

The coordinating issue records publication and the actual results at these source bytes. Development
elaboration errors were corrected before the successful build; none is recorded
as a passing check. Operational programs and logs are kept outside maintained
mathematical source.
