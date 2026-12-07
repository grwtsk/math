# Cumulative weights bound a finite exponential sum

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampMovingHeight.sum_exp_le_cumulative_layers`. [Canonical Lean source](../WeilCenteredRampMovingHeight.lean)

Let \(Z\) be a finite set of indices, \(w_i\ge0\) their weights and \(b\ge0\). Suppose that each \(\beta_i\) lies in at least one of the finitely many layers \((l_j,u_j]\). Each term \(w_ie^{b(\beta_i-1/2)}\) is bounded by the upper-edge reading of one such layer. Add the nonnegative upper-edge readings for every layer with \(l_j<\beta_i\), then exchange the two finite sums. This yields
\[
 \sum_{i\in Z} w_i e^{b(\beta_i-1/2)}
 \le\sum_j e^{b(u_j-1/2)}\sum_{\substack{i\in Z\\l_j<\beta_i}}w_i .
\]
A zero on the common boundary belongs to the layer ending there. The strict lower inequality agrees with the density count. Overlap is allowed because an additional contribution is nonnegative. With \(w_i\) the multiplicity and \(Z\) a finite shell of distinct zeros, the inner sum is the upper count needed for the ramp estimate. A missing layer for an index of positive weight would invalidate the comparison.

This is a local deduction by grwtsk contributors in the moving-height estimate. The arithmetic density input is the corrected bound of Olivier Ramaré quoted in Habiba Kadiri, Allysa Lumley and Nathan Ng, *Explicit zero density for the Riemann zeta function*, May 2018 author edition, equation (1.5) and footnote 1, p. 2. That result assumes `T ≥ 2000` and `σ ≥ 0.52`. The PDF has SHA-256 `0d9c10276e8573f1780c34c4fa0d97cbb7ed1066ed84538e608f996854f68492`. Its density estimate, the zero-free region and the full tail summation remain separate analytic inputs. [Corrected density estimate](https://www.cs.uleth.ca/~kadiri/articles/Explicit-zero-density-for-the-Riemann-zeta-function-JMAA-May2018.pdf#page=2) · [Ramp at a moving height](../WeilCenteredRampMovingHeight.md)

Lean source blob `b749b250a088d6c1ea6007e99860c34b5153c3fb`, SHA-256 `8200b3bb64bf449759d640c79316c5a9fe9bdcf603f2b75991c0cc4ebff3e0bb`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
