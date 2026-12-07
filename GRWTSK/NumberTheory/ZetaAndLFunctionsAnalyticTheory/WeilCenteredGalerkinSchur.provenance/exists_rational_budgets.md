# Rational choices for the target, mesh and entry precision

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.exists_rational_budgets` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.3, argument following equation (6.7), p. 10. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

Fix a positive radius and candidate gap, and a finite filter with strict contact headroom 1+8p²/κ < αM−p. Density of rationals chooses a positive μ below the available headroom and κ/8, and a rational lower α<αM preserving the required strict inequality. At the fixed filter the full mesh allowance tends to zero, hence a dyadic level and rational upper η below min(1/2,κ/8) exist. The width is positive, so rational density supplies a positive entry tolerance τ whose physical error 6(2ʳ+1)τ/h is below κ/8. There is no claim of a uniform rate or a source of the strict arithmetic gap. [Finite PSD consumer](corrected_matrix_of_strict_gap.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
