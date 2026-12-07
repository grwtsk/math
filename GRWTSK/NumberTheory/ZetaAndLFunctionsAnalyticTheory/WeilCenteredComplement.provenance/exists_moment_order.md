# Existence of a finite moment order

Local attribution is grwtsk contributors. Canonical declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.exists_moment_order` in [WeilCenteredComplement.lean](../WeilCenteredComplement.lean).

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied 5 December 2026 edition, equation (8.6) and the following choice of m, pp. 14–15. The PDF has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Full analytical derivation and Schur consumer](../WeilCenteredComplement.md).

Fix the radius A and frequency cutoff R first. The rational relaxation replaces π by 3 and is bounded above by the nonnegative constant 2AR/3 times the square of (AR)ᵐ/m!, since (2m+1)² ≥ 1. The latter tends to zero for fixed AR. Since J > −8, some natural m meets the positive tolerance 1/(J+8). If R grows with m this factorial limit can fail to supply the requested tolerance. The statement takes account of that order of choice.

The Fourier comparison, symbol floors and moment estimate have analytical derivations in the linked source-local argument. Their Lean proofs are separate from this declaration. Source blob `69c5929021335ebab400fa9c17d06fa96dc334a4` compiled under Lean v4.34.1 and passed kernel replay from the imported environment. Its transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Import-transitive kernel replay from an empty environment and independent mathematical review are `NOT_RUN`. No novelty is claimed.
