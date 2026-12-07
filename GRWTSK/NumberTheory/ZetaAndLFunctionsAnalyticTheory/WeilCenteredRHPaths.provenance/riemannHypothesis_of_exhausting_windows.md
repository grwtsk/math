# Exhausting centered arithmetic windows imply RH

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.riemannHypothesis_of_exhausting_windows` in [WeilCenteredRHPaths.lean](../WeilCenteredRHPaths.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §9, (9.4), and §12, pp. 16 and 19. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

For any admitted test, compact support lies in one finite centered interval. A successful radius at least that large gives nonnegativity of the unchanged full signed form. The native smooth-test Weil criterion then implies Mathlib's RiemannHypothesis. The sequence of successful radii need only be cofinal among the natural radii.

The criterion does not construct all-window certificates. A fixed support width, an isolated finite matrix, or the complement alone leaves some tests uncovered. The Schur and dyadic hierarchy constructions provide possible suppliers.

## Verification

The exact source Git blob is `584beb12af3356331a810cd2f1a838c3b604bb27`. Lean v4.34.1 elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
