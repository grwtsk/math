# `atlasCriterion`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.atlasCriterion`](../WeilCenteredHermitian.lean), source blob `3f9d77c7ae2d24cc30ddd84f2aed821dc7feb20e`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Sections 1 and 11, in particular (11.1), with the converse supplied by the native criterion.

Every admissible complex test determines an atlas vector, and every vector has the stated differentiability and compact support. The proved equality of real diagonals therefore equates the two universal positivity predicates. Transport the [native equivalence](../WeilCenteredCriterion.lean) along this identification. Under RH the divisor terms reduce to squared norms. In the converse direction an off-line zero supplies a smooth compact test with a negative arithmetic value. This construction proves the equivalence without producing either endpoint independently.

The result supplies both directions and the existing atlas's `localProfile` through its standard projections. The hypothesis-free equivalence is separate from an unconditional proof that the test-space diagonal is positive. The PDF's Section 11 uses external RH evidence to conclude positivity in the opposite direction. The descriptor's pending replay field concerns fresh replay of the full dependency closure. The mathematical equivalence lives in its proof field. Classical criterion and normalization are also described in [Suzuki, *On the Hilbert space derived from the Weil distribution*, (1.1)–(1.2) and (3.3)](https://www.cambridge.org/core/journals/canadian-journal-of-mathematics/article/on-the-hilbert-space-derived-from-the-weil-distribution/FD33EBD117A6B448053450DD8D62ADB6).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
