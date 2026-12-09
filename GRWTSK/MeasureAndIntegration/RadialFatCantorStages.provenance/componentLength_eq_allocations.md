# `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_eq_allocations`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_eq_allocations` in [RadialFatCantorStages.lean](../RadialFatCantorStages.lean).
- Exact Lean source SHA-256: `3489b2af74376184374a29ea508e1633f2121bac5d77d58ad3174e21e13fef17`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Section 9.2 total removed length; Section 9.3 displayed retained-length and missing-mass formulas.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
GRWTSK.RadialDifferentiation.FatCantorStages.componentLength_eq_allocations : ∀ (n : ℕ),
  GRWTSK.RadialDifferentiation.FatCantorStages.componentLength n =
    GRWTSK.RadialDifferentiation.FatCantorStages.allocatedRetainedMass n +
      GRWTSK.RadialDifferentiation.FatCantorStages.allocatedMissingMass n
```

## Analytical correspondence and consumer

The explicit geometric powers satisfy the two-child-plus-gap recurrence and exact finite conservation. A geometric series sums the removed total to one half. The retained total tends to one half and each component length tends to zero. The ratio of allocated missing mass to the next retained length is bounded by 2(1/2)^n and therefore tends to zero.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialFatCantorStages` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

gapLength n denotes report stage n+1; componentLength n denotes the retained intervals after n deletions. retainedTotal and allocated masses are numerical expressions in this module. Their equality with actual stage and component measures is proved by RadialSmithVolterraCantor and RadialFatCantorEndpoints, not inferred from naming these expressions.

Numerical conservation alone does not establish disjointness, existence of a nested set, or a limiting set measure. The concrete interval-family and measure-continuity arguments are separate companion proofs.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Mathlib contributors, `Mathlib/Analysis/SpecificLimits/Basic.lean`, `hasSum_geometric_of_lt_one; tendsto_pow_atTop_nhds_zero_of_lt_one`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecificLimits/Basic.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3489b2af74376184374a29ea508e1633f2121bac5d77d58ad3174e21e13fef17`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorStages`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
