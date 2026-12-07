# Decay of the complete Galerkin allowance on a fixed filter

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.meshAllowance_tendsto` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.1, equation (6.2), p. 8, and §6.3 after (6.7), p. 10. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

For fixed radius and transfer count, the multiplier of the squared dyadic width is constant. The geometric sequence (1/2)ʳ tends to zero, so the full projection allowance tends to zero. If the filter count grows together with the level, the sum of rates can grow and this argument alone gives no decay. [Rational resource choices](exists_rational_budgets.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
