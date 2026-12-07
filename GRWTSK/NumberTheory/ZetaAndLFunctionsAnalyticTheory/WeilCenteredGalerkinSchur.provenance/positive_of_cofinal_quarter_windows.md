# Exhaustion of all native tests by quarter-step windows

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.positive_of_cofinal_quarter_windows` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §1, Theorem 1.1, p. 3, and §6.3, exhaustion by Aₙ=n/4, p. 10. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

For each integer radius j choose a witness n≥4j and a positive window margin. Inclusion [−j,j]⊆[−n/4,n/4] and nonnegativity of the L² energy give positivity for every test supported on [−j,j]. Compact support provides such an integer radius for each test, so the native all-test positivity follows. The margin may depend on n. A finite prefix cannot cover arbitrary compact supports. The cofinal family of valid window margins is an explicit input. [Native compact-exhaustion lemma](../WeilCenteredWindowCriteria.lean).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
