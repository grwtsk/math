# Polar volume and density of the radial fat Cantor pole: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialFatCantorVolume.lean](RadialFatCantorVolume.lean). Source SHA-256:
`e16d7e6ed155abd8115112634c193635c0a796e0f965ab22cc45803ef8433403`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 9.5, page 20, equation (9.8), and the following pole discussion. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

Pinned Haar polar integration converts the actual radial set measure into the weighted integral of its actual radius set. The concrete endpoint estimates bound missing one-dimensional length near zero by 8r². Bounding the polar weight by r^(d−1) and dividing by the Haar ball volume gives relative missing volume at most 8dr. This proves pole density one. Positive finite radial measure, almost-everywhere full boundary density, essential-boundary nullity, and genuine zero Fréchet distance derivatives follow from that estimate and the established differentiation theorem.

The volume and pole conclusions require positive finite dimension, represented by Nontrivial E and FiniteDimensional ℝ E, and an additive Haar measure on a Borel real normed space. The topology of the same set in infinite dimension is covered separately and is not furnished with a nonexistent infinite-dimensional Lebesgue measure. The density-one-half statement for positive-radius deleted-gap endpoint spheres is not formalized here; it needs a separate local measure transport argument near those spheres. The zero-dimensional intrinsic-boundary exception is proved by RadialFatCantorRadialization.

The origin is a topological-boundary point but has density one, so it is not in the density-defined essential boundary. The one-dimensional radius set itself has symmetric density one half at zero; radialization uses positive radii and the polar weight, explaining the different pole density. This module proves that change by integration, not by an asserted density-preservation principle.

Definitions and interfaces: `missingRadii`.

## Finite-volume interpretation

`volume_real_radialize_of_positive` is an equality of Mathlib's totalized
`μ.real` and real Bochner integral. Here `μ.real S` is `ENNReal.toReal (μ S)`,
which is zero when `μ S` is infinite; the Bochner integral is also totalized
outside its integrability domain. The general identity alone therefore does
not assert finite volume or integrability. Its ordinary finite-volume
interpretation requires those conditions. The concrete applications supply
them through bounded measurable radius sets and continuous polynomial weights:
`measure_fatRadialSet_lt_top` proves finite radial mass, ball bounds control the
missing sets, and `missingRadii_weighted_integral_le` explicitly establishes
the integrability used in the missing-volume estimate.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.FatCantorVolume.volume_real_radialize_of_positive` | [volume_real_radialize_of_positive](RadialFatCantorVolume.provenance/volume_real_radialize_of_positive.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.volume_real_fatRadialSet` | [volume_real_fatRadialSet](RadialFatCantorVolume.provenance/volume_real_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.measurableSet_missingRadii` | [measurableSet_missingRadii](RadialFatCantorVolume.provenance/measurableSet_missingRadii.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.missingRadii_subset_Icc` | [missingRadii_subset_Icc](RadialFatCantorVolume.provenance/missingRadii_subset_Icc.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.missingRadii_real_le` | [missingRadii_real_le](RadialFatCantorVolume.provenance/missingRadii_real_le.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.radialize_missingRadii` | [radialize_missingRadii](RadialFatCantorVolume.provenance/radialize_missingRadii.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.missingRadial_volume_formula` | [missingRadial_volume_formula](RadialFatCantorVolume.provenance/missingRadial_volume_formula.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.missingRadii_weighted_integral_le` | [missingRadii_weighted_integral_le](RadialFatCantorVolume.provenance/missingRadii_weighted_integral_le.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.missingRadial_relative_volume_le` | [missingRadial_relative_volume_le](RadialFatCantorVolume.provenance/missingRadial_relative_volume_le.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.pole_density_error_le` | [pole_density_error_le](RadialFatCantorVolume.provenance/pole_density_error_le.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.pole_hasOpenBallDensity_one` | [pole_hasOpenBallDensity_one](RadialFatCantorVolume.provenance/pole_hasOpenBallDensity_one.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.hasBallDensity_iff_hasOpenBallDensity` | [hasBallDensity_iff_hasOpenBallDensity](RadialFatCantorVolume.provenance/hasBallDensity_iff_hasOpenBallDensity.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.pole_hasBallDensity_one` | [pole_hasBallDensity_one](RadialFatCantorVolume.provenance/pole_hasBallDensity_one.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.pole_mem_frontier_and_density_one` | [pole_mem_frontier_and_density_one](RadialFatCantorVolume.provenance/pole_mem_frontier_and_density_one.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.measure_fatRadialSet_pos` | [measure_fatRadialSet_pos](RadialFatCantorVolume.provenance/measure_fatRadialSet_pos.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.measure_fatRadialSet_lt_top` | [measure_fatRadialSet_lt_top](RadialFatCantorVolume.provenance/measure_fatRadialSet_lt_top.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.ae_frontier_density_one` | [ae_frontier_density_one](RadialFatCantorVolume.provenance/ae_frontier_density_one.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.measure_essentialBoundary_fatRadialSet_eq_zero` | [measure_essentialBoundary_fatRadialSet_eq_zero](RadialFatCantorVolume.provenance/measure_essentialBoundary_fatRadialSet_eq_zero.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.pole_distance_hasFDerivAt_zero` | [pole_distance_hasFDerivAt_zero](RadialFatCantorVolume.provenance/pole_distance_hasFDerivAt_zero.md) |
| `GRWTSK.RadialDifferentiation.FatCantorVolume.ae_frontier_distance_hasFDerivAt_zero` | [ae_frontier_distance_hasFDerivAt_zero](RadialFatCantorVolume.provenance/ae_frontier_distance_hasFDerivAt_zero.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `e16d7e6ed155abd8115112634c193635c0a796e0f965ab22cc45803ef8433403`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 20 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorVolume`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Yury Kudryashov, `Mathlib/MeasureTheory/Constructions/HaarToSphere.lean`, `integral_fun_norm_addHaar`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Constructions/HaarToSphere.lean>.
- Floris van Doorn and Sébastien Gouëzel, `Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean`, `Measure.addHaar_real_closedBall; Measure.addHaar_sphere_of_ne_zero`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean>.
- Oliver Nash, `Mathlib/MeasureTheory/Covering/DensityTheorem.lean`, `IsUnifLocDoublingMeasure.ae_tendsto_average, through RadialEssentialBoundary`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Covering/DensityTheorem.lean>.
