# Gate programs for all finite fraction operations

Local source attribution: grwtsk contributors.

The product, quotient and square-root digit blocks use the Boolean-gate writer. Sign restoration, bounded full-bus multiplexers and a binary zero detector implement signed fraction arithmetic, selection and reciprocal, including the zero case. A checked slot packages an output value, its actual count and a proof that the allocated instruction budget covers the count. Truncation routes negative magnitudes to zero before division.

The model treats sign and magnitude ports and static digit wiring as register views. Each logical AND, OR, XOR and inversion has unit cost. Width witnesses and equality proofs erase, and the schedule is padded independently of the input values.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `21013bb77d3112a09dcc259f7aabe46d20b1c0c71283186665c160644306cb41`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`signedProduct`, `signedProduct_spec`, `addProgram`, `mulProgram`, `ports`, `addProgram_spec`, `mulProgram_spec`, `chooseWord`, `chooseWord_spec`, `selectPorts`, `selectPorts_spec`, `reciprocal`, `reciprocal_spec`, `select_budget`, `paddedCount`, `paddedCount_eq`, `negateProgram`, `negateProgram_spec`, `clippedFloor`, `clippedFloor_spec`, `clippedRoot`, `clippedRoot_spec`, `floor_budget`, `pack`, `pack_eq`, `Slot`, `Slot.ticks`, `Slot.ticks_eq`, `portSlot`, `negateSlot`, `reciprocalSlot`, `floorSlot`, `rootSlot`, `addSlot`, `timesSlot`, `selectSlot`.

The transitive axiom audit for the main `QuinticBitDecoder.certified` theorem returned `propext`, `Classical.choice` and `Quot.sound`. The [quintic source issue](https://github.com/grwtsk/math/issues/1883) records the publication and verification receipts.
