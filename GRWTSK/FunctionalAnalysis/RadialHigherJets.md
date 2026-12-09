# Explicit all-order radial jets: source map

Authors: grwtsk contributors.

## Source identity and consumer

The maintained source is [RadialHigherJets.lean](RadialHigherJets.lean),
namespace `GRWTSK.Analysis.RadialHigherJets`. It closes the displayed
singleton/pair formula and exact even-axis pairing coefficient from the local
report. Its consumer is the complete Fréchet derivative of squared-radius
radial observables in any real inner product space.

The local source is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 3.4, Theorem 3.1, equation (3.12), and the immediately
following even-axis pairing identity on page 8. The supplied PDF has SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
The exact checked Lean source has SHA-256
`0a085b6590183fbfa2650e959660e3fe224d8cbf67ad2cf31e2ffb10be02c31e`.
The report is a local mathematical source, not an external publication or
a novelty certificate.

## Primary analytical argument

Let `S(a,b)=(a,‖b‖²)` and `U=φ∘S`. The actual first derivative of `S` sends
`(α,h)` to `(α,2⟪b,h⟫)`. Its actual second derivative sends a pair of directions
to `(0,2⟪h,k⟫)` and is independent of the base point. Differentiating this
constant second derivative proves the third derivative is zero. The defining
recursion for iterated derivatives then proves the zero cutoff at every order
at least three.

The proved higher chain rule from `RadialCalculus` is unfolded into Mathlib's
actual finite Faà di Bruno sum. Every partition block has positive size. If a
partition has a block of size at least three, its argument in the outer
multilinear derivative is zero, so that entire summand is zero. Filtering
these zero summands leaves exactly the singleton/pair partitions. The
remaining inner derivatives are replaced by the explicit first and second
block vectors, using the proved equality with their actual iterated
derivatives. Thus the maintained sum is derived from actual calculus; it is
not postulated as a derivative certificate.

On the axis with purely transverse directions, each singleton block vector
is zero. A pair block contributes `2⟪h_i,h_j⟫ • (0,1)`. Multilinearity pulls
these scalars out of the outer derivative. The sum therefore reduces to
complete pairings. The partition's equivalence between the disjoint union
of its blocks and `Fin (2*m)` proves that a pair partition has exactly `m`
blocks. Consequently the common factor is exactly `2^m`, and the common
profile value is the actual `m`th derivative evaluated on `m` copies of
`(0,1)`. The resulting theorem is

`D^(2m) U(a,0)[(0,h_1),…,(0,h_(2m))]`

`= (2^m * Σ_pairings Π_pairs ⟪h_i,h_j⟫) • D^m φ(a,0)[(0,1),…,(0,1)]`.

The scalar-valued case is the report's exact coefficient and pairing
formula. The source also permits an arbitrary real normed codomain, where
scalar multiplication replaces scalar multiplication written as a product.

## Representation and retained hypotheses

The finite index type is Mathlib's `OrderedFinpartition n`. A block is
parametrized in increasing order, blocks are disjoint and cover `Fin n`, and
their greatest elements are in increasing order. The ordering is canonical,
so the sum has one term for each ordinary set partition, rather than one for
each ordering of its blocks. Indices are zero-based in Lean and one-based in
the report. These representation choices introduce no multiplicity factor.

`singletonPairPartitions n` filters by block size at most two; positive block
size is part of `OrderedFinpartition`, and `mem_singletonPairPartitions`
proves the exact equivalence with sizes one or two. `squaredRadialBlock`
contains the explicit coordinate formulas, with dependent casts only to
access the first or second element of a block. `pairPartitions` filters by
size exactly two, and `pairingWeight` is the product of the corresponding
inner products. `verticalJet` is defined by the actual `iteratedFDeriv` of the
profile, not by a separately assumed ordinary derivative.

The full formula assumes `ContDiffAt ℝ N φ (S p)` and `n≤N`; it applies to
every tuple of `n` directions. The even-axis formula assumes the corresponding
local regularity through order `2*m`. Neither finite-dimensionality nor
completeness of the real inner product space is assumed. No analyticity or
convergence of an infinite Taylor series is asserted. The finite-sum formulas
include order zero through the unique empty partition. Odd transverse axis
jets were already proved to vanish in `RadialCalculus`.

