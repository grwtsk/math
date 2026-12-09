# Finite-machine interval contract: provenance and claim boundary

Authors: grwtsk contributors.

OpenAI ChatGPT assisted mathematical derivation, Lean implementation, and audit.
R.A. Jacob Martone supplied the project direction and original human research
program. This source responds to the conversation's universal scalar-evaluation
target and to the audit of its weaker declared-cost interface. The immediate
mathematical consumer is the distinction between a semantic function with a
claimed cost and one fixed finite machine with proved bounded executions.

The maintained source is [MachineIntervalContract.lean](MachineIntervalContract.lean).
Its declaration namespace is
`GRWTSK.QuantumComputation.MachineIntervalContract`.

## Primary formal sources

- The project conversation's all-source scalar interval target, fixed output
  width, source-bound verifier requirement, and original Hadamard normalization.
- [CircuitSource.lean](CircuitSource.lean) for the actual ordered Clifford+T
  syntax and source-derived scalar; [ScalarInterval.lean](ScalarInterval.lean)
  for exact rational normalization and promised threshold separation.
- [CompleteWeilCircuitComparison.lean](../../NumberTheory/ZetaAndLFunctionsAnalyticTheory/CompleteWeilCircuitComparison.lean)
  is imported through its canonical module path. Its `WeilAnalyticInput` and
  `HWeil` remain explicit in the research claim. No analytic identification is
  newly proved in this module. The project manuscript's recovered enclosing
  packet has SHA-256
  `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
- Pinned Mathlib commit `d13f23b723b8a846827a245b89c10fc7d3f11612`,
  [Computability/TuringMachine/Computable.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Computability/TuringMachine/Computable.lean),
  [Computability/TuringMachine/StackTuringMachine.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Computability/TuringMachine/StackTuringMachine.lean),
  [Computability/StateTransition.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Computability/StateTransition.lean),
  and [Computability/Encoding.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Computability/Encoding.lean).
  The local declarations use `FinTM2`, `TM2ComputableAux`,
  `TM2OutputsInTime`, `EvalsToInTime`, and the fixed binary `encodeNat`.

This is a local mathematical interface and its consequences, not an adaptation
of a published proof of a Weil-to-circuit simulation theorem.

## The repaired logical weakness

The earlier `ScalarProcedure` interface has arbitrary function-valued production
and verification fields and separately declared costs. Without a refinement
linking those fields to actual execution, a semantic supplier or exponential
evaluator can be paired with cost fields identically zero. Literal certificate
length alone does not repair this problem.

Here `BitMachine` contains a fixed Mathlib `FinTM2` with binary input/output
alphabet equivalences. Its stack index, labels, and internal states are finite.
An additional `stackFinite` field requires every internal stack alphabet to be
finite; the pinned `FinTM2` structure itself explicitly provides finiteness only
for its input alphabet. Consequently its operations are fixed finite-table
operations, not arbitrary functions on an unbounded input word.

`Execution machine input output time` is exactly the pinned
`TM2OutputsInTime` relation after the fixed alphabet equivalences. It contains a
natural step count, an equality witnessing that many iterations of the actual
transition function, and a proof that the count is at most `time`.
`RunsInTime` merely makes the existence of this execution a proposition.
There is no freely assignable execution-cost field.

The machine's single transition executes a finite statement body. This is the
pinned finite-stack TM2 step convention. A chosen fixed program has fixed
statement sizes and finite alphabets. This module does not claim to have
formalized a concrete extraction into another bit-machine model or the precise
constant for elementary stack operations.

## Complete source and exact output serialization

`frame b` is `|b|` one-bits, one zero-bit, and then the bits of `b`. It is a
self-delimiting field with exact length `2|b|+1`. `natField` frames Mathlib's
binary natural-number encoding; the numeric value is not unary. Signed integers
contain a sign bit and framed absolute value. Rational fields contain their
canonical numerator and positive denominator.

`sourceBits` is a concrete serializer of the following syntax, in order:

1. The binary format version, fixed to one.
2. The qubit count.
3. All actual computational-basis input bits, in increasing qubit index order.
4. The original gate-list length.
5. Every original gate tag and every addressed operand, in original time order.
6. The selected output-qubit address and selected bit.

The eleven gate constructors have distinct tags from zero through ten. Arity is
determined by the tag. Input bits come from `List.ofFn C.input`; gate order is
preserved by the source list's `flatMap`; all actual wire addresses are retained.
No amplitude, probability, phase count, source scalar, solution, or certificate
is a source field. No changed Hadamard count is substituted.

This is a canonical binary serialization of the typed `Circuit`, **not** the
frozen reference's JSON byte format. The established semantic target remains
`explicit-clifford-t-selected-qubit-v1`. The alternate accepted spellings
`Sdg/SDG` and `Tdg/TDG` have already become their shared typed constructors.
A charged, faithful parser from an external textual presentation and the length
comparison with that presentation remain separate obligations. The theorem's
`N` is precisely the supplied bit-list length; it is not silently equated with
the number of JSON bytes, gates, qubits, or phase classes.

The producer's output is the concrete word

\[
\operatorname{frame}(\text{source})\;\Vert\;
\operatorname{frame}(\text{rational endpoint fields})\;\Vert\;
\operatorname{frame}(\text{certificate}).
\]

The verifier consumes exactly that output. Thus the source binding, interval
serialization, and certificate serialization must all be written by the actual
producer execution. The verifier emits `[accepted, decision]`, with the second
bit equal on acceptance to the exact rational lower-endpoint comparison after
division by the original `2^h`. No mathematical decoder is called for free
between these two runs.

## Fixed codec interface and unresolved refinements

`Codec` supplies `decodeSource` and `decodeEnvelope` with both round-trip and
canonicality proofs for these **already fixed concrete serializers**. It does
not choose a different encoding or add a semantic advice field. Its source
round trip includes equality of the entire actual `Circuit` value. Its envelope
round trip includes the raw source bits, exact rational interval, and exact bit
certificate. Canonicality rules out other accepted spellings of the binary
format, unaccounted trailing data, or hidden output advice in the source.

This interface is unconstructed in the current module. The actual parsers,
their round-trip proofs, and their implementation refinement have not been
supplied. That limitation remains visible as the fixed `codec : Codec`
parameter. The producer and verifier do not receive arbitrary decoder answers
as transition oracles: their runs start from raw bits, and the soundness theorem
must establish the relation between those runs and the codec semantics.

`ProductionBound` charges the two actual execution bounds, the complete
producer-output length, and the literal certificate length against one fixed
polynomial in the actual supplied source length. The output-length term is a
linear allowance for transferring the output into the verifier's input. A
single composed machine realizing that transfer with a fixed constant overhead
has not been constructed here. The two bounded runs themselves are literal
machine execution witnesses. No total-machine-composition or complexity-class
theorem is obtained merely by writing this allowance.

To turn the remaining claim into the requested end-to-end theorem, one must
construct the codec, the two universal machines, their universal soundness and
bounded execution proofs, the fixed composition/refinement, and any required
external circuit-format compiler and uniform generator. The arithmetic
source-comparison and polynomial work estimates that would construct those
machines remain the central mathematical gap.

## Contracts and theorem correspondence

Every name below has prefix
`GRWTSK.QuantumComputation.MachineIntervalContract.`.

The definitions `Bits`, `frame`, `natField`, `integerField`, `rationalFields`,
`intervalFields`, `oneGateCode`, `twoGateCode`, `gateFields`, `sourceBits`, and
`envelope` are literal syntactic data and serializers. `Codec`, `BitMachine`,
`Execution`, `RunsInTime`, and `intervalDecision` specify the fixed semantic and
machine interfaces. They do not assert a universal simulator exists.

`MachineVerifierSoundness` quantifies over **every accepting actual run** on
every input bit string. It requires a successfully decoded complete source and
envelope, a correct scalar interval of the original required width, and a correct
emitted rational threshold decision. It is not restricted to producer outputs.
`MachineVerifierTotal` additionally requires polynomially bounded actual
termination on every bit string, including malformed inputs and certificates.

`ProductionBound` has one fixed pair of machines and fixed constants `a,K`
before its universal source quantifier. Every valid source must produce an
explicit interval, literal certificate, and two successful bounded executions
with the single joint polynomial bound. `IntervalContract` packages these
soundness, totality, and production obligations.

| Theorem | Argument and retained hypotheses |
|---|---|
| `frame_length` | Exact list-length arithmetic gives `2|b|+1`. |
| `envelope_length` | The three framed fields have length `2|source| + 2|intervalFields I| + 2|certificate| + 3`. |
| `certificate_length_le_envelope` | The literal certificate size is bounded by the entire envelope size. |
| `sourceBits_injective` | Any supplied codec's source round trip gives equality of whole source values from equal encodings; codec construction remains a premise. |
| `envelope_injective` | Envelope round-trip uniqueness preserves source, interval, and certificate separately. |
| `execution_steps_pos` | A zero-iteration execution cannot change the initial label `some main` to final label `none`. This proof uses the actual execution equality. |
| `run_time_pos` | The witnessed positive step count is at most the supplied time bound, so that bound must be positive. |
| `no_acceptance_of_malformed_envelope` | Universal run soundness contradicts an envelope decoder returning `none`. |
| `accepted_envelope_sound` | Codec round-trip uniqueness identifies the source and exact interval in an arbitrary accepting run; the verifier soundness premise supplies the scalar inequalities and emitted decision. |
| `accepted_probability_interval` | Dividing the certified scalar endpoints by the original `2^h` yields a containing interval of width at most `1/16`. |
| `accepted_promised_decision` | The imported `29/48` and `19/48` threshold separation gives correctness of the actual verifier's output bit for any supplied yes/no promise. |
| `actual_steps_joint_bound` | Each witnessed execution's actual `steps` is bounded by its run index; adding these inequalities gives the joint bound for the actual counts. |
| `production_budget_at_least_two` | A valid source has both successful runs, each requiring at least one transition; a zero polynomial budget cannot satisfy `ProductionBound`. |
| `promised_family_machine_runs` | The same machines and the same polynomial give correctly deciding executions for every member of a supplied, correctly encoded promised family. It does not supply the generator. |
| `machine_contract_of_weil_conversion` | Applies the explicit, still-unproved `UniformWeilMachineClaim` to explicit `HWeil`. This is logical closure with the missing premise retained. |

The principal analytical improvement is that the cost can no longer be made zero
by changing an unrelated function field. For every claimed run there must be an
iteration proof for the fixed transition function. The positivity of its step
count gives an elementary hostile check of that distinction. The interval and
decision consequences then consume the proved semantic properties of those
actual runs, not merely the existence of rational numbers near a real value.

## Positivity and unresolved universal claim

The definition

\[
\operatorname{UniformWeilMachineClaim}(A,\mathrm{codec}) :=
H_{\mathrm{Weil}}(A)\Longrightarrow
\exists\,\mathrm{producer},\mathrm{verifier},\;
\operatorname{IntervalContract}(\mathrm{codec},\mathrm{producer},\mathrm{verifier})
\]

is an **unproved proposition**, not an axiom or a proved existence theorem.
The analytic input `A` is also the explicit unconstructed interface documented
in the complete-Weil module. Positivity is used in this file only to instantiate
the supplied conversion implication in `machine_contract_of_weil_conversion`.
All other theorems are independent of Weil positivity and do not prove the
conversion. No declaration defines `P`, defines `BQP`, or equates them.

This is an internal proof and claim-boundary review. No external independent
mathematical review, universal machine implementation, or new published-source
novelty assessment is claimed.

## Exact-source evidence

Lean version: `4.34.1`. Mathlib pin: the commit above. No root import or
dependency pin was changed by this module.

- Lean source SHA-256:
  `373504a6900c5d1d7449bfe7bcaadb106a3062d98dc16ea0ea94face7e0afb35`.
- Direct compilation: **PASS**.
- Targeted `lake build`: **PASS**, final exact source.
- Local-declaration kernel replay relative to imports: **PASS**, using the
  bundled `leanchecker`; this is not an external verifier or fresh transitive replay.
- Transitive axiom audit for all fifteen theorem declarations: **PASS**; only
  `propext`, `Classical.choice`, and `Quot.sound` occur.
- Fresh replay of all imported and local declarations: **NOT_RUN** in this
  module's individual check; any aggregate replay has its own exact source record.
- Codec parser implementation and round-trip construction: **NOT_CONSTRUCTED**.
- Universal production/verifier machines and polynomial execution bounds:
  **NOT_PROVED**.
- Single-machine composition and external bit-machine refinement:
  **NOT_CONSTRUCTED**.
- External independent review: **NOT_RUN**.

No `sorry`, custom axiom, native evaluation proof extension, free acceptance
oracle, or freely assignable runtime field is introduced.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
