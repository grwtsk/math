# Affine extension from an integer cell

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells.cellValue`. [Canonical Lean source](../WeilCenteredRampPrimeCells.lean)

For an integer cutoff \(N\), cell index \(k\) and signed real coefficients \(a_m\), the function is
\[
 C_k(x)=\sum_{N<m\le k}a_m\bigl(1+\lfloor k/m\rfloor-x/m\bigr).
\]
Here the integer quotient \(k/m\) is taken before conversion to \(\mathbb R\). The lower endpoint condition on \(m\) excludes zero, including when \(N=0\). For \(k\le N\) the sum is empty. Evaluating this extension beyond \([k,k+1)\) supplies the left-hand endpoint value in the jump identity. [Endpoint jump](cellValue_jump.md)

This is a local arithmetic deduction by grwtsk contributors. The cell calculations support evaluation of the positive ordinary-prime deficiency. Bounds on a cofinal sequence of positive masses remain separate arithmetic claims. [Positive prime deficit](../WeilCenteredRampPrimeDeficit.md) · [Large-prime reading](../WeilCenteredRampLargePrimeBand.md)

Lean source blob `7b3cc799185d1e853a576082adcfd9ca272e92b1`, SHA-256 `31a08253784b01a89da49a54859add06e094b3c441d42ce60594e3997df12e1d`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
