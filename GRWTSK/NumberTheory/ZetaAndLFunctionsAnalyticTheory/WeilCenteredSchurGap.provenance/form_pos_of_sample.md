# A single true zero detects strict positivity

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap.form_pos_of_sample`. [Canonical Lean source](../WeilCenteredSchurGap.lean)

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, December 5, 2026, supplied edition, PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. §4.2, (4.4), p. 7. Local specialization to one actual zero of a smooth compact complex test under RH.

The native lower bound for the one-point sum is its positive analytic multiplicity times |F(ρ)|². A nonzero reading therefore gives strictly positive arithmetic value. The selected zero and margin may depend on the test. This statement alone supplies no lower bound on the entire window. [Native conductor-one square-sum identity and finite lower bound](https://github.com/grwtsk/math/blob/6e0aca43c9978a2ecf74d4e095f94b705e22b1f1/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilCenteredCriterion.lean)

Lean source blob `2306be714630572eb3112b48a2b0957e59c9c31f`, SHA-256 `5b868ade0c3c5ddcd2dbd2f1ad5eabb5f60e9ff51628216c6cca29f5865a8254`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration, target build and module kernel replay against existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
