# Integer minus ordinary-prime readings on a cell

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells.ordinaryPrime_on_cell`. [Canonical Lean source](../WeilCenteredRampPrimeCells.lean)

For \(k\le x<k+1\) let \(S=\{m\in\mathbb N:N<m\le\lfloor x\rfloor\}\) and \(W_m=1-\{x/m\}\). With \(a_m=1-\mathbf1_{\{m\ {\rm prime}\}}\log m\), the normalized difference
\[
 \frac{\sum_{m\in S}W_m-\sum_{p\in S,\ p\ {\rm prime}}(\log p)W_p}{\sqrt{x}}-c
 =\frac{C_k(x)}{\sqrt{x}}-c
\]
holds for an arbitrary real offset \(c\). On each ordinary prime the coefficient is \(1-\log p\); composite prime powers retain coefficient one. Equality follows by distributing the prime indicator and applying the cell identity. The application takes \(x=e^t>0\) and \(c=c_2\). The target does not require an assertion about which integers \(N\) satisfy the cutoff selection criterion. [Generic cell identity](weighted_sum_on_cell.md)

This is a local arithmetic deduction by grwtsk contributors. The cell calculations support evaluation of the positive ordinary-prime deficiency. Bounds on a cofinal sequence of positive masses remain separate arithmetic claims. [Positive prime deficit](../WeilCenteredRampPrimeDeficit.md) · [Large-prime reading](../WeilCenteredRampLargePrimeBand.md)

Lean source blob `7b3cc799185d1e853a576082adcfd9ca272e92b1`, SHA-256 `31a08253784b01a89da49a54859add06e094b3c441d42ce60594e3997df12e1d`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
