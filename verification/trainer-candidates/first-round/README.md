# Candidate proofs from the first trainer round

Source attribution is grwtsk contributors. The exercise statements and their imports are pinned to math commit `bfc5efef3039d859a35e132e308eba6e76ec4844`. Each SHA-256 directory preserves the proposed `Candidate.lean` and the separate `Expected.lean` used to check its exact type.

The [index](index.json) identifies each distinct proposal. A verified entry passed elaboration, comparison to the frozen type, a transitive axiom audit and fresh kernel replay with Lean 4.34.1. A rejected entry preserves the proposed step that failed on that statement. The status applies only to that candidate. The files are isolated fixtures outside the default library build because several intentionally record failed attempts.

The [curriculum](../../decision-concepts.json) gives the exercise families. The [decision models and proof obligations](../../../GRWTSK/QuantumTheory/QuantumComputation/UniformDecisionClasses.md) explain why the elementary lemmas leave the equality open.
