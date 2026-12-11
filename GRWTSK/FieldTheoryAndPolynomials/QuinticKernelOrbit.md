# Integer grid representations of a complete quintic orbit

Local source attribution: grwtsk contributors.

One step stores only integer numerators. Reattaching the common grid denominator restores precisely the published rational state. Induction identifies every integer iteration with the rational orbit. Radial disk membership bounds the two signed coordinate magnitudes, independently of the number of preceding steps.

The bound covers each field, the scale and both coordinates. The height counts dense signed numerators and positive denominators.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `009c1678c325e1d4ea90d093e0d5b9105392aec1c57cd4293e08f0f5defa7679`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`Data`, `Data.coeff`, `Data.center`, `Data.reading`, `Data.R`, `grid`, `gridPoint`, `Data.env`, `next`, `next_eq`, `loop`, `loop_eq`, `fields`, `digits`, `height`, `fields_fit`, `coordinate_fit`, `env_fit`.
