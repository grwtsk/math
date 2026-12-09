# `GRWTSK.RadialDifferentiation.BoundaryLifting.prodRight_boundary_carrier`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.BoundaryLifting.prodRight_boundary_carrier` in [RadialBoundaryLifting.lean](../RadialBoundaryLifting.lean).
- Exact Lean source SHA-256: `2a2dee4df77882673c3a1d3ad122b780aa859ff8c490b7a9470b173f68d34f39`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Sections 2.1–2.3; Section 2.5 for the conditional universal-host transfer.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
@GRWTSK.RadialDifferentiation.BoundaryLifting.prodRight_boundary_carrier : ∀ {A : Type u_1} {B : Type u_2}
  {C : Type u_3} [inst : TopologicalSpace A] [inst_1 : TopologicalSpace B] [inst_2 : TopologicalSpace C]
  (L : GRWTSK.RadialDifferentiation.BoundaryLifting.SplitContinuousMap B C) {s : Set A} {t : Set C},
  (∀ (b : B), L.encode b ∈ frontier t) →
    Topology.IsEmbedding L.prodRight.encode ∧ Set.MapsTo L.prodRight.encode (s ×ˢ Set.univ) (frontier (s ×ˢ t))
```

## Analytical correspondence and consumer

A continuous left inverse proves injectivity and a topological embedding. Product-frontier membership follows from the exact frontier-of-product formula. Composition and recovery are explicit. The Hilbert-cube embedding is composed with a supplied host embedding; the host premise is retained. The affine displacement identity exhibits the change of center.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialBoundaryLifting` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

These statements establish recoverability, product boundary carriers, and the affine center obstruction. They do not instantiate the supplied host as a Mandelbrot boundary, construct a cardioid recovery arc, or assert preservation of the ambient Euler field. The companion RadialHilbertSphere file supplies a separate actual spherical host; its hypotheses are not silently imported into the conditional theorem here.

Exact recovery is weaker than radial differential invariance: a nonzero pin has displacement (x,0) about (0,b), whereas its origin-centered position is (x,b). This distinction is proved by the two pinned-displacement lemmas.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Johannes Hölzl, Mario Carneiro, Patrick Massot, `Mathlib/Topology/Constructions/SumProd.lean`, `frontier_prod_eq`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Constructions/SumProd.lean>.
- Mathlib contributors, `Mathlib/Topology/Maps/Basic.lean`, `Function.LeftInverse.isEmbedding`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Maps/Basic.lean>.
- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/PiNat.lean`, `Metric.PiNatEmbed.exists_embedding_to_hilbert_cube`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `2a2dee4df77882673c3a1d3ad122b780aa859ff8c490b7a9470b173f68d34f39`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialBoundaryLifting`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
