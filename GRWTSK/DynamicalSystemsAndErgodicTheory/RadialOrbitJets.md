# All-order derivatives of the actual axial orbit: source correspondence

Authors: grwtsk contributors.

## Exact source and mathematical consumer

The maintained file is [RadialOrbitJets.lean](RadialOrbitJets.lean), namespace `GRWTSK.Radial.OrbitJets`.
Its exact Lean source SHA-256 is `cc99c2694fdd730571b662be82f3c4053aa005b5fa5ceb2bad4e2e03d2c45d2f`. Its mathematical consumer is
the exact return from scalar profile reconstruction to all mixed derivatives of the actual vector-valued quadratic orbit in every real Hilbert dimension.

The local manuscript is *Radial differentiation across dimensions: Mandelbrot
lifts and four boundary theories*, edition 7 December 2026, Sections 4.1–4.4, pages 9–10, and Theorem 3.1.
The supplied PDF SHA-256 is `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a private local source;
no public URL, external publication, or novelty claim is asserted. Personal
metadata are not reproduced; local source attribution follows the repository's
collective byline. The dependency is Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `4.34.1`.

## Primary analytical argument

The quadratic map is a polynomial assembled from multiplication, the squared norm, and scalar multiplication. These operations are smooth at every order, including the analytic regularity order. Induction through the orbit recurrence gives the same regularity to every finite orbit. A second induction proves it for the pair of scalar profiles.

The algebraic naturality identity from AxialQuadratic identifies the orbit after a linear isometry with the isometric image of the original orbit. Apply the iterated Fréchet chain rule on the input and output sides of this exact function identity. Evaluation on an arbitrary tuple of k directions gives all-order naturality, with no omitted mixed or transverse direction. The exact profile realization is an equality of functions, so every iterated Fréchet derivative agrees as well.

## Retained hypotheses, changes and unresolved scope

Every iteration index and derivative order is universally quantified, but the iteration is finite. Nothing here exchanges an infinite iteration limit with differentiation, assigns smooth normals to the boundary, or asserts convergence of all finite orbit jets near the boundary. The analytic regularity proof is a real polynomial proof, valid on arbitrary real inner-product spaces; no multiplication on the transverse Hilbert space is assumed. The source uses the explicit energy conventions of AxialQuadratic rather than conflating the maximum norm of a product with an L² sum.

## Individual declaration correspondence

All declaration names below have prefix `GRWTSK.Radial.OrbitJets.`.
Each also has its own record under [RadialOrbitJets.provenance/](RadialOrbitJets.provenance/).
The exact statement and its ambient instances remain in the linked Lean source.

| Declaration | Exact report locator or proof method |
|---|---|
| `contDiff_quadratic` | Section 4.1: smoothness at every regularity order by the actual polynomial formula. |
| `contDiff_orbit` | Section 4.1: induct through the original finite recurrence using composition and addition. |
| `analyticAt_orbit` | Section 4.1: specialize the all-order statement to Mathlib analytic regularity. |
| `contDiff_profile` | Section 4.2: induct through the exact scalar-profile polynomial recurrence. |
| `analyticAt_profile` | Section 4.2: analytic regularity of the actual two scalar profiles. |
| `iteratedFDeriv_orbit_dimensionInclusion` | Section 4.4: differentiate the exact isometric naturality identity at every order and every direction tuple. |
| `iteratedFDeriv_orbit_eq_profiles` | Sections 4.2–4.3: the equality of actual orbit functions implies equality of all their derivative tensors. |

## Pinned upstream sources and roles

- [Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ContDiff/Basic.lean): Sébastien Gouëzel, Floris van Doorn. SHA-256 `9cce7fc6cd06b7ce6f11c764b68e9cd9a9507deae676c34f0efb926aba661748`.
- [Comp.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ContDiff/Comp.lean): Sébastien Gouëzel, Floris van Doorn. SHA-256 `26495369d99d4815f99e8319623231a5fe25f0fdd1756c31162216323e27ed0f`.
- [Calculus.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/Calculus.lean): Yury Kudryashov. SHA-256 `af415a4e0fb388b7c90edf47159f2552566eb6573e0482d5663d500beb38cf50`.

Mathlib provides the cited foundational lemmas under its upstream authorship
and license. The local formalization combines them into the source statements
above; importing a lemma is not a new proof of its upstream theorem.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `cc99c2694fdd730571b662be82f3c4053aa005b5fa5ceb2bad4e2e03d2c45d2f`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 7 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialOrbitJets`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
