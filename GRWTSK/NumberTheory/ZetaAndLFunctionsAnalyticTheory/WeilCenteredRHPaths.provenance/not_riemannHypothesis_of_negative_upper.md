# A negative signed upper endpoint rules out RH

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.not_riemannHypothesis_of_negative_upper` in [WeilCenteredRHPaths.lean](../WeilCenteredRHPaths.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, Theorem 3.1, (3.1)–(3.2), and §4.1, (4.5), pp. 6 and 8. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

For a smooth compact f, add the complete omitted transfer allowance ε_M times its squared derivative energy to the full signed truncation. The native transfer theorem bounds the true form from above by that number. A strictly negative upper endpoint makes the true arithmetic diagonal negative, contradicting full-form positivity under RH.

The opposite endpoint has the wrong implication. The signed truncation is a lower bound and may be negative even if the exact form is zero. No negative test or failing RH instance is asserted.

## Verification

The exact source Git blob is `584beb12af3356331a810cd2f1a838c3b604bb27`. Lean v4.34.1 elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
