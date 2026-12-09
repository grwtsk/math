# AxialQuadratic: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../AxialQuadratic.lean](../AxialQuadratic.lean). Source SHA-256: `c8617be372599b4367bd48a45dcee99fb460c8268e440ea0b372e9aa94164b03`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

The exact axial quadratic recurrence, squared-radius orbit reconstruction, its axis sensitivity, linear-isometric naturality, and equivalence with ordinary complex critical-orbit boundedness.

The state type is the ordinary product of a real coordinate and a real inner-product space. Its standard Lean product norm is a maximum norm, so all Hilbert-sum norm statements are represented explicitly by energy(x,v)=x^2+norm(v)^2. The algebraic results do not require completeness, separability, finite dimension, or a nonzero vector space. This strengthens the corresponding Hilbert-space algebraic assertions without changing their squared-energy meaning.

This module does not assert differentiability of a fractal boundary or an infinite-iteration limit. All-order orbit calculus is supplied separately by the project orbit-jet modules. The scalar profile keeps the vector factor b; deleting that factor would lose transverse directional information.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Analysis/InnerProductSpace/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/Basic.lean) — upstream authors: Zhouhang Zhou, Sébastien Gouëzel, Frédéric Dupuis; SHA-256 `37f344e714ecfc34dccb622577edc40e7ff388b53d2008e3c796128f1a46d9dd`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Complex/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Basic.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `36c55b3cf65b410972ed631abef1cb74c397327c8ccb30952dc5941c59c0d930`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Calculus/Deriv/Pow.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/Deriv/Pow.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `b2781c21c39de75badfc2a305a9f848c32329e384bb9e9f3ea220b3b41ce10ea`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Calculus/Deriv/Add.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/Deriv/Add.lean) — upstream authors: Gabriel Ebner, Sébastien Gouëzel, Yury Kudryashov, Anatole Dedecker; SHA-256 `0c337370d60b27ce270b4efb71ecf5c7a2a11ddf2cda2ad19ba1049d7174b47c`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

This module has no canonical local mathematical imports.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `c8617be372599b4367bd48a45dcee99fb460c8268e440ea0b372e9aa94164b03`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 15 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.AxialQuadratic`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [norm_real_smul_sq](norm_real_smul_sq.md)
- [quadratic_eq_bilinear](quadratic_eq_bilinear.md)
- [energy_nonneg](energy_nonneg.md)
- [energy_quadratic](energy_quadratic.md)
- [energy_bilinear_le](energy_bilinear_le.md)
- [profile_axis_hasDerivAt](profile_axis_hasDerivAt.md)
- [orbit_eq_profile](orbit_eq_profile.md)
- [energy_lift](energy_lift.md)
- [quadratic_lift](quadratic_lift.md)
- [orbit_lift](orbit_lift.md)
- [complexOrbit_eq_profile](complexOrbit_eq_profile.md)
- [energy_orbit_eq_complex_normSq](energy_orbit_eq_complex_normSq.md)
- [complexBounded_iff_norm_bounded](complexBounded_iff_norm_bounded.md)
- [energyBounded_iff_complexBounded](energyBounded_iff_complexBounded.md)
- [energyBounded_lift_iff](energyBounded_lift_iff.md)
