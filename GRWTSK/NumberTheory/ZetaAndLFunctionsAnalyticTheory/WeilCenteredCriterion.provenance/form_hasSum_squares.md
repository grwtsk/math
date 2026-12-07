# `form_hasSum_squares`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.form_hasSum_squares`](../WeilCenteredCriterion.lean), source blob `b9c561041165b3c5ad65d28697eb3b91380358fc`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, p. 17, (11.1), using the reflected divisor from p. 3, (1.2).

Take real parts of the convergent centered explicit formula. For a nontrivial divisor point, the trivial conductor-one $L$-function is Riemann zeta. The critical-strip and nontriviality conditions put it within Mathlib RH. With real part one half the equality $1-\bar\rho=\rho$ holds, so the real contribution is exactly the natural multiplicity times the squared complex norm of the transform. The resulting real series sums to the same signed arithmetic value.

Finite Gram heads use the square expansion. It requires RH and a smooth compact complex test; unconditional convergence of the reflected expansion alone cannot justify replacing both arguments by one. The manuscript obtains its premise externally, whereas this declaration takes an explicit RH argument. [Unconditional reflected sum](form_hasSum.md).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
