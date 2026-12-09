# Aggregate verification scope

Authors: **grwtsk contributors**. OpenAI ChatGPT assisted the mathematical
formalization, source comparison, implementation, and audit.

The maintained consumer of [WeilCircuitFormalization.lean](WeilCircuitFormalization.lean)
is one explicit, isolated build and verification target for the conversation's
mathematical source. It is a static import file, with no added assumptions and
no root-build or dependency changes. The substantive coverage and remaining
research obligations are in [WeilCircuitConversation.md](WeilCircuitConversation.md).
Every imported module has individual adjacent provenance.

## Pinned environment and source evidence

- Lean: `4.34.1`, compiler commit `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Original intake repository revision: `fee3cf9fe6867a99118549e114f5a0938c092404`.
- Concurrent additions were preserved by fast-forwarding to
  `da39d1af93d01556dd908daa32b6b55236c4b974`; compiler pins and task paths did not conflict.
- Recovered project packet SHA-256:
  `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
- Original checkpoint SHA-256:
  `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
- Preserved exact reference SHA-256:
  `5c5729fc24782fe859894f292dacf3b46e68551b78ad66e57552f405310cfcc0`.

The recovered packet reproduction runner passed all six component programs.
Its numerical Gram diagnostics remain numerical evidence; the exact circuit
and certificate comparisons have their separately stated finite scope.
Twenty new Lean source fixtures independently reproduce the frozen reference
integer coefficients and all twenty source-bound replay results. No Python
implementation-refinement theorem is inferred from those agreements.

## Final formal checks

| Check | Actual outcome and scope |
|---|---|
| Targeted aggregate build | **PASS**; exact pinned Lean, 3794 build jobs including cached dependencies, final source, no warnings. |
| Named-theorem axiom audit | **PASS**; all 216 expected theorem names were reported, with union exactly `propext`, `Classical.choice`, and `Quot.sound`. |
| Source identity | **PASS**; all frozen Lean source hashes matched the compiled/audited source set. |
| Fresh transitive kernel replay | **STARTED_NOT_COMPLETED** at publication preparation. The actual `leanchecker --fresh -v` run targets all 491,813 imported and local constants; it had returned neither success nor an error. It is not counted as a pass, failure, or an unperformed check. |
| Finite source regressions | **PASS**; twenty kernel-reduced source coefficient proofs agree with twenty frozen exact evaluations and twenty source-bound certificate replays. |
| Preserved packet runner | **PASS** for its six current component programs; numerical diagnostics retain their numerical-only scope. |
| Internal semantic review | Completed with explicit limitations; includes hostile review of the actual finite-machine contract. |
| Independent external review | **NOT_RUN**. |

The targeted build is `lake build GRWTSK.QuantumTheory.QuantumComputation.WeilCircuitFormalization`.
The broader unfinished command is
`lake env leanchecker --fresh -v GRWTSK.QuantumTheory.QuantumComputation.WeilCircuitFormalization`.
Module-relative kernel replays and individual axiom audits are recorded in the
adjacent provenance files. The full dependency replay is an additional check,
not a required server-side publication gate. Its lack of a completion result is
preserved rather than silently promoted to successful verification.


## Exact source set

The aggregate imports **12 mathematical modules with 216 named theorems**.

| Source | Named theorems | SHA-256 |
|---|---:|---|
| [CircuitSource.lean](CircuitSource.lean) | 12 | `f9a85fd9f6636089e5489937849efbb1416b0b06c9abff9b09546624dee66443` |
| [PathAmplitude.lean](PathAmplitude.lean) | 20 | `616cabbb4a9dda5bcd814511808ffa75dbb538d9154ff5fff6740c7474ab838a` |
| [CircuitRegression.lean](CircuitRegression.lean) | 26 | `635d266573f0abe90435217f6112db2581862779d03a23b1a1e06f6e70202e60` |
| [ObservableResidue.lean](ObservableResidue.lean) | 26 | `555f19d52b0abd78e02bfb38761557e7fb769869c9ad93c64c9e84f25eef4c62` |
| [ProductObservable.lean](ProductObservable.lean) | 29 | `1f3c7f616e6590d54691255e29032dc0bb39fc32f99866ac2f2ab16fa59b9310` |
| [CheckpointBounds.lean](CheckpointBounds.lean) | 12 | `baf21ad7ba7864c518d369adb3559dac65a26611a26ea3231cd6cd6e7e5f0cc3` |
| [ScalarInterval.lean](ScalarInterval.lean) | 10 | `9e39d233752da02228fdc67d85d102d4f4821c6bc121c6ba8f4b46eb5ba2fd7a` |
| [WeilSimulationContract.lean](WeilSimulationContract.lean) | 5 | `b76b5dfda29d2bdb03465fe4daa818d46639428cbb07c64072759f9d05b516ce` |
| [MachineIntervalContract.lean](MachineIntervalContract.lean) | 15 | `373504a6900c5d1d7449bfe7bcaadb106a3062d98dc16ea0ea94face7e0afb35` |
| [WeilCircuitWork.lean](../../ComputerScience/TheoryOfComputing/WeilCircuitWork.lean) | 28 | `16158f7bf940d84f89caa81f8a8203ded2cd1d8b890fa41db144a12ce279d9e6` |
| [CompleteWeilCircuitComparison.lean](../../NumberTheory/ZetaAndLFunctionsAnalyticTheory/CompleteWeilCircuitComparison.lean) | 24 | `d4808246bb1c04d56ce52c83f007d32f6b77953bf84f805d04310e6c8d576425` |
| [SphereCircuitRelations.lean](../../ManifoldsAndCellComplexes/SphereCircuitRelations.lean) | 9 | `20279276ec4ff82da7a556f2c1754af3c3b22e39319563cae53bb9c98d2d9f30` |

Aggregate source SHA-256: `6b0a90deefe949494f5ab766e152de03f0b30f4ec67ebff4f93681ef5eff8330`.

The final source digests bind the listed checks to the maintained Lean bytes.
Operational logs, compiled objects, caches, and mutable execution receipts are
kept outside this repository; they are not mathematical source.

## Review and trust boundary

The fresh replay uses the checker distributed with the same Lean toolchain.
It is not an independent external proof checker. Axiom reporting concerns
transitive dependencies of the named local theorems; hypotheses in theorem
types, including the analytic input and `HWeil`, remain hypotheses. No new
axiom makes those premises true.

Internal AI-assisted analytic and adversarial review covered signed source
semantics, finite Born pairing, echo residue, exact product/block readout,
prospective credit, full-form normalization, and the distinction between
assigned costs and actual executions. It is not an independent published review.
External independent review is **NOT_RUN**.

Successful compilation and kernel replay do not prove the remaining analytic
interface, universal conversion, geometric gate realization, operational
refinement of the preserved Python implementations, or `H_Weil -> P=BQP`.
The machine contract records an actual execution requirement; no universal
producer and verifier satisfying it have been constructed here.

Publication evidence and the exact commit are recorded in
[grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866).
