# Product observables: source and theorem correspondence

Local authorship: **grwtsk contributors**. OpenAI ChatGPT assistance in mathematical derivation, Lean implementation, and audit.

## Maintained purpose and source identity

The mathematical consumers are exact observable factor admission, complete scalar readout, ordered local-certificate replay, and representation selection after a failed one-site factorization. This file formalizes finite algebra that the product-observable implementation consumes. It also gives a two-site block representation that repairs the particular rank-two coverage example.

Local source: *Effective Weil comparison and controlled circuit profiles*, December 8, 2026, Appendix B, Sections 2–4 (product conversion, source-bound replay, canonical coordinate heights, and the coverage obstruction). The block repair below develops the manuscript's stated two-site alternative. These are project sources, not independently published theorems or imported external Lean proofs. Novelty is not asserted.

- Coordination: [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866).
- Initial repository revision: `fee3cf9fe6867a99118549e114f5a0938c092404`.
- Full packet SHA-256: `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
- Preserved original checkpoint SHA-256: `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
- Canonical source: [ProductObservable.lean](ProductObservable.lean).
- Lean source SHA-256: `1f3c7f616e6590d54691255e29032dc0bb39fc32f99866ac2f2ab16fa59b9310`.
- Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Analytical comparison

Over a field, fix a nonzero pivot `M a b`. The minor identities imply

\[
M_{ij}=M_{ib}(M_{aj}/M_{ab})
\]

for every pair of indices. Conversely an outer product satisfies every minor identity. The finite `factorAtPivot` checker tests the nonzero pivot and the complete finite family of minors, returns the explicit two factors on success, and returns failure on a nonzero minor. Completeness requires a nonzero pivot; a badly chosen zero pivot is not asserted to find every product.

Distributivity of a finite product of sums proves the full expanded coefficient/readout identity. With the diagonal Pauli weights `(1,0,0,±1)`, it yields the computational-basis product formula without omitting signed terms. When each factor has a unit pivot, the global pivot coefficient is `alpha` and changing one local label gives `alpha` times that factor's coefficient. Thus the local coefficient is a ratio of two actual global coefficients; this proves the structural identity used by the manuscript's separate height argument, not the height bound itself.

The ordered replay theorem is induction over the actual supplied list of semantic updates. Each successful local result must decode to the exact update of the previous decoded value. The theorem then equates the final decoded result with the complete ordered fold. It does not commute gates, reconstruct marginal states, or assume that the forward state is a product.

The matrix `ZI + YX` has a nonzero minor, so it fails one-site product admission. For `m` copies, the complete support is exactly the `2^m` choices of the two local labels, and every such unscaled coefficient is one. Keeping each two-site matrix as one block stores `16m` local coefficients. The same complete product-of-sums identity proves its exact readout, including arbitrary real global normalization. This repairs this representation example while leaving arbitrary block-width control open.

## Individual declaration correspondence

All theorem names below have the prefix `GRWTSK.QuantumComputation.ProductObservable`.

