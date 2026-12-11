# Gate costs of arithmetic and conditional signed addition

Local source attribution: grwtsk contributors.

A bitwise zero detector returns the correct answer and counts two gates per bit. The unsigned long arithmetic programs return the exact product, quotient and integer root on their width domains. Signed addition uses one sign comparison and a ripple addition or up to two conditional subtracts. The counted signed operation is value-equivalent to the fraction instruction and satisfies the stated bound.

The claims use signed magnitude, fixed bus widths and static wiring. The sign branch can be padded to the conservative interpreter budget.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `a582b39501077679e6715ebf46e23e276c7811385ade2614587ebc08674eb003`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`zeroBus`, `zeroBus_spec`, `primitive_counts`, `primitive_values`, `signedAddRun`, `signedAddRun_spec`.
