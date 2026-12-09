# Herglotz differentiation, continuation and radial boundary limits: source correspondence

Authors: grwtsk contributors.

## Exact source and mathematical consumer

The maintained file is [RadialHerglotz.lean](RadialHerglotz.lean), namespace `GRWTSK.Radial.Herglotz`.
Its exact Lean source SHA-256 is `be1c8f2bf928f3813d90e58b2acf563812437f79e9d28735d5cef3e387fc6a0e`. Its mathematical consumer is
analytic observables with a thin Cantor exceptional boundary set, keeping interior derivative existence distinct from divergent boundary values.

The local manuscript is *Radial differentiation across dimensions: Mandelbrot
lifts and four boundary theories*, edition 7 December 2026, Sections 7.1–7.4, Theorem 7.1 and equation (7.6), pages 14–16.
The supplied PDF SHA-256 is `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a private local source;
no public URL, external publication, or novelty claim is asserted. Personal
metadata are not reproduced; local source attribution follows the repository's
collective byline. The dependency is Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `4.34.1`.

## Primary analytical argument

The kernel is the actual rational function (ξ+z)/(ξ-z). The quotient rule gives its derivative 2ξ/(ξ-z)^2; complex division gives the real part (normSq(ξ)-normSq(z))/normSq(ξ-z). On a unit-circle-supported measure, the interior denominator is separated from zero. This proves both an integrable uniform kernel bound and a locally uniform integrable derivative bound. Mathlib's dominated parametric-integral theorem then differentiates the actual Bochner integral; analyticity follows from complex differentiability.

For z=rξ and a support point ζ within 1-r of ξ, the denominator norm is at most 2(1-r), while the numerator 1-r² is at least 1-r. Thus the Poisson kernel is at least 1/(4(1-r)). Restricting the integral to that cap yields the actual measure lower bound. If μ(closedBall(ξ,δ))≥Kδ^α eventually, with K>0 and α<1, then Re H((1-δ)ξ)≥(K/4)δ^(α-1), which diverges as δ decreases to zero. The source proves this limit, not merely a pointwise lower bound.

The actual exponential exp(-H) is holomorphic, never zero in the disk, and bounded by one. Its norm tends to zero at each point satisfying the cap-mass hypothesis. Separately, a positive gap from the measure gives integrability and differentiability at any point of the complex plane. A closed almost-everywhere support supplies such local gaps on its complement, proving holomorphic continuation there. At a separated unit-circle point the real kernel numerator is zero, so the continuation has real part zero and its exponential has norm one.

## Retained hypotheses, changes and unresolved scope

The base theorems assume an actual finite Borel measure on ℂ, supported almost everywhere on the unit circle. Zero measure is allowed; positivity is therefore stated as nonnegativity for the integral. Blow-up has the explicit positive local mass hypothesis. This module itself does not construct the middle-third Cantor measure; the concrete [RadialCantorMeasure.lean](RadialCantorMeasure.lean) companion now constructs that probability measure, proves its exact support and lower cap-mass estimate, and discharges the hypothesis in actual Cantor radial-divergence and radial-zero theorems. The proof establishes the first derivative integral formula and actual analyticity, hence existence of all interior derivatives. It does not yet normalize every higher derivative into the report's displayed factorial integral formula. No divergent value is identified with a finite boundary derivative. Closed-support continuation uses the same integral, not an extension passed as an assumption.

## Individual declaration correspondence

All declaration names below have prefix `GRWTSK.Radial.Herglotz.`.
Each also has its own record under [RadialHerglotz.provenance/](RadialHerglotz.provenance/).
The exact statement and its ambient instances remain in the linked Lean source.

| Declaration | Exact report locator or proof method |
|---|---|
| `herglotzKernel_hasDerivAt` | Section 7.1: quotient rule for the actual rational kernel. |
| `herglotzKernel_real` | Section 7.1: expand the real part of complex division. |
| `herglotzKernel_real_pos` | Section 7.1: unit-circle numerator and interior nonzero denominator imply positivity. |
| `herglotzKernel_norm_le` | Section 7.1: triangle and reverse triangle inequalities give interior domination. |
| `herglotzKernel_derivative_norm_le` | Section 7.1: a closed interior radius bounds the actual kernel derivative uniformly. |
| `integrable_herglotzKernel` | Section 7.1: finite measure and uniform domination prove Bochner integrability. |
| `herglotzIntegral_hasDerivAt` | Section 7.1: dominated differentiation with a proved locally uniform bound. |
| `herglotzIntegral_analyticOnNhd` | Sections 7.1–7.2: actual complex differentiability yields analyticity throughout the open disk. |
| `herglotzIntegral_real_nonneg` | Section 7.1: move the real part through the integrable kernel and integrate positivity. |
| `herglotzKernel_radial_cap_lower` | Theorem 7.1 proof: a cap of radius 1-r gives kernel lower bound 1/(4(1-r)). |
| `herglotzIntegral_radial_mass_lower` | Theorem 7.1 proof: restrict the actual positive integral to the cap. |
| `herglotzIntegral_real_tendsto_atTop_of_mass_lower` | Theorem 7.1 under its explicit measure-growth premise: a negative real power diverges. |
| `singularExponential_ne_zero` | Section 7.4: complex exponential never vanishes, including at every interior point. |
| `singularExponential_norm_le_one` | Section 7.4: norm(exp(-H))=exp(-Re H)≤1. |
| `singularExponential_analyticOnNhd` | Section 7.4: analytic composition with the complex exponential. |
| `singularExponential_tendsto_zero_of_mass_lower` | Section 7.4: radial blow-up of Re H makes the actual complex exponential tend to zero in norm. |
| `integrable_herglotzKernel_of_separation` | Section 7.1 continuation: a positive measure gap proves domination outside the disk too. |
| `herglotzIntegral_hasDerivAt_of_separation` | Section 7.1 continuation: the gap persists on a smaller ball, giving dominated differentiation. |
| `herglotzIntegral_analyticOnNhd_compl_support` | Theorem 7.1 complementary gaps: closed support yields an actual analytic continuation on its complement. |
| `herglotzIntegral_real_eq_zero_on_circle_of_separation` | Theorem 7.1 boundary gaps: the unit-circle kernel numerator is exactly zero. |
| `singularExponential_norm_eq_one_on_circle_of_separation` | Section 7.4: the continued exponential has boundary modulus one off the closed support. |

## Pinned upstream sources and roles

- [ParametricIntegral.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ParametricIntegral.lean): Patrick Massot. SHA-256 `495f1a89774b147de1528e0213f519817d50fc3602724c9cbea633e9617c3375`.
- [CauchyIntegral.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/CauchyIntegral.lean): Yury Kudryashov. SHA-256 `25c76fe24a2fcc04f6eadd8353f9be268611f8f8eeaf3f119dcaf7d140b7d33f`.
- [ContinuousLinearMap.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Integral/Bochner/ContinuousLinearMap.lean): Zhouhang Zhou, Yury Kudryashov. SHA-256 `9e95482fd1e85da14a4692293bcafe3a91bb30301de93bd1bb1a3aa0fe292c09`.
- [Asymptotics.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Pow/Asymptotics.lean): Chris Hughes, Abhimanyu Pallavi Sudhir, Jean Lo, Calle Sönne, Sébastien Gouëzel, Rémy Degenne, David Loeffler. SHA-256 `f1b03c18e31b061d41e690ac92908039b1454737c7803d6269dd5c1f9cc1f3cc`.
- [ExpDeriv.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/ExpDeriv.lean): Chris Hughes, Abhimanyu Pallavi Sudhir, Jean Lo, Calle Sönne. SHA-256 `d73b5159fee4d0c7ed3f7ff31ffd091f13cfbaf0e0006cba696bb2413a16b597`.

Mathlib provides the cited foundational lemmas under its upstream authorship
and license. The local formalization combines them into the source statements
above; importing a lemma is not a new proof of its upstream theorem.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `be1c8f2bf928f3813d90e58b2acf563812437f79e9d28735d5cef3e387fc6a0e`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 21 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionsOfAComplexVariable.RadialHerglotz`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
