# Positivity from a refining finite hierarchy

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.windowPositive_of_refining_matrices` in [WeilCenteredWindowCriteria.lean](../WeilCenteredWindowCriteria.lean).

## Source and scope

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, Theorem 4.1, (4.4)–(4.5), p. 8, and §12, p. 19. The supplied PDF has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. This record identifies the supplied edition. Its analytic source is the Riemann zeta function and its observable is the full centered Weil form. [Canonical arithmetic definition](../WeilCenteredArithmetic.lean)

On [−A,A] the nodal vector samples the interior mesh nodes at spacing h = 2⁻ⁿ. Choose M = 2ⁿ, so 1/M² = h². The supplier's estimate is exactly 8 C h times the squared H² norm plus 3 h²/8 times that norm. Given a test with negative arithmetic value, take the error below its absolute value. Every subsequent transfer quadratic value on its nodal vector is negative. At any subsequently certified level the lower matrix is positive semidefinite on every complex vector and its value bounds the transfer value from below. This contradicts negativity. The source formula and finite matrices are linked by the explicit estimate on every admitted test.

## Check and consumer

The Hermitian matrix with diagonal (1,1) and both cross entries 2 has value −2 on (1,−1). Positive diagonal entries do not provide the lower matrix certificate. One certified mesh also cannot exclude a negative direction first resolved on a finer mesh.

This local threshold consequence consumes the manuscript’s interpolation estimate as an explicit hypothesis. The finite lower bounds need only occur at arbitrarily large levels. Verifying the original transfer matrices, their error enclosures and the required signs remains the supplier’s task.

The Schur comparison also uses the repository's [energy-space square completion](../../../FunctionalAnalysis/EnergySchur.lean) at base revision `88bcaeb6550c831968b7f3822825157d7e29ddea`. Both numerical methods share the same required arithmetic source identity. Neither route establishes the all-window signs in the supplied edition. Independent mathematical review is `NOT_RUN`. No novelty is claimed.

## Formal verification

For source Git blob `555b135bc7bdbac6c62cff8fb068cab662762124`, Lean v4.34.1 elaboration and compilation passed. `leanchecker` replayed the module’s declarations against its imported environment. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Replay of all imported declarations from an empty environment is `NOT_RUN` for this individual module. The finite [certificate fixture](../../../../scripts/verify_centered_weil_certificates.py) checks the paper’s specified examples separately from these universal conditional implications.
