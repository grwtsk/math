# GRWTSK.Analysis.RadialWeightedTrace.weightedTrace_hessian_error

Authors: grwtsk contributors.

## Full elaborated declaration type

Source: [../RadialWeightedTrace.lean](../RadialWeightedTrace.lean); SHA-256 `2b6d29e731a22e1a1d4eeda8b0d4d2eb42cc05eb58beb018fdb081962b8b351e`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Analysis.RadialWeightedTrace.weightedTrace_hessian_error`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Analysis.RadialWeightedTrace.weightedTrace_hessian_error : ∀ {H : Type u_1} [inst : NormedAddCommGroup H]
  [inst_1 : NormedSpace ℝ H] (e : ℕ → H),
  (∀ (n : ℕ), ‖e n‖ = 1) →
    ∀ (w : ℕ → ℝ),
      (Summable fun n => ‖w n‖) →
        ∀ (A B : GRWTSK.Analysis.RadialWeightedTrace.BilinearForm) (N : ℕ) {M₂ M₃ δ : ℝ},
          ‖B‖ ≤ M₂ →
            ‖A - B‖ ≤ M₃ * δ →
              ‖GRWTSK.Analysis.RadialWeightedTrace.weightedTrace e w A -
                    GRWTSK.Analysis.RadialWeightedTrace.finiteWeightedTrace e w B N‖ ≤
                M₂ * GRWTSK.Analysis.RadialWeightedTrace.weightTail w N + (M₃ * ∑' (n : ℕ), ‖w n‖) * δ
```

Definitions occurring in this complete type are the actual functions, series,
sets, or Fréchet derivatives in the maintained source. No surrounding section
parameter is omitted from the displayed elaborated type.

## Individual source correspondence and analytic return

Source edition: *Radial differentiation across dimensions: Mandelbrot lifts
and four boundary theories*, 7 December 2026, Section 5.3, equation (5.3) and the approximation estimate, pages 11–12.
Supplied PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.
Local attribution follows the collective repository byline.

**Exact method and correspondence:** Section 5.3 final estimate: substitute explicit bounds on the second Hessian and its difference.

The mathematical consumer is quantitative passage from finite weighted Hessian readouts to an explicitly chosen infinite-dimensional second-order observable. The complete primary
argument, representation choices, source comparison, counterexamples, retained
premises and unresolved bridges are in
[the authored module correspondence](../RadialWeightedTrace.md). Its individually named
row for this declaration is part of this record. This is a local direct
formalization or stated local consequence of the report, not a novelty claim
or a claim that cited foundational Lean results were reproved independently.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `2b6d29e731a22e1a1d4eeda8b0d4d2eb42cc05eb58beb018fdb081962b8b351e`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialWeightedTrace`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Pinned dependency correspondence

Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Exact upstream authors,
paths, source digests and mathematical roles are in the linked module record.
