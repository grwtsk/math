# `testSpace`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.testSpace`](../WeilCenteredHermitian.lean), source blob `3f9d77c7ae2d24cc30ddd84f2aed821dc7feb20e`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Section 1, (1.1).

The carrier is the entire complex submodule of smooth compactly supported functions on the real line. The sum of two tests is again smooth and compactly supported, as is any complex scalar multiple. For nontriviality, the real smooth bump with inner radius one and outer radius two about the origin extends to a complex test taking value one there. No density claim is needed to use the carrier.

The metadata binds Lebesgue measure, the centered Mellin convention, reflected complex conjugation, actual zero multiplicities and the supplied edition. The fixed-window and real-odd classes are restrictions of this test space. Positivity on a single such window does not establish positivity throughout this carrier. This instantiates [the atlas interface](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/WeilCriterion.lean).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
