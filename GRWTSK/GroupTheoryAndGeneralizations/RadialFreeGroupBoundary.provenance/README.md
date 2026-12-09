# RadialFreeGroupBoundary: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../RadialFreeGroupBoundary.lean](../RadialFreeGroupBoundary.lean). Source SHA-256: `db2cdc94345eed64eea0843ae507096cea8fd9c4b86c4fb96bd5329efba2f7ee`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

The concrete q-generator signed alphabet, reduced infinite words, their nonempty compact perfect totally disconnected geometry for q>=2, and exact finite branching and typed prefix cardinalities.

Letters are Fin q times Bool, and inversion preserves the generator index while flipping the sign. The boundary is the actual no-adjacent-inverse subset of the product alphabet space. Typed finite prefixes store legal successive letters through dependent constructors, rather than a quotient or an opaque count. Their positive-length cardinality is 2q*(2q-1)^n at length n+1.

These declarations prove the stated symbolic model. Identification with ends of a separately defined Cayley graph, an abstract Gromov boundary, and a free-group boundary action remains a separate bridge. The perfectness theorem requires q>=2; at rank one the constant positive and negative rays give a two-point boundary instead. The actual cylinder probability law is supplied by the adjacent RadialFreeGroupBoundaryMeasure module.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Topology/MetricSpace/PiNat.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `a6d5b738f8217038bc1b2889f5fa0f0ea84b544dbc21761e90b35dcf8cd0d669`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/Perfect.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Perfect.lean) — upstream authors: Felix Weilacher; SHA-256 `40c4a61f6a8a9f923674520215130f4ffd77ba4f69fb8ee0ba5ed5d461637f7f`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/Connected/TotallyDisconnected.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Connected/TotallyDisconnected.lean) — upstream authors: Kenny Lau, Patrick Massot, Yury Kudryashov; SHA-256 `7eac4d645d77e3f6efb72d3c1cebcedc986e5878d6f4fc7c4c96717f67ae1d6c`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Data/Fintype/Card.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Fintype/Card.lean) — upstream authors: Mario Carneiro; SHA-256 `a77eb573a459ee525cfb4ac753dd05968ef2cc831d7549dc4e9036c7a90a1f00`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Data/Finset/Card.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Finset/Card.lean) — upstream authors: Leonardo de Moura, Jeremy Avigad; SHA-256 `64bcf8d1632513cb27a30c2cc151b544ace823bb88cf8ede997665f990c559b8`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Data/Bool/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Bool/Basic.lean) — upstream authors: Leonardo de Moura, Jeremy Avigad; SHA-256 `3ce3bd75ab40d3b03752e1f268dbb2ee1a3c9646de141ebabcad900c2a9df96c`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

- [GRWTSK.GroupTheoryAndGeneralizations.RadialBoundaryScale](../RadialBoundaryScale.lean) — exact current source SHA-256 `ada9190ca8eb13d5d601e7a6ca8219685bead9fee0ed5e27a7bc9a1705f19acb`; local attribution: grwtsk contributors.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `db2cdc94345eed64eea0843ae507096cea8fd9c4b86c4fb96bd5329efba2f7ee`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 18 declarations. The individual records preserve each exact axiom list; 3 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundary`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [inverseLetter_involutive](inverseLetter_involutive.md)
- [inverseLetter_ne_self](inverseLetter_ne_self.md)
- [card_letter](card_letter.md)
- [card_allowed_successors](card_allowed_successors.md)
- [exists_letter_avoiding_two](exists_letter_avoiding_two.md)
- [constant_mem_boundary](constant_mem_boundary.md)
- [boundary_nonempty](boundary_nonempty.md)
- [isClosed_boundary](isClosed_boundary.md)
- [isCompact_boundary](isCompact_boundary.md)
- [isTotallyDisconnected_boundary](isTotallyDisconnected_boundary.md)
- [replaceTail_mem_boundary](replaceTail_mem_boundary.md)
- [replaceTail_mem_cylinder](replaceTail_mem_cylinder.md)
- [exists_distinct_boundary_in_cylinder](exists_distinct_boundary_in_cylinder.md)
- [perfect_boundary](perfect_boundary.md)
- [boundary_cantor_properties](boundary_cantor_properties.md)
- [card_continuation](card_continuation.md)
- [card_prefix_zero](card_prefix_zero.md)
- [card_prefix_succ](card_prefix_succ.md)
