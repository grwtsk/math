# The total location error of a finite height list

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.finite_height_location_error` in [WeilCenteredPhaseLocation.lean](../WeilCenteredPhaseLocation.lean), Git blob `3c29fa5f03a26ed422cf356838fd055e2b4b00ed`, SHA-256 `0592d709205a9411f66761385ffc12b545cef5bab27b63f403605354daecf239`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, §11.2, p. 18, transform estimate and equation (11.5). Supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Edition and normalization](../WeilCenteredArithmetic.md) · [Exact-source issue](https://github.com/grwtsk/math/issues/1864)

Let L be the integral of |f| and W the integral of |xf|. Every centered transform at a real frequency has norm at most L. The reverse triangle inequality and the pointwise location estimate bound the difference of the two norms in row j by δⱼW. The other factor in their difference of squares is at most 2L. Nonnegative integer multiplicities preserve each inequality. The triangle inequality over the finite head gives the displayed total, 2LW times the sum of the multiplicity-weighted radii. For support in [−A,A], W ≤ AL and Cauchy–Schwarz gives L² ≤ 2A E(f). Substitution yields the paper's 4A² E(f) factor.

This bounds a change in location on the supplied index set. An empty list gives zero error on that list even if genuine zeros have been omitted. A complete divisor application therefore needs identification of the points with critical-line zeros, analytic multiplicities and count exhaustion through the chosen boundary. The native all-height estimate and finite benchmark handle different parts of this comparison. [Height budget](../WeilCenteredRHPaths.lean) · [Finite benchmark](../../../../scripts/verify_centered_weil_certificates.py)

Lean v4.34.1 compilation and module kernel replay against imported dependencies passed. The transitive axiom audit returned only `propext`, `Classical.choice` and `Quot.sound`. Full-dependency kernel replay and independent mathematical review are `NOT_RUN`.
