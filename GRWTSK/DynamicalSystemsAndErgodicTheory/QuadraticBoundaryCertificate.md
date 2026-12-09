# Rational fourth-iterate petal certificate

Authors: grwtsk contributors.

## Maintained source and consumer

Source: [`QuadraticBoundaryCertificate.lean`](QuadraticBoundaryCertificate.lean).
Namespace:
`GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticBoundaryCertificate`.

This is a local algebraic certificate for the critical orbit of
`z ↦ z² + 1/4 + i/2`. Its immediate mathematical consumer is
[`QuadraticBoundedParameters.lean`](QuadraticBoundedParameters.lean), which proves
boundedness at the two conjugate parabolic parameters. It is not a replacement
for the general attracting-basin theorem, and it makes no arithmetic
cancellation or determinant claim.

The source was developed against Lean `leanprover/lean4:v4.34.1` and Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with repository source base
`b3eb8da6e72a3af4e91d2df693715a1d094c6084`.

## Exact statement and analytic proof

Translate the fixed point `i/2` to zero. The resulting polynomial is

\[
G(u)=u^2+iu.
\]

Its derivative at zero is `i`, so the fourth iterate has multiplier one. Define

\[
P=\{u\in\mathbb C:-\tfrac12\le\Im u\le0,
\quad \tfrac14\Im u\le\Re u\le0\}.
\]

The principal theorem `fourth_petal` proves

\[
G^{\circ4}(P)\subseteq P.
\]

Every point of `P` is `u=-s(t+i)` for `0≤s≤1/2`, `0≤t≤1/4`.
For `s=0` the point is zero. For `s>0`, take `s=-Im u` and
`t=Re u / Im u`. Write `v=G⁴(-s(t+i))`. Four real polynomials,
including their polynomial extensions at `s=0`, are defined by

\[
p_0=-\frac{\Re v}{s},\qquad
p_1=-\frac{\Im v}{s},\qquad
p_2=\frac{\Re v-\Im v/4}{s},\qquad
p_3=\frac{\Im v+s}{s^5}.
\]

The source defines the expanded polynomials directly; division by `s` is not
used in the formal identities. Its four `poly` definitions use the scaled
variables `X=2s` and `Y=4t`. The private theorem `fourth_coordinates` proves
these exact polynomial identities:

\[
\Re v=-s\,\mathrm{poly}_0(2s,4t),\quad
\Im v=-s\,\mathrm{poly}_1(2s,4t),
\]
\[
\Re v-\Im v/4=s\,\mathrm{poly}_2(2s,4t),\quad
\Im v+s=s^5\,\mathrm{poly}_3(2s,4t).
\]

For each polynomial, a tensor Bernstein expansion is displayed with positive
integer coefficients after clearing its denominator:

\[
D_k\,\mathrm{poly}_k(X,Y)
=\sum_{i,j}\gamma_{kij}X^i(1-X)^{N_k-i}
                         Y^j(1-Y)^{M_k-j},
\qquad \gamma_{kij}\in\mathbb N.
\]

| Polynomial | Degrees `(N,M)` | Nonzero coefficients | Denominator multiplier `D` |
|---|---:|---:|---:|
| `poly0` | `(15,16)` | 268 | 140737488355328 |
| `poly1` | `(15,15)` | 256 | 2199023255552 |
| `poly2` | `(15,16)` | 268 | 140737488355328 |
| `poly3` | `(11,15)` | 192 | 137438953472 |

There are 984 nonzero positive integer coefficients in total. The displayed
expressions are factored by the `X` index to keep checking practical. Row
identities and the four outer identities are proved by `ring`; nonnegativity
of every factor on `[0,1]²` is proved by `positivity`, followed by elementary
ordered-field inference. Neither floating-point output nor the certificate
generator is a premise of any theorem.

The four signs give, respectively,

\[
\Re v\le0,\qquad \Im v\le0,\qquad
\Im v/4\le\Re v,\qquad \Im v\ge-s\ge-1/2.
\]

These are exactly the inequalities defining `P`. The additional theorem
`norm_le_one_of_petal` follows from
`‖u‖≤|Re u|+|Im u|≤5/8≤1`. The stated radius one is intentionally loose.

## Declaration correspondence

| Declaration | Mathematical role |
|---|---|
| `step`, `fourth` | Translated quadratic and its fourth iterate |
| `Petal` | The exact closed triangular region above |
| `fourth_parameter_bounds` | Four polynomial inequalities for the rational rectangle of parameters |
| `fourth_petal` | Unconditional fourth-iterate invariance of the triangle |
| `norm_le_one_of_petal` | A uniform norm bound on the invariant triangle |

All these objects are explicit. The theorem does not assume forward invariance,
boundedness, a numerical orbit test, or membership in the Mandelbrot set.

## Source comparison and independent analytic route

This certificate is a locally constructed proof, not an adaptation of a
preexisting Lean theorem. Its exploration used exact rational polynomial
arithmetic and a numerical search for a promising region; the committed proof
retains only exact identities and order arguments. No novelty claim is made.

A distinct classical analytic route is available. For `0≤t<1`, the parameter
`c_t=t²/4+it/2` has an attracting fixed point `it/2` with multiplier `it`.
The attracting-basin critical-point theorem implies that the finite critical
point zero has a bounded orbit. Closedness of the Mandelbrot set then gives
boundedness at the limit `1/4+i/2`. See John Milnor, *Dynamics in One Complex
Variable: Introductory Lectures*, author preprint arXiv:math/9201272 (1992),
§6.6, PDF page 34:
<https://arxiv.org/pdf/math/9201272>.

That route uses complex analytic basin theory and parameter closedness. The
present proof instead establishes a particular invariant region by algebra.
The source correspondence is therefore a comparison of two analytic arguments,
not a claim to have formalized Milnor's basin theorem. Independent human review
and prior-art novelty assessment were not performed.

## Verification and trust boundary

The complete displayed certificate, its signs, `fourth_parameter_bounds`,
`fourth_petal`, and the norm theorem successfully elaborated with the pinned
Lean and Mathlib versions. Final exact-source compilation, hashes, and
publication identity are recorded in coordinating issue
<https://github.com/grwtsk/math/issues/1871>.

No `sorry`, new axiom, `native_decide`, unchecked evaluator, or external oracle
occurs in this source. A separate fresh kernel replay and transitive axiom
audit are distinct checks; their final disposition is recorded in the same
issue. Publication alone does not establish those checks. This record does not
claim verification of any unrelated repository theorem.

Final separate fresh kernel replay: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.

Final transitive axiom inspection: **PASS**. The aggregate audit covered all 140 public theorems across the nine new modules and reported only `propext`, `Classical.choice`, and `Quot.sound`.

Maintained Lean source SHA-256: `761ccfdff975d97f5a46f64c115b24fd2d2d15d712f9d4aa90f7784d2ed620ae`.

## Aggregate publication verification

The nine-module source set was checked together before publication. The
aggregate axiom probe reported all 140 public theorems, with only the three
standard axioms listed above. Fresh replay of the final `GaussianQuadraticOrbit`
module and its complete imported constant environment exited zero after
555.886 seconds. The local Lean source and compiled-object hashes were
unchanged before and after both checks. The replay uses the same Lean kernel
in a separate process, not a different proof-kernel implementation.

This result is scoped to the identified sources and their import closure.
The existing dependency cache was not rebuilt from source. Repository-wide
builds and external human review are not claimed. Publication identity and
exact source hashes are recorded in [issue #1871](https://github.com/grwtsk/math/issues/1871).
