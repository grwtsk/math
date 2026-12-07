# `CompactH1.of_locallyAbsolutelyContinuous`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.CompactH1.of_locallyAbsolutelyContinuous`](../WeilCenteredSobolevTransfer.lean), source blob `43908a8cb118245eb08859a05e710c52acca5e31`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Theorem 3.1, compactly supported one-dimensional Sobolev tests.

Use the continuous, locally absolutely continuous representative of the test. Each real component has an almost-everywhere derivative. Select Mathlib's Borel representative of each derivative and combine them into a complex function. Its assumed square integrability implies interval integrability on every finite interval. The absolute-continuity fundamental theorem recovers both real coordinate increments by integration. Passing the continuous real coordinate maps through the complex integral gives the required complex primitive identity.

The consumer is `CompactH1.form_sub_truncated`. Piecewise linear compact functions can satisfy the assumptions even though their slopes jump. The primitive identity would fail for a general continuous function of bounded variation whose distributional derivative has a singular component. The choice of representative is explicit. No quotient space or quotient-level representative selection is used. The coordinate FTC is [Mathlib's theorem in the pinned edition](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Integral/IntervalIntegral/AbsolutelyContinuousFun.lean).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
