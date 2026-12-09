# `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.ballRatio_le_of_infDist_gt`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.ballRatio_le_of_infDist_gt` in [RadialDistanceAtDensityOne.lean](../RadialDistanceAtDensityOne.lean).
- Exact Lean source SHA-256: `6a815d181fdeb8e91f3c6fe9109c4b918952152ac44da1e463b733c508d022b5`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Section 9.4, Theorem 9.1 and its missing-ball proof.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
@GRWTSK.RadialDifferentiation.DistanceAtDensityOne.ballRatio_le_of_infDist_gt : ∀ {E : Type u_1}
  [inst : NormedAddCommGroup E] [inst_1 : NormedSpace ℝ E] [inst_2 : MeasurableSpace E] [BorelSpace E]
  [FiniteDimensional ℝ E] (μ : MeasureTheory.Measure E) [μ.IsAddHaarMeasure] {s : Set E} {x y : E} {η : ℝ},
  0 < η →
    η ≤ 1 →
      y ≠ x →
        η * dist y x < Metric.infDist y s →
          GRWTSK.RadialDifferentiation.EssentialBoundary.ballRatio μ s x (2 * dist y x) ≤
            1 - (η / 4) ^ Module.finrank ℝ E
```

## Analytical correspondence and consumer

A displacement whose distance from the set is at least a fixed fraction of its length produces a genuine closed ball disjoint from the set. That hole fits in a ball of twice the displacement radius. Finite-dimensional Haar scaling gives a fixed positive missing-volume fraction, contradicting density one. The resulting uniform little-o estimate is used to prove HasFDerivAt with the zero continuous linear map. The actual Smith–Volterra set then supplies the almost-everywhere application.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialDistanceAtDensityOne` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

The general derivative theorem works in every finite-dimensional real normed space with a Borel measurable structure and an additive Haar measure. Density one is an explicit hypothesis; closedness of the set is not needed. The theorem proves actual Fréchet differentiability before deriving any fderiv identity. The Euclidean open-ball corollary includes dimension zero. No analogous infinite-dimensional Lebesgue-volume claim is made, and density alone is not assumed to encode all angular derivatives of an arbitrary observable.

The positive-volume topological boundary can contain density-one points where the distance function has zero derivative. The converse implication and differentiability at the density-one-half deleted-gap endpoints are not claimed. Using the totalized value fderiv = 0 alone would not establish differentiability; this module explicitly proves HasFDerivAt.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Floris van Doorn and Sébastien Gouëzel, `Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean`, `Measure.addHaar_real_closedBall`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean>.
- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/HausdorffDistance.lean`, `Metric.disjoint_closedBall_of_lt_infDist; Metric.infDist_nonneg`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/HausdorffDistance.lean>.
- Jeremy Avigad, Sébastien Gouëzel, and Yury Kudryashov, `Mathlib/Analysis/Calculus/FDeriv/Basic.lean`, `hasFDerivAt_iff_isLittleO`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/FDeriv/Basic.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `6a815d181fdeb8e91f3c6fe9109c4b918952152ac44da1e463b733c508d022b5`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialDistanceAtDensityOne`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
