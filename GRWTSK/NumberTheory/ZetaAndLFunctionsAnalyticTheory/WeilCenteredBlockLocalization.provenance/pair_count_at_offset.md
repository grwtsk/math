# Exact number of directed offset pairs in a finite window

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.pair_count_at_offset` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local derivation for scale propagation. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §3, (3.1)–(3.8), and §6, Theorem 6.1, gives the signed operator and one-window certificate being compared. PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The paper does not assert this sliding-block or recurrence result. [Single-window arithmetic return](../WeilCenteredGalerkinSchur.lean).

The directed pairs (i,j) in 0,…,N−1 with j=i+q are in bijection with the first (N−q)₊ indices via i↦(i,i+q). A positive shift u in cell-width units with q=floor(u) and 0<fract(u)<1 therefore meets exactly (N−q)₊+(N−q−1)₊ directed cell pairs of positive overlap. The second set drops out for integer shifts. Reverse orientations must be counted separately for a self-adjoint prime operator. [Subcell split](shift_offset_exact.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
