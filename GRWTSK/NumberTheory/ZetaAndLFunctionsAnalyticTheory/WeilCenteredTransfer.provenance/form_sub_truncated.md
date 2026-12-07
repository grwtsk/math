# `form_sub_truncated`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.form_sub_truncated`](../WeilCenteredTransfer.lean), source blob `5573b6e1e6775a1259784b6a403df049964cbfbf`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, p. 6, Theorem 3.1, (3.1)–(3.2), on the classical subdomain.

For each positive displacement the complex classical translation estimate gives $\Delta_f(u)\le u^2\int |f'|^2$. Integrating against the exponential at rate $a_j$ bounds its slice by $2\int |f'|^2/a_j^3$. The series identity recovers the full gamma integral; subtracting the finite prefix cancels the same contact, pole, and prime terms. Summation of the nonnegative omitted slices bounds the entire difference by $(8M+18)/(4M+1)^3$ times the derivative energy. The native residue argument uses a telescoping rational majorant in place of the manuscript's integral comparison.

The declaration covers all compact complex classical C¹ tests and also allows zero retained rates. The [Sobolev result](../WeilCenteredSobolevTransfer.lean) addresses the paper's larger compact H¹ domain. The signed lower approximation itself can be negative. [Classical displacement, slice bound and ordered tail](../WeilTransferRemainder.lean) and [full gamma series](slice_hasSum.md).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
