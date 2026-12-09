# `GRWTSK.RadialDifferentiation.SmithVolterraCantor.left_density_error_of_rightEndpoint`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.SmithVolterraCantor.left_density_error_of_rightEndpoint` in [RadialFatCantorEndpoints.lean](../RadialFatCantorEndpoints.lean).
- Exact Lean source SHA-256: `3c704ab3b7c9aea44a8bde29edc23fab4c6ee7420c4ace005f587e3b8ba8c932`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Sections 9.1–9.3, especially the complete endpoint argument in Section 9.3.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
@GRWTSK.RadialDifferentiation.SmithVolterraCantor.left_density_error_of_rightEndpoint : ∀ {n : ℕ} {a : ℝ},
  a ∈ GRWTSK.RadialDifferentiation.SmithVolterraCantor.leftEndpoints n →
    ∀ {r : ℝ},
      0 < r →
        r ≤ GRWTSK.RadialDifferentiation.FatCantorStages.componentLength n →
          |MeasureTheory.volume.real
                    (GRWTSK.RadialDifferentiation.SmithVolterraCantor.cantorSet ∩
                      Set.Icc (a + GRWTSK.RadialDifferentiation.FatCantorStages.componentLength n - r)
                        (a + GRWTSK.RadialDifferentiation.FatCantorStages.componentLength n)) /
                  r -
                1| ≤
            8 * r
```

## Analytical correspondence and consumer

Each actual component has a recursively generated descendant family. Its limit has the allocated retained mass, giving a lower bound on the global retained mass in that component. Summing the lower bounds across the disjoint stage partition forces equality in every component and hence exact missing masses. A proved bracketing-stage lemma and the missing-mass estimate bound the one-sided density defect by 8r. One side of each deleted gap is empty and the other has density one, so both gap endpoints have density one half. The same argument handles zero and one. Shrinking components make the deleted-gap endpoints dense in the full set.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialFatCantorEndpoints` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

The density-one premises of the general endpoint criteria are discharged by concrete missing-mass estimates. All deleted gaps, both outer endpoints, exact per-component masses, density of the gap endpoints, open/closed density equivalence, essential-boundary nullity, and a.e. density one in C are proved. The endpoint set is only proved to be a dense subset of the essential boundary; no claim says it exhausts that boundary. Section 9.4 distance differentiability and Section 9.5 radialization are separate work.

Dense exceptional density-one-half points coexist with density one almost everywhere on a set of positive measure. The proof retains branch positions and uses the actual geometry; a mere sequence of stage lengths would not establish these pointwise limits.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Johannes Hölzl and Mario Carneiro, `Mathlib/MeasureTheory/Measure/Continuity.lean`, `tendsto_measure_iInter_atTop`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Continuity.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Measure/Real.lean`, `measureReal_biUnion_finset; measureReal_inter_add_sdiff`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Real.lean>.
- Oliver Nash, `Mathlib/MeasureTheory/Covering/DensityTheorem.lean`, `IsUnifLocDoublingMeasure.ae_tendsto_average, through RadialEssentialBoundary`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Covering/DensityTheorem.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3c704ab3b7c9aea44a8bde29edc23fab4c6ee7420c4ace005f587e3b8ba8c932`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorEndpoints`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
