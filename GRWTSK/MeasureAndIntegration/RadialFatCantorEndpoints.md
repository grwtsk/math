# Exact component masses and endpoint densities: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialFatCantorEndpoints.lean](RadialFatCantorEndpoints.lean). Source SHA-256:
`3c704ab3b7c9aea44a8bde29edc23fab4c6ee7420c4ace005f587e3b8ba8c932`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Sections 9.1–9.3, especially the complete endpoint argument in Section 9.3. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

Each actual component has a recursively generated descendant family. Its limit has the allocated retained mass, giving a lower bound on the global retained mass in that component. Summing the lower bounds across the disjoint stage partition forces equality in every component and hence exact missing masses. A proved bracketing-stage lemma and the missing-mass estimate bound the one-sided density defect by 8r. One side of each deleted gap is empty and the other has density one, so both gap endpoints have density one half. The same argument handles zero and one. Shrinking components make the deleted-gap endpoints dense in the full set.

The density-one premises of the general endpoint criteria are discharged by concrete missing-mass estimates. All deleted gaps, both outer endpoints, exact per-component masses, density of the gap endpoints, open/closed density equivalence, essential-boundary nullity, and a.e. density one in C are proved. The endpoint set is only proved to be a dense subset of the essential boundary; no claim says it exhausts that boundary. Section 9.4 distance differentiability and Section 9.5 radialization are separate work.

Dense exceptional density-one-half points coexist with density one almost everywhere on a set of positive measure. The proof retains branch positions and uses the actual geometry; a mere sequence of stage lengths would not establish these pointwise limits.

