# Transfer stages with arbitrarily small sign slack characterize RH

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.riemannHypothesis_iff_transfer` in [WeilCenteredRHPaths.lean](../WeilCenteredRHPaths.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, Theorem 3.1, (3.1)–(3.2), and §12, p. 19. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

Assume RH. For every smooth compact test the signed truncations converge to its nonnegative arithmetic diagonal. For every δ > 0 some finite stage is therefore strictly above −δ. Conversely, if the true diagonal is negative choose δ equal to minus that value. Every truncation is below the full diagonal by the nonnegative omitted rate sum, contradicting the stipulated stage. The exact centered Weil criterion gives RH.

The admissible M may depend on f and δ. Requiring a nonnegative finite stage would lose tests with zero limiting value approached from below. The condition supplies no procedure giving all such witnesses independently of RH.

## Verification

The exact source Git blob is `584beb12af3356331a810cd2f1a838c3b604bb27`. Lean v4.34.1 elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
