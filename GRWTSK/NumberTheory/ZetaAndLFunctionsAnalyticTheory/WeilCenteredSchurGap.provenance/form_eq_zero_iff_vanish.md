# Zero value and vanishing on the analytic divisor

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap.form_eq_zero_iff_vanish`. [Canonical Lean source](../WeilCenteredSchurGap.lean)

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, December 5, 2026, supplied edition, PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. §4.2, (4.4) and the following kernel implication, p. 7. Local consequence of the native formula for smooth compact complex tests, with Mathlib’s RH as premise.

Under RH the full arithmetic form is the unordered sum of the analytic multiplicity times the squared norm of the centered transform over the true divisor. Each singleton is bounded above by the total. Its multiplicity is a positive natural number, so a zero total forces the associated value to vanish. Vanishing at every point conversely makes the sum zero. This supplies the precise kernel whose triviality would imply pointwise strictness. [Native conductor-one square-sum identity and finite lower bound](https://github.com/grwtsk/math/blob/6e0aca43c9978a2ecf74d4e095f94b705e22b1f1/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilCenteredCriterion.lean)

Lean source blob `2306be714630572eb3112b48a2b0957e59c9c31f`, SHA-256 `5b868ade0c3c5ddcd2dbd2f1ad5eabb5f60e9ff51628216c6cca29f5865a8254`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration, target build and module kernel replay against existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
