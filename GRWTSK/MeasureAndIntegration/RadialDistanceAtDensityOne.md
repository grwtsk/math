# Fréchet differentiation of distance at density-one points: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialDistanceAtDensityOne.lean](RadialDistanceAtDensityOne.lean). Source SHA-256:
`6a815d181fdeb8e91f3c6fe9109c4b918952152ac44da1e463b733c508d022b5`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 9.4, Theorem 9.1 and its missing-ball proof. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

A displacement whose distance from the set is at least a fixed fraction of its length produces a genuine closed ball disjoint from the set. That hole fits in a ball of twice the displacement radius. Finite-dimensional Haar scaling gives a fixed positive missing-volume fraction, contradicting density one. The resulting uniform little-o estimate is used to prove HasFDerivAt with the zero continuous linear map. The actual Smith–Volterra set then supplies the almost-everywhere application.

The general derivative theorem works in every finite-dimensional real normed space with a Borel measurable structure and an additive Haar measure. Density one is an explicit hypothesis; closedness of the set is not needed. The theorem proves actual Fréchet differentiability before deriving any fderiv identity. The Euclidean open-ball corollary includes dimension zero. No analogous infinite-dimensional Lebesgue-volume claim is made, and density alone is not assumed to encode all angular derivatives of an arbitrary observable.

The positive-volume topological boundary can contain density-one points where the distance function has zero derivative. The converse implication and differentiability at the density-one-half deleted-gap endpoints are not claimed. Using the totalized value fderiv = 0 alone would not establish differentiability; this module explicitly proves HasFDerivAt.

Definitions and interfaces: none.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.ballRatio_le_of_infDist_gt` | [ballRatio_le_of_infDist_gt](RadialDistanceAtDensityOne.provenance/ballRatio_le_of_infDist_gt.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.infDist_eq_zero_of_density_one` | [infDist_eq_zero_of_density_one](RadialDistanceAtDensityOne.provenance/infDist_eq_zero_of_density_one.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.infDist_eventually_le_mul_dist` | [infDist_eventually_le_mul_dist](RadialDistanceAtDensityOne.provenance/infDist_eventually_le_mul_dist.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.hasFDerivAt_infDist_of_density_one` | [hasFDerivAt_infDist_of_density_one](RadialDistanceAtDensityOne.provenance/hasFDerivAt_infDist_of_density_one.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.fderiv_infDist_eq_zero_of_density_one` | [fderiv_infDist_eq_zero_of_density_one](RadialDistanceAtDensityOne.provenance/fderiv_infDist_eq_zero_of_density_one.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.euclidean_hasFDerivAt_infDist_of_openDensity_one` | [euclidean_hasFDerivAt_infDist_of_openDensity_one](RadialDistanceAtDensityOne.provenance/euclidean_hasFDerivAt_infDist_of_openDensity_one.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.smithVolterra_distance_hasFDerivAt_ae` | [smithVolterra_distance_hasFDerivAt_ae](RadialDistanceAtDensityOne.provenance/smithVolterra_distance_hasFDerivAt_ae.md) |
| `GRWTSK.RadialDifferentiation.DistanceAtDensityOne.smithVolterra_distance_fderiv_zero_ae` | [smithVolterra_distance_fderiv_zero_ae](RadialDistanceAtDensityOne.provenance/smithVolterra_distance_fderiv_zero_ae.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `6a815d181fdeb8e91f3c6fe9109c4b918952152ac44da1e463b733c508d022b5`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 8 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialDistanceAtDensityOne`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Floris van Doorn and Sébastien Gouëzel, `Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean`, `Measure.addHaar_real_closedBall`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean>.
- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/HausdorffDistance.lean`, `Metric.disjoint_closedBall_of_lt_infDist; Metric.infDist_nonneg`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/HausdorffDistance.lean>.
- Jeremy Avigad, Sébastien Gouëzel, and Yury Kudryashov, `Mathlib/Analysis/Calculus/FDeriv/Basic.lean`, `hasFDerivAt_iff_isLittleO`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/FDeriv/Basic.lean>.
