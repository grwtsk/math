# Unreduced fraction instructions and operand growth

Local source attribution: grwtsk contributors.

The stored representation uses a signed integer numerator and a positive natural denominator. Each instruction is compared with its exact rational value. Multiplication adds operand widths and addition needs at most one further bit after the cross products. Induction gives an input-width multiplier depending only on the syntax of the straight-line expression.

This measures sizes of unreduced stored operands. Iterating an arbitrary expression can grow the representation without bound. The quintic orbit needs a separate integer-grid invariant.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `0a807bed8f5ed154d86f258d0dc2cda8764ee0e54f0c3c48cc50a922ceb7cc8b`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`Fraction`, `lit`, `input`, `read`, `read_lit`, `read_input`, `plus`, `neg`, `times`, `inv`, `floorN`, `negTest`, `read_plus`, `read_neg`, `read_times`, `read_inv`, `floorN_eq`, `negTest_spec`, `Expr`, `Expr.run`, `Expr.eval`, `Expr.correct`, `Fits`, `Fits.mono`, `fits_lit`, `product_lt`, `fits_plus`, `fits_times`, `fits_neg`, `fits_inv`, `floor_le_num`, `fits_floor`, `fits_sqrt`, `Expr.factor`, `Expr.width`.
