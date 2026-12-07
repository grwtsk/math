# Exact integral of complex affine hat coordinates

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.affine_cell_mass` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.2, mass matrix and lower mass bound after (6.4), p. 9. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

This is a direct calculation for the element used in the paper’s mass estimate. Expand the real and imaginary parts of (1−t)a+tb. Its squared norm is a quadratic in t. Integration on [0,1] gives (‖a‖²+‖b‖²+‖a+b‖²)/6. Multiplication by a positive cell width rescales to a physical uniform cell and keeps both nodal values. The anti-aligned choice b=−a makes the last term vanish, showing why that term contributes no uniform strictly positive lower bound. [Global nodal bound](endpoint_hat_mass_lower_bound.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
