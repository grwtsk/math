# The two conjugate parabolic boundary parameters

Authors: grwtsk contributors.

## Source, declarations, and consumer

Source: [`QuadraticBoundedParameters.lean`](QuadraticBoundedParameters.lean).
Namespace:
`GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticBoundedParameters`.

The public declarations are:

- `upper_boundary_bounded`: every critical iterate of `z²+1/4+i/2` has norm at
  most 43.
- `lower_boundary_bounded`: every critical iterate of `z²+1/4-i/2` has norm at
  most 43.

Iteration is the `complexOrbit` recurrence in
[`FourIntegerQuadraticArithmetic.lean`](FourIntegerQuadraticArithmetic.lean):
`w₀=0`, `wₙ₊₁=wₙ²+κ`. The mathematical consumer is the complete bounded-orbit
classification for four integral coefficients. The separate critical escape
theorem improves any finite bound on this critical orbit to the usual radius
two criterion; optimizing 43 within this file is unnecessary.

The source was developed against Lean `leanprover/lean4:v4.34.1` and Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with repository source base
`b3eb8da6e72a3af4e91d2df693715a1d094c6084`.

## Complete analytic argument

For the upper parameter, put `uₙ=wₙ-i/2`. Direct expansion gives

\[
u_{n+1}=G(u_n),\qquad G(u)=u^2+iu,
\qquad u_0=-i/2.
\]

The source proves this conjugacy by complex coordinate identities. The
[companion certificate](QuadraticBoundaryCertificate.md) establishes that the
closed triangle

\[
P=\{-1/2\le\Im u\le0,\quad \Im u/4\le\Re u\le0\}
\]

contains `u₀`, is preserved by `G⁴`, and lies in the unit disk. Ordinary
induction therefore gives `‖u₄ₖ‖≤1` for every natural `k`.

For any `r≥0`, the triangle inequality gives

\[
\|u\|\le r\quad\Longrightarrow\quad
\|G(u)\|\le r^2+r.
\]

Apply this three times to obtain uniform bounds `1,2,6,42` for the four residue
classes of the iterate index modulo four. Euclidean division of an arbitrary
natural index proves `‖uₙ‖≤42`. Translating back gives

\[
\|w_n\|\le42+1/2\le43.
\]

Complex conjugation commutes with the recurrence and preserves the norm. It
therefore transfers the result to `1/4-i/2`.

Every invariant-region and initial-point condition is proved in the imported
certificate and the present file. There is no boundedness hypothesis, hidden
Mandelbrot-membership assumption, or reliance on a finite iteration test.

## Analytic comparison, scope, and limitations

A distinct proof uses attracting fixed points for the interior parameters
`κ_t=t²/4+it/2`, the attracting-basin critical-point theorem, and closedness
under `t→1`. Precise primary-source correspondence and the comparison with the
algebraic invariant-region proof are given in
[the certificate record](QuadraticBoundaryCertificate.md). The present file is
a local consequence of its explicit algebraic certificate, not a
formalization of the general Fatou basin theorem. No novelty claim is made.

This theorem concerns the orbit starting at the critical point after the
quadratic is centered. The original four-coefficient polynomial started at
zero can have different boundedness behavior. This module makes no claim
about arbitrary Julia-set points, a universal orbit algorithm for all complex
parameters, uniform contraction, Kakeya minimal volume, or the signed
arithmetic remainder from the earlier twin-prime discussion.

## Verification

The full module successfully elaborated with the pinned Lean and Mathlib
versions. Exact-final-source hashes, compilation evidence, publication
identity, fresh kernel replay status, and transitive axiom audit status are
recorded in coordinating issue
<https://github.com/grwtsk/math/issues/1871>.

The source contains no `sorry`, new axiom, `native_decide`, or external oracle.
Independent human review and a novelty assessment were not performed. These
checks are not inferred from successful compilation, and no repository-wide
verification claim is made.

Final separate fresh kernel replay: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.

Final transitive axiom inspection: **PASS**. The aggregate audit covered all 140 public theorems across the nine new modules and reported only `propext`, `Classical.choice`, and `Quot.sound`.

Maintained Lean source SHA-256: `786575755ca9705cae94e38bdc262e25bd403d08bc3917b76cb9f9734f33c275`.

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
