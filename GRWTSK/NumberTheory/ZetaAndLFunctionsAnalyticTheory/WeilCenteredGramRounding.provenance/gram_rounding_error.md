# The weighted Gram error in every coefficient direction

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.gram_rounding_error`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Section 11.2, the rank-one bound after (11.6), p. 18. Two finite families of Euclidean rows have bounds ‖vⱼ‖≤Rⱼ and ‖vⱼ−wⱼ‖≤eⱼ. For every c, the absolute quadratic error is at most ‖c‖² Σⱼ mⱼ(2Rⱼ+eⱼ)eⱼ.

For an individual row, reverse triangle and Cauchy–Schwarz bound the absolute difference of the two row-response norms by eⱼ‖c‖. Their sum is bounded by (2Rⱼ+eⱼ)‖c‖. Multiplying controls the difference of squares and summing with nonnegative weights proves the stated estimate. Taking v=0 and w of norm e shows why the e² contribution is needed.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
