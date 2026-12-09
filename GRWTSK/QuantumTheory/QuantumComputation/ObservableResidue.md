# Observable residue: source and theorem correspondence

Local authorship: **grwtsk contributors**. OpenAI ChatGPT assistance in mathematical derivation, Lean implementation, and audit.

## Maintained purpose and exact source

The consumer is the source-bound observable simulation program: preserve the entire current residual through exact conversion, distinguish a new defect from transported old error, and reject a retirement that erases a correlation visible to the known suffix.

This is a local formalization of the project manuscript *Effective Weil comparison and controlled circuit profiles*, December 8, 2026, Appendix B, Section 2 (complete residual), and Appendix C, Section 3, Theorem B and its minimal repair. It is not an adaptation of an externally published Lean proof or a claim of prior-art novelty.

- Coordinating issue: [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866).
- Initial repository source revision: `fee3cf9fe6867a99118549e114f5a0938c092404`.
- Full research packet SHA-256: `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
- Original preserved constructive checkpoint SHA-256: `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
- Canonical source: [ObservableResidue.lean](ObservableResidue.lean).
- Lean source SHA-256: `555f19d52b0abd78e02bfb38761557e7fb769869c9ad93c64c9e84f25eef4c62`.
- Toolchain: Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.

The packet is a provenance reference, not a computational input to any theorem. The file does not assume positivity, RH, or geometric realization of gates.

## Primary analytical argument

Linearity gives `A (retained + residual) = A retained + A residual`. Adding an exactly resolved term to the first component and subtracting it from the second preserves this equality. Discarding a genuinely new term reverses these signs. A norm bound follows from the triangle inequality and an explicitly supplied contraction bound on the full old residual. It neither restarts the old residual nor charges it once per source layer.

For a compression with an erased residual, a zero-preserving test map and energy send that residual to energy zero. Substitution into the claimed squared-readout comparison forces the tail to contain the entire detectable error. Independently, equal retained data force equal decoder outputs, so a collision with distinct readouts rules out an exact decoder.

The concrete hostile check uses rational two-by-two matrices. `hadamardConjugation M = (1/2) • (B*M*B)` for `B = [[1,1],[1,-1]]` is the exact normalized Hadamard conjugation written without irrational entries. The residual `X/2` is erased by diagonal pinching and carried to `Z/2` by this conjugation. Its selected readout is `1/2`, so the squared tail must be at least `1/4`. The same suffix distinguishes the plus and minus matrices despite their identical diagonals. Retaining the coherence parameter `a` repairs the stated family with readout `(1+a)/2`. Trace, involution, and nonnegative rational-vector quadratic forms provide additional checks of this explicitly encoded example.

## Individual declaration correspondence

Every theorem below is in namespace `GRWTSK.QuantumComputation.ObservableResidue`; the displayed names identify its exact fully qualified declaration by that prefix.

