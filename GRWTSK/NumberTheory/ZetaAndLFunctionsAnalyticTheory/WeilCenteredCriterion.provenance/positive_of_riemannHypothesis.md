# `positive_of_riemannHypothesis`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.positive_of_riemannHypothesis`](../WeilCenteredCriterion.lean), source blob `b9c561041165b3c5ad65d28697eb3b91380358fc`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, p. 17, (11.1).

For each smooth compact complex test, specialize the finite-head inequality to the empty set. Its sum is zero and the upper bound is the complete signed arithmetic diagonal. This proves uniform nonnegativity across the precise test class after supplying Mathlib RH. Directly summing the nonnegative multiplicity-weighted squares gives the same conclusion and shares the same critical-line premise.

The reverse implication of the atlas criterion consumes this direction. The proof makes no sign assertion about a finite transfer truncation or any individual prime, contact or pole term. [Finite-head bound](spectral_head_le_form.md) and [native reflected sum](form_hasSum.md).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
