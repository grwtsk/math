# Finite traces and genuine Hilbert limits: source correspondence

Authors: grwtsk contributors.

## Exact source and mathematical consumer

The maintained file is [RadialLimits.lean](RadialLimits.lean), namespace `GRWTSK.Analysis.RadialLimits`.
Its exact Lean source SHA-256 is `d95110f03ca07a53d1f35ade41de5bc997f05e7add1e61a2682d68fdf7c5776a`. Its mathematical consumer is
the finite-dimensional and infinite-dimensional meanings of complete radial differentiation, including the actual Hessian of a squared-radius observable.

The local manuscript is *Radial differentiation across dimensions: Mandelbrot
lifts and four boundary theories*, edition 7 December 2026, Sections 5.1–5.3 and Appendix A, pages 10–12 and the derivative audit.
The supplied PDF SHA-256 is `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a private local source;
no public URL, external publication, or novelty claim is asserted. Personal
metadata are not reproduced; local source attribution follows the repository's
collective byline. The dependency is Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `4.34.1`.

## Primary analytical argument

The transverse Hessian is the explicit bilinear expression 2*s1*inner(h,k)+4*s2*inner(b,h)*inner(b,k). Unit diagonal evaluation and finite Parseval give its complete finite orthonormal trace. The dimension factor comes from the constant diagonal term, not from a substitution of infinity for a natural number. For countably many specified unit directions, Cauchy–Schwarz bounds the rank-one term by norm(b)^2. Absolutely summable weights therefore make the actual diagonal series summable, and linearity of summation proves the weighted formula. The actual nested Fréchet derivative is connected to this expression using RadialCalculus, so the trace calculation returns to the original smooth observable.

The infinite-dimensional space is actual real ℓ². A continuous functional must be bounded on its unit coordinate vectors. Requiring values n+1 contradicts that bound, proving that compatible finite-coordinate formulae need not extend continuously. The finite projections are sums of actual continuous coordinate operators. The Hilbert series theorem gives strong convergence on every vector. Pointwise coordinate domination bounds the complementary projection norm by one, and the next coordinate unit vector gives the reverse bound. Hence the error is exactly one for every finite projection. Multiplication by two gives the squared-norm Hessian error exactly two.

These are distinct checks on different implications: summable diagonal traces converge, while unweighted squared-norm traces diverge; strong projection convergence holds, while operator-norm convergence fails. They do not establish independent proofs of all report claims.

## Retained hypotheses, changes and unresolved scope

The weights and directions are explicit. They need not form an orthonormal basis for the summability theorem; the finite trace theorem does require a full orthonormal basis. Identifying the infinite diagonal expression with an arbitrary trace-class operator requires a supplied spectral representation; no general spectral theorem is asserted here. The later RadialWeightedTrace module proves actual tail and Hessian perturbation estimates. All differentiation statements concern ambient smooth observables, not the indicator or a classical normal of the Mandelbrot boundary. No finite-coordinate regularity is promoted to infinite-dimensional continuity.

## Individual declaration correspondence

All declaration names below have prefix `GRWTSK.Analysis.RadialLimits.`.
Each also has its own record under [RadialLimits.provenance/](RadialLimits.provenance/).
The exact statement and its ambient instances remain in the linked Lean source.

| Declaration | Exact report locator or proof method |
|---|---|
| `radialHessian_unit_diagonal` | Section 3.3/5.2: evaluate the explicit Hessian on a unit vector, using inner(e,e)=1. |
| `finite_radialHessian_trace` | Section 5.2: sum the diagonal formula over a complete finite orthonormal basis and use Parseval. |
| `squaredNorm_hessian_diagonal` | Section 5.2: specialize the actual radial bilinear form to squared norm. |
| `squaredNorm_finite_trace` | Section 5.2: sum the constant diagonal value two over a finite basis. |
| `squaredNorm_trace_tendsto_atTop` | Section 5.2: the finite traces 2*n tend to positive infinity. |
| `inner_sq_le_of_norm_one` | Section 5.3 proof: Cauchy–Schwarz gives the uniform rank-one diagonal bound. |
| `summable_weighted_inner_sq` | Section 5.3: compare each weighted rank-one diagonal with the summable absolute weights. |
| `summable_weighted_radialHessian` | Section 5.3: sum the constant and rank-one diagonal contributions. |
| `weightedRadialTrace_eq` | Equation (5.3), spectral diagonal version: linearity of two proved summable series. |
| `weightedRadialTrace_axis` | Equation (5.3) at zero transverse coordinate: the rank-one term vanishes. |
| `hasSum_dyadicWeight` | Section 5.3 concrete covariance: the positive weights 2^(-n-1) sum to one. |
| `dyadicWeight_pos` | Section 5.3: every specified geometric spectral weight is strictly positive. |
| `squaredNorm_dyadic_trace` | Section 5.3: squared-norm Hessian has weighted trace two. |
| `norm_coordinateUnit` | Sections 5.1–5.2: the explicit single-coordinate ℓ² vectors have norm one. |
| `no_continuous_linear_extension_of_growing_coordinates` | Section 5.1 obstruction: operator boundedness contradicts the growing coordinate values n+1. |
| `coordinateProjection_apply` | Section 5.1: evaluate the finite sum of actual coordinate continuous linear maps. |
| `coordinateProjection_apply_coordinate` | Section 5.1: the projection keeps exactly the first N coordinates. |
| `coordinateProjection_tendsto` | Section 5.1: lp.hasSum_single proves strong convergence of these projections. |
| `coordinateProjection_unit_next` | Section 5.2: the next unit vector is killed by the finite projection. |
| `one_le_coordinateProjection_operator_error` | Section 5.2: that unit vector witnesses operator error at least one. |
| `coordinateProjection_operator_error_le_one` | Section 5.2: coordinatewise norm domination gives error at most one. |
| `coordinateProjection_operator_error_eq_one` | Section 5.2: combine the two exact bounds; strong convergence is not operator-norm convergence. |
| `two_le_squaredNorm_hessian_projection_error` | Section 5.2: scale the complementary projection by the squared-norm Hessian factor two. |
| `squaredNorm_hessian_projection_error_eq_two` | Section 5.2: the Hessian compression error is exactly two. |
| `actual_transverse_hessian_eq_radialHessian` | Return to equations (3.10)/(5.3): instantiate the proved C² Fréchet Hessian formula. |
| `actual_finite_transverse_trace` | Return to the actual smooth observable: sum its real Fréchet Hessian in a finite full basis. |
| `actual_weighted_transverse_trace` | Return to the actual smooth observable: sum its actual Fréchet Hessian against the explicit weights. |

## Pinned upstream sources and roles

- [PiL2.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/PiL2.lean): Joseph Myers, Sébastien Gouëzel, Heather Macbeth. SHA-256 `e721db719dcfdaa8b26fca4dded8b6b7b47206e46fe600294aa2fed1ad130036`.
- [l2Space.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/l2Space.lean): Heather Macbeth. SHA-256 `966298cee79055f1b18d0f073bfd3b0b5d9275cdf2d7a52ee50a8a1d7be8cf33`.
- [InfiniteSum.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/InfiniteSum.lean): Sébastien Gouëzel, Heather Macbeth, Johannes Hölzl, Yury Kudryashov. SHA-256 `84c9f196d25f4c8790a4ecdb8ca47dd85a29430c69fd5f4bad45a8a6ee02f1ea`.
- [Normed.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecificLimits/Normed.lean): Anatole Dedecker, Sébastien Gouëzel, Yury Kudryashov, Dylan MacKenzie, Patrick Massot. SHA-256 `281b0bb77fdc58f9c98d50cc626303bf30d7302c48d3ae8522d071ad07d40480`.

Mathlib provides the cited foundational lemmas under its upstream authorship
and license. The local formalization combines them into the source statements
above; importing a lemma is not a new proof of its upstream theorem.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `d95110f03ca07a53d1f35ade41de5bc997f05e7add1e61a2682d68fdf7c5776a`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 27 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialLimits`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
