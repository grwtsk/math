# `GRWTSK.RadialDifferentiation.FatCantorRadialization.frontier_radialize`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.FatCantorRadialization.frontier_radialize` in [RadialFatCantorRadialization.lean](../RadialFatCantorRadialization.lean).
- Exact Lean source SHA-256: `dff24a4ee77bc09633f7905226439313fd7738b579ddff700987d90d3f956ba6`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Section 9.5, page 20, equation (9.8), and the following pole discussion, with the zero-dimensional convention from Section 2.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
@GRWTSK.RadialDifferentiation.FatCantorRadialization.frontier_radialize : ∀ {E : Type u_1} [inst : NormedAddCommGroup E]
  [NormedSpace ℝ E] [Nontrivial E] {C : Set ℝ},
  IsClosed C →
    interior C = ∅ →
      frontier (GRWTSK.RadialDifferentiation.FatCantorRadialization.radialize C) =
        GRWTSK.RadialDifferentiation.FatCantorRadialization.radialize C
```

## Analytical correspondence and consumer

The radial set is the preimage of the real set under the norm. A unit direction exists even at the origin in every nontrivial real normed space. Moving along that direction realizes every nearby positive radius. An open ball in a radialized set would therefore produce a real interval in the radius set, contradicting its empty interior. The norm is one-Lipschitz, while a radial point realizes the reverse distance bound, proving exact equality of infimum distances. These general results are instantiated by the concrete Smith–Volterra set.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialFatCantorRadialization` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

Closedness is general. Empty interior, nowhere density, frontier equality, and the exact distance formula are proved in nontrivial real normed spaces, including infinite-dimensional spaces. The distance theorem retains nonemptiness and nonnegative radii. Compactness additionally requires ProperSpace. In a subsingleton space the actual radial set is the entire space and its intrinsic frontier is empty. Volume and pointwise density are separate proofs in RadialFatCantorVolume, not consequences of the topology.

At the pole, the unit direction used in the existence proof is chosen and is not a canonical differentiable direction field. The distance equality is pointwise and does not by itself transport measure density or derivatives under the nonsmooth norm map at zero. No claim here identifies all topological-boundary points with essential-boundary points.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Yury Kudryashov, Patrick Massot, Eric Wieser, and Yaël Dillies, `Mathlib/Analysis/Normed/Module/RCLike/Real.lean`, `exists_norm_eq; norm_smul_of_nonneg`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Module/RCLike/Real.lean>.
- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/HausdorffDistance.lean`, `Metric.le_infDist; Metric.infDist_le_dist_of_mem`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/HausdorffDistance.lean>.
- Mathlib contributors, `Mathlib/Analysis/Normed/Group/Basic.lean`, `dist_norm_norm_le`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/Basic.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `dff24a4ee77bc09633f7905226439313fd7738b579ddff700987d90d3f956ba6`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorRadialization`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
