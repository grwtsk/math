# GRWTSK.Analysis.RadialHigherJets.iteratedFDeriv_radialLift_singleton_pair_sum

Authors: grwtsk contributors.

## Full elaborated declaration type

[../RadialHigherJets.lean](../RadialHigherJets.lean); SHA-256 `0a085b6590183fbfa2650e959660e3fe224d8cbf67ad2cf31e2ffb10be02c31e`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Analysis.RadialHigherJets.iteratedFDeriv_radialLift_singleton_pair_sum`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Analysis.RadialHigherJets.iteratedFDeriv_radialLift_singleton_pair_sum : ∀ {H : Type u_1} {F : Type u_2}
  [inst : NormedAddCommGroup H] [inst_1 : InnerProductSpace ℝ H] [inst_2 : NormedAddCommGroup F]
  [inst_3 : NormedSpace ℝ F] {φ : ℝ × ℝ → F} {N : WithTop ℕ∞} {p : ℝ × H},
  ContDiffAt ℝ N φ (GRWTSK.Analysis.RadialCalculus.squaredRadialData p) →
    ∀ (n : ℕ),
      ↑n ≤ N →
        ∀ (v : Fin n → ℝ × H),
          (iteratedFDeriv ℝ n (GRWTSK.Analysis.RadialCalculus.radialLift φ) p) v =
            ∑ c ∈ GRWTSK.Analysis.RadialHigherJets.singletonPairPartitions n,
              (iteratedFDeriv ℝ c.length φ (GRWTSK.Analysis.RadialCalculus.squaredRadialData p)) fun i =>
                GRWTSK.Analysis.RadialHigherJets.squaredRadialBlock p (v ∘ c.emb i)
```

Ambient implicit instances and locally scoped variables remain exactly those
in the maintained source. The actual functions and maps, rather than a
replacement certificate predicate, occur in this statement.

## Individual analytical correspondence

Local report: *Radial differentiation across dimensions*, 7 December 2026,
Section 3.4, Theorem 3.1, equation (3.12), and the following even-axis pairing formula. Supplied PDF SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public report URL is asserted.

**Exact method:** Direct formalization of Theorem 3.1, equation (3.12), with all larger-block zero terms removed and explicit block vectors substituted.

The full primary argument, source observations, representation choices,
mathematical consumer, counterchecks, upstream theorem authors and pins, and
unresolved scope are in the corresponding individually named row and prose of
[../RadialHigherJets.md](../RadialHigherJets.md). The source is a direct local formalization or
local consequence with explicitly acknowledged foundational adaptations.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `0a085b6590183fbfa2650e959660e3fe224d8cbf67ad2cf31e2ffb10be02c31e`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialHigherJets`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
