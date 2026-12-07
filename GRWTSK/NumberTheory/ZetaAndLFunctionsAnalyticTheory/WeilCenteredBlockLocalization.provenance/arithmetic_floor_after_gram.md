# Propagating the signed residual while retaining a positive Gram

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.arithmetic_floor_after_gram` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local derivation for scale propagation. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §3, (3.1)–(3.8), and §6, Theorem 6.1, gives the signed operator and one-window certificate being compared. PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The paper does not assert this sliding-block or recurrence result. [Single-window arithmetic return](../WeilCenteredGalerkinSchur.lean).

Choose feature vectors Yᵢ in a complex Hilbert space and subtract Re⟨Yᵢ,Yⱼ⟩ from each actual polarized arithmetic entry. On any set of indices the subtracted diagonal is exactly the squared norm of the feature sum. Apply the finite-block estimate to the residual and restore this nonnegative global square. The resulting lower bound is ‖ΣYᵢ‖²+(μ−B/m)Σeᵢ. Local certificates must lower-bound the residual after subtraction, and only its signed off-diagonal terms enter B. The feature data, row estimates and scale-dependent margins may be chosen separately for each window. If B is uniformly bounded, the charge is O(1/m); comparison of B/m with a shrinking μ still matters. Subtracting a finite spectral head can leave a recurrent residual if any positive mass remains. No uniform residual estimates are claimed. [Actual divisor Gram](../WeilCenteredGram.lean) and [raw-row obstruction](translated_absolute_row_unbounded.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
