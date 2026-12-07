# Finitely many actual readings detect a compact family

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap.finite_samples_of_compact_separation`. [Canonical Lean source](../WeilCenteredSchurGap.lean)

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, December 5, 2026, supplied edition, PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. §4.2, (4.4)–(4.5), pp. 6–7. Local compact-cover alternative to the limiting null-vector argument. Continuous samples of actual zeros separate every point of a given compact set.

The open subsets where an evaluation is nonzero cover the compact set. A finite subcover selects actual distinct zero labels. Their positive-multiplicity sum of squared observations is continuous and strictly positive everywhere on the set, and has a uniform positive lower bound there. The argument works for an empty compact family as well. On an entire infinite-dimensional unit sphere, any finite family of linear functionals has a nontrivial common kernel. Restricting the finite detection result to a separated compact family is essential. [Mathlib’s compactness theorems](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Compactness/Compact.lean)

Lean source blob `2306be714630572eb3112b48a2b0957e59c9c31f`, SHA-256 `5b868ade0c3c5ddcd2dbd2f1ad5eabb5f60e9ff51628216c6cca29f5865a8254`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration, target build and module kernel replay against existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
