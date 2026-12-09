# Symbolic boundary scale reconstruction: source correspondence

Authors: grwtsk contributors.

Maintained source: [RadialBoundaryScale.lean](RadialBoundaryScale.lean). Source SHA-256:
`ada9190ca8eb13d5d601e7a6ca8219685bead9fee0ed5e27a7bc9a1705f19acb`.

The local report is *Radial differentiation across dimensions*, edition dated
7 December 2026, Sections 8.1–8.4, especially Theorem 8.1 and its proof. Report SHA-256:
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This local report is not represented as an external publication.

## Primary argument and precise scope

The actual PiNat first-difference metric is ultrametric and its depth-n cylinders have diameter at most 2^(-n). Finite increments telescope. Integrating a Hölder bound against an actual probability measure supported in a cylinder gives the uniform error estimate, and the estimate tends to zero. Finite-prefix information is an explicit filtration whose supremum is the product sigma-algebra, allowing the pinned martingale convergence theorem to give a.e. and L1 recovery.

The metric is the visual scale epsilon=log 2. The inverse-letter map in reducedWords is explicit; the proof only establishes closedness of its no-immediate-cancellation constraint. The identification with the abstract Gromov boundary of a free-group Cayley graph, its canonical non-backtracking probability, arbitrary-epsilon visual metrics, Hausdorff dimension, quasisymmetric invariance, and L2 energy identity are not supplied here. The cylinder-average probability/support/integrability premises remain explicit. The product-filtration convergence holds for any finite measure and every integrable real observable.

An observable determined by finitely many letters can be nonconstant while all later depth increments vanish. The exact finite-prefix and zero-increment theorems record this, so depth differences are not represented as classical smooth radial derivatives.

Definitions and interfaces: `prefixDistance`, `reducedWords`, `scaleIncrement`, `codedCylinder`, `cylinderAverage`, `prefixFiltration`.

## Individual theorem records

Each record contains the exact elaborated type, individual source digest and
axiom result, report locator, representation changes, consumer, and limitations.

| Fully qualified declaration | Individual provenance |
|---|---|
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefixDistance_self` | [prefixDistance_self](RadialBoundaryScale.provenance/prefixDistance_self.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefixDistance_nonneg` | [prefixDistance_nonneg](RadialBoundaryScale.provenance/prefixDistance_nonneg.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefixDistance_eq_of_ne` | [prefixDistance_eq_of_ne](RadialBoundaryScale.provenance/prefixDistance_eq_of_ne.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefixDistance_ultrametric` | [prefixDistance_ultrametric](RadialBoundaryScale.provenance/prefixDistance_ultrametric.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.mem_cylinder_iff_prefixDistance_le` | [mem_cylinder_iff_prefixDistance_le](RadialBoundaryScale.provenance/mem_cylinder_iff_prefixDistance_le.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.cylinder_diameter_bound` | [cylinder_diameter_bound](RadialBoundaryScale.provenance/cylinder_diameter_bound.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.isClosed_reducedWords` | [isClosed_reducedWords](RadialBoundaryScale.provenance/isClosed_reducedWords.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.reconstruction_finite` | [reconstruction_finite](RadialBoundaryScale.provenance/reconstruction_finite.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.increment_zero_of_eventually_exact` | [increment_zero_of_eventually_exact](RadialBoundaryScale.provenance/increment_zero_of_eventually_exact.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_eq_of_constant` | [cylinderAverage_eq_of_constant](RadialBoundaryScale.provenance/cylinderAverage_eq_of_constant.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_holder_error` | [cylinderAverage_holder_error](RadialBoundaryScale.provenance/cylinderAverage_holder_error.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.holder_error_tendsto_zero` | [holder_error_tendsto_zero](RadialBoundaryScale.provenance/holder_error_tendsto_zero.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_tendstoUniformly` | [cylinderAverage_tendstoUniformly](RadialBoundaryScale.provenance/cylinderAverage_tendstoUniformly.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_exact_of_prefix_dependence` | [cylinderAverage_exact_of_prefix_dependence](RadialBoundaryScale.provenance/cylinderAverage_exact_of_prefix_dependence.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_increment_zero` | [cylinderAverage_increment_zero](RadialBoundaryScale.provenance/cylinderAverage_increment_zero.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.iSup_prefixFiltration` | [iSup_prefixFiltration](RadialBoundaryScale.provenance/iSup_prefixFiltration.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefixFiltration_zero` | [prefixFiltration_zero](RadialBoundaryScale.provenance/prefixFiltration_zero.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefix_condExp_reconstruction_ae` | [prefix_condExp_reconstruction_ae](RadialBoundaryScale.provenance/prefix_condExp_reconstruction_ae.md) |
| `GRWTSK.RadialDifferentiation.BoundaryScale.prefix_condExp_reconstruction_L1` | [prefix_condExp_reconstruction_L1](RadialBoundaryScale.provenance/prefix_condExp_reconstruction_L1.md) |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `ada9190ca8eb13d5d601e7a6ca8219685bead9fee0ed5e27a7bc9a1705f19acb`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 19 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GroupTheoryAndGeneralizations.RadialBoundaryScale`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Relevant pinned upstream sources

- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/PiNat.lean`, `PiNat.dist_triangle_nonarch; PiNat.mem_cylinder_iff_dist_le`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean>.
- Kexing Ying, `Mathlib/Probability/Martingale/Convergence.lean`, `MeasureTheory.tendsto_ae_condExp; MeasureTheory.tendsto_eLpNorm_condExp`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/Martingale/Convergence.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Integral/Bochner/Basic.lean`, `norm_integral_le_of_norm_le_const; integral_eq_const`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Integral/Bochner/Basic.lean>.
