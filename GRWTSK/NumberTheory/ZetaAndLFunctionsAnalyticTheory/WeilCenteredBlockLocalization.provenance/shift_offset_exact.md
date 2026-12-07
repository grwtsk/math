# Exact split of a translated cell across two neighboring rows

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.shift_offset_exact` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local derivation for scale propagation. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §3, (3.1)–(3.8), and §6, Theorem 6.1, gives the signed operator and one-window certificate being compared. PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The paper does not assert this sliding-block or recurrence result. [Single-window arithmetic return](../WeilCenteredGalerkinSchur.lean).

For q=floor(u), a point in cell i goes to i+q or i+q+1 according as its fractional position is below 1−fract(u) or at least that threshold. At an integer shift only the first offset occurs. On equal-width physical cells this gives overlap lengths h(1−fract(u)) and h·fract(u) before truncation at the endpoints. [Directed pair counts](pair_count_at_offset.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
