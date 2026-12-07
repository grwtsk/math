# `hermitianForm_diagonal`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.hermitianForm_diagonal`](../WeilCenteredHermitian.lean), source blob `3f9d77c7ae2d24cc30ddd84f2aed821dc7feb20e`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Section 1, (1.2)–(1.4), and Section 2, (2.1).

For equal arguments the symmetrized summand is one half of the original multiplicity-weighted reflected term plus its complex conjugate. The unconditional [explicit formula on the native diagonal](../WeilCenteredCriterion.lean) sums that term to the complex embedding of the real physical value. Adding its conjugate and dividing by two preserves precisely that value. Taking the real part recovers the diagonal convention of the atlas.

The consumer is the equivalence between positivity quantified over the atlas vectors and positivity of the centered arithmetic form. A real odd test can have negative pole contribution, and the agreement is with the full signed sum. No termwise positivity has been used.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
