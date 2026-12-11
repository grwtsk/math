# Boolean arithmetic on signed fractions

Local source attribution: grwtsk contributors.

Signed multiplication separates sign and magnitude. Signed addition selects ripple addition or a magnitude difference according to the input sign bits. Word arithmetic followed by sign restoration implements the cross products, division, and square root in the rational program.

A positive denominator and bounded inputs establish that every stored result has the intended unreduced integer value.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `b70e29b2fb1d71358fc101c9f8a4d23690d44bb99cb085057ee7f5e842d348d1`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`prodN`, `prodN_eq`, `quotN`, `quotN_eq`, `sqrtN`, `sqrtN_eq`, `sign`, `signed`, `signed_abs`, `prodZ`, `prodZ_eq`, `sumZ`, `sumZ_eq`, `plusBits`, `timesBits`, `floorBits`, `sqrtBitsF`, `plusBits_eq`, `timesBits_eq`, `toNat_le_abs`, `floorBits_eq`, `sqrtBitsF_eq`.
