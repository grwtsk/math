# Rational conditioning tests for a quintic chart

Local source attribution: grwtsk contributors.

Horner evaluation supplies the translated quadratic, cubic, and quartic coefficients. Rounding each norm upwards gives a rational upper bound on the nonlinear derivative norm. Subtracting a grid unit from the rounded derivative norm gives a lower gain bound. Two rational comparisons then imply contraction by at most one half and the stated positive margin.

The test is sufficient and may reject on a coarse norm grid. Acceptance certifies the chart at the supplied center and radius. Root membership and acquisition noise require their own evidence.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `26b4bb708ea0553ac28dcff8742cce152c22f8adfa428f714c4ff46d943f8d41`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`quadratic`, `cubic`, `quartic`, `denote_quadratic`, `denote_cubic`, `denote_quartic`, `lower`, `upper`, `lower_valid`, `upper_valid`, `accepts`, `accepts_sound`.
