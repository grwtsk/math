# Exact positivity of a rounded Gram matrix

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.gram_posSemidef`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Equation (11.6), p. 18. The same conclusion holds for arbitrary complex rows and nonnegative natural multiplicities. Any rounded row may be used, regardless of the size of its rounding error.

The diagonal multiplicity matrix is positive semidefinite. Its congruence by the full rectangular feature matrix V yields V* diag(m) V. A zero multiplicity supplies a zero row contribution, and rank deficiency is allowed.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
