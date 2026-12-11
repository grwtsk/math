# Compilation of the rounded quintic step

Local source attribution: grwtsk contributors.

A pair of fixed arithmetic expressions compiles Horner evaluation, the signed complex quotient, disk clipping and truncation toward zero. Inductive equality of their rational meanings identifies the output with the published rational implementation of advance. The two stored output denominators equal one.

Complex division agrees with the total algebraic rational expression even at zero. The contraction and angular theorems require the separately stated nonzero derivative.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `47eb93966f8c07b162800f95378fd316d7ceb503706bd6d7e16d81f4ee6cf71e`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`Pair`, `subE`, `divE`, `sqE`, `realE`, `plusE`, `minusE`, `timesE`, `squareE`, `overE`, `scaleE`, `branch`, `Pair.eval`, `eval_real`, `eval_plus`, `eval_minus`, `eval_times`, `eval_over`, `eval_scale`, `eval_branch`, `eval_square`, `upperE`, `eval_upper`, `clipE`, `eval_clip`, `truncE`, `snapIntE`, `trunc_den`, `eval_grid`, `hornerE`, `eval_horner`, `coeffE`, `derivE`, `centerE`, `readingE`, `currentE`, `rawE`, `kernel`, `coefficients`, `eval_raw`, `unpack`, `kernel_refines`, `kernel_integer`.
