# Weighted Hessian trace error bounds: source correspondence

Authors: grwtsk contributors.

## Exact source and mathematical consumer

The maintained file is [RadialWeightedTrace.lean](RadialWeightedTrace.lean), namespace `GRWTSK.Analysis.RadialWeightedTrace`.
Its exact Lean source SHA-256 is `2b6d29e731a22e1a1d4eeda8b0d4d2eb42cc05eb58beb018fdb081962b8b351e`. Its mathematical consumer is
quantitative passage from finite weighted Hessian readouts to an explicitly chosen infinite-dimensional second-order observable.

The local manuscript is *Radial differentiation across dimensions: Mandelbrot
lifts and four boundary theories*, edition 7 December 2026, Section 5.3, equation (5.3) and the approximation estimate, pages 11–12.
The supplied PDF SHA-256 is `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a private local source;
no public URL, external publication, or novelty claim is asserted. Personal
metadata are not reproduced; local source attribution follows the repository's
collective byline. The dependency is Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `4.34.1`.

## Primary analytical argument

A continuous bilinear form A has |A(e,e)|≤norm(A) on every unit vector. Multiplication by summable absolute weights gives a genuinely summable diagonal series. The triangle inequality for this series proves the weighted trace norm bound. Subtraction of two summable series proves the trace difference identity and its operator-norm Lipschitz estimate.

Splitting a summable series after N terms expresses the exact truncation remainder as a shifted infinite series. The absolute weight tail equals the total absolute weight minus its first N terms and therefore tends to zero. Applying the same bilinear norm bound to the shifted series controls the truncation error. Adding and subtracting the full trace of a second Hessian separates the Hessian perturbation error from the truncation error. Supplied bounds on norm(B) and norm(A-B) yield precisely the spectral form of the report's two Hessian terms.

## Retained hypotheses, changes and unresolved scope

The source defines a weighted diagonal trace of an actual continuous bilinear form. It does not construct arbitrary trace-class operators or claim that a weight is canonical. Substituting A=D²_b U(a,b), B=D²_b U(a,P_N b), and the appropriate Hessian norm/Lipschitz bounds gives the stated application. The separate real-axis second derivative in the report must still be added; it is not silently included in the transverse trace. Unit directions and absolute summability remain hypotheses. No covariance-free infinite Laplacian is introduced.

## Individual declaration correspondence

All declaration names below have prefix `GRWTSK.Analysis.RadialWeightedTrace.`.
Each also has its own record under [RadialWeightedTrace.provenance/](RadialWeightedTrace.provenance/).
The exact statement and its ambient instances remain in the linked Lean source.

| Declaration | Exact report locator or proof method |
|---|---|
| `diagonal_norm_le` | Section 5.3 proof: apply the continuous bilinear operator bound twice on a unit vector. |
| `summable_weighted_diagonal` | Section 5.3: absolute-weight comparison proves actual series summability. |
| `weightedTrace_norm_le` | Section 5.3 trace estimate in explicit spectral form: triangle inequality and the diagonal bound. |
| `weightedTrace_sub` | Section 5.3: subtract two convergent weighted series. |
| `weightedTrace_lipschitz_bound` | Section 5.3: apply the trace norm bound to A-B. |
| `weightTail_nonneg` | The actual absolute-weight tail is nonnegative term by term. |
| `weightTail_eq_tsum_sub` | Section 5.3 truncation: exact sum splitting at N. |
| `weightTail_tendsto_zero` | Section 5.3: absolute summability gives a vanishing tail. |
| `weightedTrace_truncation_error` | Section 5.3: apply the bilinear bound to the actual shifted series. |
| `weightedTrace_approximation_error` | Section 5.3: triangle inequality separates trace truncation from Hessian perturbation. |
| `weightedTrace_hessian_error` | Section 5.3 final estimate: substitute explicit bounds on the second Hessian and its difference. |

## Pinned upstream sources and roles

- [InfiniteSum.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/InfiniteSum.lean): Sébastien Gouëzel, Heather Macbeth, Johannes Hölzl, Yury Kudryashov. SHA-256 `84c9f196d25f4c8790a4ecdb8ca47dd85a29430c69fd5f4bad45a8a6ee02f1ea`.
- [NatInt.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Algebra/InfiniteSum/NatInt.lean): Johannes Hölzl. SHA-256 `bb9cfc34434d5c37f0085ca0d64a01bfc4afed88bab0fe1961dc496f7a30e5c1`.
- [Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Operator/Basic.lean): Jan-David Salchow, Sébastien Gouëzel, Jean Lo. SHA-256 `548a0efc514e14f51df886f708e6693436c91692a73cfb814024c41ae7725138`.

Mathlib provides the cited foundational lemmas under its upstream authorship
and license. The local formalization combines them into the source statements
above; importing a lemma is not a new proof of its upstream theorem.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `2b6d29e731a22e1a1d4eeda8b0d4d2eb42cc05eb58beb018fdb081962b8b351e`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 11 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialWeightedTrace`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
