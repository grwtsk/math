# Finite-height upper bound for positive mass on a ramp window

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampHeightTail.integral_posPart_le_of_heightEnvelope`. [Canonical Lean source](../WeilCenteredRampHeightTail.lean)

Assume \(v,A,B,C\ge0\) and \(R\) is Lebesgue integrable on \([v,3v/2]\). Suppose \(R(t)\le A+B e^{t/2}+C e^{-t/2}\) almost everywhere on this interval. The envelope is nonnegative, so it also bounds \(R_+(t)=\max(R(t),0)\). The positive part is integrable, and monotonicity of the integral followed by exact evaluation gives
\[
 \int_v^{3v/2}R_+(t)\,dt
 \le A v/2+2B(e^{3v/4}-e^{v/2})+2C(e^{-v/2}-e^{-3v/4}).
\]
At \(v=0\) both sides vanish. Taking every coefficient and the ramp to be zero gives equality. In the finite-height application, the on-line part supplies \(A\), the unverified tail supplies \(B\), and the explicit-formula remainder supplies \(C\). The result still contains the growing tail term whenever \(B>0\). [Exact evaluation](integral_heightEnvelope.md)

This is a local calculus deduction by grwtsk contributors. The zero verification, count estimates and the identification of the pointwise envelope with the actual principal ramp are arithmetic inputs in the analytical comparison. [Positive prime-ramp mass](../WeilCenteredRampPositiveMass.md) · [Principal ramp and zero expansion](../XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

Lean source blob `a41b5a3a3c9f7a7d6ed2c3af8a76575087801f74`, SHA-256 `87e939997cf4d987480007350e2d86c065a8fe2c52c31d23def6971b7e74a502`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
