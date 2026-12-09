# Radial fat Cantor topology and exact distance: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialFatCantorRadialization.lean](RadialFatCantorRadialization.lean). Source SHA-256:
`dff24a4ee77bc09633f7905226439313fd7738b579ddff700987d90d3f956ba6`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 9.5, page 20, equation (9.8), and the following pole discussion, with the zero-dimensional convention from Section 2. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

The radial set is the preimage of the real set under the norm. A unit direction exists even at the origin in every nontrivial real normed space. Moving along that direction realizes every nearby positive radius. An open ball in a radialized set would therefore produce a real interval in the radius set, contradicting its empty interior. The norm is one-Lipschitz, while a radial point realizes the reverse distance bound, proving exact equality of infimum distances. These general results are instantiated by the concrete Smith–Volterra set.

Closedness is general. Empty interior, nowhere density, frontier equality, and the exact distance formula are proved in nontrivial real normed spaces, including infinite-dimensional spaces. The distance theorem retains nonemptiness and nonnegative radii. Compactness additionally requires ProperSpace. In a subsingleton space the actual radial set is the entire space and its intrinsic frontier is empty. Volume and pointwise density are separate proofs in RadialFatCantorVolume, not consequences of the topology.

At the pole, the unit direction used in the existence proof is chosen and is not a canonical differentiable direction field. The distance equality is pointwise and does not by itself transport measure density or derivatives under the nonsmooth norm map at zero. No claim here identifies all topological-boundary points with essential-boundary points.

Definitions and interfaces: `radialize`, `fatRadialSet`.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.isClosed_radialize` | [isClosed_radialize](RadialFatCantorRadialization.provenance/isClosed_radialize.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.exists_unit_radialDirection` | [exists_unit_radialDirection](RadialFatCantorRadialization.provenance/exists_unit_radialDirection.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.dist_smul_radialDirection` | [dist_smul_radialDirection](RadialFatCantorRadialization.provenance/dist_smul_radialDirection.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.interior_radialize_empty` | [interior_radialize_empty](RadialFatCantorRadialization.provenance/interior_radialize_empty.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.isNowhereDense_radialize` | [isNowhereDense_radialize](RadialFatCantorRadialization.provenance/isNowhereDense_radialize.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.frontier_radialize` | [frontier_radialize](RadialFatCantorRadialization.provenance/frontier_radialize.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.infDist_radialize` | [infDist_radialize](RadialFatCantorRadialization.provenance/infDist_radialize.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.isClosed_fatRadialSet` | [isClosed_fatRadialSet](RadialFatCantorRadialization.provenance/isClosed_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.zero_mem_fatRadialSet` | [zero_mem_fatRadialSet](RadialFatCantorRadialization.provenance/zero_mem_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.fatRadialSet_subset_unitClosedBall` | [fatRadialSet_subset_unitClosedBall](RadialFatCantorRadialization.provenance/fatRadialSet_subset_unitClosedBall.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.interior_fatRadialSet_empty` | [interior_fatRadialSet_empty](RadialFatCantorRadialization.provenance/interior_fatRadialSet_empty.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.isNowhereDense_fatRadialSet` | [isNowhereDense_fatRadialSet](RadialFatCantorRadialization.provenance/isNowhereDense_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.frontier_fatRadialSet` | [frontier_fatRadialSet](RadialFatCantorRadialization.provenance/frontier_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.infDist_fatRadialSet` | [infDist_fatRadialSet](RadialFatCantorRadialization.provenance/infDist_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.isCompact_fatRadialSet` | [isCompact_fatRadialSet](RadialFatCantorRadialization.provenance/isCompact_fatRadialSet.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.fatRadialSet_of_subsingleton` | [fatRadialSet_of_subsingleton](RadialFatCantorRadialization.provenance/fatRadialSet_of_subsingleton.md) |
| `GRWTSK.RadialDifferentiation.FatCantorRadialization.frontier_fatRadialSet_of_subsingleton` | [frontier_fatRadialSet_of_subsingleton](RadialFatCantorRadialization.provenance/frontier_fatRadialSet_of_subsingleton.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `dff24a4ee77bc09633f7905226439313fd7738b579ddff700987d90d3f956ba6`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 17 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.MeasureAndIntegration.RadialFatCantorRadialization`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Yury Kudryashov, Patrick Massot, Eric Wieser, and Yaël Dillies, `Mathlib/Analysis/Normed/Module/RCLike/Real.lean`, `exists_norm_eq; norm_smul_of_nonneg`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Module/RCLike/Real.lean>.
- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/HausdorffDistance.lean`, `Metric.le_infDist; Metric.infDist_le_dist_of_mem`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/HausdorffDistance.lean>.
- Mathlib contributors, `Mathlib/Analysis/Normed/Group/Basic.lean`, `dist_norm_norm_le`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/Basic.lean>.
