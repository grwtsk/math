# Typed decomposition of each circle

Local authorship: grwtsk contributors.

## Mathematical consumer

The user asks to bifurcate both individual prime-root loops and the collection of loops, then use those decomposed types to represent polynomials. This module supplies the first layer: a lossless, disjoint decomposition of each unit direction. A consuming module may scale and translate the unit circle, attach an index for a family of circles, and retain enough radial data to represent arbitrary complex values. Those further operations are not assumptions of the present proofs.

The representation is

\[
\mathsf{Code}
=\bigl(\{e\in\mathbb R:0<e\}\sqcup\{e\in\mathbb R:e<0\}\bigr)
\sqcup\{\mathsf{vanishing},\mathsf{antipode}\}.
\]

It retains the full real coordinate on either open arc and gives the two boundary points their own constructors. An additional `Option Branch` tag records upper, lower, or boundary without claiming that this tag alone reconstructs a point. Explicit maps prove

\[
\mathsf{Code}\simeq\mathsf{Circle}.
\]

This is an equivalence of types, established by two inverse identities. No topology is installed on `Code`. In particular, an unglued disjoint sum of two open arcs and two isolated points does not have the topology of a circle. Recovering circle topology from pieces requires appropriate endpoint gluing or transporting the topology along the equivalence.

## Source identities

- Repository baseline: `grwtsk/math` commit `15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`.
- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib revision: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Conversation locator C3: the repeated request to bifurcate individual loops and the set of loops, retain distinct decomposition types, and use those types to define polynomials.
- Repository primary source: [StereographicCircle.lean](StereographicCircle.lean) and its [complete analytic argument](StereographicCircle.md), at the baseline above. The exact used facts are `direction_norm`, `direction_zero`, `direction_im_pos_iff`, `direction_im_neg_iff`, `direction_ne_neg_one`, `recover_parameter`, `direction_inverseChart`, and `direction_neg_conj`.
- Mathlib contributors, [Analysis/Complex/Circle.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Circle.lean): the actual `Circle` type, `Circle.norm_coe`, `Circle.ext`, and coercions of the two boundary values.
- Mathlib contributors, [Logic/Equiv/Defs.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Equiv/Defs.lean): equivalences with explicit forward and inverse maps, and their injectivity and surjectivity.
- Ordinary real-order trichotomy and the constructors of `Sum`, `Option`, and subtypes provide the disjoint classification. The construction is elementary and makes no novelty claim.

## Complete analytic argument

### A1. The four disjoint kinds of point

Let

\[
U(e)=\frac{1-e^2}{1+e^2}+i\frac{2e}{1+e^2}.
\]

The previously verified geometric source proves that `U(e)` has norm one, that the sign of its imaginary coordinate agrees with the sign of `e`, and that `U(0)=1`. The denominator `1+e²` is positive for every real `e`.

For `e>0`, the code is the upper constructor carrying `e` and the proof of positivity. For `e<0`, it is the lower constructor carrying `e` and its negativity proof. For `e=0`, it is the vanishing constructor. Real trichotomy gives precisely one of those alternatives. The antipode constructor separately supplies `-1`, which no finite `e` represents.

The sums and the distinct boundary constructors make the four possibilities disjoint at the type level. The proof fields in subtypes do not create additional real values: subtype equality is determined by the retained real coordinate. Neither a boundary nor a signed real coordinate is discarded from the complete code.

The `branch` function deliberately retains less information than `Code`: its values are `some upper`, `some lower`, and `none`. The first two occur on their corresponding open arcs; `none` occurs at either boundary. For `finiteCode e`, only the vanishing boundary is possible, and the three tag statements are exactly `e>0`, `e<0`, and `e=0`.

### A2. Exact decoding

Decode either open-arc code by `U(e)`, the vanishing code by `1`, and the antipode code by `-1`. All four outputs have unit norm, so this is a function to Mathlib's actual `Circle`, not merely a complex-valued function with an unproved geometric interpretation.

