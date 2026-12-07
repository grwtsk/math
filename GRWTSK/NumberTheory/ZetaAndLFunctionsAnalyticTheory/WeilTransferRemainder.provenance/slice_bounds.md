# `slice_bounds`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilQuadraticForm.TransferRemainder.slice_bounds`](../WeilTransferRemainder.lean), source blob `fab1f47861bba7d83b1f4fd413619037e20df3cc`.

R. A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied manuscript, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Proof of Theorem 3.1 after (3.2), with the rate from (2.3) and the integral in (2.4).

Fix $a=2j+1/2>0$. Multiplying $0\leq\Delta(u)\leq u^2D$ by $e^{-au}$ and integrating on $(0,\infty)$ bounds the slice. The gamma integral gives $\int_0^\infty u^2 e^{-au}du=\Gamma(3)/a^3=2/a^3$. In particular the comparison function is integrable. Two elementary integrations by parts give the same moment independently of the gamma evaluation. Omitting the leading factor of two would already give the wrong moment at $a=1$.

The Lean comparison is stated for the totalized real integral. The intended displacement profile of a compact smooth test is measurable, and its pointwise majorant gives integrability. The theorem supplies the individual estimates needed by the summable-tail comparison. It carries no prime, pole, or contact terms.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration and compilation passed. Target-module kernel replay against the existing imports passed. The transitive axiom report listed only `propext`, `Classical.choice`, and `Quot.sound`. Fresh replay of the entire dependency closure, clean dependency rebuild and independent analytic review are `NOT_RUN`.
