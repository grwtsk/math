# One transfer-slice multiplier

Local attribution is grwtsk contributors. The declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.QuantitativeTruncation.symbol` is in [the canonical Lean source](../WeilCenteredQuantitativeTruncation.lean). Git blob `7fba12c2de8ff4dde0b150e83d08215739adb7e1`, SHA-256 `0af992a49ef7ac4b575f153f7b443e769b41acc14bba66d5b45745cc71daf1a6`.

The source comparison is R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, equation (5.2), p. 7. Supplied edition SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Arithmetic source comparison and gate](../WeilCenteredSchurExhaustion.md) · [Quantitative analytical argument](../WeilCenteredQuantitativeTruncation.md)

Direct correspondence with one summand of the finite Fourier multiplier. For zero-based index j, the imported rate is 2j+1/2. Fourier transformation of the kernel exp(−a|x|) gives 2a/(a²+t²). Subtracting this from the contact coefficient 2/a gives 2t²/[a(a²+t²)]. The declaration defines this rational function at every real angular frequency t. Its equality to the Fourier multiplier of the physical kernel is the analytical identity in the source. The definition alone proves no operator inequality.

Lean v4.34.1 with Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The target built, and the module passed fresh kernel replay against its existing imports. The declaration’s transitive axiom query reported `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the dependency closure and independent human review are `NOT_RUN`. [Verification issue](https://github.com/grwtsk/math/issues/1864)
