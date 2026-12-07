# The finite Gram family of the zeta divisor

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.spectralGram` in [WeilCenteredGram.lean](../WeilCenteredGram.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §7.1, (7.2), and §11, (11.1)–(11.4), pp. 13, 17–18. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

The manuscript builds a finite Gram sum from verified on-line heights and a global sum of squares under RH. Here the index set at n is the exact set of conductor-one zeros with |Im ρ| < n, with both signs included. The coordinate of a smooth compact test f at ρ equals √mρ times its centered Mellin transform F(ρ). This is a complex linear map into a finite Euclidean space and exists for arbitrary zeros in the strip.

Every stage is positive by its Gram construction. An off-line F(ρ) still yields an absolute square, whereas the original zero summand contains the transform at the reflected zero. The finite stage alone does not establish their equality. The limit theorem below is the consumer.

## Verification

The exact source Git blob is `0ac5a81de12a071fff2cb5a59394ecd770870c4c`. Lean v4.34.1 elaboration and compilation passed. Kernel replay of the module from its imports passed. The declaration's transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
