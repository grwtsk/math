# Passing a bounded filter floor to the native arithmetic window

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.windowFloor_of_operator_floor` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §3, finite lower approximants, pp. 4–5, and §6.2, Theorem 6.1, (6.6), p. 9. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

For each smooth compact test in the physical window, the hypothesis identifies a Hilbert vector with the same energy and the same finite signed arithmetic truncation. Apply the operator lower bound to that vector. Nonnegativity of the native full-form truncation remainder then gives the same lower margin for the exact centered arithmetic form. Dropping signed prime or pole terms from the model would break the identification. Both equalities in the model and its whole-space floor have to be established by the caller. [Signed truncation remainder](../WeilCenteredTransfer.lean).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
