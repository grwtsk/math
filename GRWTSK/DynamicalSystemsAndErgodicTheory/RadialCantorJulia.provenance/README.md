# RadialCantorJulia: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../RadialCantorJulia.lean](../RadialCantorJulia.lean). Source SHA-256: `3322828fabc6b4887d0a9da463f1880e7e008494783ad507cbf461668f51d5d3`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

For the fixed map z squared minus three, exact inverse branches and contractions, classification of every bounded complex orbit by real interval survival, divergence of every other orbit, and identification of the actual escape-basin frontier with the nonempty compact bounded set.

The fixed-map orbit starts at the arbitrary initial point z; it is distinct from the parameter critical-orbit recurrence. BoundedOrbit is an existential uniform norm bound; escapeBasin is actual convergence of orbit norms to infinity. The frontier and interior are taken in the ambient complex plane.

Perfectness and total disconnectedness are supplied separately by the adjacent RadialCantorTopology module; they are not inferred from this file name or from compactness and empty complex interior alone. An explicit homeomorphism with binary Cantor space and a symbolic shift conjugacy remain unproved. The abstract Julia set defined by normal families is not introduced; the proved basin-frontier and boundedness sets are exact concrete objects.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Analysis/SpecialFunctions/Sqrt.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Sqrt.lean) — upstream authors: Yury Kudryashov; SHA-256 `38c916b763ade8ed7174488bad31aee40735d03877a1bf9e540c1cf0107ec1ab`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Complex/Norm.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Norm.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `7f719d7b3ba3ba8b4667a8f79e7efd5d8fb4da2b82dcca011e64129113a63eba`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Order/Filter/AtTopBot/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Order/Filter/AtTopBot/Basic.lean) — upstream authors: Johannes Hölzl, Jeremy Avigad, Yury Kudryashov, Patrick Massot; SHA-256 `6320c2e81caeea51c7a80593bea9723294e20acf2355d9a747685de6ba637b96`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Basic.lean) — upstream authors: Johannes Hölzl, Mario Carneiro, Jeremy Avigad; SHA-256 `7ed5bc70e1b1afb811bb65e61f8820b334408d9a92c656efd74dcb79f9169f99`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/Closure.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Closure.lean) — upstream authors: Johannes Hölzl, Mario Carneiro, Jeremy Avigad; SHA-256 `d4e49fd0b092d34d5db79261bfc58b69ad3383a113ff2a0f54c0912a8b9afb5c`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Topology/MetricSpace/ProperSpace.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/ProperSpace.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `fd2754c20d5709e40b04584270a90bbf117d5a8c2726c9a7005b7ef47a5dc38c`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

- [GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics](../RadialBoundaryDynamics.lean) — exact current source SHA-256 `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`; local attribution: grwtsk contributors.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3322828fabc6b4887d0a9da463f1880e7e008494783ad507cbf461668f51d5d3`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 44 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorJulia`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [beta_sq](beta_sq.md)
- [beta_gt_two](beta_gt_two.md)
- [beta_lt_five_halves](beta_lt_five_halves.md)
- [beta_nonneg](beta_nonneg.md)
- [alpha_sq](alpha_sq.md)
- [alpha_nonneg](alpha_nonneg.md)
- [alpha_gt_half](alpha_gt_half.md)
- [alpha_le_beta](alpha_le_beta.md)
- [real_preimage_interval](real_preimage_interval.md)
- [positiveBranch_sq](positiveBranch_sq.md)
- [positiveBranch_mem](positiveBranch_mem.md)
- [negativeBranch_mem](negativeBranch_mem.md)
- [positiveBranch_right_inverse](positiveBranch_right_inverse.md)
- [negativeBranch_right_inverse](negativeBranch_right_inverse.md)
- [positiveBranch_lipschitz](positiveBranch_lipschitz.md)
- [negativeBranch_lipschitz](negativeBranch_lipschitz.md)
- [inverse_branch_contraction_constant](inverse_branch_contraction_constant.md)
- [orbit_ofReal](orbit_ofReal.md)
- [norm_step_lower](norm_step_lower.md)
- [real_expansion](real_expansion.md)
- [norm_escape_growth](norm_escape_growth.md)
- [norm_le_beta_of_bounded](norm_le_beta_of_bounded.md)
- [bounded_iff_norm_le_beta](bounded_iff_norm_le_beta.md)
- [tendsto_norm_atTop_of_escape](tendsto_norm_atTop_of_escape.md)
- [tendsto_norm_atTop_of_not_bounded](tendsto_norm_atTop_of_not_bounded.md)
- [abs_re_lower_of_bounded](abs_re_lower_of_bounded.md)
- [abs_im_expansion_of_bounded](abs_im_expansion_of_bounded.md)
- [initial_zero_of_bounded_expansion](initial_zero_of_bounded_expansion.md)
- [im_eq_zero_of_bounded](im_eq_zero_of_bounded.md)
- [bounded_iff_real_survivor](bounded_iff_real_survivor.md)
- [orbit_continuous](orbit_continuous.md)
- [filledSet_eq_iInter](filledSet_eq_iInter.md)
- [isClosed_filledSet](isClosed_filledSet.md)
- [isCompact_filledSet](isCompact_filledSet.md)
- [filledSet_subset_real](filledSet_subset_real.md)
- [interior_filledSet](interior_filledSet.md)
- [escapeBasin_eq_compl](escapeBasin_eq_compl.md)
- [isOpen_escapeBasin](isOpen_escapeBasin.md)
- [frontier_filledSet](frontier_filledSet.md)
- [frontier_escapeBasin](frontier_escapeBasin.md)
- [mem_frontier_escapeBasin_iff](mem_frontier_escapeBasin_iff.md)
- [orbit_beta](orbit_beta.md)
- [beta_mem_filledSet](beta_mem_filledSet.md)
- [filledSet_nonempty](filledSet_nonempty.md)
