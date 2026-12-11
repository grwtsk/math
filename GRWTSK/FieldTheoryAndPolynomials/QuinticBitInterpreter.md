# Executing the expression tree with a bounded bit backend

Local source attribution: grwtsk contributors.

The interpreter calls signed-magnitude product and addition, binary division and base-four square root on input buses whose widths follow from the fraction program. Its dependent return type proves that the computed fraction is exactly the unreduced reference value. Charging both branches at a conditional produces a data-independent schedule. Induction on the expression gives its total padded gate budget.

The charge is a conservative word-circuit schedule. It counts positive-denominator data in full and treats proof fields as erased.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `365d243446df8acc3c02c98813260df26b8006792e815685226c46f2c538f8de`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`Result`, `fitsResult`, `execute`, `execute_gates`, `run`, `run_spec`.

The transitive axiom audit for the main `QuinticBitDecoder.certified` theorem returned `propext`, `Classical.choice` and `Quot.sound`. The [quintic source issue](https://github.com/grwtsk/math/issues/1883) records the publication and verification receipts.
