# `riemannHypothesis_of_positive`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.riemannHypothesis_of_positive`](../WeilCenteredCriterion.lean), source blob `b9c561041165b3c5ad65d28697eb3b91380358fc`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 3 and 19, the target (1.2) and the independent global-positivity question in Section 12. The converse comes from the native negative-witness argument.

Suppose a nontrivial zeta zero were off the line. Put it in the critical strip using the native zero theorem and view it as a zero of the trivial conductor-one character. The repository's all-height counting bound supplies the hypotheses of the compact odd witness theorem. Its output is a real smooth compact test whose complex embedding has a spectral sum with strictly negative real part. Factoring each term as the reflected Mellin product identifies it with the same series occurring in the global arithmetic formula. Uniqueness of the sum forces that arithmetic value to be negative, contradicting the assumed all-test positivity.

The constructed witness, including its tails, is essential: opposite hypothetical values at two spectral points by themselves need not come from an admitted test. No positive margin on a prescribed finite family supplies the universal hypothesis. [`exists_heightCount_bound`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/DirichletZeroCounting.lean#L157), [`exists_negative_primitive_correlation_of_heightCount`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilPrimitiveCompactOddSpectralReturn.lean#L80) and [unconditional reflected sum](form_hasSum.md).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
