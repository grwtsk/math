# Return of sampled rows to the actual on-line divisor

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding.centered_gram_at_zeros`. [Canonical Lean source](../WeilCenteredGramRounding.lean)

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Section 11.2, p. 18, specialized to real ordinates of actual nontrivial zeta zeros whose real parts equal one half. The weight of each indexed zero is its analytic order. The theorem concerns the given indexed family, with no claim of distinctness or exhaustive coverage.

Each supplied line hypothesis gives the complex identity 1/2+i·Im(ρ)=ρ by equality of real and imaginary parts. Substitute this identity in each centered Gram evaluation. An off-line zero cannot be substituted using just its imaginary part. A repeated index repeats its contribution, so a caller representing an exhausted head must supply the correct point inventory.

Lean source SHA-256 `112c0c74c3c83780df1f79ff329cacd0493e869d2aa16f6e878ada30fd247289`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration and the module-level kernel recheck passed. The transitive axiom query returned `propext`, `Classical.choice`, and `Quot.sound`. Independent whole-dependency kernel replay and independent analytic review are `NOT_RUN`. [Matrix positivity at the source pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean) · [Centered location estimate](../WeilCenteredPhaseLocation.lean)
