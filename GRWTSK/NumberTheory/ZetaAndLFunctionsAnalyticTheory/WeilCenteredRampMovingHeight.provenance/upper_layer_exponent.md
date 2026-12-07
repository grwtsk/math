# Exponent comparison for the higher real-part layers

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampMovingHeight.upper_layer_exponent`. [Canonical Lean source](../WeilCenteredRampMovingHeight.lean)

Write \(x=\log T\) and let \(b\ge0\) be the final time in the ramp window. Given \(s\ge0\), \(\frac14\le\sigma\le1\), \(x\ge b/4-s\), and \(\beta\le\sigma+\delta\), the coefficient \(8(1-\sigma)/3-2\) of \(x\) is nonpositive. Using the lower bound on \(x\) and the upper bound on \(\beta\) gives
\[
 b(\beta-\tfrac12)+[8(1-\sigma)/3-2]x
 \le -b(1-\sigma)/3+2s+b\delta .
\]
Here \(e^{-2x}\) comes from the squared-ordinate denominator, and \(8(1-\sigma)/3\) is the exponent in the corrected density estimate. The proof discards the nonpositive term \(-8s(1-\sigma)/3\). At \(b=3v/2\) the first term on the right is \(-v(1-\sigma)/2\). The arithmetic application starts at \(\sigma=0.70\), within the source range. The formal algebraic statement uses the wider range starting at \(1/4\) where the coefficient has the required sign.

This is a local deduction by grwtsk contributors in the moving-height estimate. The arithmetic density input is the corrected bound of Olivier Ramaré quoted in Habiba Kadiri, Allysa Lumley and Nathan Ng, *Explicit zero density for the Riemann zeta function*, May 2018 author edition, equation (1.5) and footnote 1, p. 2. That result assumes `T ≥ 2000` and `σ ≥ 0.52`. The PDF has SHA-256 `0d9c10276e8573f1780c34c4fa0d97cbb7ed1066ed84538e608f996854f68492`. Its density estimate, the zero-free region and the full tail summation remain separate analytic inputs. [Corrected density estimate](https://www.cs.uleth.ca/~kadiri/articles/Explicit-zero-density-for-the-Riemann-zeta-function-JMAA-May2018.pdf#page=2) · [Ramp at a moving height](../WeilCenteredRampMovingHeight.md)

Lean source blob `b749b250a088d6c1ea6007e99860c34b5153c3fb`, SHA-256 `8200b3bb64bf449759d640c79316c5a9fe9bdcf603f2b75991c0cc4ebff3e0bb`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
