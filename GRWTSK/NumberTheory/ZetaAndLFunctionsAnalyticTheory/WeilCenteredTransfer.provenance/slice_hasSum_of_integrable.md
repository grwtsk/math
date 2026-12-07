# `slice_hasSum_of_integrable`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.slice_hasSum_of_integrable`](../WeilCenteredTransfer.lean), source blob `5573b6e1e6775a1259784b6a403df049964cbfbf`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 4–6, (2.1), (2.3)–(2.4) and the proof of Theorem 3.1.

At any displacement $u>0$, geometric summation gives $k(u)=\sum_{j\ge0}\exp(-(2j+1/2)u)$. Multiply by the squared shift energy. Every resulting term is nonnegative and measurable, so its finite partial sums are bounded by the full gamma density. Integrability of that density on the positive half-line then permits interchanging the series and the integral. Continuity of the test supplies shift measurability.

This is the reusable gamma-domain result for both compact smooth and Sobolev tests. It neither truncates displacement nor subtracts any signed terms. The isolated singular point of the kernel at zero lies outside the integration domain. [`parityKernel_zero_eq_tsum`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilOddKernelSineTransform.lean#L60) and [`shiftEnergy_measurable`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilGammaHeadIntegrability.lean#L99).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
