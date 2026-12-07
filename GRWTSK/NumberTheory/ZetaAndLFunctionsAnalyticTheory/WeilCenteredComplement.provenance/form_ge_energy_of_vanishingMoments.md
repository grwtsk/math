# Transfer of the Fourier floor to the centered arithmetic complement

Local attribution is grwtsk contributors. Canonical declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.form_ge_energy_of_vanishingMoments` in [WeilCenteredComplement.lean](../WeilCenteredComplement.lean).

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied 5 December 2026 edition, equations (8.2)–(8.7), Theorem 8.1, pp. 13–15. The PDF has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Full analytical derivation and Schur consumer](../WeilCenteredComplement.md).

Use the actual centered transform at 1/2+it, angular density divided by 2π, the conductor-one digamma symbol and both prime and negative pole allowances. The symbol exceeds −8 everywhere and J outside the cutoff band. Comparing integrands gives the lower bound J times the total mass minus (J+8) times the mass inside the band. The original signed comparison subtracts the negative allowance. Moment vanishing bounds the band loss by one unit of physical mass. The required gap of two units leaves at least one. A positive complement alone leaves low directions and mixed terms, and cannot discharge an uncomputed finite Schur sign.

The Fourier comparison, symbol floors and moment estimate have analytical derivations in the linked source-local argument. Their Lean proofs are separate from this declaration. Source blob `69c5929021335ebab400fa9c17d06fa96dc334a4` compiled under Lean v4.34.1 and passed kernel replay from the imported environment. Its transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Import-transitive kernel replay from an empty environment and independent mathematical review are `NOT_RUN`. No novelty is claimed.