For a finite error, trichotomy proves `decode(finiteCode(e))=U(e)`: the two strict-sign cases retain exactly `e`; the zero case uses `U(0)=1`. The imaginary-coordinate sign lemmas prove that upper and lower constructors really inhabit their stated open semicircles. Boundary decoding is by definition.

### A3. Exact encoding and the two inverse laws

For a circle point `z`, first test whether `z=-1`. If so, retain the antipode constructor. Otherwise set

\[
e=\frac{\operatorname{Im}z}{1+\operatorname{Re}z}
\]

and apply the finite sign classification. The antecedent `z≠-1`, together with unit norm, supplies the previously proved inverse-chart identity `U(e)=z`; the same prior argument proves that this chart denominator is nonzero. The encoder does not use this quotient in its `z=-1` branch.

For an open-arc input `e`, the existing facts `U(e)≠-1` and

\[
\frac{\operatorname{Im}U(e)}{1+\operatorname{Re}U(e)}=e
\]

show that decoding and re-encoding returns the same real value and the same strict-sign constructor. At `1` the inverse coordinate is zero, recovering the vanishing constructor. At `-1` the initial equality test recovers the antipode constructor. This proves `encode(decode(q))=q` for every complete code `q`.

Conversely, for `z=-1` the decoded encoder is `-1`. For every other circle point, the finite decoding identity followed by the inverse-chart theorem recovers `z`. This proves `decode(encode(z))=z`. These are the two fields required for the explicit equivalence; injectivity and surjectivity of decoding follow immediately. In particular, the construction is both exhaustive and nonredundant.

### A4. Reflection and the scope of a sign flip

Reflection replaces the retained coordinate `e` by `-e` and swaps its strict-sign constructor. It fixes both boundary constructors. Applying it twice returns the original real value because `-(-e)=e`, and retains the same boundary if the input was a boundary. Thus reflection is an involution.

The previously verified identity `U(-e)=conj(U(e))` proves exact conjugation after decoding either open arc. Both real boundary values are fixed by complex conjugation. This gives the conjugation identity for every complete code.

Changing the sign of an error while retaining its absolute value is stronger than two errors having opposite signs. Consequently this reflection theorem makes no assertion that two successive continued-fraction samples are conjugate. The consuming arithmetic module must use the strict-sign tag facts for alternating errors unless it separately proves exact negation.

## Per-declaration correspondence

All names are in `GRWTSK.ConvexAndDiscreteGeometry.TypedCircleDecomposition`. T-labels agree with source docstrings. The assumptions column lists the actual domain or additional hypotheses; no prime, degree, smoothness, or solvability assumptions are hidden.

