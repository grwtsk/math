# Uniform margin for the count coefficient

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount.densityExponent_margin`. [Canonical Lean source](../WeilCenteredRampSparseCount.lean)

For \(\sigma\ge1/2\), multiply the comparison
\[
 \tfrac32(\sigma-\tfrac12)A(\sigma)
 \le\tfrac{1259}{10000}(2-A(\sigma)/2)
\]
by \(2(3+5\sigma)\cdot10000>0\). The right side minus the left becomes
\[
 450000\sigma^2-630935\sigma+221223
 =450000(\sigma-126187/180000)^2+4897031/72000.
\]
The comparison is therefore strict. On the strip \(1/2\le\sigma\le1\) its denominator \(2-A(\sigma)/2\) is positive, and the bound on the ratio leaves a margin of \(1/10000\) below \(63/500\). This is a rational upper bound on the ratio. [Bounds for its denominator](densityExponent_bounds.md)

The local deduction is by grwtsk contributors. The analytic input for its application is Larry Guth and James Maynard, *New large value estimates for Dirichlet polynomials*, arXiv:2405.20552v2, 7 April 2026, Theorem 1.2 on p. 2. The paper PDF has SHA-256 `915392cf7d0ecd108479814a9a1481e23423ef63415776471cec3975ae482cae`. [Density theorem](https://arxiv.org/pdf/2405.20552v2#page=2) · [Retained intermediate band](../WeilCenteredRampIntermediateBand.md)

Lean source blob `79c730de997f20ed9c576c41eadbafb958b8ebec`, SHA-256 `86fd98fa5e09f4f2a15b0be1012209f9934522d3773368e11832ebe4173b8c1c`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
