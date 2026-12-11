# Four bits of calibrated precision suffice for a threshold decision

For a uniform quantum circuit family with the total acceptance gap, write $p$ for the Born probability on the literal input $x$. A four-bit unsigned word $m$ with $|16p-m|\leq 1$ suffices to recover the answer. If $p\geq 2/3$, then $m\geq 16(2/3)-1=29/3$, so the integer $m$ is at least 10. If $p\leq 1/3$, then $m\leq 16(1/3)+1=19/3$, so it is at most 6. Bit three, counting from zero, is one on the words 8 through 15. The two cases therefore give exactly the decision $p>1/2$. [Lean proof](ThresholdEstimateMachine.lean)

Every probability in $[0,1]$ admits a word meeting that specification. Round $16p$ down and clip at 15. The floor error is less than one until the right endpoint; at $p=1$, the clipped word misses by exactly one. The lemma `four_bit_estimate_exists` proves this existence statement for real numbers, including irrational probabilities. It does not produce a polynomial-time estimator from a circuit description. [Existence and bit interpretation](ThresholdEstimateMachine.lean)

## From counts to physical probability

The core lessons compare integer counts. `calibrated_grid` proves that when $p=t/d$ with $d>0$, the real calibration inequalities reduce exactly to `WithinError t m e`. For arbitrary real $p$, `calibrated_threshold` proves the same threshold conclusion under the actual error promise and $6e<d$. In the high case $m\geq dp-e>d/2$; in the low case $m\leq dp+e<d/2$. The strict inequality on the error budget matters. On a scale of 6, the high endpoint $p=2/3$ and reading 3 with radius 1 are exactly at the excluded boundary. The reading ties at half. [Core definitions](ThresholdEvidence.lean), [Real comparison](ThresholdEstimateMachine.lean), [Boundary fixture](../../../verification/threshold-estimate-audit.lean)

## The actual deterministic machine

`EstimateBitsInP estimate` requires that each of the four bits of the *same* estimate function has a fixed deterministic finite machine on the original binary input. Each machine has its own fixed coefficient and degree and an actual TM2 execution within that polynomial bound on every input. The calibration hypothesis ties the word on each input to the acceptance of its actual circuit. The proof of `threshold_in_P_of_estimate` selects the bit-three machine and reuses its witnessed execution and polynomial exactly. It needs no extra routine for decoding a certificate or consulting a real number at runtime. [Bit machines and proof](ThresholdEstimateMachine.lean), [Decision models](UniformDecisionClasses.lean)

The sufficient supply premise in `thresholdDeciders_of_estimators` still asks for such accurate and efficiently computable words across **all** uniform gapped families. The result `thresholdDeciders_iff_inclusion` identifies the precise open target with BQP contained in P. The checked estimator theorem gives one possible route. A general language decider need only distinguish the gap, so an alternative proof can avoid estimating the probability on either side. [Open target](ThresholdDeciders.lean), [Containment equivalence](UniformDecisionGap.lean)

## Exercises and reproducibility

The rounds use the pinned binary-language convention, the natural-number precision definitions and three original English glosses of terms in the Cambridge Learner's Dictionary. The fixture pairs each gloss with the Lean relation, an example, a near miss and a transfer question. The first four tasks train unperturbed separation, zero error and monotone precision. The last four test decisions under perturbation, a change of resolution and propagation of two errors. These families were frozen together before the model run at commit `3bfff5686d10ac70d70f56ee89010861b5396bca`. Training and held-out candidates import only the core definitions. [Frozen exercises and references](../../../verification/threshold-decider-concepts.json)

The build, boundary cases, axiom audit and both module replays passed. The transitive audit for the highest-bit truth table lists only `propext`. The seven other audited theorems list `propext`, `Classical.choice` and `Quot.sound`. The declaration audit found no custom axiom or placeholder in their dependencies.

The following commands typecheck the finite-word arguments, check the strict boundary and inspect declaration-level transitive axioms. The last command replays the named modules in the kernel from their imports. They use the root pins for Lean 4.34.1 and Mathlib. [Audit fixture](../../../verification/threshold-estimate-audit.lean)

```sh
lake build GRWTSK.QuantumTheory.QuantumComputation.ThresholdEstimateMachine
lake env lean verification/threshold-estimate-audit.lean
lake env leanchecker -v GRWTSK.QuantumTheory.QuantumComputation.ThresholdDeciders GRWTSK.QuantumTheory.QuantumComputation.ThresholdEstimateMachine
```
