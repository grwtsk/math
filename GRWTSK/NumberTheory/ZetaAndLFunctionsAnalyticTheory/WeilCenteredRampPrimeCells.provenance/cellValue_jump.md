# Divisor jump between two affine extensions

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells.cellValue_jump`. [Canonical Lean source](../WeilCenteredRampPrimeCells.lean)

For \(N\le k\), let \(n=k+1\). At \(n\) the difference \(C_n(n)-C_k(n)\) equals \(\sum_{N<m\le n,\ m\mid n}a_m\). For old indices \(\lfloor n/m\rfloor-\lfloor k/m\rfloor\) is one exactly when \(m\mid n\), and otherwise is zero. The newly admitted index \(m=n\) contributes \(a_n\). Since each \(C_k\) is affine, its endpoint evaluation is its left limit. The normalized reading jumps by the same divisor sum divided by \(\sqrt n\). When \(k=N\), the old sum is empty and the new jump is exactly \(a_{N+1}\). [Affine extensions](cellValue_affine.md) · [Normalized reading](ordinaryPrime_on_cell.md)

This is a local arithmetic deduction by grwtsk contributors. The cell calculations support evaluation of the positive ordinary-prime deficiency. Bounds on a cofinal sequence of positive masses remain separate arithmetic claims. [Positive prime deficit](../WeilCenteredRampPrimeDeficit.md) · [Large-prime reading](../WeilCenteredRampLargePrimeBand.md)

Lean source blob `7b3cc799185d1e853a576082adcfd9ca272e92b1`, SHA-256 `31a08253784b01a89da49a54859add06e094b3c441d42ce60594e3997df12e1d`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
