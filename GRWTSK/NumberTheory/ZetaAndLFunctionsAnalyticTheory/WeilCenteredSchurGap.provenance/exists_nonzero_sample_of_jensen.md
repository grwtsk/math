# A finite distinct-sample obstruction from Jensen

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap.exists_nonzero_sample_of_jensen`. [Canonical Lean source](../WeilCenteredSchurGap.lean)

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, December 5, 2026, supplied edition, PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. §4.1, (4.2), p. 6. Finite quantitative specialization for any entire scalar function, prior to the use of zeta density.

Let F(c) be nonzero. Each zero in the finite sample inside the closed disk of radius r has finite positive analytic order. The sum of these orders is bounded above by log(M/|F(c)|)/log(R/r), with an outer circle of radius R>r and bound M≥1. If the number of distinct points exceeds the bound, some value must be nonzero. Reusing a point with different labels cannot increase this count. [Pinned local finite-divisor Jensen bound](https://github.com/grwtsk/math/blob/6e0aca43c9978a2ecf74d4e095f94b705e22b1f1/GRWTSK/FunctionsOfAComplexVariable/JensenFiniteMultiplicity.lean)

Lean source blob `2306be714630572eb3112b48a2b0957e59c9c31f`, SHA-256 `5b868ade0c3c5ddcd2dbd2f1ad5eabb5f60e9ff51628216c6cca29f5865a8254`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration, target build and module kernel replay against existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
