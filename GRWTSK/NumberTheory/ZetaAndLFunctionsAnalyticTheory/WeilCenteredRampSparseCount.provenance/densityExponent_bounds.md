# Range of the zero-count exponent

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount.densityExponent_bounds`. [Canonical Lean source](../WeilCenteredRampSparseCount.lean)

For \(1/2\le\sigma\le1\), the numerator \(15(1-\sigma)\) is nonnegative and \(3+5\sigma>0\). Multiplying the desired upper bound \(A(\sigma)\le15/11\) by the positive denominator reduces it to \(\sigma\ge1/2\). The bounds are attained at \(1\) and \(1/2\), respectively. The application divides by \(2-A(\sigma)/2\), which this inequality bounds below by \(29/22\). [Transfer to the count](count_exponent_le_of_retained.md)

The local deduction is by grwtsk contributors. The analytic input for its application is Larry Guth and James Maynard, *New large value estimates for Dirichlet polynomials*, arXiv:2405.20552v2, 7 April 2026, Theorem 1.2 on p. 2. The paper PDF has SHA-256 `915392cf7d0ecd108479814a9a1481e23423ef63415776471cec3975ae482cae`. [Density theorem](https://arxiv.org/pdf/2405.20552v2#page=2) · [Retained intermediate band](../WeilCenteredRampIntermediateBand.md)

Lean source blob `79c730de997f20ed9c576c41eadbafb958b8ebec`, SHA-256 `86fd98fa5e09f4f2a15b0be1012209f9934522d3773368e11832ebe4173b8c1c`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
