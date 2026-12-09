# GRWTSK.Topology.RadialHilbertSphere.exists_embedding_to_energySphere

Authors: grwtsk contributors.

## Full elaborated declaration type

Source: [../RadialHilbertSphere.lean](../RadialHilbertSphere.lean); SHA-256 `58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Topology.RadialHilbertSphere.exists_embedding_to_energySphere`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
GRWTSK.Topology.RadialHilbertSphere.exists_embedding_to_energySphere : ∀ (X : Type u_1) [inst : MetricSpace X]
  [TopologicalSpace.SeparableSpace X], ∃ F, Topology.IsEmbedding F
```

Lean's pretty-printer suppresses the existential binder annotation in the
audit output above. The complete maintained source explicitly binds
`F : X → energySphere`. This annotation belongs to the same frozen statement;
it is not an additional hypothesis or a new conclusion.

Definitions occurring in this complete type are the actual functions, series,
sets, or Fréchet derivatives in the maintained source. No surrounding section
parameter is omitted from the displayed elaborated type.

## Individual source correspondence and analytic return

Source edition: *Radial differentiation across dimensions: Mandelbrot lifts
and four boundary theories*, 7 December 2026, Section 2.5 and equation (2.12).
Supplied PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.
Local attribution follows the collective repository byline.

**Exact method and correspondence:** Report Section 2.5, universality for every separable metric space; explicit cap composed with the pinned Mathlib `Metric.PiNatEmbed.exists_embedding_to_hilbert_cube`.

The mathematical consumer is the mathematical return to the local report described in the authored module correspondence. The complete primary
argument, representation choices, source comparison, counterexamples, retained
premises and unresolved bridges are in
[the authored module correspondence](../RadialHilbertSphere.md). Its individually named
row for this declaration is part of this record. This is a local direct
formalization or stated local consequence of the report, not a novelty claim
or a claim that cited foundational Lean results were reproved independently.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialHilbertSphere`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Pinned dependency correspondence

Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Exact upstream authors,
paths, source digests and mathematical roles are in the linked module record.
