# RadialFreeGroupBoundaryMeasure: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../RadialFreeGroupBoundaryMeasure.lean](../RadialFreeGroupBoundaryMeasure.lean). Source SHA-256: `c8112b7e873a8ef0a8e83a1568b70906f1686bd3f2d705f89884bf56dc801fc0`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

An actual probability measure concentrated on the explicit reduced-word boundary, with exact mass 1/[2q*(2q-1)^n] for every reduced prefix cylinder of length n+1.

A finite equivalence enumerates each allowed-successor subtype. The decoder consumes a uniformly chosen initial letter and independent uniform successor indices. The pushforward law is defined on the full symbolic space and is proved to give the reduced-word subset mass one. The definition uses NeZero q and NeZero (2q-1); both hold for the report range q>=2. No transition probability or cylinder-mass formula is assumed as a hypothesis.

The cylinder formula is proved for reduced cylinders, using the actual decoder and product measure. The output is the conventional symbolic non-backtracking law, not an asserted identification with a measure on a separately defined Gromov boundary or Cayley-graph end space. This module does not prove action invariance, Hausdorff dimension, or an abstract uniqueness theorem for all alternate constructions. The cylinder law itself does not mention the chosen finite enumeration.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Data/Fintype/EquivFin.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Fintype/EquivFin.lean) — upstream authors: Mario Carneiro; SHA-256 `891fdb687fc067b1511701992301e28de0d4fd6ab53d74a96f51be39d5aa8f92`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Probability/Distributions/Uniform.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/Distributions/Uniform.lean) — upstream authors: Josha Dekker, Devon Tuma, Kexing Ying; SHA-256 `745c71d9a6a92b3174f92af3d546068516da7ecb622457cbd3c3b2f0bf8b1b91`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Probability/ProbabilityMassFunction/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/ProbabilityMassFunction/Basic.lean) — upstream authors: Johannes Hölzl, Devon Tuma; SHA-256 `c8bb4397cc2ba0a606029a2d251e8f625532da9fb577d8036ba1c0728fa90f84`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Probability/ProductMeasure.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/ProductMeasure.lean) — upstream authors: Etienne Marion; SHA-256 `eb819acda01942c788d813ac5eccf98fa16c60867dfd4295a6becd8828a7107c`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/MeasureTheory/MeasurableSpace/Constructions.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/MeasurableSpace/Constructions.lean) — upstream authors: Johannes Hölzl, Mario Carneiro; SHA-256 `29218ab53544ed4031079acfe91ce4880ccbc0b705fe6b1c0168be4c4c8ca416`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean) — upstream authors: Johannes Hölzl, Mario Carneiro; SHA-256 `054a34de6303b06fb714c4f8e583a92a3513a1ae95354e672404830c33ba3632`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Basic/ENNReal/Inv.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Basic/ENNReal/Inv.lean) — upstream authors: Johannes Hölzl, Yury Kudryashov; SHA-256 `024c956d19cb36cc510d615ca8737fc3bcc1e9c4e50e6ec67176c7aad18ba370`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

- [GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundary](../RadialFreeGroupBoundary.lean) — exact current source SHA-256 `db2cdc94345eed64eea0843ae507096cea8fd9c4b86c4fb96bd5329efba2f7ee`; local attribution: grwtsk contributors.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `c8112b7e873a8ef0a8e83a1568b70906f1686bd3f2d705f89884bf56dc801fc0`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 12 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundaryMeasure`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [decode_mem_boundary](decode_mem_boundary.md)
- [decode_encoded](decode_encoded.md)
- [measurable_decode_coordinate](measurable_decode_coordinate.md)
- [measurable_decode](measurable_decode.md)
- [decode_prefix_iff](decode_prefix_iff.md)
- [decode_preimage_cylinder](decode_preimage_cylinder.md)
- [inputMeasure_isProbabilityMeasure](inputMeasure_isProbabilityMeasure.md)
- [boundaryMeasure_isProbabilityMeasure](boundaryMeasure_isProbabilityMeasure.md)
- [boundaryMeasure_boundary](boundaryMeasure_boundary.md)
- [independent_steps_cylinder](independent_steps_cylinder.md)
- [boundaryMeasure_cylinder_succ](boundaryMeasure_cylinder_succ.md)
- [boundaryMeasure_cylinder_zero](boundaryMeasure_cylinder_zero.md)
