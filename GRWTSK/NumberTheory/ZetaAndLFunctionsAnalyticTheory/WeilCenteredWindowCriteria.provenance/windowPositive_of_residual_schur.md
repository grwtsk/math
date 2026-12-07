# A finite Schur certificate for a full window

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.windowPositive_of_residual_schur` in [WeilCenteredWindowCriteria.lean](../WeilCenteredWindowCriteria.lean).

## Source and scope

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, Theorem 9.2, equations (9.3) and (9.4), pp. 15–16. The supplied PDF has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. This record identifies the supplied edition. Its analytic source is the Riemann zeta function and its observable is the full centered Weil form. [Canonical arithmetic definition](../WeilCenteredArithmetic.lean)

The source realization writes every original test value as the energy of a retained coordinate x and a complementary vector z. In the energy Hilbert space, Riesz square completion shows that the trial value at −Xx exceeds the exact Schur value by the squared norm of its dual residual. The physical residual R represents the negative of that functional after embedding the whole complement. Coercivity gives ‖embed z‖ ≤ ‖z‖/√δ. Cauchy–Schwarz and the dual norm give a penalty at most ‖Rx‖²/δ. The matrix D bounds that physical square in every direction. On each coefficient vector the positive semidefinite matrix J − ηI − D/δ pays both the trial observation error η‖x‖₂² and the residual penalty. The exact Schur value is therefore nonnegative. Square completion gives the sign for each original arithmetic test.

## Check and consumer

For the scalar retained and complementary blocks K=1, A₁=1, B=2, take the zero trial X. The trial Schur value is 1 while the true Schur value is −3. The residual majorant 4 at δ=1 rejects this example. Omitting that charge gives an unsound certificate even in dimension two.

The finite block is indexed by Fin N over ℂ. The mass matrix is I, evaluated with the Euclidean coefficient quadratic value. The source realization, positive complementary floor, physical residual identity for every complementary vector, observation enclosure, majorant and corrected finite PSD must all be supplied. Combining the resulting window signs with compact support gives the cofinal path to the centered Weil criterion.

The Schur comparison also uses the repository's [energy-space square completion](../../../FunctionalAnalysis/EnergySchur.lean) at base revision `88bcaeb6550c831968b7f3822825157d7e29ddea`. Both numerical methods share the same required arithmetic source identity. Neither route establishes the all-window signs in the supplied edition. Independent mathematical review is `NOT_RUN`. No novelty is claimed.

## Formal verification

For source Git blob `555b135bc7bdbac6c62cff8fb068cab662762124`, Lean v4.34.1 elaboration and compilation passed. `leanchecker` replayed the module’s declarations against its imported environment. The transitive axiom audit for this declaration returned `propext`, `Classical.choice` and `Quot.sound`. Replay of all imported declarations from an empty environment is `NOT_RUN` for this individual module. The finite [certificate fixture](../../../../scripts/verify_centered_weil_certificates.py) checks the paper’s specified examples separately from these universal conditional implications.
