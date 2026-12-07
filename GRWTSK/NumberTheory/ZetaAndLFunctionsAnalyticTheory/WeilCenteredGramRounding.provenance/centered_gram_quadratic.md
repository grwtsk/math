# The sampled Gram reads the original smooth test combination

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.centered_gram_quadratic`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The feature rows immediately preceding (11.6), p. 18. The inputs are an arbitrary finite family of smooth compact complex tests, sample heights and natural multiplicities. The coherent quadratic equals the finite sum of squared centered evaluations of Σᵢ cᵢφᵢ.

Write each stored Riesz row using the conjugate centered test evaluations. The matrix action cancels this conjugation. The centered evaluation map is complex linear, so its value on the single combined test is the row response. This comparison keeps interference terms even when the test family is linearly dependent.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
