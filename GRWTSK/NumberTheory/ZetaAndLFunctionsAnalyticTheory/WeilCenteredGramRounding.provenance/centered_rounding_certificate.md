# Positive Gaussian-rational rows with certified coherent errors

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.centered_rounding_certificate`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Equation (11.6) and its following bound, p. 18. Row entries have exact rational real and imaginary parts. The row radii are supplied for the specified centered evaluations. The conclusion simultaneously gives positive semidefiniteness and the uniform weighted absolute error on all coefficient vectors.

Interpret the rational pairs as complex values, conjugating once for the Riesz convention. Form the matrix after this conversion and apply Gram positivity to these very same rows. Compare the true rows to the rounded ones by the established error estimate. Independently rounding the entries of the already formed Gram matrix would require a separate PSD argument.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
