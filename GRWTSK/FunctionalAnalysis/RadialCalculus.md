# Squared-radius calculus: source and theorem correspondence

Authors: grwtsk contributors.

## Source identity and mathematical consumer

The maintained source is [RadialCalculus.lean](RadialCalculus.lean), namespace
`GRWTSK.Analysis.RadialCalculus`. Its mathematical consumers are smooth radial
observables of the axial Mandelbrot iteration, exact transport of their jets,
and the identification of the actual transverse Hessian used in finite and
weighted trace statements. This is mathematical source, not an operational
proof-admission artifact.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Theorem 3.1 and Sections 3.3--3.4, 4.4, 5.1 and 11. Its supplied
PDF has SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
The report is a local source, not a claimed external publication or novelty
certificate. The exact Lean source checked on 9 December 2026 has SHA-256
`a45eaf2ddb75cbe2f70770bad9a7a1c136ce6747ba5dd826f6539be71ceb4366`.

## Primary argument and retained hypotheses

Let `H` be an arbitrary real inner product space. The coordinate map is
`S(a,b) = (a, ‖b‖²)`, and `radialLift φ = φ ∘ S`. The squared norm is a bounded
quadratic form. Its differential is `2 ⟪b,h⟫`, and differentiation once more
gives `2 ⟪h,k⟫`. Product and chain rules give the displayed first and second
derivatives. Composition with the smooth map `S` preserves every available
finite regularity order, infinite smoothness, and analyticity.

The higher chain rule is represented by the actual Mathlib `ftaylorSeries`
composition, and is available under local `ContDiffAt` hypotheses. All-order
transport follows from `S(a,Jb)=S(a,b)` and the iterated chain rule for a
continuous linear map. At the axis, reflection `b ↦ -b` fixes the base point.
Multilinearity changes an odd transverse jet by a factor of `-1`, so it vanishes.
This supplies a separate symmetry argument for the odd-axis assertion rather
than inferring it from an unchecked pairing expansion.

The full scalar transverse Hessian is proved to be
`2*s1*⟪h,k⟫ + 4*s2*⟪b,h⟫*⟪b,k⟫`, with `s1` and `s2` defined by actual first
and second derivatives of the profile. The `ContDiff ℝ 2` versions obtain all
derivative existence premises from regularity. The general second-derivative
version states its differentiability premises explicitly.

No finite-dimensionality or completeness assumption is imposed on `H`.
`ℝ × H` uses Lean's maximum product norm, and the squared Hilbert energy is
written explicitly; the source never identifies those two norms. The scalar
profile can take values in any real normed space. The derivative-left-inverse
results apply to arbitrary real normed spaces and explicitly require both maps
to be differentiable.

## Individual declaration correspondence

Every declaration below has the prefix `GRWTSK.Analysis.RadialCalculus.`.
The definitions `squaredRadialData`, `radialLift`, `squaredRadialDataDeriv`,
`squaredRadialDataSecond`, and `dimensionInclusion` expose the mathematical
objects used by the theorems rather than hiding them in proposition wrappers.

