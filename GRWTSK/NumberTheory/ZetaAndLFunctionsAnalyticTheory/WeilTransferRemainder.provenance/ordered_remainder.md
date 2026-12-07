# `ordered_remainder`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilQuadraticForm.TransferRemainder.ordered_remainder`](../WeilTransferRemainder.lean), source blob `fab1f47861bba7d83b1f4fd413619037e20df3cc`.

R. A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied manuscript, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Theorem 3.1, (3.1)–(3.2), and the quadratic evaluations underlying (3.3).

For each $j$, write $q=4j+1$. The slice weight is $16/q^3$ and the paper's bound is $\varepsilon_j=2/q^2+16/q^3$. Direct subtraction gives

$$
\varepsilon_j-16/q^3-\varepsilon_{j+1}
=\frac{2(48q+64)}{q^2(q+4)^3}\geq 0.
$$

Multiplying by a nonnegative derivative budget $D$ and summing over any consecutive finite block bounds the block by the difference of its endpoint budgets. Bounded, increasing partial sums give summability. Splitting the convergent series at $M$ now bounds the entire tail between zero and $\varepsilon_M D$. The unchanged signed offset cancels. This works also for $M=0$. The manuscript instead compares the decreasing cubic sum with an improper integral. Both routes require the same nonnegative slices and cubic envelope.

The consumer is the truncation of the centered arithmetic form, pointwise on each test or each complex linear combination. The theorem permits a negative signed offset, so its lower approximation can be negative. The slice integral and the identification of the series with the integral of the full archimedean kernel have separate mathematical content.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration and compilation passed. Target-module kernel replay against the existing imports passed. The transitive axiom report listed only `propext`, `Classical.choice`, and `Quot.sound`. Fresh replay of the entire dependency closure, clean dependency rebuild and independent analytic review are `NOT_RUN`.
