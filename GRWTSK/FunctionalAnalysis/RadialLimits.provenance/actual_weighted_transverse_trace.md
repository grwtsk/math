# GRWTSK.Analysis.RadialLimits.actual_weighted_transverse_trace

Authors: grwtsk contributors.

## Full elaborated declaration type

Source: [../RadialLimits.lean](../RadialLimits.lean); SHA-256 `d95110f03ca07a53d1f35ade41de5bc997f05e7add1e61a2682d68fdf7c5776a`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Analysis.RadialLimits.actual_weighted_transverse_trace`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Analysis.RadialLimits.actual_weighted_transverse_trace : ∀ {H : Type u_1} [inst : NormedAddCommGroup H]
  [inst_1 : InnerProductSpace ℝ H] (e : ℕ → H),
  (∀ (n : ℕ), ‖e n‖ = 1) →
    ∀ (w : ℕ → ℝ),
      (Summable fun n => ‖w n‖) →
        ∀ {φ : ℝ × ℝ → ℝ},
          ContDiff ℝ 2 φ →
            ∀ (p : ℝ × H),
              ∑' (i : ℕ),
                  w i *
                    (fderiv ℝ (fun q => (fderiv ℝ (GRWTSK.Analysis.RadialCalculus.radialLift φ) q) (0, e i)) p)
                      (0, e i) =
                2 * (fderiv ℝ φ (GRWTSK.Analysis.RadialCalculus.squaredRadialData p)) (0, 1) * ∑' (n : ℕ), w n +
                  4 * ((fderiv ℝ (fderiv ℝ φ) (GRWTSK.Analysis.RadialCalculus.squaredRadialData p)) (0, 1)) (0, 1) *
                    GRWTSK.Analysis.RadialLimits.weightedRadialEnergy e w p.2
```

Definitions occurring in this complete type are the actual functions, series,
sets, or Fréchet derivatives in the maintained source. No surrounding section
parameter is omitted from the displayed elaborated type.

## Individual source correspondence and analytic return

Source edition: *Radial differentiation across dimensions: Mandelbrot lifts
and four boundary theories*, 7 December 2026, Sections 5.1–5.3 and Appendix A, pages 10–12 and the derivative audit.
Supplied PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.
Local attribution follows the collective repository byline.

**Exact method and correspondence:** Return to the actual smooth observable: sum its actual Fréchet Hessian against the explicit weights.

The mathematical consumer is the finite-dimensional and infinite-dimensional meanings of complete radial differentiation, including the actual Hessian of a squared-radius observable. The complete primary
argument, representation choices, source comparison, counterexamples, retained
premises and unresolved bridges are in
[the authored module correspondence](../RadialLimits.md). Its individually named
row for this declaration is part of this record. This is a local direct
formalization or stated local consequence of the report, not a novelty claim
or a claim that cited foundational Lean results were reproved independently.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `d95110f03ca07a53d1f35ade41de5bc997f05e7add1e61a2682d68fdf7c5776a`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialLimits`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Pinned dependency correspondence

Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Exact upstream authors,
paths, source digests and mathematical roles are in the linked module record.
