# Exact diagonal of a finite spectral Gram stage

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.spectralGram_diagonal` in [WeilCenteredGram.lean](../WeilCenteredGram.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §7.1, (7.2), and §11, (11.1), pp. 13 and 17. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

This module-private lemma evaluates the real self-pairing of the finite feature map. The Euclidean squared norm is the sum of the coordinate squared norms. Each real nonnegative square root squares to the original analytic multiplicity, so the value is the finite sum of mρ |F(ρ)|² over the strict height window.

Using multiplicity as the weight in the feature map itself would square it again. Neither a plot of positive heights nor conjugation of the test supplies the negative-height feature for a general complex test. The proof of spectral convergence consumes the exact two-sided diagonal.

## Verification

The exact source Git blob is `0ac5a81de12a071fff2cb5a59394ecd770870c4c`. Lean v4.34.1 elaboration and compilation passed. Kernel replay of the module from its imports passed. The declaration's transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
