# Boolean refinement of unsigned digit arithmetic

Local source attribution: grwtsk contributors.

Ripple addition computes an unsigned sum when it fits. A carry from complemented subtraction controls a bit multiplexer implementing conditional subtraction. Substituting these rows into the digit algorithms preserves every quotient, product and root register.

This is a fixed-width circuit model with free port wiring and constant-cost Boolean gates. The domain bounds preclude overflow.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `6a3c3c4935122e33bf2279ea30b8a14552478cb8896f5fefa9f7b6ea206c2087`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`sumWord`, `muxWord`, `sumWord_eq`, `muxWord_eq`, `restore`, `restore_eq`, `productBits`, `productBits_eq`, `quotientBits`, `quotientBits_eq`, `sqrtBits`, `sqrtBits_eq`.
