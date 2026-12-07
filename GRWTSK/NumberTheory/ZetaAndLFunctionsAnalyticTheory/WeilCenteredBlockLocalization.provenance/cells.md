# Occupied cells in one translated window

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.cells` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local derivation for scale propagation. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §3, (3.1)–(3.8), and §6, Theorem 6.1, gives the signed operator and one-window certificate being compared. PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The paper does not assert this sliding-block or recurrence result. [Single-window arithmetic return](../WeilCenteredGalerkinSchur.lean).

Filter the given finite index set by membership of the window start in each cell’s interval of eligible starts. This is the actual set of occupied indices for the local arithmetic test. [Arithmetic gluing](arithmetic_floor_of_local_blocks.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
