# The coherent quadratic reading of the Gram matrix

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.gram_quadratic`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Equation (11.6), p. 18, expanded on an arbitrary complex coefficient vector. The result is the real part of the matrix quadratic, equal to the weighted sum of squared absolute inner products.

The stored vector for each row is its conjugate, so its inner product with c is the ordinary, linear matrix action Vc. Moving the adjoint to the other factor leaves the sum of multiplicities times squared row evaluations. Conjugating the coefficients without swapping slots can give a different value.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
