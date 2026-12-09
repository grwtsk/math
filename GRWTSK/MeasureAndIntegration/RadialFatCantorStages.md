# Exact Smith–Volterra stage arithmetic: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialFatCantorStages.lean](RadialFatCantorStages.lean). Source SHA-256:
`3489b2af74376184374a29ea508e1633f2121bac5d77d58ad3174e21e13fef17`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 9.2 total removed length; Section 9.3 displayed retained-length and missing-mass formulas. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

The explicit geometric powers satisfy the two-child-plus-gap recurrence and exact finite conservation. A geometric series sums the removed total to one half. The retained total tends to one half and each component length tends to zero. The ratio of allocated missing mass to the next retained length is bounded by 2(1/2)^n and therefore tends to zero.

gapLength n denotes report stage n+1; componentLength n denotes the retained intervals after n deletions. retainedTotal and allocated masses are numerical expressions in this module. Their equality with actual stage and component measures is proved by RadialSmithVolterraCantor and RadialFatCantorEndpoints, not inferred from naming these expressions.

Numerical conservation alone does not establish disjointness, existence of a nested set, or a limiting set measure. The concrete interval-family and measure-continuity arguments are separate companion proofs.

Definitions and interfaces: `gapLength`, `componentLength`, `removedAtStage`, `retainedTotal`, `allocatedRetainedMass`, `allocatedMissingMass`.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_zero` | [componentLength_zero](RadialFatCantorStages.provenance/componentLength_zero.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_pos` | [componentLength_pos](RadialFatCantorStages.provenance/componentLength_pos.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_split` | [componentLength_split](RadialFatCantorStages.provenance/componentLength_split.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_eq_allocations` | [componentLength_eq_allocations](RadialFatCantorStages.provenance/componentLength_eq_allocations.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.removedAtStage_eq` | [removedAtStage_eq](RadialFatCantorStages.provenance/removedAtStage_eq.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.retainedTotal_eq` | [retainedTotal_eq](RadialFatCantorStages.provenance/retainedTotal_eq.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.finite_removed_sum` | [finite_removed_sum](RadialFatCantorStages.provenance/finite_removed_sum.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.stage_conservation` | [stage_conservation](RadialFatCantorStages.provenance/stage_conservation.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.removedAtStage_hasSum` | [removedAtStage_hasSum](RadialFatCantorStages.provenance/removedAtStage_hasSum.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.removedAtStage_tsum` | [removedAtStage_tsum](RadialFatCantorStages.provenance/removedAtStage_tsum.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.retainedTotal_tendsto_half` | [retainedTotal_tendsto_half](RadialFatCantorStages.provenance/retainedTotal_tendsto_half.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_tendsto_zero` | [componentLength_tendsto_zero](RadialFatCantorStages.provenance/componentLength_tendsto_zero.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.quarter_pow_eq_half_pow_sq` | [quarter_pow_eq_half_pow_sq](RadialFatCantorStages.provenance/quarter_pow_eq_half_pow_sq.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.endpoint_error_bound` | [endpoint_error_bound](RadialFatCantorStages.provenance/endpoint_error_bound.md) |
| `GRWTSK.RadialDifferentiation.FatCantorStages.endpoint_error_tendsto_zero` | [endpoint_error_tendsto_zero](RadialFatCantorStages.provenance/endpoint_error_tendsto_zero.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3489b2af74376184374a29ea508e1633f2121bac5d77d58ad3174e21e13fef17`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 15 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorStages`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Mathlib contributors, `Mathlib/Analysis/SpecificLimits/Basic.lean`, `hasSum_geometric_of_lt_one; tendsto_pow_atTop_nhds_zero_of_lt_one`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecificLimits/Basic.lean>.
