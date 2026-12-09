# GRWTSK.Topology.RadialBoundaryTransport.integral_encodeObservable

Authors: grwtsk contributors.

## Full elaborated declaration type

[../RadialBoundaryTransport.lean](../RadialBoundaryTransport.lean); SHA-256 `1528328a5a6b4a5c211e980caf69e3342d70f81e8b254284d6f51cc2e7130cb5`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Topology.RadialBoundaryTransport.integral_encodeObservable`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Topology.RadialBoundaryTransport.integral_encodeObservable : ∀ {X : Type u_1} {Y : Type u_2} {V : Type u_3}
  [inst : TopologicalSpace X] [inst_1 : TopologicalSpace Y] [inst_2 : MeasurableSpace X] [BorelSpace X]
  [inst_4 : MeasurableSpace Y] [BorelSpace Y] [inst_6 : NormedAddCommGroup V] [inst_7 : NormedSpace ℝ V] (h : X ≃ₜ Y)
  (μ : MeasureTheory.Measure X) (f : X → V),
  ∫ (y : Y),
      GRWTSK.Topology.RadialBoundaryTransport.encodeObservable h f
        y ∂GRWTSK.Topology.RadialBoundaryTransport.transportMeasure h μ =
    ∫ (x : X), f x ∂μ
```

Ambient implicit instances and locally scoped variables remain exactly those
in the maintained source. The actual functions and maps, rather than a
replacement certificate predicate, occur in this statement.

## Individual analytical correspondence

Local report: *Radial differentiation across dimensions*, 7 December 2026,
Sections 2.5, 8.4 and 11. Supplied PDF SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.

**Exact method:** Sections 8.4 and 11: the measurable embedding change-of-variables theorem preserves the actual Bochner integral.

The full primary argument, source observations, representation choices,
mathematical consumer, counterchecks, upstream theorem authors and pins, and
unresolved scope are in the corresponding individually named row and prose of
[../RadialBoundaryTransport.md](../RadialBoundaryTransport.md). The source is a direct local formalization or
local consequence with explicitly acknowledged foundational adaptations.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `1528328a5a6b4a5c211e980caf69e3342d70f81e8b254284d6f51cc2e7130cb5`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialBoundaryTransport`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