| Label | Declaration | Actual domain or hypotheses | Source and complete argument |
| --- | --- | --- | --- |
| T1 | `BoundaryPoint` | Two constructors | C3; A1. Retains vanishing and antipodal boundary identities separately. |
| T2 | `Branch` | Two constructors | C3; A1. Supplies upper/lower labels without merging them with boundaries. |
| T3 | `Code` | Positive or negative real subtype, or `BoundaryPoint` | C3; A1. Explicit disjoint sum retains every coordinate and boundary. |
| T4 | `branch` | `Code` | A1. Constructor classification; boundaries return `none`. |
| T5 | `finiteCode` | Any `e : ℝ` | A1. Strict-positive test, strict-negative test, and remaining zero case. |
| T6 | `decode` | `Code` | A2; `direction_norm`. Each branch is an actual unit-circle point. |
| T7 | `encode` | `z : Circle` | A3. Tests `z=-1` before using the inverse finite chart. |
| T8 | `finiteCode_of_pos` | `e : ℝ`, `0<e` | A1. The positive test selects the upper subtype exactly. |
| T9 | `finiteCode_of_neg` | `e : ℝ`, `e<0` | A1. Negativity excludes positivity and selects the lower subtype. |
| T10 | `finiteCode_zero` | None | A1. Both strict-sign tests fail at zero. |
| T11 | `decode_finiteCode` | Any `e : ℝ` | A2. Trichotomy; T8, T9, T10; `direction_zero`. |
| T12 | `branch_finiteCode_upper_iff` | Any `e : ℝ` | A1. Trichotomy and distinct `Option`/branch constructors. |
| T13 | `branch_finiteCode_lower_iff` | Any `e : ℝ` | A1. The corresponding exact negative-sign classification. |
| T14 | `branch_finiteCode_none_iff` | Any `e : ℝ` | A1. In the finite chart, only zero lacks an open-arc tag. |
| T15 | `decode_upper_im_pos` | `e : {e : ℝ // 0<e}` | A2; `direction_im_pos_iff` and the subtype's actual proof. |
| T16 | `decode_lower_im_neg` | `e : {e : ℝ // e<0}` | A2; `direction_im_neg_iff` and the subtype's actual proof. |
| T17 | `decode_vanishing` | None | A2. The defining boundary value is `1`. |
| T18 | `decode_antipode` | None | A2. The defining other boundary value is `-1`. |
| T19 | `encode_decode` | Any `q : Code` | A3. Four constructors; omitted-point exclusion and exact parameter recovery. |
| T20 | `decode_encode` | Any `z : Circle` | A3. Antipode case or `direction_inverseChart` with `z.norm_coe` and the actual exclusion hypothesis. |
| T21 | `equiv` | `Code ≃ Circle` | A3. Explicit maps T6–T7 and inverse laws T19–T20. |
| T22 | `decode_injective` | Equality of decoded codes | A3; `Equiv.injective`. Exact reconstruction excludes duplicate codes. |
| T23 | `decode_surjective` | Arbitrary circle point | A3; `Equiv.surjective`. Every point has its encoded preimage. |
| T24 | `reflect` | `Code` | A4. Negates the coordinate, swaps signs, and fixes each boundary. |
| T25 | `reflect_involutive` | Any `q : Code` | A4. Double negation on arcs and identity on boundary constructors. |
| T26 | `decode_reflect` | Any `q : Code` | A4; `direction_neg_conj` on arcs and conjugation of real boundary values. |

## Scope and separate comparison

- The full real parameter remains inside the upper/lower subtype. A sign label by itself is insufficient to encode points.
- The encoder uses classical real equality and order decisions. It is an exact mathematical representation, not a claim that arbitrary real coordinates have finite integer descriptions or that these decisions are effective numerical algorithms.
- Both boundary points are needed for a disjoint decomposition of the complete circle. Two closed semicircles overlap at these points and are not used as disjoint types.
- The equivalence handles the actual circle, including points not sampled by any continued-fraction sequence. It does not turn discrete convergents into a finite closed orbit.
- A positive radius and a fulcrum may transport this decomposition to another circle. Families of circles and polynomial representations require their own data and proofs.
- Prime radii alone do not represent every complex number. This module does not claim that they do, or infer any algebraic-degree restriction from geometric sign or boundary types.
- The code's explicit maps prove set-theoretic reconstruction. A homeomorphism for an unglued disjoint-sum topology is neither asserted nor supplied.
- A1–A4 are a direct analytic reconstruction of the sign decomposition and inverse maps, documented by the module author. Separate-agent and kernel checks are recorded separately below.

## Verification status

Translation status: **ELABORATED_SOURCE**. All 26 declarations above (including 17 theorems) have been elaborated with ordinary proofs and no added axioms.

- Pinned Mathlib API inspection: **PERFORMED**.
- Direct Lean elaboration with warnings as errors: **PASS**, exit 0 with empty diagnostics, using `lake env lean -E warning GRWTSK/ConvexAndDiscreteGeometry/TypedCircleDecomposition.lean` under the pinned runtime.
- Warning-as-error Lake module build: **PASS**, exit 0 with 2071 jobs and no warnings, using `lake build --wfail GRWTSK.ConvexAndDiscreteGeometry.TypedCircleDecomposition`.
- Direct analytic comparison A1–A4: **DOCUMENTED**, by the module author.

Source SHA256: `892729db5e79a49cb7fc9e719544bfeb7cf1bd4d8a050ba0fa2ae78a52b0deae`.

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

