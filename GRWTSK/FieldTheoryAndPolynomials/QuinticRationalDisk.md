# Executable projection of a Gaussian rational

Local source attribution: grwtsk contributors.

A squared-norm comparison selects the interior branch exactly. The integer square root of the floored scaled squared norm gives an upper norm endpoint within one grid spacing. Using that upper endpoint in radial clipping keeps the point inside the disk. Coordinate truncation toward zero decreases both absolute coordinates and contributes at most two grid spacings in Euclidean norm. Adding the radial defect gives the uniform bound 3/s. All integer, fraction and comparison operations in the returned Point are computable.

Rounding to nearest after exact projection can move a boundary point outside the disk. The proof also treats radius zero and squared-norm equality.

## Source and evidence

Local development for [issue #1883](https://github.com/grwtsk/math/issues/1883), returning to the [projected single-reading inverse](https://github.com/grwtsk/math/blob/7ac89515b778f8fe740071b2c96155a12ffab432/GRWTSK/FieldTheoryAndPolynomials/QuinticLocalInverse.lean). The root conditioning supplier is its sibling `QuinticRootConditioning.lean` at the same revision. The target namespace is `GRWTSK.FieldTheoryAndPolynomials.QuinticRationalDisk`.

Source SHA-256: `2274100ef2e87845cd31d8b1a27bd49847f2c277ddb019b9f0ae9391fdda7af1`. Lean 4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source compiled with `--trust=0 -DwarningAsError=true`. Independent external kernel verification and independent mathematical review: NOT_RUN. This module establishes the stated analytic or executable refinement; the primitive bit-cost claim requires a separate implementation proof.

## Declarations

`Point`, `origin`, `add`, `sub`, `mul`, `scale`, `square`, `div`, `denote`, `denote_origin`, `denote_add`, `denote_sub`, `denote_mul`, `denote_scale`, `denote_div`, `square_eq`, `quantPos`, `quant`, `snap`, `quantPos_spec`, `quant_spec`, `snap_norm`, `snap_error`, `upperNorm`, `upperNorm_spec`, `clip`, `denote_clip`, `project`, `project_mem`, `project_error`.
