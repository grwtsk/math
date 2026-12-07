# `positive_iff_riemannHypothesis`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.positive_iff_riemannHypothesis`](../WeilCenteredCriterion.lean), source blob `b9c561041165b3c5ad65d28697eb3b91380358fc`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 3 and 17–19, (1.2), (11.1) and Section 12. The reverse-from-positivity direction uses the native criterion.

One direction uses the negative smooth compact test forced by an off-line zero. The other places all zeros on the line and sums their multiplicity-weighted squared norms. Both arguments identify their zero sums with the same full arithmetic form first. Their shared explicit-formula premise and distinct uses of zero information are preserved.

The atlas and the exhausting-window, transfer and hierarchy arguments consume this equivalence. Finite positive windows or the existence of an ordered approximation do not themselves prove the all-test predicate. [Negative-witness direction](riemannHypothesis_of_positive.md), [square-sum direction](positive_of_riemannHypothesis.md) and [Suzuki, *On the Hilbert space derived from the Weil distribution*, (1.2) and (3.3)](https://www.cambridge.org/core/journals/canadian-journal-of-mathematics/article/on-the-hilbert-space-derived-from-the-weil-distribution/FD33EBD117A6B448053450DD8D62ADB6).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
