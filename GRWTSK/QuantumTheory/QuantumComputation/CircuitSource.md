# Source-derived Clifford+T paths and the original scalar

Maintained source: [CircuitSource.lean](CircuitSource.lean).
Namespace: `GRWTSK.QuantumComputation.CircuitSource`.
Local authorship: **grwtsk contributors**. OpenAI ChatGPT assisted mathematical derivation, Lean implementation, and audit. Project direction and human manuscript authorship: **R.A. Jacob Martone**.

## Mathematical consumer and source identity

The consumer is the exact source-bound scalar contract. The input carries the actual computational-basis assignment, the complete ordered and addressed gate list, and the selected output address and bit. The phase counts are constructed from this input. They are not independently supplied numbers, an acceptance-probability oracle, or a promised compressed representation.

This is a local project formalization of *Effective Weil comparison and controlled circuit profiles*, December 8, 2026, section 1, section 2.2, and Appendix B.1, together with the fixed grammar and scalar normalization in the preceding constructive checkpoint. The Lean proofs of path length, swapping symmetry, and normalization are elementary local consequences of the displayed definitions. They are not adaptations of an independently published circuit-simulation theorem. No novelty claim is made.

| Source identity | Value |
|---|---|
| Coordination | [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866) |
| Initial repository revision | `fee3cf9fe6867a99118549e114f5a0938c092404` |
| Full research packet SHA-256 | `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c` |
| Original constructive checkpoint archive SHA-256 | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` |
| Frozen exact source reference SHA-256 | `5c5729fc24782fe859894f292dacf3b46e68551b78ad66e57552f405310cfcc0` |
| Lean source SHA-256 | `f9a85fd9f6636089e5489937849efbb1416b0b06c9abff9b09546624dee66443` |
| Exact environment | Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` |

The recovered packet's `checkpoint_provenance.json` records the original archive digest, verification of 1,034 manifest entries, and preservation of the frozen reference. That is provenance of the prior implementation evidence. The Lean theorems do not derive their validity from those reported finite checks.

## Analytical correspondence

The grammar accepts `H`, `X`, `Y`, `Z`, `S`, `Sdg`, `SDG`, `T`, `Tdg`, `TDG`, `CNOT`, `CZ`, and `SWAP`, exactly as the preserved reference. Addresses are elements of `Fin n`; every two-qubit gate carries a proof that its two addresses are distinct. The selected output forces the source to have an addressable output qubit.

A path record consists of a basis assignment and a phase in `ZMod 8`. A Hadamard produces two records, including its negative sign on the input-one/output-one branch. Every other gate produces one record. In particular, the `Y` update adds phase exponent 2 on input zero and 6 on input one. `CNOT` uses its first address as control and second as target. `SWAP` reads both original bits before updating them. The run is an ordered list traversal; it does not commute gates or remove inverse words.

If the original gate list contains `h` Hadamards, its generated list has exactly `2^h` records. Records are indexed by positions in that list. Thus repeated endpoint/phase values retain their path multiplicity instead of being collapsed by a set representation.

The doubled-path predicate requires equal complete endpoints and the declared selected bit. Swapping the two path indices preserves this predicate and negates the phase difference. This bijection proves `A_j = A_{-j}`, including `A_7=A_1`, `A_6=A_2`, and `A_5=A_3`. Expanding the eight real phase weights therefore gives

\[
S_C=A_0-A_4+(A_1-A_3)\sqrt2=u_C+v_C\sqrt2.
\]

The source probability quantity is defined using the **original** Hadamard count:

\[
p_C=S_C/2^h.
\]

The source file proves the normalization identity for that quantity. [PathAmplitude.lean](PathAmplitude.lean) separately proves its finite Born-pairing interpretation for the declared path amplitudes. Identification with a separately specified unitary gate-matrix interpreter remains an additional refinement obligation.

## Individual declaration correspondence

All names have prefix `GRWTSK.QuantumComputation.CircuitSource`. The table includes every named source definition, type, and theorem; generated constructors and instances belong to the indicated type declarations.

