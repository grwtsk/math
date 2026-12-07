# Growth on the outer Jensen circle

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap.transform_bound_on_sphere`. [Canonical Lean source](../WeilCenteredSchurGap.lean)

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, December 5, 2026, supplied edition, PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. §4.1, (4.1), p. 6. Local variant for continuous compact complex inputs with support in [−A,A], at every point of a circle about c.

For |z−c|=R and f(x) nonzero, one has |x|≤A and |z−1/2|≤R+|c−1/2|. Integrating the absolute value of the centered exponential gives the L¹ norm times exp((R+|c−1/2|)A). The paper uses the sharper directional exponent and bounds the L¹ norm by √(2A) times the L² norm. The radial estimate suffices for linear growth in Jensen’s budget. [Bochner norm estimate](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Integral/Bochner/Basic.lean)

Lean source blob `2306be714630572eb3112b48a2b0957e59c9c31f`, SHA-256 `5b868ade0c3c5ddcd2dbd2f1ad5eabb5f60e9ff51628216c6cca29f5865a8254`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration, target build and module kernel replay against existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
