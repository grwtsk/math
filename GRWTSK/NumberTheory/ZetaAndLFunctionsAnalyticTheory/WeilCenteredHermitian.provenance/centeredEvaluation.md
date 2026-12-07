# `centeredEvaluation`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.centeredEvaluation`](../WeilCenteredHermitian.lean), source blob `3f9d77c7ae2d24cc30ddd84f2aed821dc7feb20e`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, (1.1) and (11.1), supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`.

At complex parameter $s$, multiply the test by $\exp((s-1/2)x)$ and integrate against Lebesgue measure on the real line. The weight is continuous and the product retains compact support, so it is integrable. The two linearity laws follow from addition and scalar multiplication under this integral. On the critical line the exponential is $e^{itx}$, fixing the phase orientation of finite-height features. Off the line its real growth still causes no integrability issue on this test domain.

The [centered Hermitian form](hermitianForm.md) consumes this linear map at a zero and at its reflected point. There is no assertion here that a given evaluation is itself positive or that those two points coincide.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. Its transitive axiom audit returned `propext`, `Classical.choice`, and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
