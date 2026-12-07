# Combined finite location and rational rounding errors

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.height_location_and_rounding`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Equations (11.5)–(11.6), p. 18. For every supplied finite label j, |sⱼ−tⱼ|≤δⱼ and the row around tⱼ has the stated Euclidean bounds. The conclusion retains the test-specific location factor 2‖f‖₁‖x f‖₁, where f is the coherent test combination, and adds the weighted rounding error.

Use the exact Gram reading at the true and approximate sample heights. The location estimate bounds their difference for the combined compact smooth test. Insert the approximate-height Gram value between the true and rational values and use the triangle inequality. The location and rounding inputs alone do not include zeros above a chosen cutoff or prove count exhaustion.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
