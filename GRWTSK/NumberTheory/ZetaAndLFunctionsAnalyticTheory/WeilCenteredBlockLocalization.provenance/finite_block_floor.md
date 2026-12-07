# Window gluing with exact missing multiplicities and a row budget

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.finite_block_floor` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local derivation for scale propagation. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §3, (3.1)–(3.8), and §6, Theorem 6.1, gives the signed operator and one-window certificate being compared. PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The paper does not assert this sliding-block or recurrence result. [Single-window arithmetic return](../WeilCenteredGalerkinSchur.lean).

Sum all local lower bounds. Each single-cell mass occurs m times. An ordered pair at distance d is missing min(m,d) times, with no diagonal loss. A symmetric one-sided bound qᵢⱼ ≥ −cᵢⱼ(eᵢ+eⱼ)/2 for distinct indices pays each missing term. Interchanging the symmetric row and column contributions bounds the total charge by B times total mass provided every row satisfies Σⱼmin(m,d)cᵢⱼ≤B. Division by m gives the global margin μ−B/m, for any finite number of occupied cells. The moment bound and the estimates on actual local forms are hypotheses. An unchecked positive diagonal can coexist with an indefinite two-by-two block. [Arithmetic specialization](arithmetic_floor_of_local_blocks.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