| Declaration | Exact source/method and admitted statement |
|---|---|
| `squaredRadialDataDeriv_apply` | Report Section 3.4; evaluation of the explicit first differential. |
| `hasFDerivAt_squaredRadialData` | Report Section 3.4; Mathlib `HasFDerivAt.norm_sq` and `HasFDerivAt.prodMk`. |
| `fderiv_squaredRadialData` | First differential identified with Mathlib's actual `fderiv`. |
| `contDiff_squaredRadialData` | Report Theorem 3.1; Mathlib `ContDiff.norm_sq` and product regularity, every order. |
| `analyticAt_squaredRadialData` | Local consequence of analytic-order regularity of the same quadratic map. |
| `contDiff_radialLift` | Report Theorem 3.1, global `ContDiff` specialization by composition. |
| `contDiffAt_radialLift` | Report Theorem 3.1, local `ContDiffAt` version. |
| `iteratedFDeriv_radialLift_at` | Report Theorem 3.1, actual all-order local Taylor-composition chain rule. |
| `iteratedFDeriv_radialLift` | Global-hypothesis form of the preceding all-order chain rule. |
| `analyticAt_radialLift` | Analytic profile composition through the quadratic data map. |
| `hasFDerivAt_radialLift` | Report Sections 3.3--3.4; first chain rule with an explicit profile derivative. |
| `fderiv_radialLift_apply` | Actual first derivative in an arbitrary axial/transverse direction. |
| `fderiv_radialLift_axis` | Report Section 3.3; first derivative at `b=0` without division by a radius. |
| `fderiv_radialLift_axis_transverse` | First transverse derivative on the axis is zero. |
| `squaredRadialDataSecond_apply` | Report Section 3.4; explicit second differential of squared-radius data. |
| `hasFDerivAt_squaredRadialDataDeriv_apply` | Second differential proved by differentiating the affine first differential. |
| `secondFDeriv_radialLift_apply` | Full mixed second chain rule; Mathlib `HasFDerivAt.clm_apply`. |
| `secondFDeriv_radialLift_of_contDiff` | The same actual Hessian obtained directly from a `C²` profile. |
| `secondFDeriv_radialLift_transverse` | Report Section 3.3; scalar Hessian in inner-product form with actual profile derivatives. |
| `secondFDeriv_radialLift_transverse_of_contDiff` | Scalar Hessian with all derivative premises supplied by `C²`. |
| `secondFDeriv_radialLift_axis_transverse` | Report axis formula, including all pairs of transverse directions. |
| `dimensionInclusion_apply` | Report Section 4.4; explicit map `(a,b) ↦ (a,Jb)`. |
| `squaredRadialData_dimensionInclusion` | Isometric preservation of squared-radius data. |
| `radialLift_dimensionInclusion` | Exact observable preservation under the same dimension map. |
| `iteratedFDeriv_radialLift_dimensionInclusion` | Report Sections 4.4 and 5.1; all derivative orders and every direction tuple, using Mathlib `ContinuousLinearMap.iteratedFDeriv_comp_right`. |
| `iteratedFDeriv_radialLift_axis_odd` | Report Theorem 3.1 axis clause; reflection and multilinearity prove every odd transverse jet is zero. |
| `derivative_leftInverse` | Report Section 11's transport requirement; differentiate `P ∘ L = id` to obtain `P' ∘ L' = id`. |
| `derivative_leftInverse_injective` | Concrete consequence: a differentiable recoverable lift retains every first-order source direction. |

The private helper `map_vertical` is homogeneity of a continuous linear map on
the vector `(0,t)`, used in the scalar Hessian specialization.

## Upstream source identities

The dependency revision is Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with Lean `4.34.1`.
Upstream authorship and Apache 2.0 licensing remain attached to Mathlib; the
local source is newly written under the repository's MIT license.

- Yury Kudryashov and Mathlib contributors, [InnerProductSpace/Calculus.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/Calculus.lean): `hasStrictFDerivAt_norm_sq`, `HasFDerivAt.norm_sq`, `contDiff_norm_sq`, `ContDiff.norm_sq`. File SHA-256 `af415a4e0fb388b7c90edf47159f2552566eb6573e0482d5663d500beb38cf50`.
- Sébastien Gouëzel, Floris van Doorn and Mathlib contributors, [ContDiff/Comp.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ContDiff/Comp.lean): `iteratedFDeriv_comp`, composition regularity and `ContDiff.fderiv_right`. File SHA-256 `26495369d99d4815f99e8319623231a5fe25f0fdd1756c31162216323e27ed0f`.
- Sébastien Gouëzel, Floris van Doorn and Mathlib contributors, [ContDiff/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ContDiff/Basic.lean): `ContinuousLinearMap.iteratedFDeriv_comp_right`. File SHA-256 `9cce7fc6cd06b7ce6f11c764b68e9cd9a9507deae676c34f0efb926aba661748`.
- Jeremy Avigad, Sébastien Gouëzel, Yury Kudryashov and Mathlib contributors, [FDeriv/CompCLM.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/FDeriv/CompCLM.lean): `HasFDerivAt.clm_apply`. File SHA-256 `b10c028ec8c0f4372cedb132de640d86e6db1f433247a3df4a509cf7ba27707e`.

## Comparison, counterexamples, and open correspondence

The exact mathematical objects are smooth ambient observables and their actual
Fréchet derivatives. They are not derivatives of a fractal membership function.
This module's all-order result uses Mathlib's full Taylor composition. The report's singleton/pair partition display (3.12), all higher quadratic cutoffs, and exact even-axis pairing coefficient are now proved in [RadialHigherJets.lean](RadialHigherJets.lean), with their own exact-source records. The first two differentials and odd-axis parity remain explicit here.
No claim is made here that a formal parameter `dimension = infinity` supplies a
trace or that finite-coordinate smoothness implies a continuous infinite lift.

The separately maintained
[radial directional counterexample](../RealFunctions/RadialDirectionalCounterexample.lean)
provides a concrete hostile check: all ray derivatives can exist and vanish
while no Fréchet derivative exists. This checks the necessity of the full
derivative hypotheses but is not a second independent proof of this calculus.
Independent analytic review and a prior-art novelty assessment are `NOT_RUN`.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `a45eaf2ddb75cbe2f70770bad9a7a1c136ce6747ba5dd826f6539be71ceb4366`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 28 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialCalculus`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
