# A cubic schedule for the integer-grid orbit

Local source attribution: grwtsk contributors.

A digit loop of length b with buses of width 2b+4 costs quadratically many gates. The fixed expression tree has constant size, so a step has a quadratic schedule in its maximum input width. The disk invariant bounds that width by a linear expression in height and precision. The iteration count is linear in the same quantities.

The schedule is specified separately from instruction semantics. Connecting every scheduled instruction to a Boolean circuit is a separate proof obligation.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `bbe4c22d02bfeb82866e283c3f178bed1f0222c1ce79c68b7f57cd28f7947b07`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`Instruction`, `instructionCost`, `instruction_bound`, `program`, `schedule`, `schedule_bound`, `stepCost`, `kernelConstant`, `step_bound`, `meteredLoop`, `meteredLoop_eq`, `orbit_schedule`.
