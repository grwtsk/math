# Density-defined essential boundaries: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialEssentialBoundary.lean](RadialEssentialBoundary.lean). Source SHA-256:
`562a213cde69c7cf68035014aab79b524f1e68003e2339bea8a362611a9e08e9`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 9.1, equation (9.2); Section 9.2, equation (9.4); Section 9.3 endpoint argument. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

Lebesgue differentiation is applied to the locally integrable indicator of the measurable set. Its ball average is exactly the real measure quotient. The limiting indicator is zero or one, proving essential-boundary nullity. Positive-radius spheres are null, giving equality of open- and closed-ball densities in every finite Euclidean dimension, including zero. The gap-endpoint criteria divide a one-sided density-one quotient by two.

The general theorem retains the stated Borel, second-countability, local-finiteness, uniform-local-doubling, and measurable-set assumptions. Euclidean instances are discharged. The closed nowhere-dense application retains those geometric hypotheses. The endpoint criteria retain a genuine one-sided density premise; the companion RadialFatCantorEndpoints proves that premise for the actual Smith–Volterra set. No infinite-dimensional Lebesgue differentiation theorem, distance-function derivative, or reduced-boundary theorem is asserted here.

Topological and essential boundaries need not agree. The companion concrete Smith–Volterra set has topological boundary of measure one half and null essential boundary. The term essentialBoundary explicitly includes points where the density limit fails to exist.

Definitions and interfaces: `ballRatio`, `HasBallDensity`, `essentialBoundary`, `openBallRatio`, `HasOpenBallDensity`, `openEssentialBoundary`.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.EssentialBoundary.ballRatio_eq_average_indicator` | [ballRatio_eq_average_indicator](RadialEssentialBoundary.provenance/ballRatio_eq_average_indicator.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.ae_hasBallDensity_indicator` | [ae_hasBallDensity_indicator](RadialEssentialBoundary.provenance/ae_hasBallDensity_indicator.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.ae_density_zero_or_one` | [ae_density_zero_or_one](RadialEssentialBoundary.provenance/ae_density_zero_or_one.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.measure_essentialBoundary_eq_zero` | [measure_essentialBoundary_eq_zero](RadialEssentialBoundary.provenance/measure_essentialBoundary_eq_zero.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.ae_restrict_density_one` | [ae_restrict_density_one](RadialEssentialBoundary.provenance/ae_restrict_density_one.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.ae_restrict_compl_density_zero` | [ae_restrict_compl_density_zero](RadialEssentialBoundary.provenance/ae_restrict_compl_density_zero.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.euclidean_measure_essentialBoundary_eq_zero` | [euclidean_measure_essentialBoundary_eq_zero](RadialEssentialBoundary.provenance/euclidean_measure_essentialBoundary_eq_zero.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.ballRatio_eq_openBallRatio_of_ae` | [ballRatio_eq_openBallRatio_of_ae](RadialEssentialBoundary.provenance/ballRatio_eq_openBallRatio_of_ae.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.euclidean_closedBall_ae_eq_ball` | [euclidean_closedBall_ae_eq_ball](RadialEssentialBoundary.provenance/euclidean_closedBall_ae_eq_ball.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.euclidean_hasBallDensity_iff_hasOpenBallDensity` | [euclidean_hasBallDensity_iff_hasOpenBallDensity](RadialEssentialBoundary.provenance/euclidean_hasBallDensity_iff_hasOpenBallDensity.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.euclidean_essentialBoundary_eq_openEssentialBoundary` | [euclidean_essentialBoundary_eq_openEssentialBoundary](RadialEssentialBoundary.provenance/euclidean_essentialBoundary_eq_openEssentialBoundary.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.euclidean_measure_openEssentialBoundary_eq_zero` | [euclidean_measure_openEssentialBoundary_eq_zero](RadialEssentialBoundary.provenance/euclidean_measure_openEssentialBoundary_eq_zero.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.fat_boundary_separation_of_closed_nowhereDense` | [fat_boundary_separation_of_closed_nowhereDense](RadialEssentialBoundary.provenance/fat_boundary_separation_of_closed_nowhereDense.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.endpoint_density_half_of_left_gap` | [endpoint_density_half_of_left_gap](RadialEssentialBoundary.provenance/endpoint_density_half_of_left_gap.md) |
| `GRWTSK.RadialDifferentiation.EssentialBoundary.endpoint_density_half_of_right_gap` | [endpoint_density_half_of_right_gap](RadialEssentialBoundary.provenance/endpoint_density_half_of_right_gap.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `562a213cde69c7cf68035014aab79b524f1e68003e2339bea8a362611a9e08e9`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 15 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialEssentialBoundary`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Oliver Nash, `Mathlib/MeasureTheory/Covering/DensityTheorem.lean`, `IsUnifLocDoublingMeasure.ae_tendsto_average`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Covering/DensityTheorem.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Function/LocallyIntegrable.lean`, `locallyIntegrable_const; LocallyIntegrable.indicator`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Function/LocallyIntegrable.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean`, `Measure.addHaar_sphere_of_ne_zero`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean>.
