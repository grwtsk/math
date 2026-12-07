# A location bound for the centered transform

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.transform_location_error` in [WeilCenteredPhaseLocation.lean](../WeilCenteredPhaseLocation.lean), Git blob `3c29fa5f03a26ed422cf356838fd055e2b4b00ed`, SHA-256 `0592d709205a9411f66761385ffc12b545cef5bab27b63f403605354daecf239`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, §11.2, p. 18, transform estimate and equation (11.5). Supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Edition and normalization](../WeilCenteredArithmetic.md) · [Exact-source issue](https://github.com/grwtsk/math/issues/1864)

On the critical line the exponential in the centered Mellin transform is the character exp(itx). Factor exp(isx) − exp(itx) by exp(itx), which has norm one. The elementary inequality |exp(iz)−1| ≤ |z| on the real axis bounds the remaining difference by |s−t| |x|. Multiplication by the original test and the triangle inequality under the integral prove the stated estimate. Continuity and compact support ensure integrability of both tests and their first absolute moment. The proof works at arbitrary real frequencies, irrespective of whether a certified zero occurs there.

The finite-height comparison uses this inequality one row at a time. Substitution of a complex frequency invalidates the unit-modulus argument. In particular, a disk containing an off-line zero cannot be identified with a real phase using only its imaginary coordinate.

Lean v4.34.1 compilation and module kernel replay against imported dependencies passed. The transitive axiom audit returned only `propext`, `Classical.choice` and `Quot.sound`. Full-dependency kernel replay and independent mathematical review are `NOT_RUN`.
