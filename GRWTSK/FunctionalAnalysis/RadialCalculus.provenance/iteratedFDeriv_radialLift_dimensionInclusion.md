# GRWTSK.Analysis.RadialCalculus.iteratedFDeriv_radialLift_dimensionInclusion

Authors: grwtsk contributors.

## Full elaborated declaration type

Source: [../RadialCalculus.lean](../RadialCalculus.lean); SHA-256 `a45eaf2ddb75cbe2f70770bad9a7a1c136ce6747ba5dd826f6539be71ceb4366`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Analysis.RadialCalculus.iteratedFDeriv_radialLift_dimensionInclusion`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Analysis.RadialCalculus.iteratedFDeriv_radialLift_dimensionInclusion : ∀ {H : Type u_1} {K : Type u_2}
  {F : Type u_3} [inst : NormedAddCommGroup H] [inst_1 : InnerProductSpace ℝ H] [inst_2 : NormedAddCommGroup K]
  [inst_3 : InnerProductSpace ℝ K] [inst_4 : NormedAddCommGroup F] [inst_5 : NormedSpace ℝ F] (j : H →ₗᵢ[ℝ] K)
  {φ : ℝ × ℝ → F} {n : WithTop ℕ∞},
  ContDiff ℝ n φ →
    ∀ (p : ℝ × H) (k : ℕ),
      ↑k ≤ n →
        ∀ (v : Fin k → ℝ × H),
          (iteratedFDeriv ℝ k (GRWTSK.Analysis.RadialCalculus.radialLift φ) p) v =
            (iteratedFDeriv ℝ k (GRWTSK.Analysis.RadialCalculus.radialLift φ)
                ((GRWTSK.Analysis.RadialCalculus.dimensionInclusion j) p))
              fun i => (GRWTSK.Analysis.RadialCalculus.dimensionInclusion j) (v i)
```

Definitions occurring in this complete type are the actual functions, series,
sets, or Fréchet derivatives in the maintained source. No surrounding section
parameter is omitted from the displayed elaborated type.

## Individual source correspondence and analytic return

Source edition: *Radial differentiation across dimensions: Mandelbrot lifts
and four boundary theories*, 7 December 2026, Theorem 3.1 and Sections 3.3–3.4, 4.4, 5.1 and 11.
Supplied PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.
Local attribution follows the collective repository byline.

**Exact method and correspondence:** Report Sections 4.4 and 5.1; all derivative orders and every direction tuple, using Mathlib `ContinuousLinearMap.iteratedFDeriv_comp_right`.

The mathematical consumer is the mathematical return to the local report described in the authored module correspondence. The complete primary
argument, representation choices, source comparison, counterexamples, retained
premises and unresolved bridges are in
[the authored module correspondence](../RadialCalculus.md). Its individually named
row for this declaration is part of this record. This is a local direct
formalization or stated local consequence of the report, not a novelty claim
or a claim that cited foundational Lean results were reproved independently.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `a45eaf2ddb75cbe2f70770bad9a7a1c136ce6747ba5dd826f6539be71ceb4366`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialCalculus`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Pinned dependency correspondence

Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Exact upstream authors,
paths, source digests and mathematical roles are in the linked module record.
