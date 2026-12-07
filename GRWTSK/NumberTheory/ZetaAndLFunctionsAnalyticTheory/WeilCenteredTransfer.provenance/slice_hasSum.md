# `slice_hasSum`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.slice_hasSum`](../WeilCenteredTransfer.lean), source blob `5573b6e1e6775a1259784b6a403df049964cbfbf`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 4–7, (2.1), (2.3)–(2.4), Theorem 3.1 and the spatial tail in Section 3.2.

A compactly supported continuously differentiable test lies in a finite symmetric window. The bounded classical derivative controls the near-zero quadratic translation energy. Past the support diameter the two translates are disjoint, and the remaining density has an integrable exponential tail. The native gamma-domain result establishes the combined integrability. Applying the general interchange theorem sums the exponential slices to the untruncated archimedean integral.

The classical ordered residue uses this equality with exact physical displacements, including the entire large-shift tail. Compact support alone would not bound the singular small-shift contribution on an arbitrary measurable input. [`gammaCorrection_integrableOn_of_contDiff`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilGammaHeadIntegrability.lean#L332) and [gamma-domain interchange](slice_hasSum_of_integrable.md).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
