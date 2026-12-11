# Digit arithmetic for the quintic decoder

Local source attribution: grwtsk contributors.

Full-adder truth tables give the ripple value and gate count. Complementing one operand turns the carry into an unsigned comparison. Induction on the multiplication prefix gives its product. The division recurrence maintains quotient times divisor plus remainder equal to the prefix, with remainder below the divisor. The base-four root recurrence maintains q²+r equal to the prefix and r≤2q. These inequalities determine the floor square root. Bounds on all three registers permit fixed-width digit rows.

Positive divisors and the stated bit widths are essential. The row-count theorem bounds a specified schedule. Composing its gates with an actual fraction instruction requires a further refinement theorem.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `aa8040063c02aac4cfe6f80dcb12e2d59295fb0ce7f01a863d4e5182666854ad`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`ripple`, `value`, `fullAdder`, `ripple_correct`, `ripple_len`, `rippleGates`, `ripple_gate_count`, `digits`, `digits_len`, `digits_value`, `value_lt`, `not_value`, `subtract_compare`, `multiply`, `multiply_correct`, `divide`, `divide_spec`, `divide_correct`, `root`, `root_spec`, `root_correct`, `muxGates`, `addGates`, `compareSubGates`, `muxBits`, `muxBits_correct`, `DigitTask`, `lanes`, `cell`, `chargeRows`, `chargeRows_eq`, `digit_cost`, `product_fits`, `division_registers`, `root_registers`.
