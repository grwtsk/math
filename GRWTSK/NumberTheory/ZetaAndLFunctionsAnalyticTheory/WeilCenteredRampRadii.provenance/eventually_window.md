# Window coverage with a one-quarter loss

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampRadii.eventually_window`. [Canonical Lean source](../WeilCenteredRampRadii.lean)

Let \(R\) be fixed and \(E(n)\le n/4\) for all sufficiently large \(n\). For \(n=\lfloor 5v/8\rfloor_+\) and \(v\ge32(|R|+2)\), floor rounding gives \(5v/8-1<n\le5v/8\). Cofinality places \(n\) in the tail where the loss bound holds. Then \(2n-E(n)\ge7n/4>35v/32-7/4\ge v+R\), and \(2n\le5v/4\le3v/2-R\). Thus the entire interval \([\,2n-E(n)-R,\,2n+R\,]\) lies inside \([v,3v/2]\) whenever its endpoints are ordered. A linear loss cannot grow arbitrarily fast here. For example, \(E(n)=n/2\) gives \(2n-E(n)\le15v/16\) for positive \(v\), below \(v\) already at \(R=0\). [Integer cofinality](radius_tendsto_atTop.md)

This is a local geometric deduction by grwtsk contributors for the ordinary-prime ramp transfer. The sampling geometry supplies support inclusion. The bounds on the signed prime readings are separate arithmetic hypotheses. [Arithmetic ramp transfer](../WeilCenteredOrdinaryPrimeRampTransfer.md) · [Terminal prime samples](../WeilCenteredSparseFrequencyProbes.md#the-outstanding-arithmetic-estimate)

Lean source blob `448ecd71a54137dcbc9ec95c9b01da4143727ae0`, SHA-256 `7619b2ddb50265c69818ba59f8dafe16f7ae8dc626dc966bd309519ed40097ca`. The target build and fresh module kernel replay against existing imports passed with Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
