# Quantum Galois bridge for the actual source path semantics

Attribution: grwtsk contributors. OpenAI ChatGPT assisted mathematical
derivation, Lean source drafting, and reference replay.

Continuation of [#1867](https://github.com/grwtsk/math/issues/1867).
Development base: [f322911e08944e62429083a0710f7da0c32aabb0](https://github.com/grwtsk/math/commit/f322911e08944e62429083a0710f7da0c32aabb0).
The original probability interface was published at
[da39d1af93d01556dd908daa32b6b55236c4b974](https://github.com/grwtsk/math/commit/da39d1af93d01556dd908daa32b6b55236c4b974).
The new modules are **SOURCE_PROOF_CANDIDATE**. Native Lean elaboration,
transitive axiom inspection and kernel replay are **NOT_RUN**. They are
intentionally isolated in a draft branch rather than imported into the
maintained aggregate entry point.

## Source connection

The original `CircuitSource.lean` and `PathAmplitude.lean` in
`GRWTSK/QuantumTheory/QuantumComputation` define the addressed gate
word, indexed source paths, phase fibers, integers sourceU/sourceV,
and the actual normalized selected-output Born sum. This extension
does not change the source, its normalization, acceptance bit, or
path multiplicities.

### 1. Normalization

[SourceBornNormalization.lean](SourceBornNormalization.lean)
uses a list fold to sum all path weights ending at each basis state,
and proves its correspondence with the original indexed sum.
For H the two local rows on a pair are a+b and a-b. Their squared
energies sum to twice the old energy. The bit-flip involution
reindexes the complete finite cube, including both partners.
Every other gate in the full existing source grammar is monomial:
a proved basis permutation followed by a phase of norm one.
Thus the unnormalized energy scales exactly by 2 per H and by 1
per other gate. The normalized source mass is one for every
basis input. No normalization hypothesis is included in the
statement of source_total_mass or sourceProbability_bounds.

### 2. Galois transport

[QuantumGaloisBridge.lean](QuantumGaloisBridge.lean)
uses the cyclotomic involution omega -> omega^5. Its path action is
(x,j) -> (x,5j mod 8); it is an involution preserving endpoints,
branch ordering and multiplicity. At the circuit level insert Z
after each T or Tdg. This realizes their exponent change from 1 to 5
and 7 to 3 respectively. The other gates have even phase increments
and are fixed. The normalized H signs from the field automorphism
are one common global phase, irrelevant for the Born probability.

The candidate `conjugate_paths` proves equality of the complete ordered
path lists after this map; `sourceCount_conjugate` proves that the
original indexed accepted pair fibers are reindexed by j -> 5j.
The Hadamard count is unchanged and gate count grows by at most 2x.

Let a = sourceU C, b = sourceV C, h = hadamards C.gates, D = 2^h.
The source probabilities are (a+b sqrt(2))/D and
(a-b sqrt(2))/D respectively. Both computations are normalized
by the preceding theorem. Consequently the declaration
`source_pair_bounds` supplies the actual ProbabilityPairBounds
hypothesis of #1867 without adding a normalization or coefficient
premise. The same source gives the sharper interference bound

    |b| sqrt(2) <= min(a,D-a).

The existing dyadic interval and low/high Boolean decision are
reused in source_interval, source_decision_low and
source_decision_high.

### 3. Two source phase sectors

[QuantumGaloisChannels.lean](QuantumGaloisChannels.lean)
splits the original list (with multiplicity) by exponent parity.
The involution fixes the even phase sector E and negates the odd
sector O. The candidate sum and difference identities give

    a = sum_accepted (|E|^2+|O|^2)
    b sqrt(2) = 2 sum_accepted Re(E conjugate(O)).

These are unnormalized numerator identities; dividing by D gives
the normalized channels. No arbitrary signed path labels are
assumed to preserve total mass.

## Reference replay

[QuantumGaloisBridgeReference.py](QuantumGaloisBridgeReference.py)
is a standalone exact-integer reference using the same addressed
gate tables. Its tested local Git blob matches the published blob.
It compares the ordered paths, coefficient extraction by the
four-coordinate cyclotomic norm, independent matched-pair counts,
the conjugate residue permutation, total mass, the sharp bound,
interval width, and both promise implications. No floating point
or imported proof checker is used.

| Exhaustive finite range | Gate words | Basis-input instances | Readouts | Result |
| --- | ---: | ---: | ---: | --- |
| 1 qubit, length 0..4 | 4681 | 9362 | 18724 | PASS |
| 2 qubits, length 0..3 | 11155 | 44620 | 178480 | PASS |
| Total | 15836 | 53982 | 197204 | PASS |

Reproduce using Python 3 on QuantumGaloisBridgeReference.py.
These tests are not an all-size proof, a Lean replay, or evidence
that the computation takes polynomial time in source length.

## Scope and verification

| Source | Git blob | Lexical theorem heads |
| --- | --- | ---: |
| SourceBornNormalization.lean | 517bd8cada8ea8b9d556ea97623e34c8bbd0355e | 27 |
| QuantumGaloisBridge.lean | a4ce0826784c7dd86ccc92b5dff39302eff5e825 | 34 |
| QuantumGaloisChannels.lean | 79c21351b18a886307b47910d46bca2527900bce | 9 |
| QuantumGaloisBridgeReference.py | 08189394691c2073ffbf90b668477fbf2dbc38a2 | n/a |

The 70 lexical theorem heads include private lemmas and are NOT
a count of elaborated declarations. Source scripts are drafted
without placeholder proofs or new axioms. This is a lexical review
only, not transitive axiom inspection. The available execution
environment lacks Lean and the repository checkout; the available
local build gateway exposes only a different repository. No changes
to CI, pinned dependencies, or aggregate imports are made.

Remaining obligations:
- Elaborate the three modules against the pinned Lean/Mathlib
  checkout, repair any script failures, and perform axiom and
  kernel replay before admission.
- The concrete cyclotomic action on phases is formalized in source
  form here; a standalone field-automorphism theorem for Q(zeta8)
  and general matrix-unitarity transport are not separately supplied.
  The normalization argument is direct at the actual source-path level.
- Independently prove the JSON decoder and Hilbert-matrix semantics
  correspondence if that stronger source-refinement claim is required.
- Prove the actual functional-CNF filter-to-source-count correspondence.
  This change consumes the original sourceCount, not arbitrary free
  coefficients; it does not complete the separate Boolean emitter proof.
- No efficient signed-count extraction, uniform bounded-width schedule,
  classical BQP simulation, or P=BQP is established. The remaining
  algorithmic target is to approximate the normalized signed counts
  with certified error below the promise gap.
- The general marked-occurrence Fourier twist bridge in #1877 is not
  automatically discharged for arbitrary labels by this specific
  global Galois involution.

The draft PR should remain unmerged until pinned elaboration and the
required audits are complete.
