# Strict lower bound on a real-radius arithmetic support window

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.WindowFloor` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §1, Theorem 1.1, p. 3, and §6.2, (6.6), p. 9. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

The definition compares μ times the physical L² energy with the diagonal of the native centered Weil form on every smooth compactly supported complex test whose topological support lies in [−A,A]. The paper treats the larger closed form domain. Restriction to smooth compact tests is sufficient for the repository RH criterion. Bounds on finitely many basis functions alone do not meet the universal quantifier. [Native arithmetic form](../WeilCenteredArithmetic.lean).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