Definitions and interfaces: `descendantEndpoints`, `descendantStage`, `descendantCantor`, `deletedGapEndpoints`.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantStage_zero` | [descendantStage_zero](RadialFatCantorEndpoints.provenance/descendantStage_zero.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.mem_descendantStage_iff` | [mem_descendantStage_iff](RadialFatCantorEndpoints.provenance/mem_descendantStage_iff.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantEndpoints_subset` | [descendantEndpoints_subset](RadialFatCantorEndpoints.provenance/descendantEndpoints_subset.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantStage_subset` | [descendantStage_subset](RadialFatCantorEndpoints.provenance/descendantStage_subset.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantStage_succ_subset` | [descendantStage_succ_subset](RadialFatCantorEndpoints.provenance/descendantStage_succ_subset.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantStage_antitone` | [descendantStage_antitone](RadialFatCantorEndpoints.provenance/descendantStage_antitone.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantCantor_subset_root` | [descendantCantor_subset_root](RadialFatCantorEndpoints.provenance/descendantCantor_subset_root.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantCantor_subset_cantorSet` | [descendantCantor_subset_cantorSet](RadialFatCantorEndpoints.provenance/descendantCantor_subset_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.isClosed_descendantStage` | [isClosed_descendantStage](RadialFatCantorEndpoints.provenance/isClosed_descendantStage.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantEndpoints_disjoint_rightImage` | [descendantEndpoints_disjoint_rightImage](RadialFatCantorEndpoints.provenance/descendantEndpoints_disjoint_rightImage.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.card_descendantEndpoints` | [card_descendantEndpoints](RadialFatCantorEndpoints.provenance/card_descendantEndpoints.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantComponents_pairwiseDisjoint` | [descendantComponents_pairwiseDisjoint](RadialFatCantorEndpoints.provenance/descendantComponents_pairwiseDisjoint.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.volume_real_descendantStage` | [volume_real_descendantStage](RadialFatCantorEndpoints.provenance/volume_real_descendantStage.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.descendantTotal_eq` | [descendantTotal_eq](RadialFatCantorEndpoints.provenance/descendantTotal_eq.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.volume_descendantCantor_ne_top` | [volume_descendantCantor_ne_top](RadialFatCantorEndpoints.provenance/volume_descendantCantor_ne_top.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.volume_real_descendantCantor` | [volume_real_descendantCantor](RadialFatCantorEndpoints.provenance/volume_real_descendantCantor.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.component_missing_mass_le` | [component_missing_mass_le](RadialFatCantorEndpoints.provenance/component_missing_mass_le.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.component_retained_mass_eq` | [component_retained_mass_eq](RadialFatCantorEndpoints.provenance/component_retained_mass_eq.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.component_missing_mass_eq` | [component_missing_mass_eq](RadialFatCantorEndpoints.provenance/component_missing_mass_eq.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.leftEndpoints_monotone` | [leftEndpoints_monotone](RadialFatCantorEndpoints.provenance/leftEndpoints_monotone.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.rightEndpoint_persistent` | [rightEndpoint_persistent](RadialFatCantorEndpoints.provenance/rightEndpoint_persistent.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.exists_bracketing_stage` | [exists_bracketing_stage](RadialFatCantorEndpoints.provenance/exists_bracketing_stage.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.missing_fraction_le_linear` | [missing_fraction_le_linear](RadialFatCantorEndpoints.provenance/missing_fraction_le_linear.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.interval_ratio_error_eq_missing` | [interval_ratio_error_eq_missing](RadialFatCantorEndpoints.provenance/interval_ratio_error_eq_missing.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.right_density_error_of_leftEndpoint` | [right_density_error_of_leftEndpoint](RadialFatCantorEndpoints.provenance/right_density_error_of_leftEndpoint.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.right_density_one_of_leftEndpoint` | [right_density_one_of_leftEndpoint](RadialFatCantorEndpoints.provenance/right_density_one_of_leftEndpoint.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.left_density_error_of_rightEndpoint` | [left_density_error_of_rightEndpoint](RadialFatCantorEndpoints.provenance/left_density_error_of_rightEndpoint.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.left_density_one_of_rightEndpoint` | [left_density_one_of_rightEndpoint](RadialFatCantorEndpoints.provenance/left_density_one_of_rightEndpoint.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.leftEndpoint_mem_cantorSet` | [leftEndpoint_mem_cantorSet](RadialFatCantorEndpoints.provenance/leftEndpoint_mem_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.rightEndpoint_mem_cantorSet` | [rightEndpoint_mem_cantorSet](RadialFatCantorEndpoints.provenance/rightEndpoint_mem_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.centralGap_disjoint_cantorSet` | [centralGap_disjoint_cantorSet](RadialFatCantorEndpoints.provenance/centralGap_disjoint_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.leftGapEndpoint_density_half` | [leftGapEndpoint_density_half](RadialFatCantorEndpoints.provenance/leftGapEndpoint_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.rightGapEndpoint_density_half` | [rightGapEndpoint_density_half](RadialFatCantorEndpoints.provenance/rightGapEndpoint_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.zero_density_half` | [zero_density_half](RadialFatCantorEndpoints.provenance/zero_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.one_density_half` | [one_density_half](RadialFatCantorEndpoints.provenance/one_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.mem_essentialBoundary_of_density_half` | [mem_essentialBoundary_of_density_half](RadialFatCantorEndpoints.provenance/mem_essentialBoundary_of_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.deletedGapEndpoints_subset_cantorSet` | [deletedGapEndpoints_subset_cantorSet](RadialFatCantorEndpoints.provenance/deletedGapEndpoints_subset_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.deletedGapEndpoints_subset_essentialBoundary` | [deletedGapEndpoints_subset_essentialBoundary](RadialFatCantorEndpoints.provenance/deletedGapEndpoints_subset_essentialBoundary.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.closure_deletedGapEndpoints` | [closure_deletedGapEndpoints](RadialFatCantorEndpoints.provenance/closure_deletedGapEndpoints.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.real_hasBallDensity_iff_hasOpenBallDensity` | [real_hasBallDensity_iff_hasOpenBallDensity](RadialFatCantorEndpoints.provenance/real_hasBallDensity_iff_hasOpenBallDensity.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.essentialBoundary_eq_openEssentialBoundary` | [essentialBoundary_eq_openEssentialBoundary](RadialFatCantorEndpoints.provenance/essentialBoundary_eq_openEssentialBoundary.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.leftGapEndpoint_open_density_half` | [leftGapEndpoint_open_density_half](RadialFatCantorEndpoints.provenance/leftGapEndpoint_open_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.rightGapEndpoint_open_density_half` | [rightGapEndpoint_open_density_half](RadialFatCantorEndpoints.provenance/rightGapEndpoint_open_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.zero_open_density_half` | [zero_open_density_half](RadialFatCantorEndpoints.provenance/zero_open_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.one_open_density_half` | [one_open_density_half](RadialFatCantorEndpoints.provenance/one_open_density_half.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.measure_essentialBoundary_cantorSet` | [measure_essentialBoundary_cantorSet](RadialFatCantorEndpoints.provenance/measure_essentialBoundary_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.ae_cantorSet_density_one` | [ae_cantorSet_density_one](RadialFatCantorEndpoints.provenance/ae_cantorSet_density_one.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.measure_openEssentialBoundary_cantorSet` | [measure_openEssentialBoundary_cantorSet](RadialFatCantorEndpoints.provenance/measure_openEssentialBoundary_cantorSet.md) |
| `GRWTSK.RadialDifferentiation.SmithVolterraCantor.ae_cantorSet_open_density_one` | [ae_cantorSet_open_density_one](RadialFatCantorEndpoints.provenance/ae_cantorSet_open_density_one.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3c704ab3b7c9aea44a8bde29edc23fab4c6ee7420c4ace005f587e3b8ba8c932`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 49 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorEndpoints`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Johannes Hölzl and Mario Carneiro, `Mathlib/MeasureTheory/Measure/Continuity.lean`, `tendsto_measure_iInter_atTop`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Continuity.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Measure/Real.lean`, `measureReal_biUnion_finset; measureReal_inter_add_sdiff`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Real.lean>.
- Oliver Nash, `Mathlib/MeasureTheory/Covering/DensityTheorem.lean`, `IsUnifLocDoublingMeasure.ae_tendsto_average, through RadialEssentialBoundary`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Covering/DensityTheorem.lean>.
