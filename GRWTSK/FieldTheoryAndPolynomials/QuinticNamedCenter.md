# A finite direction at a named simple root

Local source attribution: grwtsk contributors.

The zero-reading decoder at the seed refines a supplied root on its naming disk. Its output is added to the seed. On the disk containing both possible evaluation points the polynomial has the explicit Lipschitz constant valueLip. For v=p+2e+2, the error of replacing the root by this computed center, after division by the final inverse margin, uses at most half of the displacement budget. The final projected decode uses the other half. Calibration includes the probe sign. Prescaling and rational upper-norm division preserve the returned ray.

Membership in the naming disk, the root equation, the physical reading error, the chart hypotheses and a positive signal margin enter the theorem. A zero ray can occur at the noise threshold. The inverse margin refers to the computed center.

## Source and evidence

This module develops the single-reading projected inverse in [grwtsk/math #1883](https://github.com/grwtsk/math/issues/1883). Its numerical reference point is the [checked rational decoder](https://github.com/grwtsk/math/blob/96d50b4356c2fbec8c632a2d4749f48fa663d0f9/GRWTSK/FieldTheoryAndPolynomials/QuinticFiniteDecoder.lean).

Source SHA-256: `1e08f0a33fa896b655f20eee3af9337c32511a0d9ae457e1445f793af250f91d`. Compiler check: PASS with Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, `--trust=0 -DwarningAsError=true`. Independent external kernel replay and independent mathematical review: NOT_RUN.

## Declarations

`refine`, `refine_error`, `calibrated`, `denote_calibrated`, `prescale`, `unitRepresentative`, `max_pos`, `prescale_norm`, `unitRepresentative_norm`, `unitRepresentative_angle`, `valueLip`, `value_lipschitz`, `namedDecode`, `named_error`, `direction`, `output_angle`, `direction_correct`.
