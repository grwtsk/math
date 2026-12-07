# Cofinality of the selected radii

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampRadii.radius_tendsto_atTop`. [Canonical Lean source](../WeilCenteredRampRadii.lean)

For each \(N\in\mathbb N\), every \(v\ge8N\) satisfies \(5v/8\ge N\), hence \(\lfloor 5v/8\rfloor_+\ge N\). This proves convergence to infinity and transfers an eventual hypothesis on all integer radii to an eventual hypothesis on the selected radii. An estimate available only on an arbitrary sparse subsequence of integer radii would require a separate argument to obtain coverage for every large real displacement. [Radius selector](radius.md)

This is a local geometric deduction by grwtsk contributors for the ordinary-prime ramp transfer. The sampling geometry supplies support inclusion. The bounds on the signed prime readings are separate arithmetic hypotheses. [Arithmetic ramp transfer](../WeilCenteredOrdinaryPrimeRampTransfer.md) · [Terminal prime samples](../WeilCenteredSparseFrequencyProbes.md#the-outstanding-arithmetic-estimate)

Lean source blob `448ecd71a54137dcbc9ec95c9b01da4143727ae0`, SHA-256 `7619b2ddb50265c69818ba59f8dafe16f7ae8dc626dc966bd309519ed40097ca`. The target build and fresh module kernel replay against existing imports passed with Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
