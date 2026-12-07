# Real part of the centered Hermitian pairing

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.realPairing` in [WeilCenteredGram.lean](../WeilCenteredGram.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §1, (1.1)–(1.3), and §4, (4.3), pp. 3 and 8. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

This local definition takes the real part of the repository's polarized centered zeta form on two smooth compact complex tests. On the diagonal its value is definitionally the Hermitian diagonal used in the atlas criterion. On distinct vectors it retains only the real component. The complex transform convention and the conjugate-linear first slot stay in the source Hermitian pairing.

The positive-limit and forest consumers require a real-valued pairing. Off-diagonal complex identities must still use the Hermitian pairing or polarization. The real-valued consumer obtains no positivity from a change of codomain.

## Verification

The exact source Git blob is `0ac5a81de12a071fff2cb5a59394ecd770870c4c`. Lean v4.34.1 elaboration and compilation passed. Kernel replay of the module from its imports passed. The declaration's transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
