# `contact_eq`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.contact_eq`](../WeilCenteredArithmetic.lean), source blob `782aa630edf7ea15abc4d37f554dd626bdb47023`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 3–4, (1.3) and (2.1), including the contact-constant calculation.

For conductor one and even gamma parity the native constant is $-\log\pi-\gamma_E-\pi/2-3\log2$. Combining the two logarithms gives the negative coefficient in the manuscript. Its derivation there shifts twice the integral of $(1-e^{-u/2})k(u)$ from the compensated kernel to the scalar contact. With the substitution $x=e^{-u/2}$, the compensating integral becomes $2\int_0^1((1+x)(1+x^2))^{-1}dx=(\log 2)/2+\pi/4$. Doubling it and adding $\log(4\pi)+\gamma_E$ yields the same contact magnitude as the quarter-digamma evaluation.

Fixing this coefficient is necessary when the archimedean contribution is expressed by a positive squared displacement. Dropping the compensation would change the diagonal by a constant multiple of the squared mass. [`gammaConstant_one_zero_eq`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilGammaData.lean#L134).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
