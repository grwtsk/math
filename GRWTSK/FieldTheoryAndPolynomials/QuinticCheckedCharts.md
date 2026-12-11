# Angular error from rational chart comparisons

Local source attribution: grwtsk contributors.

The executable chart tests at the seed and computed center provide the contraction and gain hypotheses. Subtracting the upper nonlinear bound from the lower linear gain gives a positive rational margin μ. Since μ is at most the real inverse margin, monotonicity of division and of arcsine transfer the bound to E = 2^(−p) + ε/μ. Both coordinates and the numerator E can therefore be specified using finite input data.

The theorem takes the two test results as hypotheses. Its cost field concerns the two-pass decoder itself. The test grid n is supplied independently, and the theorem makes no timing claim about checking a certificate at arbitrary n.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `522836815d9283cb1beeac43936dd768a6633eea18265c531833f152e05db5ba`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`certified`.

The transitive axiom audit for the main `QuinticBitDecoder.certified` theorem returned `propext`, `Classical.choice` and `Quot.sound`. The [quintic source issue](https://github.com/grwtsk/math/issues/1883) records the publication and verification receipts.
