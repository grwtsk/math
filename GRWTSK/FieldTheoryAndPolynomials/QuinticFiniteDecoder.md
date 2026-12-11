# The returned iterate at a rational center

Local source attribution: grwtsk contributors.

Horner evaluation computes the monic polynomial and its frozen derivative. The update x+(Y-P(c+x))/P'(c) is algebraically the published raw inverse step when the derivative is nonzero. The rational projection therefore realizes each exact step up to 3/s. Substitution into the rounded-orbit theorem yields the finite observation and implementation bound. At s=2^(p+4) and k=p+e+1 with radius at most 2^e, the half-contraction and rounding terms sum to at most 2^-p. Calibration gives the wrapped arcsine bound for the actual returned displacement.

The observation may lie outside the polynomial image. An error at least the signed probe magnitude permits a zero ray. The exponent e is a bound on radius, and p is an absolute displacement precision.

## Source and evidence

Local development for [issue #1883](https://github.com/grwtsk/math/issues/1883), returning to the [projected single-reading inverse](https://github.com/grwtsk/math/blob/7ac89515b778f8fe740071b2c96155a12ffab432/GRWTSK/FieldTheoryAndPolynomials/QuinticLocalInverse.lean). The root conditioning supplier is its sibling `QuinticRootConditioning.lean` at the same revision. The target namespace is `GRWTSK.FieldTheoryAndPolynomials.QuinticFiniteDecoder`.

Source SHA-256: `36e025ba969cdf62392154da0ac9b06ecd257e492ea2655d0484b61856c77311`. Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source compiled with `--trust=0 -DwarningAsError=true`. Independent external kernel verification and independent mathematical review: NOT_RUN. This module establishes the stated analytic or executable refinement; the primitive bit-cost claim requires a separate implementation proof.

## Declarations

`realPoint`, `lift`, `horner`, `eval`, `gain`, `denote_realPoint`, `denote_eval`, `denote_gain`, `raw`, `advance`, `orbit`, `orbit_mem`, `state`, `raw_eq`, `state_defect`, `orbit_error`, `decode`, `scheduling`, `decode_error`, `decode_angle`.
