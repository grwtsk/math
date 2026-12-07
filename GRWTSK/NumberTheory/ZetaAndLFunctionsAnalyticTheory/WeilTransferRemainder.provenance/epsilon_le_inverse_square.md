# `epsilon_le_inverse_square`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilQuadraticForm.TransferRemainder.epsilon_le_inverse_square`](../WeilTransferRemainder.lean), source blob `fab1f47861bba7d83b1f4fd413619037e20df3cc`.

R. A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied manuscript, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Theorem 3.1, the last inequality of (3.2).

For an integer $M\geq1$, both denominators are strictly positive. Clearing them reduces the estimate to $128M^3+36M+3\geq0$. The bound converts the exact rational coefficient to a uniform $O(M^{-2})$ estimate on tests with bounded squared derivative norm. At index zero the reciprocal-square expression has a zero denominator. The ordered-tail theorem still uses its separate finite coefficient at that index.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration and compilation passed. Target-module kernel replay against the existing imports passed. The transitive axiom report listed only `propext`, `Classical.choice`, and `Quot.sound`. Fresh replay of the entire dependency closure, clean dependency rebuild and independent analytic review are `NOT_RUN`.