## Individual declaration correspondence

Every declaration below has prefix `GRWTSK.Analysis.RadialHigherJets.`.

| Declaration | Exact report correspondence and proof role |
|---|---|
| `iteratedFDeriv_squaredRadialData_one` | Theorem 3.1's singleton vector, expressed as the actual first iterated derivative. |
| `iteratedFDeriv_squaredRadialData_two` | Theorem 3.1's pair vector, derived by differentiating the first derivative. |
| `iteratedFDeriv_squaredRadialData_three` | The first zero derivative in Theorem 3.1's quadratic cutoff argument. |
| `iteratedFDeriv_squaredRadialData_eq_zero` | Theorem 3.1: every derivative of `S` of order at least three vanishes as an actual multilinear-map-valued function. |
| `squaredRadialBlock_eq_iteratedFDeriv` | Exact bridge between the explicit singleton/pair vectors and actual derivatives for every positive block size. |
| `mem_singletonPairPartitions` | The finite filter is exactly the report's partitions into blocks of size one or two. |
| `iteratedFDeriv_radialLift_partition_sum` | Actual higher chain rule unfolded into the complete finite ordered-partition sum. |
| `iteratedFDeriv_radialLift_singleton_pair_sum` | Direct formalization of Theorem 3.1, equation (3.12), with all larger-block zero terms removed and explicit block vectors substituted. |
| `mem_pairPartitions` | Exact characterization of the report's complete pairings. |
| `squaredRadialBlock_axis_transverse` | At the transverse axis, singletons vanish and pairs are `2⟪h_i,h_j⟫ • (0,1)`. |
| `pairingWeight_eq_zero_of_not_pairs` | A non-pair block forces the axis scalar product contribution to zero. |
| `partition_axis_contraction` | Multilinear extraction of the factors two and inner products from each actual profile derivative. |
| `iteratedFDeriv_radialLift_axis_pair_sum` | The axis derivative sum retains precisely complete pairings. |
| `pair_partition_length` | A pairing of `2*m` directions has exactly `m` blocks, proved from the partition's disjoint-union equivalence. |
| `iteratedFDeriv_radialLift_axis_even_pairing` | Direct formalization of the even-axis formula following equation (3.12), including its exact `2^m` coefficient and complete inner-product pairing sum. |

## Exact dependencies

The local dependency [RadialCalculus.lean](RadialCalculus.lean) has SHA-256
`a45eaf2ddb75cbe2f70770bad9a7a1c136ce6747ba5dd826f6539be71ceb4366`.
Its actual first/second differential proofs and
`iteratedFDeriv_radialLift_at` are used directly.

All upstream declarations are imported at mathlib4 revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with Lean 4.34.1:

- Sébastien Gouëzel, `OrderedFinpartition`, `OrderedFinpartition.equivSigma`,
  `FormalMultilinearSeries.taylorComp`, and
  `FormalMultilinearSeries.compAlongOrderedFinpartition_apply`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ContDiff/FaaDiBruno.lean>.
- Sébastien Gouëzel, `iteratedFDeriv_succ_apply_left`,
  `DifferentiableAt.iteratedFDeriv_succ_apply_left'`, and the actual recursive
  definition of `iteratedFDeriv`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/ContDiff/FTaylorSeries.lean>.
- Mathlib contributors, `ContinuousMultilinearMap.map_coord_zero` and
  `ContinuousMultilinearMap.map_smul_univ`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Algebra/Module/Multilinear/Basic.lean>.

## Comparison and verification scope

The primary argument follows the quadratic cutoff and finite chain rule.
An alternative derivation would expand the squared-radius increment and
compare homogeneous Taylor coefficients. That alternate route is not
formalized here, and no independent proof review is claimed. Independent
human review and an exact-statement novelty assessment are `NOT_RUN`.

The complete second-order pair term is essential: for `φ(a,s)=s`, the
transverse Hessian is twice the inner product, including tangent directions
to a fixed-radius sphere. Retaining only radial first-order variations would
lose this term. Likewise, all orders here refer to Fréchet derivatives on
arbitrary direction tuples, not merely repeated derivatives along one ray.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `0a085b6590183fbfa2650e959660e3fe224d8cbf67ad2cf31e2ffb10be02c31e`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 15 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionalAnalysis.RadialHigherJets`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
