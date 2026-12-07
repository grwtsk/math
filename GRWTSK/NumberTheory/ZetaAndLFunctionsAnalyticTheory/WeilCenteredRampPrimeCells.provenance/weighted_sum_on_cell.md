# Sawtooth sum including the left cell endpoint

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells.weighted_sum_on_cell`. [Canonical Lean source](../WeilCenteredRampPrimeCells.lean)

Fix \(k\le x<k+1\) with \(k\) natural. The sum with cutoff \(N<m\le\lfloor x\rfloor\) and weights \(a_m(1-\{x/m\})\) equals \(C_k(x)\). Since \(x\ge0\), the cutoff is exactly \(k\), and \(\lfloor x/m\rfloor=\lfloor\lfloor x\rfloor/m\rfloor=k/m\) for each positive integer \(m\). Inserting \(\{x/m\}=x/m-\lfloor x/m\rfloor\) gives the formula term by term. At \(x=k\) a divisor of \(k\) thus has weight one. The open right endpoint accounts for the divisor jumps at \(k+1\). [Affine numerator](cellValue.md)

This is a local arithmetic deduction by grwtsk contributors. The cell calculations support evaluation of the positive ordinary-prime deficiency. Bounds on a cofinal sequence of positive masses remain separate arithmetic claims. [Positive prime deficit](../WeilCenteredRampPrimeDeficit.md) · [Large-prime reading](../WeilCenteredRampLargePrimeBand.md)

Lean source blob `7b3cc799185d1e853a576082adcfd9ca272e92b1`, SHA-256 `31a08253784b01a89da49a54859add06e094b3c441d42ce60594e3997df12e1d`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
