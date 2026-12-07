# Compact support and exhaustion

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.positive_of_exhausting_windows` in [WeilCenteredWindowCriteria.lean](../WeilCenteredWindowCriteria.lean).

## Source and scope

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §12, pp. 18–19, the exhausting-window condition. The supplied PDF has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. This record identifies the supplied edition. Its analytic source is the Riemann zeta function and its observable is the full centered Weil form. [Canonical arithmetic definition](../WeilCenteredArithmetic.lean)

This local consequence takes, for every natural radius j, a certified window of integer radius A ≥ j. Each window certificate must apply to every smooth compactly supported complex test on that window. Given an individual test, its closed support is compact and lies in a ball of finite radius R centered at zero. Choose an integer j ≥ R and one of its certified windows. Containment of the ball in [−A,A] puts the unchanged test under the original bound. This yields positivity of the same arithmetic diagonal on every test.

## Check and consumer

A bounded collection of radii need not contain the support of even one translate of a fixed bump. Positivity on one window alone cannot implement this exhaustion argument. A separate source-specific translation and covering argument would be needed to relate such tests.

The finite-matrix and residual-corrected Schur window criteria both feed this result. The theorem assumes successful windows at unbounded radii. It supplies no window certificates.

The Schur comparison also uses the repository's [energy-space square completion](../../../FunctionalAnalysis/EnergySchur.lean) at base revision `88bcaeb6550c831968b7f3822825157d7e29ddea`. Both numerical methods share the same required arithmetic source identity. Neither route establishes the all-window signs in the supplied edition. Independent mathematical review is `NOT_RUN`. No novelty is claimed.

## Formal verification

For source Git blob `555b135bc7bdbac6c62cff8fb068cab662762124`, Lean v4.34.1 elaboration and compilation passed. `leanchecker` replayed the module’s declarations against its imported environment. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Replay of all imported declarations from an empty environment is `NOT_RUN` for this individual module. The finite [certificate fixture](../../../../scripts/verify_centered_weil_certificates.py) checks the paper’s specified examples separately from these universal conditional implications.
