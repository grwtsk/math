# Intercept and slope of the integer cell

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampPrimeCells.cellValue_affine`. [Canonical Lean source](../WeilCenteredRampPrimeCells.lean)

For arbitrary \(x\) the affine extension \(C_k(x)\) has intercept \(\sum_{N<m\le k}a_m(1+\lfloor k/m\rfloor)\) and slope \(-\sum_{N<m\le k}a_m/m\). Distribute each coefficient in the defining finite sum and collect the terms in \(x\). The identity also covers a zero slope and an empty cell sum. After division by \(\sqrt{x}\) and subtraction of the scalar offset, the sign can be determined by a quadratic in \(\sqrt{x}\) for \(x>0\). [Membership on the physical cell](weighted_sum_on_cell.md)

This is a local arithmetic deduction by grwtsk contributors. The cell calculations support evaluation of the positive ordinary-prime deficiency. Bounds on a cofinal sequence of positive masses remain separate arithmetic claims. [Positive prime deficit](../WeilCenteredRampPrimeDeficit.md) · [Large-prime reading](../WeilCenteredRampLargePrimeBand.md)

Lean source blob `7b3cc799185d1e853a576082adcfd9ca272e92b1`, SHA-256 `31a08253784b01a89da49a54859add06e094b3c441d42ce60594e3997df12e1d`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The individual transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
