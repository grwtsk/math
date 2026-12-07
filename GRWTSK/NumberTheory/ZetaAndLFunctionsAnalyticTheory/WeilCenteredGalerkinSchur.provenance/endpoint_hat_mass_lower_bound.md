# Endpoint-inclusive lower estimate for finite-element mass

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.endpoint_hat_mass_lower_bound` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.2, mass estimate after (6.4), p. 9. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

Sum the exact cell masses across N≥1 equal-width cells. Every node contributes a nonnegative squared modulus in at least one adjacent cell, including the last endpoint, and each cell also contributes a nonnegative squared sum. This proves the h/6 coefficient lower bound on all N+1 complex nodal coordinates. The proof gives an alternative to the manuscript’s Gershgorin calculation. A partition with zero cells would miss the single node, which explains the positive-cell hypothesis. [Reference-cell integral](affine_cell_mass.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
