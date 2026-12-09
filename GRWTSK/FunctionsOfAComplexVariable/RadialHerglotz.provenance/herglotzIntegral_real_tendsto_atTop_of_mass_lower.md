# GRWTSK.Radial.Herglotz.herglotzIntegral_real_tendsto_atTop_of_mass_lower

Authors: grwtsk contributors.

## Full elaborated declaration type

Source: [../RadialHerglotz.lean](../RadialHerglotz.lean); SHA-256 `be1c8f2bf928f3813d90e58b2acf563812437f79e9d28735d5cef3e387fc6a0e`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.Herglotz.herglotzIntegral_real_tendsto_atTop_of_mass_lower`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
GRWTSK.Radial.Herglotz.herglotzIntegral_real_tendsto_atTop_of_mass_lower : ∀ (μ : MeasureTheory.Measure ℂ)
  [MeasureTheory.IsFiniteMeasure μ],
  (∀ᵐ (ζ : ℂ) ∂μ, ‖ζ‖ = 1) →
    ∀ (ξ : ℂ),
      ‖ξ‖ = 1 →
        ∀ {K α : ℝ},
          0 < K →
            α < 1 →
              (∀ᶠ (δ : ℝ) in nhdsWithin 0 (Set.Ioi 0), K * δ ^ α ≤ μ.real (Metric.closedBall ξ δ)) →
                Filter.Tendsto (fun δ => (GRWTSK.Radial.Herglotz.herglotzIntegral μ ((1 - δ) • ξ)).re)
                  (nhdsWithin 0 (Set.Ioi 0)) Filter.atTop
```

Definitions occurring in this complete type are the actual functions, series,
sets, or Fréchet derivatives in the maintained source. No surrounding section
parameter is omitted from the displayed elaborated type.

## Individual source correspondence and analytic return

Source edition: *Radial differentiation across dimensions: Mandelbrot lifts
and four boundary theories*, 7 December 2026, Sections 7.1–7.4, Theorem 7.1 and equation (7.6), pages 14–16.
Supplied PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.
Local attribution follows the collective repository byline.

**Exact method and correspondence:** Theorem 7.1 under its explicit measure-growth premise: a negative real power diverges.

The mathematical consumer is analytic observables with a thin Cantor exceptional boundary set, keeping interior derivative existence distinct from divergent boundary values. The complete primary
argument, representation choices, source comparison, counterexamples, retained
premises and unresolved bridges are in
[the authored module correspondence](../RadialHerglotz.md). Its individually named
row for this declaration is part of this record. This is a local direct
formalization or stated local consequence of the report, not a novelty claim
or a claim that cited foundational Lean results were reproved independently.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `be1c8f2bf928f3813d90e58b2acf563812437f79e9d28735d5cef3e387fc6a0e`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionsOfAComplexVariable.RadialHerglotz`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Pinned dependency correspondence

Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Exact upstream authors,
paths, source digests and mathematical roles are in the linked module record.
