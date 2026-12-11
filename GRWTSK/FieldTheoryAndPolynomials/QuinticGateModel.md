# Counting gates in the arithmetic digit circuits

Local source attribution: grwtsk contributors.

A writer counts one unit at each two-input Boolean gate or inversion. Ripple addition, bit flips and word multiplexers carry their counts along with the output wires. A counted subtract-and-restore computes the comparison bit and the surviving remainder. Induction over the actual product, quotient and square-root programs identifies their outputs with the word backend and the executed gate counts with their digit schedules.

The gate model uses fixed port wiring for digit shifts, register views and padding. Running this model in the Lean virtual machine also incurs host representation costs.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `e52ce8ec96a1adc73c8eeeb0372309505d80e61972fafcdd429da769a9e2940d`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`Run`, `xor`, `land`, `lor`, `invGate`, `full`, `addBus`, `addBus_spec`, `selectTail`, `muxBus`, `muxBus_spec`, `flipBus`, `flipBus_spec`, `restoreBus`, `restoreBus_spec`, `productRow`, `productRow_spec`, `productRun`, `productRun_spec`, `divisionRun`, `rootRun`, `divisionRun_spec`, `rootRun_spec`.
