# RadialBoundaryDynamics: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../RadialBoundaryDynamics.lean](../RadialBoundaryDynamics.lean). Source SHA-256: `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

Exact classification of the parameters i and 12i/13, an explicit quadratic escape criterion, and a quantitative Newton trapping/convergence certificate near every cube root of unity.

Critical parameter dynamics starts at zero. Newton dynamics starts at the specified point and uses the rational expression (2z^3+1)/(3z^2), with all uses of denominator cancellation justified by explicit nonvanishing or the trapping-disk bound. Rational computations use proof-producing normalization, not numerical sampling.

The Newton theorems certify convergence of the stated starting points. They do not identify the common boundary of the three full basins, prove a rational-map Julia theorem, or certify points merely because a finite raster assigns them a color. The quadratic escape criterion is sufficient; finite nonescape is not used as a membership proof.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Analysis/Complex/Norm.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Norm.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `7f719d7b3ba3ba8b4667a8f79e7efd5d8fb4da2b82dcca011e64129113a63eba`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/SpecificLimits/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecificLimits/Basic.lean) — upstream authors: Sébastien Gouëzel, Johannes Hölzl, Yury Kudryashov, Patrick Massot; SHA-256 `99612bce858ecc7b474b279ac386b7b5955d303efff374518064d05db534831d`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Order/Filter/AtTopBot/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Order/Filter/AtTopBot/Basic.lean) — upstream authors: Johannes Hölzl, Jeremy Avigad, Yury Kudryashov, Patrick Massot; SHA-256 `6320c2e81caeea51c7a80593bea9723294e20acf2355d9a747685de6ba637b96`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

- [GRWTSK.DynamicalSystemsAndErgodicTheory.AxialQuadratic](../AxialQuadratic.lean) — exact current source SHA-256 `c8617be372599b4367bd48a45dcee99fb460c8268e440ea0b372e9aa94164b03`; local attribution: grwtsk contributors.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 14 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [imaginary_unit_orbit_states](imaginary_unit_orbit_states.md)
- [imaginary_unit_bounded](imaginary_unit_bounded.md)
- [rational_imaginary_seventh_escape](rational_imaginary_seventh_escape.md)
- [quadratic_norm_lower](quadratic_norm_lower.md)
- [escape_linear_growth](escape_linear_growth.md)
- [not_complexBounded_of_escape](not_complexBounded_of_escape.md)
- [rational_imaginary_not_bounded](rational_imaginary_not_bounded.md)
- [newton_error_identity](newton_error_identity.md)
- [newton_error_norm_contraction](newton_error_norm_contraction.md)
- [newton_geometric_bound](newton_geometric_bound.md)
- [newton_tendsto_one](newton_tendsto_one.md)
- [newton_rotation](newton_rotation.md)
- [newtonOrbit_rotation](newtonOrbit_rotation.md)
- [newton_tendsto_cube_root](newton_tendsto_cube_root.md)
