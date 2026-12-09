# RadialCantorTopology: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../RadialCantorTopology.lean](../RadialCantorTopology.lean). Source SHA-256: `e42aa5ab71fcced9a2293db12b383cb2974ea66ad8eb33853b0c2b757280f895`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

Proof that the actual bounded set, already identified with the escape-basin frontier for z squared minus three, is nonempty, compact, perfect and totally disconnected.

RealSurvivor is the exact infinite interval-survival predicate. A sign-selected inverse branch reconstructs the reference point and contracts distance by 1/(2 alpha)<1. The proof of perfectness constructs distinct survivors at every prescribed scale. Total disconnectedness is proved separately using preconnected real orbit images and expansion of pairwise differences.

The final theorems assert the four displayed concrete Cantor properties. An explicit homeomorphism to binary sequence space and a conjugacy with the shift map are not constructed. The proof uses the actual escape-basin and bounded-set definitions from RadialCantorJulia, and does not invoke an unproved abstract rational-dynamics or normal-family Julia theorem. No general Newton full-basin boundary claim is transferred from this quadratic example.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Topology/Perfect.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Perfect.lean) — upstream authors: Felix Weilacher; SHA-256 `40c4a61f6a8a9f923674520215130f4ffd77ba4f69fb8ee0ba5ed5d461637f7f`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/Connected/TotallyDisconnected.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Connected/TotallyDisconnected.lean) — upstream authors: Kenny Lau, Patrick Massot, Yury Kudryashov; SHA-256 `7eac4d645d77e3f6efb72d3c1cebcedc986e5878d6f4fc7c4c96717f67ae1d6c`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/Order/IntermediateValue.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Order/IntermediateValue.lean) — upstream authors: Yury Kudryashov, Alistair Tucker, Wen Yang; SHA-256 `786525c2a6ff8f69c77a2e49049d3f89901d0bd08482adaa28581c154a39687f`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/SpecificLimits/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecificLimits/Basic.lean) — upstream authors: Sébastien Gouëzel, Johannes Hölzl, Yury Kudryashov, Patrick Massot; SHA-256 `99612bce858ecc7b474b279ac386b7b5955d303efff374518064d05db534831d`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Real/Sqrt.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Real/Sqrt.lean) — upstream authors: Mario Carneiro, Floris van Doorn, Yury Kudryashov; SHA-256 `f4e96c735ead60a8983bcf8eb6e38dfd05d8102c3f741094f73639858605bb6a`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

- [GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorJulia](../RadialCantorJulia.lean) — exact current source SHA-256 `3322828fabc6b4887d0a9da463f1880e7e008494783ad507cbf461668f51d5d3`; local attribution: grwtsk contributors.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `e42aa5ab71fcced9a2293db12b383cb2974ea66ad8eb33853b0c2b757280f895`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 21 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorTopology`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [realSurvivor_iff_filledSet](realSurvivor_iff_filledSet.md)
- [realSurvivor_mem_interval](realSurvivor_mem_interval.md)
- [realOrbit_succ_start](realOrbit_succ_start.md)
- [realSurvivor_forward](realSurvivor_forward.md)
- [realSurvivor_of_step](realSurvivor_of_step.md)
- [branchAt_mem_interval](branchAt_mem_interval.md)
- [branchAt_right_inverse](branchAt_right_inverse.md)
- [branchAt_left_inverse](branchAt_left_inverse.md)
- [branchAt_lipschitz](branchAt_lipschitz.md)
- [branchAt_survivor](branchAt_survivor.md)
- [realSurvivor_beta](realSurvivor_beta.md)
- [realSurvivor_neg_beta](realSurvivor_neg_beta.md)
- [exists_distinct_near_survivor](exists_distinct_near_survivor.md)
- [exists_distinct_filledSet_dist_lt](exists_distinct_filledSet_dist_lt.md)
- [perfect_filledSet](perfect_filledSet.md)
- [abs_add_lower_of_preconnected](abs_add_lower_of_preconnected.md)
- [orbit_im_zero_of_bounded](orbit_im_zero_of_bounded.md)
- [orbit_re_succ_of_bounded](orbit_re_succ_of_bounded.md)
- [isTotallyDisconnected_filledSet](isTotallyDisconnected_filledSet.md)
- [filledSet_cantor_properties](filledSet_cantor_properties.md)
- [escape_frontier_cantor_properties](escape_frontier_cantor_properties.md)
