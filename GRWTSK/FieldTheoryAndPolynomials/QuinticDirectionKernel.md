# A straight-line direction normalization program

Local source attribution: grwtsk contributors.

Fixed expressions compute absolute values, the larger coordinate, preconditioning, and the rational upper-norm divisor. After calibration by the signed probe, the resulting Gaussian-rational direction equals the one in the angular theorem.

Only positive rescalings preserve a nonzero ray. The analytic theorem establishes the required positive signal margin.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `627ce900df8ca94b1dad9fa3b59ec550658fd0cea56cbd1895bcc2763bb2246e`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`absE`, `maxE`, `preE`, `unitE`, `eval_abs`, `eval_max`, `eval_pre`, `eval_unit`, `finish`, `finish_correct`.
