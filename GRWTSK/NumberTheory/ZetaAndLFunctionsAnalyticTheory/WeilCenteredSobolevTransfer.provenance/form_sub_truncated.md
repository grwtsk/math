# `CompactH1.form_sub_truncated`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.CompactH1.form_sub_truncated`](../WeilCenteredSobolevTransfer.lean), source blob `43908a8cb118245eb08859a05e710c52acca5e31`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Theorem 3.1, (3.1)–(3.2), for the complete signed arithmetic form.

The derivative estimate bounds each slice by $2D/a_j^3$ with $D=\int |g|^2$. For compact support in $[-A,A]$, split the gamma integral at $R=2A+1$. Near zero, the shift estimate and integrability of $u^2k(u)$ give an integrable majorant. Beyond $R$ the translated supports are disjoint, and the complete tail has the existing finite kernel integral. These bounds place the test in the gamma form domain. The [actual kernel/slice sum](../WeilCenteredTransfer.lean) identifies the entire gamma integral with the stable series. The [ordered-tail theorem](../WeilTransferRemainder.lean) then cancels the identical prime, pole, and contact contributions on both sides and gives the stated coefficient for the infinite remainder.

The consumer is the refining hierarchy, including continuous piecewise linear hats. Compact support and an absolutely continuous representative with genuine square-integrable derivative are retained. The ordered difference gives a lower approximation at each stage, whose value can still be negative. It requires no zeros or critical-line premise.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
