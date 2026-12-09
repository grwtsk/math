# Recoverable boundary copies and transported analysis

Authors: grwtsk contributors.

## Exact source and consumer

Canonical source: [RadialBoundaryTransport.lean](RadialBoundaryTransport.lean), namespace
`GRWTSK.Topology.RadialBoundaryTransport`; SHA-256 `1528328a5a6b4a5c211e980caf69e3342d70f81e8b254284d6f51cc2e7130cb5`.
Local manuscript: *Radial differentiation across dimensions*, 7 December 2026,
Sections 2.5, 8.4 and 11. PDF SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public manuscript URL or
external publication is asserted. Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.

The mathematical consumer is the requested universal lifting channel interpreted
as lossless encoding on an actual boundary copy. This file returns the concrete
Mandelbrot-frontier embedding to continuous recovery, observables, operator
composition and integration. It does not replace an unproved differential
identity by an abstract certificate.

## Primary argument

A topological embedding is a homeomorphism onto its range. Apply that theorem
to the actual universal axial Mandelbrot boundary embedding, obtaining a subset
of that frontier homeomorphic to any separable metric source. Recovery is the
inverse homeomorphism on the subset.

For a homeomorphism h, encode f as f composed with h inverse and recover g as
g composed with h. The inverse identities prove both exact recovery statements.
Transport an operator T on source observables by the actual conjugation
encode composed with T composed with recover. Cancellation proves that its
action, compositions and every finite iterate commute with encoding. A
continuous observable remains continuous by composition. Proper operator domains
are transported explicitly as the set of encoded observables whose recovered
function lies in the original domain. The source proves exact domain membership
and conjugacy for an operator on that subtype, so no value outside its domain
is invented.

For Borel spaces the homeomorphism is a measurable embedding. Define the
transported measure to be the actual Measure.map h μ. Its measurable-set
formula, the proved integrability equivalence, and the Bochner change-of-variables identity prove exact preservation
of the original integrals. The latter theorem follows the totalized Bochner
integral convention also for nonintegrable functions; an application claiming
a finite classical integral must retain its integrability premise.

## Scope and source comparison

Recovery is continuous on the encoded copy. A continuous recovery map on the
whole ambient Hilbert space is neither constructed nor asserted. The existence
theorem requires a separable metric source; it does not include nonseparable
spaces in a separable universal host. Operator transport is exact conjugation:
an ambient radial operator is not identified with the transported operator,
and differentiability is not inferred from a homeomorphism. Likewise the
pushforward measure is a stated mathematical choice and does not become
ambient volume or harmonic measure merely because its support is encoded.
These distinctions are the substantive content of the report's transport
requirements, not hidden unproved premises.

## Individual correspondence

All declarations have prefix `GRWTSK.Topology.RadialBoundaryTransport.`.

| Declaration | Exact source method and analytic return |
|---|---|
| `exists_homeomorphic_boundary_copy` | Sections 2.5 and 11: the actual proved boundary embedding induces a homeomorphism onto its range, supplying continuous recovery exactly on that range. |
| `encodeObservable_apply` | Section 11: pullback through the inverse homeomorphism retains the original value at the encoded point. |
| `recover_encodeObservable` | Section 11: inverse homeomorphisms make recovery after encoding the identity on every source observable. |
| `encode_recoverObservable` | Section 11: encoding after recovery is the identity on every observable on the copy. |
| `transportOperator_encode` | Sections 8.4 and 11: conjugation carries the original operator action to the encoded observable. |
| `transportOperator_apply` | Section 11: the transported operator result has exactly the original source value. |
| `transportOperator_comp` | Section 11: operator conjugation preserves composition because recovery and encoding cancel. |
| `transportOperator_iterate` | Section 11: induction proves preservation of every finite operator iterate. |
| `continuous_encodeObservable` | Section 11: continuity of the source observable is preserved by composition with the inverse homeomorphism. |
| `transportMeasure_apply` | Sections 8.4 and 11: the actual pushforward measure evaluates measurable sets by their source preimages. |
| `integral_encodeObservable` | Sections 8.4 and 11: the measurable embedding change-of-variables theorem preserves the actual Bochner integral. |
| `encode_mem_transportDomain` | Section 11.2: the encoded observable belongs to the transported proper domain if and only if the original observable belongs to the original domain. |
| `transportPartialOperator_encode` | Section 11.2: exact operator conjugacy on a specified subtype domain, without assigning values outside that domain. |
| `transportPartialOperator_apply` | Section 11.2: the partial-domain operator retains its exact pointwise value at every encoded point. |
| `integrable_encodeObservable_iff` | Sections 8.4 and 11: a measurable homeomorphism preserves actual Bochner integrability, in both directions. |

The foundational maps use Mathlib `Topology.IsEmbedding.toHomeomorph` in
[Topology/Homeomorph/Lemmas.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Homeomorph/Lemmas.lean),
`Homeomorph.measurableEmbedding` in
[Constructions/BorelSpace/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Constructions/BorelSpace/Basic.lean),
and `MeasurableEmbedding.integral_map` in
[Integral/Bochner/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Integral/Bochner/Basic.lean).
Upstream authorship and licensing remain attached to those exact pinned
sources. These imports are foundational adaptations, not independent proofs
of the local manuscript.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `1528328a5a6b4a5c211e980caf69e3342d70f81e8b254284d6f51cc2e7130cb5`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 15 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialBoundaryTransport`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
