# Integer radius at displacement \(v\)

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampRadii.radius`. [Canonical Lean source](../WeilCenteredRampRadii.lean)

The function takes the natural-number floor of \(5v/8\). Since \(2(5v/8)=5v/4\), the unrounded terminal point is separated from both \(v\) and \(3v/2\) by \(v/4\). Natural floor truncates negative values at zero. The consumer takes \(v\to+\infty\), where the ordinary floor and this natural floor agree.

This is a local geometric deduction by grwtsk contributors for the ordinary-prime ramp transfer. The sampling geometry supplies support inclusion. The bounds on the signed prime readings are separate arithmetic hypotheses. [Arithmetic ramp transfer](../WeilCenteredOrdinaryPrimeRampTransfer.md) · [Terminal prime samples](../WeilCenteredSparseFrequencyProbes.md#the-outstanding-arithmetic-estimate)

Lean source blob `448ecd71a54137dcbc9ec95c9b01da4143727ae0`, SHA-256 `7619b2ddb50265c69818ba59f8dafe16f7ae8dc626dc966bd309519ed40097ca`. The target build and fresh module kernel replay against existing imports passed with Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
