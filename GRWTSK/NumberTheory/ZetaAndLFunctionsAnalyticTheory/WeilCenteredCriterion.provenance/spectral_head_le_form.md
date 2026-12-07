# `spectral_head_le_form`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.spectral_head_le_form`](../WeilCenteredCriterion.lean), source blob `b9c561041165b3c5ad65d28697eb3b91380358fc`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 17–18, lower side of (11.3) and the positive Gram head of (11.6).

Fix RH and a smooth compact complex test. The complete real square series converges. Each summand is nonnegative because it is a natural zero multiplicity times a squared norm. The sum over any finite subset of the actual zero divisor is therefore bounded above by the full arithmetic value. The complement may contain arbitrarily many zeros.

The paper's height-truncated subset is one instance. This result requires actual zero points and a common test, and makes no numerical claim about an uncertified list or the error from omitted heights. The empty subset yields global nonnegativity conditional on RH. [Square series](form_hasSum_squares.md).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
