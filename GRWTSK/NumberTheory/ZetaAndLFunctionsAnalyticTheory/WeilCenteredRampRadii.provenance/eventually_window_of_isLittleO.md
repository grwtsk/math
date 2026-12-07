# Window coverage with sublinear loss

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampRadii.eventually_window_of_isLittleO`. [Canonical Lean source](../WeilCenteredRampRadii.lean)

For any fixed \(R\in\mathbb R\), assume \(E(n)=o(n)\) along the natural numbers. Take the positive constant \(1/4\) in the definition of little-o. Eventually \(E(n)\le |E(n)|\le n/4\), so the one-quarter covering result gives \(v+R\le2n-E(n)\) and \(2n\le3v/2-R\) for all large \(v\), with \(n=\lfloor 5v/8\rfloor_+\). The loss may have either sign. The application uses nonnegative losses which incorporate the leftward extent of the smoothed sample. This implication also applies when the little-o estimate lacks an explicit starting radius. [One-quarter estimate](eventually_window.md)

This is a local geometric deduction by grwtsk contributors for the ordinary-prime ramp transfer. The sampling geometry supplies support inclusion. The bounds on the signed prime readings are separate arithmetic hypotheses. [Arithmetic ramp transfer](../WeilCenteredOrdinaryPrimeRampTransfer.md) · [Terminal prime samples](../WeilCenteredSparseFrequencyProbes.md#the-outstanding-arithmetic-estimate)

Lean source blob `448ecd71a54137dcbc9ec95c9b01da4143727ae0`, SHA-256 `7619b2ddb50265c69818ba59f8dafe16f7ae8dc626dc966bd309519ed40097ca`. The target build and fresh module kernel replay against existing imports passed with Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
