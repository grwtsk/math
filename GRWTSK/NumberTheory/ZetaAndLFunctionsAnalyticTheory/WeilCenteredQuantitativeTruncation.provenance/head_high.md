# A lower bound for the retained high-frequency energy

Local attribution is grwtsk contributors. The declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.QuantitativeTruncation.head_high` is in [the canonical Lean source](../WeilCenteredQuantitativeTruncation.lean). Git blob `7fba12c2de8ff4dde0b150e83d08215739adb7e1`, SHA-256 `0af992a49ef7ac4b575f153f7b443e769b41acc14bba66d5b45745cc71daf1a6`.

The source comparison is R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, equation (5.2), p. 7, and the high-frequency estimate in the proof of Theorem 5.1, pp. 7–8. Supplied edition SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Arithmetic source comparison and gate](../WeilCenteredSchurExhaustion.md) · [Quantitative analytical argument](../WeilCenteredQuantitativeTruncation.md)

Local quantitative consequence. If L≤M and |t|≥2L, then for j<L the positive rate 2j+1/2 is at most |t|. The corresponding multiplier is at least the reciprocal rate. Summing and retaining the extra nonnegative terms proves the lower bound. The empty prefix gives zero for L=0. This supplies a frequency cutoff for a prescribed signed multiplier cost. No growth or positivity statement about the complete prime block follows from this comparison alone.

Lean v4.34.1 with Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The target built, and the module passed fresh kernel replay against its existing imports. The declaration’s transitive axiom query reported `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the dependency closure and independent human review are `NOT_RUN`. [Verification issue](https://github.com/grwtsk/math/issues/1864)
