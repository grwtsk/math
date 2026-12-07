# Strict finite matrix margin after all Schur charges

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.corrected_matrix_of_strict_gap` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.3, equation (6.7) and subsequent termination argument, p. 10. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

The contact headroom and η<1/2 give d=α−p−η−μ>8p²/κ and thus p²/d<κ/8. The observed matrix loses ε once in comparison with the exact 3κ/4 mass floor and once in its corrected acceptance gate. Together with the charges η, μ and p²/d below κ/8, the five losses leave at least κ/8 times the mass matrix. Hermiticity gives an exactly real quadratic value and converts this floor to complex PSD. Hermiticity of the observed matrix, nonnegative mass and the finite compression floor are explicit. The argument supplies no RH-free derivation of the 3κ/4 floor for every arithmetic window. [Operator soundness](operator_floor_of_corrected_matrix.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
