# GRWTSK.FunctionalAnalysis.CompactResolventConvergence.tendsto_of_variational_minimizers

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [CompactResolventConvergence.lean](../CompactResolventConvergence.lean), namespace `GRWTSK.FunctionalAnalysis.CompactResolventConvergence`.
The source file SHA-256 is `1bc3d2f139607e643583b6d4003433f28b1665837d4245ac7f52fa1f8eb5faa1`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.CompactResolventConvergence.tendsto_of_variational_minimizers`. This record identifies the source by digest; the publication
commit containing this record also contains those exact Lean bytes.

This is a local analytic derivation for issue #1864. It is not identified as a
formalization of an external paper theorem, and no prior-art novelty claim is made.
The local analytic draft `interval_operator_convergence.md` has SHA-256
`881041b493f3ac8297c89c53594f84da945a2019d590f13d8da82e07d5260dec`.
That draft contains broader results than this declaration; its existence is not
used as formal evidence. Imported Lean source is credited to the authors in the
pinned maintained files and to Mathlib contributors. Local source attribution is
`grwtsk contributors`; AI assistance supplied source drafting and checking.

The following is the elaborated type of this exact constant, including its
ambient assumptions. It was extracted from the checked module:

```lean
∀ {𝕜 : Type u_1} {E : Type u_2} [inst : RCLike 𝕜] [inst_1 : NormedAddCommGroup E] [inst_2 : InnerProductSpace 𝕜 E]
  {T : ℕ → E →L[𝕜] E} {R : E →L[𝕜] E} (q : ℕ → E → ℝ) (perturb : E → E → ℝ),
  (∀ (f : E), Monotone fun n => q n f) →
    (∀ (n : ℕ), Continuous (q n)) →
      (∀ (h : E), Continuous (perturb h)) →
        (∀ (h : E) (n : ℕ) (f : E), q n ((T n) h) + perturb h ((T n) h) ≤ q n f + perturb h f) →
          (∀ (h : E),
              GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUniqueMinimizer
                (fun f => GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitValue q f + perturb h f)
                (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitDomain q) (R h)) →
            (∀ (n : ℕ) (x y : E), inner 𝕜 ((T n) x) y = inner 𝕜 x ((T n) y)) →
              (∀ (x y : E), inner 𝕜 (R x) y = inner 𝕜 x (R y)) →
                GRWTSK.FunctionalAnalysis.CompactResolventConvergence.UnitImageCompact T →
                  IsCompactOperator ⇑↑R → Filter.Tendsto T Filter.atTop (nhds R)
```

## Primary argument and mathematical comparison

A variational norm-convergence theorem. The finite operators supply actual
minimizers of the finite-head functionals; the compact exact operator supplies
the unique minimizers of the supremum form. Strong convergence is derived by
`tendsto_minimizers`, then upgraded using symmetry and compactness.

Neither strong nor norm operator convergence is a hypothesis. Existence and
uniqueness of these physical minimizers must be established when this theorem
is instantiated for an interval operator.

UnitImageCompact means that images of arbitrary unit vectors at stage indices tending to infinity admit a strongly convergent subsequence. First, subtracting one compact operator preserves this property: extract a convergent stage-image subsequence, then a further subsequence on which the fixed compact operator images converge. For symmetric operators converging strongly to zero, suppose a uniform unit-sphere bound fails. Choose unit witnesses at escaping indices and extract a strong limit y of their images. Symmetry moves the operator onto the fixed vector y; Cauchy–Schwarz then bounds the corresponding inner products by the norm of the operator applied to y, which tends to zero. The image convergence makes the same inner products tend to the inner product of y with itself, forcing y = 0 and contradicting the witnesses. Unit-sphere bounds control the genuine continuous-linear-map norm. Subtracting the compact symmetric limit proves the norm upgrade. For the variational specialization, fixed-head minimizer convergence gives strong convergence on unit inputs, and linearity extends it to all inputs. Finally, comparison of a shifted minimizer with zero, the common quadratic lower bound, and Cauchy–Schwarz give the conservative norm and energy budgets used later. The argument explicitly distinguishes asymptotic image compactness from compactness of individual stages.

The operator results use actual bounded RCLike-linear maps on an inner-product space and their ordinary operator-norm topology. UnitImageCompact quantifies over every escaping index sequence and every sequence of unit inputs; it is not a statement that each stage is compact. The strong-to-norm theorem retains symmetry of both the stages and limit, strong convergence, UnitImageCompact, and compactness of the fixed limiting map. The variational versions replace the strong-convergence premise with monotone continuous real heads, a continuous common perturbation, actual finite-stage minimizing comparisons, and an exact unique-minimizer characterization, while retaining image compactness and compactness of the limit. The budget lemma needs q(0)=0, q(u) ≥ -B‖u‖², B≥0, s>B, ‖h‖≤1, and comparison with zero; it does not assume that q is homogeneous. Later modules prove these retained inputs from tail control and actual stage inverses.

## Consumer and hostile checks

Issue grwtsk/math#1864: the operator-norm upgrade after the interval energy compactness argument. LowBandCompactness provides UnitImageCompact from bounded inverse-image energies. MonotoneResolventTail derives both compactness inputs and applies the variational resolvent theorem. MonotoneStageResolvent subsequently constructs the actual minimizing inverse maps.

Symmetry is substantive. On l², the rank-one maps T_n x = ⟨e_n,x⟩ e_1 converge strongly to zero and have uniformly compact images, but their norms stay 1; they are not symmetric. Conversely the symmetric projections onto e_n converge strongly to the compact zero operator with norms 1, and fail UnitImageCompact. Thus neither symmetry nor asymptotic image compactness can be dropped. The zero-dimensional space causes no difficulty: the unit-sphere condition is vacuous and the operator norm is zero. The variational characterization is not asserted to prove existence of exact minimizers in this module.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Mathlib pin d13f23b723b8a846827a245b89c10fc7d3f11612. IsCompactOperator.isCompact_closure_image_closedBall: Mathlib/Analysis/Normed/Operator/Compact/Basic.lean. IsCompact.tendsto_subseq: Mathlib/Topology/Sequences.lean. ContinuousLinearMap.opNorm_le_of_unit_norm: Mathlib/Analysis/Normed/Operator/Basic.lean. norm_inner_le_norm and re_inner_le_norm: Mathlib/Analysis/InnerProductSpace/Basic.lean. Local dependency: MonotoneFormFloor.tendsto_minimizers in GRWTSK/FunctionalAnalysis/MonotoneFormFloor.lean. The compactness/symmetry contradiction and explicit minimizer budgets are local analytic derivations.

- [Research target: grwtsk/math#1864](https://github.com/grwtsk/math/issues/1864).
- [Maintained repository comparison revision](https://github.com/grwtsk/math/tree/954d1291f53fff12a0a4d505a2795f793193d74e).
- [Pinned Mathlib source](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612).
- [Pinned Lean compiler](https://github.com/leanprover/lean4/tree/5045d0056413266e57c625dcd7c365b10e377c52).

## Verification and trust boundary

At the source digest above, using Lean 4.34.1 (compiler commit
`5045d0056413266e57c625dcd7c365b10e377c52`) and Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`:

- Elaboration/typechecking with `-DwarningAsError=true`: **PASS**.
- Targeted Lake build of the integrated module dependency graph: **PASS**.
- `leanchecker GRWTSK.FunctionalAnalysis.CompactResolventConvergence` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