| Declaration | Exact source/consumer and hypothesis scope |
|---|---|
| `pivot_minors_iff` | Appendix B §2; any field, any index types, nonzero specified pivot; complete minor identities iff explicit reconstruction. |
| `product_has_pivot_minors` | Same section; an actual outer-product witness implies all minors, even with zero factors. |
| `hasProduct_iff_pivot_minors` | Same section; equivalence of product existence and the complete test at a nonzero pivot. |
| `factorAtPivot_sound` | Finite checker consumer; finite index types and decidable field equality; every accepted factor pair reproduces every entry. |
| `factorAtPivot_complete` | Same checker; a nonzero pivot and a product witness force successful production of the stated factors. |
| `factorAtPivot_failure_of_minor` | Hostile check; any exhibited nonzero minor forces failure, with no implicit truncation. |
| `expanded_readout_eq_product` | Appendix B complete readout; finite types and a commutative semiring; accounts for the entire coefficient tensor. |
| `local_pauli_readout` | Appendix B basis readout; commutative ring, exact diagonal Pauli weights `(1,0,0,±1)`. |
| `pauli_product_readout` | Same section; complete signed expansion equals the product of the local diagonal readouts on the supplied basis input. |
| `pivot_coefficient` | Appendix B arithmetic-height argument; unit local pivots make the global pivot coefficient equal to `alpha`. |
| `one_coordinate_coefficient` | Same argument; fixing all other pivots isolates one local factor. |
| `canonical_factor_ratio` | Same argument; nonzero `alpha`; local factor equals the ratio of two global coefficients. |
| `checkedRun_sound` | Appendix B exactness/replay argument; consumes each successful local semantic equality and proves exact ordered fold equality. |
| `rankTwoBlock_minor` | Appendix B coverage example; exact rational nonzero minor of the `ZI + YX` block. |
| `rankTwoBlock_not_product` | Same example; no one-site product factorization. |
| `rankTwoBlock_rejected` | Concrete specialization of checker failure, preserving the specified pivot. |
| `blockLabel_injective` | Support-count proof; the two local labels are distinct. |
| `blockWord_injective` | Support-count proof; different binary choices produce different expanded labels. |
| `blockWord_count` | Exact cardinality of indexed labels is `2^m`; no computational lower bound is asserted. |
| `rankTwoBlock_ne_zero_iff` | Exhaustive one-block support characterization, including every zero entry. |
| `blockCoefficient_at_word` | Every indexed unscaled global coefficient equals one. |
| `blockCoefficient_ne_zero_iff` | Complete two-way support characterization; no extra nonzero records outside the indexed words. |
| `blockCoefficient_support_count` | The actual nonzero coefficient support, not merely an injected subset, has cardinality `2^m`. |
| `block_product_readout` | Exact two-site block alternative suggested by the manuscript; all sixteen local entries are preserved. |
| `merge_readout` | Exact contraction agrees before and after merging two complete local factors into a block. |
| `rankTwoBlock_local_zero_readout` | The repaired block's all-zero-input scalar is exactly one before global normalization. |
| `rankTwoBlock_zero_readout` | For all lengths and rational normalization, the complete block-family contraction equals the retained normalization. |
| `rankTwoBlock_real_zero_readout` | Same equality for arbitrary real normalization, including the irrational factors in odd-length examples. |
| `block_representation_slots` | Exact number of local table slots is `16m`; global normalization, source, and replay data remain additional charged data. |

The executable definitions `factorAtPivot` and `checkedRun` do not install any oracle or new axiom. `HasProduct` is an existence predicate, whereas `factorAtPivot` supplies the explicit finite check and factor data. The support-count statements concern this representation, not arbitrary algorithms.

## Remaining obligations and negative coverage

The module does not prove a uniform upper bound on product/block width for arbitrary addressed circuits. It does not prove that all intermediate prefixes of an unreduced source retain a product observable: the manuscript family is defined at processed reverse boundaries after certified inverse cancellation.

The generic replay theorem consumes local semantic equality. Refinement of the Python JSON parser, every Clifford+T transfer implementation, canonical factor choice, interval rounding, certificate serialization, and complete bit-cost bound are separate obligations. In particular, these algebraic proofs alone do not certify the informal `O((N+b+2)^8)` implementation theorem. The canonical ratio identity is a component of that proof, not a replacement for integer-height and operation-count analysis.

The block repair covers the displayed tensor-product family. An actual all-source compiler into polynomially bounded blocks is still unproved. No theorem uses `H_Weil`, asserts geometric gate realization, or concludes `P=BQP`.

## Verification scope

- Exact Lean elaboration and targeted build: **PASS** at the stated pins and source digest.
- Local-declaration kernel replay with `leanchecker` relative to imports: **PASS** for all 29 theorems in the displayed source.
- Transitive theorem-axiom audit: **PASS** for all 29 theorems; the union is contained in `propext`, `Classical.choice`, and `Quot.sound`. No added axioms, `sorryAx`, or native-decision trust extensions occur.
- Fresh transitive replay into an empty environment: **NOT_RUN** in this module-specific check; an aggregate result can be recorded separately in the coordinating issue.
- Independent external verifier and independent published analytical review: **NOT_RUN**.
- Python implementation refinement and formal bit complexity: **NOT_FORMALIZED** here.

Intermediate draft errors were repaired; evidence applies only to the listed final source identity. Operational logs and mutable build artifacts remain outside maintained mathematical source.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
