# `form_hasSum`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.form_hasSum`](../WeilCenteredCriterion.lean), source blob `b9c561041165b3c5ad65d28697eb3b91380358fc`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 3–4, (1.1)–(1.4) and (2.1).

Choose a symmetric interval containing the support of the smooth compact complex test. The native conductor-one explicit formula sums the weighted transforms of its autocorrelation over the actual nontrivial divisor, with analytic zero multiplicities. Fubini and the centered exponential factor that transform into $F(\rho)\overline{F(1-\bar\rho)}$. The two pole products at zero and one sum to $2\operatorname{Re}(F(1)\overline{F(0)})$. The finite arithmetic expression now agrees exactly with the global real diagonal. The Lean conclusion is an unordered complex sum and so supplies summability prior to any rearrangement.

The Hermitian polarization and the spectral consequences both consume this equality without assuming RH. An off-line zero need not equal its reflected argument. The source and normalization comparisons are [`zeta_hasSum_physical_arithmetic`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilGammaPhysicalReturn.lean#L294), [`correlation_contour_weight_eq_centered_mellin_pair`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilZeroSumReturn.lean#L73) and [Suzuki, *On the Hilbert space derived from the Weil distribution*, (1.2) and (3.3)](https://www.cambridge.org/core/journals/canadian-journal-of-mathematics/article/on-the-hilbert-space-derived-from-the-weil-distribution/FD33EBD117A6B448053450DD8D62ADB6).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
