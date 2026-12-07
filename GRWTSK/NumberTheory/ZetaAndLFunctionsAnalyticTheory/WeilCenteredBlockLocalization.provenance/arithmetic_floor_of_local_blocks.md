# Gluing lower bounds for the actual full centered form

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.arithmetic_floor_of_local_blocks` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local derivation for scale propagation. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §3, (3.1)–(3.8), and §6, Theorem 6.1, gives the signed operator and one-window certificate being compared. PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The paper does not assert this sliding-block or recurrence result. [Single-window arithmetic return](../WeilCenteredGalerkinSchur.lean).

Expand the diagonal on a finite sum of smooth compact test vectors by additivity of the canonical Hermitian form in each variable. Its real part gives the native centered arithmetic diagonal and every mixed term has the polarization identity in the cited source. Apply the exact finite-block bound to that array. The caller provides the translated local bounds, nonnegative masses and actual one-sided mixed-entry estimates for distinct cells. For disjoint pieces the physical masses add. For overlapping smooth cutoff pieces the local mass lower bounds require separate justification. The theorem does not infer a cofinal family from the finite certified windows. [Arithmetic Hermitian form](../WeilCenteredHermitian.lean) and [finite-block bound](finite_block_floor.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
