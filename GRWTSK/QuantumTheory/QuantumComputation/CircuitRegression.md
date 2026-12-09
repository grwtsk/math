# Exact-source circuit regression provenance

Authors: grwtsk contributors.

The maintained mathematical consumer is
[CircuitRegression.lean](CircuitRegression.lean), which imports the actual finite
source semantics in [CircuitSource.lean](CircuitSource.lean). It checks source
inputs, ordered addressed gates, endpoint equality, selected-bit acceptance,
phase signs, and the original Hadamard normalization through concrete exact
instances. OpenAI ChatGPT assisted mathematical derivation, implementation, and
audit. R.A. Jacob Martone supplied project direction and the original human
research program; this is project provenance, not an external published theorem.

## Source identity and trust boundary

The preserved executable comparison source is
`weil_source_comparison/algorithm/frozen_exact_reference.py`, whose SHA-256 was
recomputed before use and matched
`5c5729fc24782fe859894f292dacf3b46e68551b78ad66e57552f405310cfcc0`.
The recovered enclosing packet is `weil_source_comparison_packet.zip`, SHA-256
`bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
The original constructive checkpoint, retained inside that packet, has SHA-256
`7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
No implementation was edited for this comparison.

All fixtures use the source format `finite-word-quantum-circuit-v1` and semantic
target `explicit-clifford-t-selected-qubit-v1`. JSON input bit position zero is
qubit zero and the least significant basis bit. Typed Lean inputs use the same
index order. Gate lists in both representations run from left to right in time.
A selected output `q=b` means acceptance exactly when qubit `q` has bit `b`.

The Lean proofs enumerate the **source-derived** doubled paths and their signed
phase-class counts. They do not import the Python answer, a certificate hash,
or a native evaluation result as a proof axiom. Python independently performs
exact dense amplitude propagation in integer coordinates of
`Q(sqrt(2), i)`. Agreement is meaningful finite evidence between these two
constructions, but is not a general implementation-refinement theorem.

No theorem in this module assumes Weil positivity. No theorem establishes an
all-circuit running-time bound, positivity-to-source comparison, or the proposed
conditional equality of complexity classes.

## Exact source correspondence

For every row, the named definition is a `Circuit` with the displayed actual
input, gates, and selected bit. The theorem `<name>_coefficients` proves the
conjunction `hadamards C.gates = h`, `sourceU C = u`, and `sourceV C = v` by kernel
`decide`. All addressed operands are bounded `Fin` values; each two-qubit gate
carries a proof that its operands differ. There is no free probability or free
count field in a fixture.

Here `S = u + v sqrt(2)` and `p = S / 2^h`. The exact scalar normalization is the
imported theorem `CircuitSource.sourceScalar_normalization`; probability scaling
uses the original source gate word. Gate spellings in this table are also the
spellings supplied to the frozen JSON reference, including its four inverse
aliases.

| Definition and coefficient theorem prefix | Input bits | Ordered gates | Accept | h | u | v |
|---|---|---|---|---:|---:|---:|
| `emptyZero` | `[0]` | `empty word` | `0=0` | 0 | 1 | 0 |
| `basisOneRejectZero` | `[1]` | `empty word` | `0=0` | 0 | 0 | 0 |
| `xBasisOne` | `[1]` | `X(0)` | `0=0` | 0 | 1 | 0 |
| `yInterference` | `[0]` | `H(0); Y(0); H(0)` | `0=1` | 2 | 4 | 0 |
| `zInterference` | `[0]` | `H(0); Z(0); H(0)` | `0=1` | 2 | 4 | 0 |
| `sInterference` | `[0]` | `H(0); S(0); H(0)` | `0=0` | 2 | 2 | 0 |
| `sdgInterference` | `[0]` | `H(0); Sdg(0); H(0)` | `0=1` | 2 | 2 | 0 |
| `tInterferenceZero` | `[0]` | `H(0); T(0); H(0)` | `0=0` | 2 | 2 | 1 |
| `tInterferenceOne` | `[0]` | `H(0); T(0); H(0)` | `0=1` | 2 | 2 | -1 |
| `tdgInterference` | `[1]` | `H(0); Tdg(0); H(0)` | `0=0` | 2 | 2 | -1 |
| `hhEchoZero` | `[0]` | `H(0); H(0)` | `0=0` | 2 | 4 | 0 |
| `hhEchoOne` | `[1]` | `H(0); H(0)` | `0=1` | 2 | 4 | 0 |
| `cnotBasis` | `[1,0]` | `CNOT(0,1)` | `1=1` | 0 | 1 | 0 |
| `reverseCnotBasis` | `[1,0]` | `CNOT(1,0)` | `1=1` | 0 | 0 | 0 |
| `bellOutput` | `[0,0]` | `H(0); CNOT(0,1)` | `1=1` | 1 | 1 | 0 |
| `czPhase` | `[0,1]` | `H(0); CZ(0,1); H(0)` | `0=1` | 2 | 4 | 0 |
| `swapBasis` | `[1,0]` | `SWAP(0,1)` | `1=1` | 0 | 1 | 0 |
| `orderedReturn` | `[0,0]` | `H(0); CNOT(0,1); T(1); CNOT(0,1); H(0)` | `0=1` | 2 | 2 | -1 |
| `inverseWord` | `[1,0]` | `H(0); CNOT(0,1); T(1); TDG(1); CNOT(0,1); H(0)` | `0=1` | 2 | 4 | 0 |
| `sInverseEcho` | `[0]` | `H(0); S(0); SDG(0); H(0)` | `0=0` | 2 | 4 | 0 |

