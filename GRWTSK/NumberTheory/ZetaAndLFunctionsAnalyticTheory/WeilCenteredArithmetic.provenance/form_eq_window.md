# `form_eq_window`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.form_eq_window`](../WeilCenteredArithmetic.lean), source blob `782aa630edf7ea15abc4d37f554dd626bdb47023`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 3–5, (1.3)–(1.4) and (2.1)–(2.2).

Expand the global form and replace its prime series with the finite sum on a containing window. This gives the scalar contact, the integral of the gamma translation density on the entire positive half-line, minus twice the real prime correlation sum, plus the signed pole pair. Changing to a larger containing window adds only vanishing correlations. Compact support localizes the prime translations even though the gamma displacement integral still extends to infinity.

The conductor-one physical explicit formula consumes this display; its restriction to fixed supports therefore evaluates the same diagonal. A real odd test has opposite transforms at zero and one, so its pole contribution can be negative. The exact support inclusion suffices for this algebraic display. [Finite prime identity](primeSum_eq_window.md) and [`gammaCorrectionDensity`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilConductorFrontier.lean#L145).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
