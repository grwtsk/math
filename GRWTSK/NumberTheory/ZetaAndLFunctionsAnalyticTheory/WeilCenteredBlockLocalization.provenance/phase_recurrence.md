# Arbitrarily late returns of an absolutely convergent phase sum

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.phase_recurrence` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local consequence of Yury Kudryashov’s Mathlib compact-group recurrence and Sébastien Gouëzel’s uniform-series continuity theorem (links below). The Mathlib revision is `d13f23b723b8a846827a245b89c10fc7d3f11612`, with recurrence-source Git blob `8fb11d1947b243b2cb988eeb4512e157963e9611`. These inputs are reused through imports.

Take the product of one unit circle for each phase. Powers of the element formed by the phases cluster at the identity along the positive integers. Absolute summability of the weights makes their weighted real evaluation continuous on the whole product by the uniform majorant test, since each phase has modulus one. Pull back any strict lower neighborhood of the identity value to obtain an arbitrarily late return. Signed real weights are permitted, and no zero-distribution assumption enters. An absolutely continuous spectral measure need not have this recurrence. [Mathlib compact-group recurrence](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Algebra/Group/SubmonoidClosure.lean#L53) and [uniform-series continuity](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/FunctionSeries.lean#L125).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
