# `GRWTSK.RadialDifferentiation.FatCantorVolume.volume_real_radialize_of_positive`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.FatCantorVolume.volume_real_radialize_of_positive` in [RadialFatCantorVolume.lean](../RadialFatCantorVolume.lean).
- Exact Lean source SHA-256: `e16d7e6ed155abd8115112634c193635c0a796e0f965ab22cc45803ef8433403`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Section 9.5, page 20, equation (9.8), and the following pole discussion.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
@GRWTSK.RadialDifferentiation.FatCantorVolume.volume_real_radialize_of_positive : ∀ {E : Type u_1}
  [inst : NormedAddCommGroup E] [inst_1 : NormedSpace ℝ E] [Nontrivial E] [inst_3 : MeasurableSpace E] [BorelSpace E]
  [FiniteDimensional ℝ E] (μ : MeasureTheory.Measure E) [μ.IsAddHaarMeasure] {S : Set ℝ},
  MeasurableSet S →
    S ⊆ Set.Ioi 0 →
      μ.real (GRWTSK.RadialDifferentiation.FatCantorRadialization.radialize S) =
        ↑(Module.finrank ℝ E) * μ.real (Metric.ball 0 1) * ∫ (t : ℝ) in S, t ^ (Module.finrank ℝ E - 1)
```

## Analytical correspondence and consumer

Pinned Haar polar integration converts the actual radial set measure into the weighted integral of its actual radius set. The concrete endpoint estimates bound missing one-dimensional length near zero by 8r². Bounding the polar weight by r^(d−1) and dividing by the Haar ball volume gives relative missing volume at most 8dr. This proves pole density one. Positive finite radial measure, almost-everywhere full boundary density, essential-boundary nullity, and genuine zero Fréchet distance derivatives follow from that estimate and the established differentiation theorem.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialFatCantorVolume` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

The volume and pole conclusions require positive finite dimension, represented by Nontrivial E and FiniteDimensional ℝ E, and an additive Haar measure on a Borel real normed space. The topology of the same set in infinite dimension is covered separately and is not furnished with a nonexistent infinite-dimensional Lebesgue measure. The density-one-half statement for positive-radius deleted-gap endpoint spheres is not formalized here; it needs a separate local measure transport argument near those spheres. The zero-dimensional intrinsic-boundary exception is proved by RadialFatCantorRadialization.

The origin is a topological-boundary point but has density one, so it is not in the density-defined essential boundary. The one-dimensional radius set itself has symmetric density one half at zero; radialization uses positive radii and the polar weight, explaining the different pole density. This module proves that change by integration, not by an asserted density-preservation principle.

## Totalized real measure and integral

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

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Yury Kudryashov, `Mathlib/MeasureTheory/Constructions/HaarToSphere.lean`, `integral_fun_norm_addHaar`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Constructions/HaarToSphere.lean>.
- Floris van Doorn and Sébastien Gouëzel, `Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean`, `Measure.addHaar_real_closedBall; Measure.addHaar_sphere_of_ne_zero`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/EqHaar.lean>.
- Oliver Nash, `Mathlib/MeasureTheory/Covering/DensityTheorem.lean`, `IsUnifLocDoublingMeasure.ae_tendsto_average, through RadialEssentialBoundary`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Covering/DensityTheorem.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `e16d7e6ed155abd8115112634c193635c0a796e0f965ab22cc45803ef8433403`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorVolume`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
