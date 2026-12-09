# Complete-suffix retirement checks and the star error envelope

Maintained source: [CheckpointBounds.lean](CheckpointBounds.lean).
Namespace: `GRWTSK.QuantumComputation.CheckpointBounds`.
Local authorship: **grwtsk contributors**. OpenAI ChatGPT assisted mathematical derivation, Lean implementation, and audit. Project direction and human manuscript authorship: **R.A. Jacob Martone**.

## Consumer, provenance, and exact scope

The consumers are the original fresh-body last-use check and the transported single-defect star bound. The module formalizes the complete-suffix address predicate and the exact geometric sequence used by that bound. It keeps the source-to-density comparison as a separate premise; it does not manufacture a complete quantum retirement theorem from a schedule flag or a small numerical envelope.

These are local project consequences of the constructive channel/work/residue checkpoint, items B and C in the project conversation, preserved as provenance in *Effective Weil comparison and controlled circuit profiles*, December 8, 2026, section 8 and the accompanying recovered packet. The simple schedule and geometric-sequence proofs are not adaptations of a published trace-distance theorem. A physical trace-distance application needs its own channel and state comparison.

| Source identity | Value |
|---|---|
| Coordination | [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866) |
| Initial repository revision | `fee3cf9fe6867a99118549e114f5a0938c092404` |
| Full research packet SHA-256 | `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c` |
| Original constructive checkpoint SHA-256 | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` |
| Frozen exact source reference SHA-256 | `5c5729fc24782fe859894f292dacf3b46e68551b78ad66e57552f405310cfcc0` |
| Lean source SHA-256 | `baf21ad7ba7864c518d369adb3559dac65a26611a26ea3231cd6cd6e7e5f0cc3` |
| Exact environment | Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` |

The archive digest identifies the preserved checkpoint. Its reported 164 exact reduced-density prefix comparisons and 66 exact star boundary-residue checks are **prior finite implementation evidence**. This module does not claim to replay that entire suite, infer an all-length theorem from those counts, or formally verify the Python arithmetic certifiers.

## Complete finite argument

`touches` checks the actual typed addresses of a declared one- or two-qubit gate. `unusedInSuffix suffix selected body` returns true exactly when the body differs from the selected output and every gate in the supplied suffix leaves that address untouched. The equivalence theorem proves both directions of that statement. Removing an initial segment of a suffix cannot introduce a new touch. Conversely, any exhibited future touching gate forces rejection, and the selected output address is always rejected.

The quantifier ranges over the **whole supplied suffix**. A caller must still prove that it supplied the complete remaining source schedule. Checking a shorter prefix is not a no-return certificate. Likewise, checking that a body was unused at an earlier point does not authorize recreating its correlations from a marginal if a later source contains a return.

For the star envelope, define

\[
q=1/\sqrt2,\qquad \Omega_k=q^k,\qquad E_k=\Omega_k/2.
\]

The real square-root identity proves `0≤q≤1`, so `E_k≥0` and `E_(k+1)=E_k*q`. This gives antitonicity for all natural indices. The exact identity `(sqrt(2))^8=16` gives `E_8=1/32`; consequently `E_k≤1/32` whenever `k≥8`.

`transported_star_readout` takes a single complete current-error comparison `|error|≤E_k` and derives `|error|≤1/32`. It does not sum the same transported defect over all preceding indices. It also does not prove that a specific circuit's residual equals or is bounded by `E_k`; that is precisely the separate `hcomparison` premise.

## Individual declaration correspondence

Every name has prefix `GRWTSK.QuantumComputation.CheckpointBounds`.

| Declaration | Kind | Project checkpoint and retained scope |
|---|---|---|
| `touches` | Definition | Checkpoint B: inspect all addresses of the actual typed gate. |
| `unusedInSuffix` | Definition | Checkpoint B: exclude the selected output and every address used anywhere in the supplied suffix. |
| `unusedInSuffix_iff` | Theorem | Exact soundness and completeness of that Boolean schedule check. |
| `unused_tail` | Theorem | A certified entire concatenated suffix also certifies its trailing segment. |
| `returning_body_rejected` | Theorem | An exhibited touching gate in the supplied suffix forces rejection. |
| `selected_body_rejected` | Theorem | The selected output qubit cannot be admitted by this predicate. |
| `starCoherence` | Noncomputable definition | Checkpoint C: the exact real sequence `(1/sqrt(2))^k`. |
| `starResidue` | Noncomputable definition | Checkpoint C: half the coherence sequence. |
| `inverse_sqrt_two_nonneg` | Theorem | The geometric ratio is nonnegative. |
| `inverse_sqrt_two_le_one` | Theorem | The geometric ratio is at most one. |
| `starResidue_nonneg` | Theorem | Every envelope value is nonnegative. |
| `starResidue_succ` | Theorem | Exact one-step recurrence, with no new independent defect. |
| `starResidue_antitone` | Theorem | The complete envelope decreases with the index. |
| `starResidue_eight` | Theorem | Exact value `1/32` at body/index eight. |
| `starResidue_le_one_thirtysecond` | Theorem | The exact envelope meets the bound for every `k≥8`. |
| `transported_star_readout` | Theorem | Given a complete current readout-error comparison to that envelope, the same error meets `1/32`. |

## Remaining implementation and analytic obligations

The schedule result is a finite syntactic statement. A semantic last-use theorem must separately establish that partial trace of the retired body preserves the future selected readout, with the actual suffix and retained joint state. It must not replace a correlated returning body by a fresh state. The module does not prove exact reduced-density propagation, arbitrary fresh-body gate-block correctness, or the checkpoint's stated `O((N+b+2)^4)` bit bound.

The star sequence is not a universally valid decay estimate for arbitrary interacting bodies. Its identification with the existing star circuit's trace-distance defect, preservation by exact attachments and unitary operations, and contraction by verified partial trace remain source-bound obligations. The residue transport algebra in [ObservableResidue.lean](ObservableResidue.lean) can be used once the relevant map and contraction hypotheses are established. Neither file silently proves those physical hypotheses for arbitrary source updates.

A complete program must also refine its parsed source to the typed ordered list in [CircuitSource.lean](CircuitSource.lean), account for schedule scanning and bookkeeping, and connect cost quantities to actual deterministic classical bit operations. The real envelope definitions are mathematical bounds; they are not an exact-real arithmetic oracle.

No result assumes Weil positivity. No uniform bound on a returning/interacting boundary, no arbitrary-source compression, and no complexity-class conclusion is asserted.

## Verification scope

- Exact pinned targeted build: **PASS**, no warnings emitted for this module.
- Transitive theorem-axiom audit of all 12 named theorems: **PASS**; every dependency set is contained in `propext`, `Classical.choice`, and `Quot.sound`.
- No new custom axiom, `sorryAx`, or native-decision trust extension occurs in those proofs.
- Separate fresh transitive kernel replay: **NOT_RUN** in this module-specific record; a later aggregate result may be recorded separately.
- Internal AI-assisted semantic cross-review: **PERFORMED**, including actual future-address coverage, the selected qubit, the exact body-eight constant, and the explicit error-comparison premise.
- Independent external verifier and independent external mathematical review: **NOT_RUN**.
- Full parser, density-matrix/channel refinement, Python implementation proof, and operational bit-cost bound: **NOT_FORMALIZED** here.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