| Declaration | Source locator, retained hypotheses, and conclusion |
|---|---|
| `exact_resolution_identity` | Appendix B §2; a linear map on modules over a semiring; exact equal-and-opposite resolution identity. |
| `source_transport` | Appendix B §2; additionally consumes the original source decomposition; returns the updated source equality. |
| `new_defect_identity` | Manuscript residue convention; exact identity for a newly discarded term, with the whole old residual transported. |
| `transported_defect_bound` | Appendix B residue argument; seminormed additive groups and an explicit contraction at the current residual; total bound is old budget plus the new defect budget. |
| `exact_transport_bound` | Same locator; explicit contraction and old bound; no additional charge. |
| `compression_kernel_tail_floor` | Appendix C Theorem B, abstracted; zero-preserving embedding and energy, erased residual, and a supplied comparison; tail dominates squared readout. |
| `equal_retained_readout` | Appendix C stronger distinguishability statement; a correct single-valued decoder and a compression collision force equal readouts. |
| `no_decoder_of_collision` | Same statement; one collided pair with unequal readouts excludes every exact decoder. |
| `readoutBound_mono` | Original continuation-family invariant; enlarging a declared bound preserves coverage of the same explicitly quantified family. |
| `plus_decomposition` | Appendix C Theorem B; exact rational identity `plusState = mixedState + xResidual`. |
| `pinch_plus` | Same example; pinching the plus matrix gives the mixed matrix. |
| `pinch_minus` | Stronger distinguishability example; pinching the minus matrix gives the same mixed matrix. |
| `pinch_residual` | Theorem B; diagonal pinching erases `xResidual`. |
| `hadamard_plus` | Theorem B; the exact rational conjugation sends the plus matrix to the zero-basis matrix. |
| `hadamard_mixed` | Theorem B; the same conjugation preserves the mixed matrix. |
| `hadamard_residual` | Theorem B; the single existing defect is transported from `X/2` to `Z/2`. |
| `hadamardConjugation_involutive` | Local inverse-word check of the encoded conjugation; holds for every rational two-by-two matrix. |
| `hadamardConjugation_trace` | Local check of the encoded conjugation; the complete trace is preserved. |
| `echo_residual` | Theorem B; selected error is exactly `1/2`. |
| `echo_plus` | Stronger distinguishability statement; plus-matrix readout is one. |
| `echo_minus` | Same statement; minus-matrix readout is zero. |
| `no_exact_diagonal_echo_decoder` | Exact concrete specialization of the collision theorem; no decoder from only the retained diagonal covers every encoded matrix. |
| `diagonal_echo_tail_floor` | Theorem B; any supplied comparison through this pinching and a zero-preserving test map requires tail at least `1/4`, independently of positivity. |
| `coherent_echo_readout` | Appendix C minimal repair; exact readout `(1+a)/2` for every rational `a`. |
| `coherent_trace` | Additional local check; every matrix in that one-parameter family has trace one. |
| `coherent_quadratic_nonneg` | Additional local check; for `-1 ≤ a ≤ 1`, the quadratic form is nonnegative on every rational vector. |

`ReadoutBound` explicitly quantifies the declared readout family. The concrete `QubitMatrix` and matrix definitions are executable rational data; no unknown acceptance probability is supplied to construct them.

## Comparison and unresolved bridges

The generic contraction premise is not a formal proof of complete positivity, trace-distance contraction, or a physical quantum channel. The concrete arithmetic identities match the manuscript's encoded Hadamard map, but this file alone does not prove refinement of the JSON source parser, its full Clifford+T interpreter, or the frozen Python evaluator. Nonnegative quadratic form on rational vectors is the theorem actually checked; it is not silently renamed a formal complex-Hilbert-space density-matrix theorem.

The collision theorem limits this compression only. It proves neither a classical running-time lower bound nor failure of all source-dependent quotients. The one-parameter repair is exact for its specified family and does not bound the correlations required by arbitrary circuits. The claimed geometric profile correspondence and universal Weil-derived work bound remain separate obligations.

## Verification scope

- Lean elaboration and targeted module build: **PASS** for the stated source digest and pins.
- Local-declaration kernel replay with `leanchecker` relative to imported modules: **PASS**.
- Transitive theorem-axiom audit: **PASS**; the union is contained in `propext`, `Classical.choice`, and `Quot.sound`. No added axioms, `sorryAx`, or native-decision trust extensions occur.
- Fresh replay of all imported constants into an empty environment: **NOT_RUN** in this module-specific check; the coordinating issue may record a later aggregate check separately.
- Independent external verifier and independent published mathematical review: **NOT_RUN**.
- Full Python refinement and its bit-cost bound: **NOT_FORMALIZED** here; the original exact replay evidence remains a separate kind of evidence.

These statuses apply to the exact final source, not to every intermediate draft or to unrelated repository declarations. Operational logs and caches are not maintained in this source record.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
