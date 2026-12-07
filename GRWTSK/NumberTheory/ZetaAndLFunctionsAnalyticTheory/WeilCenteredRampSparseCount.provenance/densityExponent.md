# Density exponent in the retained zero count

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount.densityExponent`. [Canonical Lean source](../WeilCenteredRampSparseCount.lean)

The real function \(A(\sigma)=15(1-\sigma)/(3+5\sigma)\) records the exponent used in the upper bound \(N(\sigma,T)\le T^{A(\sigma)+o(1)}\). Here \(N\) in the cited paper counts zeros with real part at least \(\sigma\) and absolute ordinate at most \(T\). The application uses \(1/2\le\sigma\le1\). On this interval the denominator is positive. The record is a local representation of the rational function. The asymptotic estimate for actual zeta zeros remains an analytic input. [Range on the critical strip](densityExponent_bounds.md)

The local deduction is by grwtsk contributors. The analytic input for its application is Larry Guth and James Maynard, *New large value estimates for Dirichlet polynomials*, arXiv:2405.20552v2, 7 April 2026, Theorem 1.2 on p. 2. The paper PDF has SHA-256 `915392cf7d0ecd108479814a9a1481e23423ef63415776471cec3975ae482cae`. [Density theorem](https://arxiv.org/pdf/2405.20552v2#page=2) · [Retained intermediate band](../WeilCenteredRampIntermediateBand.md)

Lean source blob `79c730de997f20ed9c576c41eadbafb958b8ebec`, SHA-256 `86fd98fa5e09f4f2a15b0be1012209f9934522d3773368e11832ebe4173b8c1c`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