The full source JSON of each row is reconstructed without unspecified fields as
follows: `qubits` is the number of input bits; `input` is the displayed array;
`gates` is the displayed ordered list of objects with fields `op` and `qubits`;
`accept` is an object with fields `qubit` and `value`; and `format` is the fixed
format string above. Mixed-case and uppercase inverse spellings map to the same
Lean constructor. This is an explicit finite correspondence, not a proved
correctness theorem for a general JSON parser.

## Per-declaration mathematical argument

Each of the twenty fixture definitions and its `_coefficients` theorem is
identified individually in the preceding table. The proofs unfold the input,
source gate list, Hadamard branching, `ZMod 8` phase updates, endpoint constraints,
selected-bit constraint, and finite phase-fiber cardinalities. Their conclusion
is equality of exact integers, not a tolerance test. The expected integers were
first obtained by the unchanged dense reference and were then separately proved
from the Lean path semantics.

| Additional declaration | Exact assertion and analytical role |
|---|---|
| `complete_gate_tag_table` | All thirteen accepted spellings map to the eleven declared gate constructors, including `Sdg/SDG` and `Tdg/TDG`. This is a finite decoder theorem. |
| `tInterferenceZero_probability` | On input zero, `H; T; H` has selected-zero probability `(2 + sqrt(2))/4`. |
| `tInterferenceOne_probability` | The same ordered word has selected-one probability `(2 - sqrt(2))/4`, retaining the negative irrational coefficient. |
| `orderedReturn_probability` | `H(0); CNOT(0,1); T(1); CNOT(0,1); H(0)` on `[0,0]` has selected-one probability `(2 - sqrt(2))/4`. The second interaction with body one is essential to the source. |
| `inverseWord_probability` | The displayed word followed through its inverse gates returns the nonzero input qubit with probability one. |
| `addressed_cnot_distinction` | On input `[1,0]`, `CNOT(0,1)` accepts output-one at qubit one with probability one, while `CNOT(1,0)` accepts it with probability zero. |

A separate analytic route explains the hostile cases without relying on path
cardinality: on input zero, the amplitudes after `H; T; H` are
`(1 + exp(i*pi/4))/2` and `(1 - exp(i*pi/4))/2`. Their squared absolute values
give the two irrational probabilities. In the returning-body word, the first
CNOT correlates the hub and body; the phase applied to the body is carried back
to the hub by the second CNOT, which restores the body to zero before the final
Hadamard. Replacing that body by an uncorrelated state before its return would
lose the tested interference. The `HH` cases and inverse word check cancellation;
the directed CNOT pair checks address order; nonzero inputs prevent an implicit
all-zero-input assumption. The `Y`, `Z`, `S`, and inverse-phase interference
examples put relative phases before a readout that can detect them.

These analytic explanations and the two finite computations share the chosen
gate conventions. They are not independent proofs of that convention's
identification with every external circuit presentation. General physical
semantics and external compilation require their own proved bridges.

## Reproducing the executable comparison

Call `evaluate(source, precision=4)` from the hash-identified frozen reference
for each reconstructed JSON source and then
`verify(source, certificate, required_precision=4)`. Its `exact_probability`
record represents `(a + b sqrt(2))/2^d`. Count the **original** source Hadamards
and compute the rational numbers `u = a*2^h/2^d` and `v = b*2^h/2^d`; in every
row both are integers and equal the displayed values. The certificate verifier
reexecutes the actual source and checks the exact amplitude normalization.
All twenty evaluation calls and all twenty source-bound replay calls succeeded.
This record describes reproducible finite checks; no runtime log or mutable
certificate is admitted into the mathematical source tree.

## Formal evidence and remaining obligations

The exact environment is Lean `4.34.1` and Mathlib commit
`d13f23b723b8a846827a245b89c10fc7d3f11612`. This module is a targeted source
addition; it changes neither dependency pins nor the repository root imports.

| Evidence | Status and scope |
|---|---|
| Lean parsing/elaboration/typechecking | PASS for this exact source under the pinned environment. |
| Targeted `lake build` | PASS for `GRWTSK.QuantumTheory.QuantumComputation.CircuitRegression`. |
| Kernel replay of local declarations relative to imports | PASS using the bundled `leanchecker`; this is not a fresh transitive replay or an external verifier. |
| Transitive axiom audit of all 26 theorem declarations | PASS; the union of reported axioms is only `propext`, `Classical.choice`, and `Quot.sound`. The decoder-table theorem uses no axioms. |
| Fresh replay of all imports and declarations | NOT_RUN in this module's individual check; the project aggregate audit records any later run. |
| Frozen dense evaluation and source-bound replay | PASS for all twenty displayed sources; exact integer arithmetic, no floating point. |
| General Python/Lean parser or evaluator refinement | NOT_PROVED here. |
| External independent review | NOT_RUN. |
| Uniform polynomial coverage or Weil comparison | NOT_PROVED; no finite regression supplies either claim. |

A proof of a particular scalar is a complete finite mathematical theorem. It
does not bound the growth of path enumeration on arbitrary sources. These tests
also do not certify quotient retirement under arbitrary future operations: the
returning-body example is deliberately a case in which future recollision can
read information that a local marginal discarded.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
