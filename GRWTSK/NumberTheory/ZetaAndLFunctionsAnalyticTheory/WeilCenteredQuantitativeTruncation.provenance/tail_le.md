# Uniform quadratic error beyond the retained filters

Local attribution is grwtsk contributors. The declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.QuantitativeTruncation.tail_le` is in [the canonical Lean source](../WeilCenteredQuantitativeTruncation.lean). Git blob `7fba12c2de8ff4dde0b150e83d08215739adb7e1`, SHA-256 `0af992a49ef7ac4b575f153f7b443e769b41acc14bba66d5b45745cc71daf1a6`.

The source comparison is R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, equation (5.2), p. 7, and its positive omitted summands. Supplied edition SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Arithmetic source comparison and gate](../WeilCenteredSchurExhaustion.md) · [Quantitative analytical argument](../WeilCenteredQuantitativeTruncation.md)

Local quantitative consequence. For integer M≥1 and every real t, the full sum minus its first M terms is at most t²/M². Positivity of the rates bounds the j-th term by 2t²/(2j+1/2)³. The ordered-remainder bound for this exact rate sequence is at most t²/M². This is the error term after box smoothing. Direct integration against an arbitrary test before smoothing would leave its derivative norm in the bound. The whole-window conclusion requires the separate support and matrix argument.

Lean v4.34.1 with Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The target built, and the module passed fresh kernel replay against its existing imports. The declaration’s transitive axiom query reported `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the dependency closure and independent human review are `NOT_RUN`. [Verification issue](https://github.com/grwtsk/math/issues/1864)
