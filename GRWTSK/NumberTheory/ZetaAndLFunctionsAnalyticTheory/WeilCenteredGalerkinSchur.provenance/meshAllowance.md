# Explicit dyadic compact-projection allowance

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.meshAllowance` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.1, equation (6.2), p. 8. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

The cell width is 2A·2⁻ʳ on the endpoint-inclusive mesh of 2ʳ cells. The coefficient multiplying 2h²/π² contains the entire finite rate sum at rates 2j+1/2 and the bound (2A+2 sinh A)/4 for the pole contribution. The allowance concerns the signed compact part after fixing the transfer count. It does not control the prime translations. [Compression theorem](projection_error_le_meshAllowance.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
