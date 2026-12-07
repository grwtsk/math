# Full operator allowance from output interpolation and regularity

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.projection_error_le_meshAllowance` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.1, equations (6.1)–(6.2), p. 8. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

Apply the supplied L² interpolation estimate to Vx and the supplied second-derivative estimate to that output. Their product bounds the full one-sided operator norm. Twice this norm controls V−ΠVΠ by self-adjointness. The allowance uses the manuscript’s complete finite rate sum, pole bound and mesh width. The physical H² interpolation inequality and the convolution and pole derivative estimates are explicit hypotheses. Merely checking the derivative estimate on retained vectors would not justify the operator norm. [One-sided compression inequality](projection_error_le_twice.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
