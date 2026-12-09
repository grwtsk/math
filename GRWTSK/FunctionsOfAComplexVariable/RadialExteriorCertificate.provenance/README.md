# RadialExteriorCertificate: source correspondence

Local attribution: grwtsk contributors.

## Source identity

The private supplied report is *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition **7 December 2026**. The exact original PDF has SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`; the inspected page-marked text extraction has SHA-256 `34601b165c3d6a6ab9ff56fb23809a5d01fe26d683624f3e78e11ce88c65b876`. There is no public report URL and no public copy is asserted. The source digests identify the original supplied edition, not a redacted republication. Personal report metadata is not reproduced in maintained source.

Canonical Lean source: [../RadialExteriorCertificate.lean](../RadialExteriorCertificate.lean). Source SHA-256: `bdd9d7a7f8b4df4fd92a45283f7ca8512ec4c298e9c4ab66f4f4e9132bd2d822`. The starting repository main revision was `5f60a88fde24ff9e9b64b65178dc7780007c8f18`. Lean: `leanprover/lean4:v4.34.1` (commit `5045d0056413266e57c625dcd7c365b10e377c52`). Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source-local records below preserve individual report/declaration correspondences; imports do not establish a formalization of an unseen external paper.

## Mathematical consumer and representation

Absolute convergence and an exact norm bound for the actual principal-log orbit tail, an exact finite remainder identity, and every-order complex derivative bounds derived from a uniform finite escape test on a closed parameter disk.

The factor 2^(1-N) is represented as 2*(1/2)^N to avoid natural-number subtraction. The index j>=N is represented by j=N+k. The geometric-series and Cauchy bounds have exactly the report constant eta/(1-eta). The final theorem assumes sigma>0, R>=2, 2C<=R^2 and bounds on every point of the closed disk. It derives holomorphy and continuity rather than assuming them; a separate analytic neighborhood hypothesis is unnecessary for this stated Cauchy application.

This proves the concrete logarithmic series and its derivatives. Identification with a normalized Green function or a Böttcher coordinate, and the associated telescoping/branch normalization, are not proved or asserted here. A pointwise escape test cannot replace the uniform disk hypotheses. The radius must be positive, and no uniform boundary derivative bound is inferred as the disk radius shrinks.

## Totalized expressions and classical domain

The pointwise ratio-only lemmas `logTailTerm_norm_le`, `logTail_summable`,
`logTail_norm_le`, `logTail_sub_partialSum`, and `logTail_remainder_norm_le`
use Lean's totalized division. Their ratio premise does not by itself exclude
`complexOrbit c (N + k) = 0`: for example, `c = 0`, `N = 0`, and `η = 0`
satisfy the premise because the totalized quotients are zero. These are valid
statements about the defined expressions. Interpreting them as the classical
orbit-logarithm tail additionally requires every denominator iterate to be
nonzero. The uniform closed-disk theorems supply this condition from `R ≥ 2`
and the persistent orbit lower bound; `logTailTerm_differentiableAt` also retains
its explicit nonzero-iterate hypothesis. Thus the final holomorphy and Cauchy
bounds do not rely on a value assigned to division by zero.

## Pinned upstream inputs

The public authors below are the authors credited in the pinned upstream source headers. Reusing these existing results is an adaptation/dependency, not a claim of an independent proof or new paper theorem.

- [Mathlib/Analysis/SpecialFunctions/Complex/LogBounds.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Complex/LogBounds.lean) — upstream authors: Michael Stoll; SHA-256 `5555dbaa4313f7590501bc8b6ea0d0a387de82ae40d9aa235e9c58ba0472cc85`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/SpecialFunctions/Complex/LogDeriv.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Complex/LogDeriv.lean) — upstream authors: Chris Hughes, Abhimanyu Pallavi Sudhir, Jean Lo, Calle Sönne, Benjamin Davidson; SHA-256 `7a7c358ba10a903bf52fa81d83e08eb637e546f3886af13a2dc9190110892f28`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Complex/LocallyUniformLimit.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/LocallyUniformLimit.lean) — upstream authors: Vincent Beffara; SHA-256 `6a45962a3a35c3669ff355ee5d7cad55eb545f96b4fd53ebb688491881ac372c`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Complex/Liouville.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Liouville.lean) — upstream authors: Yury Kudryashov; SHA-256 `b89f71000f1a70d3813d3a954b2aa2f415c2c1bbe2a456e3f65938b99fe5609c`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Normed/Group/InfiniteSum.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/InfiniteSum.lean) — upstream authors: Sébastien Gouëzel, Heather Macbeth, Johannes Hölzl, Yury Kudryashov; SHA-256 `84c9f196d25f4c8790a4ecdb8ca47dd85a29430c69fd5f4bad45a8a6ee02f1ea`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/Normed/Group/FunctionSeries.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/FunctionSeries.lean) — upstream authors: Sébastien Gouëzel; SHA-256 `7852e142cb21d54b365d84ed4e1e2607a041242981cb96510b10f61b30aab5ac`; Apache-2.0, with the upstream notices retained in the dependency.
- [Mathlib/Analysis/SpecificLimits/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecificLimits/Basic.lean) — upstream authors: Sébastien Gouëzel, Johannes Hölzl, Yury Kudryashov, Patrick Massot; SHA-256 `99612bce858ecc7b474b279ac386b7b5955d303efff374518064d05db534831d`; Apache-2.0, with the upstream notices retained in the dependency.

## Canonical local mathematical inputs

- [GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics](../../DynamicalSystemsAndErgodicTheory/RadialBoundaryDynamics.lean) — exact current source SHA-256 `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`; local attribution: grwtsk contributors.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `bdd9d7a7f8b4df4fd92a45283f7ca8512ec4c298e9c4ab66f4f4e9132bd2d822`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 13 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionsOfAComplexVariable.RadialExteriorCertificate`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Individual correspondences

- [complexOrbit_differentiable](complexOrbit_differentiable.md)
- [orbit_norm_persistent](orbit_norm_persistent.md)
- [orbit_ratio_norm_le](orbit_ratio_norm_le.md)
- [escape_ratio_range](escape_ratio_range.md)
- [norm_log_one_add_le_ratio](norm_log_one_add_le_ratio.md)
- [logTailTerm_norm_le](logTailTerm_norm_le.md)
- [logTail_summable](logTail_summable.md)
- [logTail_norm_le](logTail_norm_le.md)
- [logTail_sub_partialSum](logTail_sub_partialSum.md)
- [logTail_remainder_norm_le](logTail_remainder_norm_le.md)
- [logTailTerm_differentiableAt](logTailTerm_differentiableAt.md)
- [logTail_diffContOnCl](logTail_diffContOnCl.md)
- [logTail_iteratedDeriv_norm_le](logTail_iteratedDeriv_norm_le.md)
