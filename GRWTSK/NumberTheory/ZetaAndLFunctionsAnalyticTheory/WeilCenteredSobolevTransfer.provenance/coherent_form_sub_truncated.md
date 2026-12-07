# `coherent_form_sub_truncated`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.coherent_form_sub_truncated`](../WeilCenteredSobolevTransfer.lean), source blob `43908a8cb118245eb08859a05e710c52acca5e31`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Section 3.1, (3.3), the finite-family Loewner bound stated on arbitrary complex coefficient vectors.

Choose any finite family of compact Sobolev representatives and any complex coefficients. Finite sums and constant complex multiples preserve the compact support, continuity and square integrability conditions. Linearity of the interval integral shows that the derivative of the combined test is the same combination of the supplied derivatives. Apply the actual scalar truncation inequality to this combined pair. Consequently the upper bound is $\varepsilon_M\int|\sum c_i g_i|^2$, including all interference terms.

For a supplied basis and its usual matrices this is exactly the quadratic evaluation of $0\preceq A-A_M\preceq\varepsilon_M S$ on every coefficient vector. The root declaration gives the bound directly on the functions without a coordinate independence assumption. For opposite coefficients of repeated functions both sides vanish, which a sum of individual upper bounds would miss. Matrix numerical enclosures and strict positivity of a particular finite family are separate results.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
