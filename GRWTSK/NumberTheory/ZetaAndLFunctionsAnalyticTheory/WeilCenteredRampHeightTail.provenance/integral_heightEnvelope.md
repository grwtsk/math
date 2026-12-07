# Exact integral of the finite-height ramp envelope

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampHeightTail.integral_heightEnvelope`. [Canonical Lean source](../WeilCenteredRampHeightTail.lean)

For real \(a,b,A,B,C\), integrate \(A+B e^{t/2}+C e^{-t/2}\) in order from \(a\) to \(b\). The constant gives \(A(b-a)\). The substitutions \(u=t/2\) and \(u=-t/2\) give \(2B(e^{b/2}-e^{a/2})\) and \(2C(e^{-a/2}-e^{-b/2})\), respectively. Continuity supplies integrability on every compact interval. Reversing the endpoints changes the sign of each term. This also checks the orientation of the decaying term. [Positive-mass inequality](integral_posPart_le_of_heightEnvelope.md)

This is a local calculus deduction by grwtsk contributors. The zero verification, count estimates and the identification of the pointwise envelope with the actual principal ramp are arithmetic inputs in the analytical comparison. [Positive prime-ramp mass](../WeilCenteredRampPositiveMass.md) · [Principal ramp and zero expansion](../XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

Lean source blob `a41b5a3a3c9f7a7d6ed2c3af8a76575087801f74`, SHA-256 `87e939997cf4d987480007350e2d86c065a8fe2c52c31d23def6971b7e74a502`. The target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
