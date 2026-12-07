# `hermitianForm_apply`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.hermitianForm_apply`](../WeilCenteredHermitian.lean), source blob `3f9d77c7ae2d24cc30ddd84f2aed821dc7feb20e`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Sections 1 and 3.1, (1.2) and the coherent evaluations in (3.3).

For $B$ conjugate-linear in the first variable, put $V_c=Q(f+cg)-Q(f)-Q(g)$ for $c=1,i$. Expanding the four evaluations gives $V_1=B(f,g)+B(g,f)$ and $V_i=iB(f,g)-iB(g,f)$. Consequently $B(f,g)=(V_1-iV_i)/2$. The Lean proof expands this identity before taking the zero sum, combining four diagonal source sums to establish absolute summability as well as the identity of their limits.

This gives a zero-independent prescription for evaluating any atlas pairing using the four complete arithmetic diagonals. Changing the sign before $iV_i$ would instead compute $B(g,f)$, which can differ when the pairing has nonzero imaginary part. The same polarization applies to the conjugate argument order in [Suzuki, *On the Hilbert space derived from the Weil distribution*, (1.1)–(1.2) and (3.3)](https://www.cambridge.org/core/journals/canadian-journal-of-mathematics/article/on-the-hilbert-space-derived-from-the-weil-distribution/FD33EBD117A6B448053450DD8D62ADB6).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
