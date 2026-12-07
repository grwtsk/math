# Whole-window lower bound from the corrected finite matrix

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.operator_floor_of_corrected_matrix` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.2, Theorem 6.1, equations (6.3)–(6.6), pp. 9–10. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

Decompose a vector z into orthogonal retained and complementary vectors v and w. The PSD gate and the observation enclosure give the retained lower bound (η+μ+p²/d)‖v‖² in physical mass. Replacing V by ΠVΠ costs at most η‖z‖². The remaining prime terms cost at most 2p‖v‖‖w‖+p‖w‖². The square (p‖v‖−d‖w‖)² ≥ 0 pays the coupling using d = α−p−η−μ > 0. Pythagoras returns the full lower margin μ. The model must span the projected vector in its coordinates, represent its physical mass, enclose the retained signed form, and bound the complete compression error and prime norm. These estimates and finite PSD are visible hypotheses. A two-dimensional matrix with diagonals 1 and both off-diagonal entries 2 has a positive retained diagonal and a negative eigenvalue. [Transfer to the arithmetic window](windowFloor_of_operator_floor.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
