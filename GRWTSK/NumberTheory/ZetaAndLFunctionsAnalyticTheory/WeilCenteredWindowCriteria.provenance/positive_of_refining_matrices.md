# A cofinal finite-matrix path to arithmetic positivity

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.positive_of_refining_matrices` in [WeilCenteredWindowCriteria.lean](../WeilCenteredWindowCriteria.lean).

## Source and scope

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, Theorem 4.1 and (4.4)–(4.5), p. 8, with the alternative in §12, p. 19. The supplied PDF has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. This record identifies the supplied edition. Its analytic source is the Riemann zeta function and its observable is the full centered Weil form. [Canonical arithmetic definition](../WeilCenteredArithmetic.lean)

Choose the support window first by compactness. On that fixed window the same test and the same H² mass enter every refined matrix approximation. The finite transfer approximation converges in value by its displayed error. Along arbitrarily accurate certified levels, its value dominates a positive semidefinite quadratic form on the test’s own nodal coefficients. Passing to the limit gives the desired sign. The finite widths and the sequences of passing levels may vary from one radius to another.

## Check and consumer

A sequence that increases both the radius and the level without controlling the radius-dependent continuity constant does not give this fixed-window limit. The two cofinal quantifiers in the statement preserve the order needed for the estimate.

This theorem concludes positivity of the complete centered arithmetic form. It does not assume RH. Constructing a successful hierarchy on a cofinal set of windows, and linking positivity to the particular RH criterion, are separate obligations.

The Schur comparison also uses the repository's [energy-space square completion](../../../FunctionalAnalysis/EnergySchur.lean) at base revision `88bcaeb6550c831968b7f3822825157d7e29ddea`. Both numerical methods share the same required arithmetic source identity. Neither route establishes the all-window signs in the supplied edition. Independent mathematical review is `NOT_RUN`. No novelty is claimed.

## Formal verification

For source Git blob `555b135bc7bdbac6c62cff8fb068cab662762124`, Lean v4.34.1 elaboration and compilation passed. `leanchecker` replayed the module’s declarations against its imported environment. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Replay of all imported declarations from an empty environment is `NOT_RUN` for this individual module. The finite [certificate fixture](../../../../scripts/verify_centered_weil_certificates.py) checks the paper’s specified examples separately from these universal conditional implications.
