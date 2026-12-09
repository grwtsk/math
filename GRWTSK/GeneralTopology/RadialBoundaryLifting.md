# Recoverable topological boundary lifts: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialBoundaryLifting.lean](RadialBoundaryLifting.lean). Source SHA-256:
`2a2dee4df77882673c3a1d3ad122b780aa859ff8c490b7a9470b173f68d34f39`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Sections 2.1–2.3; Section 2.5 for the conditional universal-host transfer. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

A continuous left inverse proves injectivity and a topological embedding. Product-frontier membership follows from the exact frontier-of-product formula. Composition and recovery are explicit. The Hilbert-cube embedding is composed with a supplied host embedding; the host premise is retained. The affine displacement identity exhibits the change of center.

These statements establish recoverability, product boundary carriers, and the affine center obstruction. They do not instantiate the supplied host as a Mandelbrot boundary, construct a cardioid recovery arc, or assert preservation of the ambient Euler field. The companion RadialHilbertSphere file supplies a separate actual spherical host; its hypotheses are not silently imported into the conditional theorem here.

Exact recovery is weaker than radial differential invariance: a nonzero pin has displacement (x,0) about (0,b), whereas its origin-centered position is (x,b). This distinction is proved by the two pinned-displacement lemmas.

Definitions and interfaces: `SplitContinuousMap`, `comp`, `pin`, `prodRight`.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.BoundaryLifting.SplitContinuousMap.recover_apply_encode` | [recover_apply_encode](RadialBoundaryLifting.provenance/SplitContinuousMap_recover_apply_encode.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.SplitContinuousMap.injective` | [injective](RadialBoundaryLifting.provenance/SplitContinuousMap_injective.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.SplitContinuousMap.isEmbedding` | [isEmbedding](RadialBoundaryLifting.provenance/SplitContinuousMap_isEmbedding.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.pin_mem_frontier_product` | [pin_mem_frontier_product](RadialBoundaryLifting.provenance/pin_mem_frontier_product.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.pin_mem_frontier_product_of_mem` | [pin_mem_frontier_product_of_mem](RadialBoundaryLifting.provenance/pin_mem_frontier_product_of_mem.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.pin_boundary_carrier` | [pin_boundary_carrier](RadialBoundaryLifting.provenance/pin_boundary_carrier.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.prodRight_boundary_carrier` | [prodRight_boundary_carrier](RadialBoundaryLifting.provenance/prodRight_boundary_carrier.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.zero_dimensional_seed_frontier` | [zero_dimensional_seed_frontier](RadialBoundaryLifting.provenance/zero_dimensional_seed_frontier.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.exists_embedding_of_boundary_host` | [exists_embedding_of_boundary_host](RadialBoundaryLifting.provenance/exists_embedding_of_boundary_host.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.pinned_displacement` | [pinned_displacement](RadialBoundaryLifting.provenance/pinned_displacement.md) |
| `GRWTSK.RadialDifferentiation.BoundaryLifting.pinned_displacement_ne_ambient` | [pinned_displacement_ne_ambient](RadialBoundaryLifting.provenance/pinned_displacement_ne_ambient.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `2a2dee4df77882673c3a1d3ad122b780aa859ff8c490b7a9470b173f68d34f39`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 11 declarations. The individual records preserve each exact axiom list; 2 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialBoundaryLifting`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Johannes Hölzl, Mario Carneiro, Patrick Massot, `Mathlib/Topology/Constructions/SumProd.lean`, `frontier_prod_eq`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Constructions/SumProd.lean>.
- Mathlib contributors, `Mathlib/Topology/Maps/Basic.lean`, `Function.LeftInverse.isEmbedding`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Maps/Basic.lean>.
- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/PiNat.lean`, `Metric.PiNatEmbed.exists_embedding_to_hilbert_cube`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean>.
