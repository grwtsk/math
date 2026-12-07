# One-sided projection error controls the compression

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.projection_error_le_twice` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.1, (6.2), p. 8. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

Write V−ΠVΠ as (V−ΠV)+Π(V−VΠ). Self-adjointness of V and Π makes V−VΠ the adjoint of V−ΠV. The adjoint is isometric and Π is a contraction, so the two terms cost at most twice the one-sided error in operator norm. This argument applies throughout a complete complex Hilbert space for any orthogonally projectable closed subspace. Self-adjointness matters here. A map taking the complement into the retained space can have zero output-projection error and nonzero compression error. [Quantitative interpolation consumer](projection_error_le_meshAllowance.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
