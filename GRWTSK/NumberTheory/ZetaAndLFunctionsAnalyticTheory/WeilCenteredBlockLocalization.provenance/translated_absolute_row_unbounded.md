# Obstruction to uniformly charging the absolute translated rows

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.BlockLocalization.translated_absolute_row_unbounded` in [WeilCenteredBlockLocalization.lean](../WeilCenteredBlockLocalization.lean).

## Source and mathematical return

Local consequence of the repository’s centered explicit formula and compact-group recurrence. The arithmetic source is R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied edition dated 5 December 2026, §1, (1.1)–(1.3), PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The recurrence is a separate deduction from the actual mixed form.

Assume RH and fix a test of positive arithmetic mass, a lattice step, a positive integer localization width m, and any real budget B. Recurrence supplies infinitely many n≥m with mixed real value above half the diagonal. Select k of them so k·m·Q(f)/2>B. Each retained absolute entry carries the exact missing-block count min(m,n)=m. Their finite sum exceeds B. For positive step these are genuinely distant translates; its size can also be chosen larger than the support diameter to make the physical pieces disjoint. For a one-sided bound on arbitrary sign choices, negate the translated pieces while leaving the anchor fixed. This shows why charging the absolute raw prime, pole or even the full mixed form term-by-term cannot give a uniform row budget on these families. Cancellation in signed blocks, or a window-dependent Gram subtraction and control of its residual, remains possible. [Arithmetic gluing after Gram subtraction](arithmetic_floor_after_gram.md) and [native recurrence](translated_correlation_recurrence.md).

## Verification

The exact Lean source Git blob is `218a1e7b44f691bd1bcd4cc7832516b5fdefc3d9`. Lean 4.34.1 elaboration and compilation passed, followed by kernel replay of this module from its imports. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full imported dependency closure from an empty environment are `NOT_RUN`.
