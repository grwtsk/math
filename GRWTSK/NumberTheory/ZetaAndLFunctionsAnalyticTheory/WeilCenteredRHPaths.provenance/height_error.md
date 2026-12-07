# Complete signed zero-height remainder for the centered form

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.height_error` in [WeilCenteredRHPaths.lean](../WeilCenteredRHPaths.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §11.1, (11.2)–(11.4) and the unsigned envelope after (11.4), p. 17. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

On support [−A,A], with A ≥ 0 and 2ᴶ ≤ 1+H, the canonical height window uses |Im ρ| < H. The native first-derivative tail estimate applies to the original conductor-one contour correlation weight. The centered Mellin product identity identifies that weight at every zero with reflectTerm f ρ. Uniqueness of the convergent original zero sum changes its full value to the actual centered arithmetic form. The remaining complex norm is bounded by 16·exp(A)·sourceCountConstant·derivativeL1Cost(f,1)²·(J+2)·2⁻ᴶ.

This is the repository's first-order dyadic count bound, with its own constant and natural J, not the manuscript's separate q-dependent constant. It does not require RH. At a zero off the line the reflected product stays signed. A boundary zero with |Im ρ|=H is charged to the error. The primary native [height-tail estimate](../WeilSourceHeightTail.lean) supplies convergence and the bound.

## Verification

The exact source Git blob is `584beb12af3356331a810cd2f1a838c3b604bb27`. Lean v4.34.1 elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
