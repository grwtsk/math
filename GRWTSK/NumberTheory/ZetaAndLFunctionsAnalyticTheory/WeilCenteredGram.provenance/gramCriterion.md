# Instantiating the zeta criterion for real-valued kernel consumers

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.gramCriterion` in [WeilCenteredGram.lean](../WeilCenteredGram.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §1, (1.1)–(1.3), and §11, (11.1), pp. 3 and 17. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

The constructor supplies the existing WeilCriterionForZeta record for all smooth compactly supported complex tests, with the real part of the centered Hermitian form as its target. Its proof field is the exact previously constructed equivalence between all-test positivity on that same diagonal and Mathlib RH. It carries the test space's source and normalization identifiers alongside the proof term.

Identifier agreement alone does not establish the criterion. Using the actual equivalence makes the positive-generator and positive-limit consumers return to the same arithmetic observable. No extra RH axiom or arithmetic positivity assumption is introduced.

## Verification

The exact source Git blob is `0ac5a81de12a071fff2cb5a59394ecd770870c4c`. Lean v4.34.1 elaboration and compilation passed. Kernel replay of the module from its imports passed. The declaration's transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
