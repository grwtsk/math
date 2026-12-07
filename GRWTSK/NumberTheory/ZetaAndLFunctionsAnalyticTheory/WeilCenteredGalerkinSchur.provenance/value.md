# Signed finite-filter operator diagonal

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.value` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §3, equations (3.3)–(3.6), pp. 4–5, and §6.2, (6.6), pp. 9–10. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

The diagonal is α‖x‖² − Re⟨x,Px⟩ + Re⟨x,Vx⟩. The abstract Hilbert space permits zero-extended window functions and any bounded realization of the prime and compact operators. This definition keeps the minus sign of the prime term. To recover the physical truncation, the realization must also preserve energy and every signed term. [Native truncation](../WeilCenteredTransfer.lean).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
