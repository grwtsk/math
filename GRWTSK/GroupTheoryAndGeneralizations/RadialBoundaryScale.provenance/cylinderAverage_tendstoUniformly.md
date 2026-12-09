# `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_tendstoUniformly`

Authors: grwtsk contributors.

## Exact source identity

- Canonical declaration: `GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_tendstoUniformly` in [RadialBoundaryScale.lean](../RadialBoundaryScale.lean).
- Exact Lean source SHA-256: `ada9190ca8eb13d5d601e7a6ca8219685bead9fee0ed5e27a7bc9a1705f19acb`.
- Local source: *Radial differentiation across dimensions*, supplied edition dated 7 December 2026; Sections 8.1–8.4, especially Theorem 8.1 and its proof.
- Report PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a supplied local report, not an external publication; no stable public report URL or externally established authorship is asserted. The coordinating source task is [grwtsk/math issue 1869](https://github.com/grwtsk/math/issues/1869).
- Classification: direct formalization of the indicated report method or a local consequence supporting it. Imported upstream theorems are adaptations/dependencies, not new proofs of their external literature.
- Environment: Lean 4.34.1; mathlib4 `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Exact elaborated hypotheses and conclusion

The following is the source-bound `#check @` output. It includes the implicit type and typeclass assumptions; no certificate predicate or report conclusion is silently added.

```lean
@GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage_tendstoUniformly : ∀ {A : Type u_1} {Ω : Type u_2}
  [inst : MeasurableSpace Ω] (code : Ω → ℕ → A) (κ : ℕ → Ω → MeasureTheory.Measure Ω) (f : Ω → ℝ) {C α : ℝ}
  [∀ (n : ℕ) (x : Ω), MeasureTheory.IsProbabilityMeasure (κ n x)],
  0 ≤ C →
    0 < α →
      (∀ (x y : Ω), |f y - f x| ≤ C * GRWTSK.RadialDifferentiation.BoundaryScale.prefixDistance (code y) (code x) ^ α) →
        (∀ (n : ℕ) (x : Ω), ∀ᵐ (y : Ω) ∂κ n x, y ∈ GRWTSK.RadialDifferentiation.BoundaryScale.codedCylinder code x n) →
          (∀ (n : ℕ) (x : Ω), MeasureTheory.Integrable f (κ n x)) →
            TendstoUniformly (GRWTSK.RadialDifferentiation.BoundaryScale.cylinderAverage κ f) f Filter.atTop
```

## Analytical correspondence and consumer

The actual PiNat first-difference metric is ultrametric and its depth-n cylinders have diameter at most 2^(-n). Finite increments telescope. Integrating a Hölder bound against an actual probability measure supported in a cylinder gives the uniform error estimate, and the estimate tends to zero. Finite-prefix information is an explicit filtration whose supremum is the product sigma-algebra, allowing the pinned martingale convergence theorem to give a.e. and L1 recovery.

This individual declaration is the step named by its exact statement above; auxiliary identities and structural lemmas are local consequences, not separately attributed publication theorems. Its consumer is the concrete construction or reconstruction in `RadialBoundaryScale` and the explicitly importing companion modules.

## Representation, retained hypotheses, and unresolved bridges

The metric is the visual scale epsilon=log 2. The inverse-letter map in reducedWords is explicit; the proof only establishes closedness of its no-immediate-cancellation constraint. The identification with the abstract Gromov boundary of a free-group Cayley graph, its canonical non-backtracking probability, arbitrary-epsilon visual metrics, Hausdorff dimension, quasisymmetric invariance, and L2 energy identity are not supplied here. The cylinder-average probability/support/integrability premises remain explicit. The product-filtration convergence holds for any finite measure and every integrable real observable.

An observable determined by finitely many letters can be nonconstant while all later depth increments vanish. The exact finite-prefix and zero-increment theorems record this, so depth differences are not represented as classical smooth radial derivatives.

## Pinned upstream source correspondence

The following identifies the module's relevant existing infrastructure. The checked Lean proof records which of these, or preceding local lemmas, the individual declaration actually invokes.

- Sébastien Gouëzel, `Mathlib/Topology/MetricSpace/PiNat.lean`, `PiNat.dist_triangle_nonarch; PiNat.mem_cylinder_iff_dist_le`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/PiNat.lean>.
- Kexing Ying, `Mathlib/Probability/Martingale/Convergence.lean`, `MeasureTheory.tendsto_ae_condExp; MeasureTheory.tendsto_eLpNorm_condExp`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/Martingale/Convergence.lean>.
- Mathlib contributors, `Mathlib/MeasureTheory/Integral/Bochner/Basic.lean`, `norm_integral_le_of_norm_le_const; integral_eq_const`. <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Integral/Bochner/Basic.lean>.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `ada9190ca8eb13d5d601e7a6ca8219685bead9fee0ed5e27a7bc9a1705f19acb`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GroupTheoryAndGeneralizations.RadialBoundaryScale`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
