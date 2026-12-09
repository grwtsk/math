# `GRWTSK.RadialDifferentiation.EssentialBoundary.fat_boundary_separation_of_closed_nowhereDense`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.EssentialBoundary.fat_boundary_separation_of_closed_nowhereDense` in [RadialEssentialBoundary.lean](../RadialEssentialBoundary.lean).
- Exact Lean source SHA-256: `562a213cde69c7cf68035014aab79b524f1e68003e2339bea8a362611a9e08e9`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Section 9.1, equation (9.2); Section 9.2, equation (9.4); Section 9.3 endpoint argument.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
GRWTSK.RadialDifferentiation.EssentialBoundary.fat_boundary_separation_of_closed_nowhereDense : ∀ (d : ℕ)
  {s : Set (EuclideanSpace ℝ (Fin d))},
  IsClosed s →
    IsNowhereDense s →
      0 < MeasureTheory.volume s →
        frontier s = s ∧
          0 < MeasureTheory.volume (frontier s) ∧
            MeasureTheory.volume
                  (GRWTSK.RadialDifferentiation.EssentialBoundary.openEssentialBoundary MeasureTheory.volume s) =
                0 ∧
              ∀ᵐ (x : EuclideanSpace ℝ (Fin d)) ∂MeasureTheory.volume.restrict (frontier s),
                GRWTSK.RadialDifferentiation.EssentialBoundary.HasOpenBallDensity MeasureTheory.volume s x 1
```

## Analytical correspondence and consumer

Lebesgue differentiation is applied to the locally integrable indicator of the measurable set. Its ball average is exactly the real measure quotient. The limiting indicator is zero or one, proving essential-boundary nullity. Positive-radius spheres are null, giving equality of open- and closed-ball densities in every finite Euclidean dimension, including zero. The gap-endpoint criteria divide a one-sided density-one quotient by two.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialEssentialBoundary` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

The general theorem retains the stated Borel, second-countability, local-finiteness, uniform-local-doubling, and measurable-set assumptions. Euclidean instances are discharged. The closed nowhere-dense application retains those geometric hypotheses. The endpoint criteria retain a genuine one-sided density premise; the companion RadialFatCantorEndpoints proves that premise for the actual Smith–Volterra set. No infinite-dimensional Lebesgue differentiation theorem, distance-function derivative, or reduced-boundary theorem is asserted here.

Topological and essential boundaries need not agree. The companion concrete Smith–Volterra set has topological boundary of measure one half and null essential boundary. The term essentialBoundary explicitly includes points where the density limit fails to exist.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Oliver Nash, `Mathlib/MeasureTheory/Covering/DensityTheorem.lean`, `IsUnifLocDoublingMeasure.ae_tendsto_average`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Covering/DensityTheorem.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Function/LocallyIntegrable.lean`, `locallyIntegrable_const; LocallyIntegrable.indicator`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Function/LocallyIntegrable.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean`, `Measure.addHaar_sphere_of_ne_zero`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `562a213cde69c7cf68035014aab79b524f1e68003e2339bea8a362611a9e08e9`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialEssentialBoundary`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