| Declaration | Kind | Source correspondence and retained scope |
|---|---|---|
| `sourceIdentifier` | Definition | Fixed target identifier `explicit-clifford-t-selected-qubit-v1`. |
| `sourceFormat` | Definition | Preserved source format name `finite-word-quantum-circuit-v1`. |
| `OneGate` | Inductive type | The eight accepted one-qubit gate kinds. |
| `TwoGate` | Inductive type | The three accepted two-qubit gate kinds. |
| `GateTag` | Inductive type | Arity-tagged gate kind, before addresses are supplied. |
| `decodeGateTag` | Definition | Exact accepted spellings and inverse aliases; all other strings return `none`. |
| `accepted_inverse_aliases` | Theorem | Exact finite equality of `SDG`/`Sdg` and `TDG`/`Tdg` decoding. |
| `Gate` | Inductive type | Addressed gate with distinctness evidence for two-qubit operations. |
| `Basis` | Abbreviation | Actual Boolean assignment to the source's finite qubit addresses. |
| `PathEndpoint` | Abbreviation | Basis assignment together with an oriented phase exponent modulo eight. |
| `Circuit` | Structure | Qubit count, basis input, ordered gate list, selected output address, and selected bit. |
| `hadamardCost` | Definition | One for a Hadamard, zero for every other original gate. |
| `hadamards` | Definition | Original ordered-list Hadamard count. |
| `setBit` | Definition | Update one addressed basis bit. |
| `flipBit` | Definition | Flip the bit at the specified address. |
| `stepPath` | Definition | Complete unnormalized basis/phase update for every grammar gate. |
| `stepPaths` | Definition | Apply a gate to every path while preserving list multiplicities. |
| `runPaths` | Definition | Process the complete supplied ordered gate list. |
| `sourcePaths` | Definition | Start at the actual input with phase zero and process the source. |
| `stepPath_length` | Theorem | A single input record yields exactly `2^hadamardCost` records. |
| `stepPaths_length` | Theorem | One gate multiplies arbitrary input-list length by that factor. |
| `runPaths_length` | Theorem | The ordered run has length `2^hadamards * initialLength`. |
| `sourcePaths_length` | Theorem | The source's actual path list has length `2^h`. |
| `acceptsPair` | Definition | Complete endpoint equality and selected-qubit acceptance are both imposed. |
| `acceptsPair_swap` | Theorem | Swapping path indices preserves precisely that predicate. |
| `phaseFiber` | Definition | All accepted finite pairs in a specified source-derived phase class. |
| `phaseCount` | Definition | Cardinality of the specified finite class; no externally supplied count. |
| `phaseCount_neg` | Theorem | The swap bijection proves equal counts at opposite phase indices. |
| `sourceCount` | Definition | Specialize the finite count to indexed paths actually produced by `sourcePaths`. |
| `sourceCount_neg` | Theorem | Opposite-phase equality for every typed source. |
| `sourceCount_pairs` | Theorem | The three opposite-phase equalities needed for the scalar normalization. |
| `phaseReal` | Noncomputable definition | Exact real table of eighth-root real parts, including signs. |
| `sourceScalar` | Noncomputable definition | Full real phase-weighted sum of actual source counts. |
| `sourceU` | Definition | Exact integer `A_0-A_4`. |
| `sourceV` | Definition | Exact integer `A_1-A_3`. |
| `sourceScalar_normalization` | Theorem | Complete sum equals `u+v*sqrt(2)` for every typed source. |
| `sourceProbability` | Noncomputable definition | Original scalar divided by the original `2^h`. |
| `sourceProbability_scaled` | Theorem | Multiplication by the original denominator returns the original scalar. |
| `sector32_identity` | Theorem | In any monoid, `(zeta32^4)^j=zeta32^(4*j)`; no bound on records or evaluated coefficients follows. |

## Scope and unresolved bridges

The finite path construction may use exponentially many records. Its existence and exactness do not supply a polynomial classical simulator. Real-valued definitions express exact mathematics, not executable unit-cost arithmetic on arbitrary real numbers. The `sector32_identity` is exponent arithmetic; the theorem does not by itself assert that its parameter is a primitive 32nd root or compress a boundary into five bits.

The tag decoder is an executable finite definition. A full JSON parser, validation of all external fields, and a proved correspondence between the typed source and the complete input bit length are not formalized here. Gate-matrix equivalence, total unitary normalization, and actual acceptance probability at a conventional circuit interface are separate semantic obligations. The arithmetic certifiers and Python source reference have not been replaced or claimed to follow from these Lean statements.

No theorem in this module assumes Weil positivity, proves a circuit-to-Weil comparison, constructs a geometric realization of a gate, or concludes a complexity-class equality.

## Verification scope

- Exact pinned source elaboration: **PASS**, no warnings. The earlier nonfatal unused-section-variable warning in `phaseCount_neg` was repaired by explicitly omitting its unused instance; the final source was rechecked.
- Transitive theorem-axiom audit of all 12 named theorems: **PASS**; every dependency set is contained in `propext`, `Classical.choice`, and `Quot.sound`. No new custom axiom, `sorryAx`, or native-decision trust extension occurs in those proofs.
- Separate fresh transitive kernel replay: **NOT_RUN** in this module-specific record; a later aggregate record must identify the checked sources.
- Internal AI-assisted semantic cross-review: **PERFORMED**, including accepted aliases, phase signs, endpoint constraints, selected bit, and original denominator.
- Independent external verifier and independent external mathematical review: **NOT_RUN**.
- Full parser/implementation refinement and classical bit-cost verification: **NOT_FORMALIZED** here.

Prior packet regression counts are finite implementation evidence. They do not establish these all-source theorems, the missing semantic refinements, or universal polynomial coverage.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
