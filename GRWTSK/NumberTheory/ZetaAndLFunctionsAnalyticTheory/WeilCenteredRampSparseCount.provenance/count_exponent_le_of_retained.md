# Counting a retained dyadic layer with its error

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount.count_exponent_le_of_retained`. [Canonical Lean source](../WeilCenteredRampSparseCount.lean)

Write \(A=A(\sigma)\) and take any \(1/2\le\sigma\le1\), \(v\ge0\), \(E\ge0\). Suppose the retained shell satisfies \((2-A/2)x\le\tfrac32(\sigma-\tfrac12)v+E\), where \(x=\log U\) in the application. Since \(0\le A\le15/11\), the factor \(A/(2-A/2)\) is nonnegative and at most \(30/29\). Multiply the shell inequality by this factor and use the rational margin for its coefficient of \(v\). This gives
\[
 A x\le(1259/10000)v+(30/29)E.
\]
The factor of \(E\) is attained at \(\sigma=1/2\). The density estimate supplies a further \(o(x)\) in the logarithm of the arithmetic count. That error and the number of layers must still be accounted for in the application. A bound on the number of retained zeros leaves their signed contributions to the ramp to be controlled. [Coefficient comparison](densityExponent_margin.md)

The local deduction is by grwtsk contributors. The analytic input for its application is Larry Guth and James Maynard, *New large value estimates for Dirichlet polynomials*, arXiv:2405.20552v2, 7 April 2026, Theorem 1.2 on p. 2. The paper PDF has SHA-256 `915392cf7d0ecd108479814a9a1481e23423ef63415776471cec3975ae482cae`. [Density theorem](https://arxiv.org/pdf/2405.20552v2#page=2) · [Retained intermediate band](../WeilCenteredRampIntermediateBand.md)

Lean source blob `79c730de997f20ed9c576c41eadbafb958b8ebec`, SHA-256 `86fd98fa5e09f4f2a15b0be1012209f9934522d3773368e11832ebe4173b8c1c`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
