# A source-bound positive-generator forest implies RH

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.riemannHypothesis_of_centered_forest` in [WeilCenteredGram.lean](../WeilCenteredGram.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §10, pp. 16–17, requirement that a comparison preserve the whole signed form; locally composed forest result. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

For each centered test, SourceRealization supplies its window, signal, integrability, and equality of its full diagonal to the real kernel integral. ForestConjecture requires for every window A and precision k a uniform kernel certificate with error budget at most 2⁻ᵏ. Applied to one fixed test these arbitrarily accurate lower bounds force the original kernel integral to be nonnegative. The realization transfers that inequality to the exact arithmetic diagonal, and gramCriterion returns Mathlib RH.

The manuscript does not exhibit such a forest. A forest for a different kernel or a finite number of successful windows cannot satisfy these two hypotheses. The native [positive-generator forest](../WeilPositiveGeneratorForest.lean), base blob `542eb6fcc64073779761dc6e60aca4237e9b990a`, supplies the generic implication.

## Verification

The exact source Git blob is `0ac5a81de12a071fff2cb5a59394ecd770870c4c`. Lean v4.34.1 elaboration and compilation passed. Kernel replay of the module from its imports passed. The declaration's transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
