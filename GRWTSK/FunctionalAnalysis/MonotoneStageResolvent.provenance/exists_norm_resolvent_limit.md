# GRWTSK.FunctionalAnalysis.MonotoneStageResolvent.exists_norm_resolvent_limit

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [MonotoneStageResolvent.lean](../MonotoneStageResolvent.lean), namespace `GRWTSK.FunctionalAnalysis.MonotoneStageResolvent`.
The source file SHA-256 is `4356554feb349940642e67866c4ace2a55c9a8e87e374c65d8b2b43d4229f268`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.MonotoneStageResolvent.exists_norm_resolvent_limit`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] [inst_1 : InnerProductSpace ℂ E] [CompleteSpace E] {A : ℕ → E →L[ℂ] E}
  {B s : ℝ},
  0 ≤ B →
    (∀ (n : ℕ), (↑(A n)).IsSymmetric) →
      B < s →
        (∀ (n : ℕ) (x : E), -B * ‖x‖ ^ 2 ≤ GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic (A n) x) →
          (∀ (x : E), Monotone fun n => GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic (A n) x) →
            (∀ (D : ℝ),
                0 < D →
                  ∃ K,
                    IsCompactOperator ⇑K ∧
                      ∃ N,
                        ∀ (n : ℕ),
                          N ≤ n →
                            ∀ (f : E),
                              D * ‖f - K f‖ ^ 2 ≤
                                GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic (A n) f + B * ‖f‖ ^ 2) →
              ∃ R,
                (↑R).IsSymmetric ∧
                  IsCompactOperator ⇑R ∧
                    (∀ (h : E),
                        GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUniqueMinimizer
                          (fun v =>
                            GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitValue
                                (fun n => GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic (A n)) v +
                              GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h v)
                          (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitDomain fun n =>
                            GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic (A n))
                          (R h)) ∧
                      Filter.Tendsto (fun n => GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse (A n) s)
                        Filter.atTop (nhds R)
```

## Primary argument and mathematical comparison

The actual monotone bounded stages construct an exact symmetric
variational resolvent and converge to it in operator norm under compact tail
control. Neither finite-stage nor exact minimizing maps are assumed.

Let T_n be the actual ring inverse of the shifted bounded symmetric stage A_n. Evaluate the nth completed-square gap at T_m h for n≤m. Monotonicity of the quadratic forms and the exact mth minimum value give (s-B)‖T_mh-T_nh‖²≤Re⟨h,T_nh⟩-Re⟨h,T_mh⟩. The scalar values decrease and remain nonnegative, so scalar convergence makes each output sequence Cauchy. Completeness provides its strong limit, and the uniform inverse norm bound makes the pointwise limit an actual bounded linear map R. Symmetry passes through inner-product limits. For each fixed head K, continuity and eventual n≥K pass the minimizing energy bound to Rh. A common bound on every head proves Rh belongs to the proper supremum domain and has exact perturbed energy at most -Re⟨h,Rh⟩. Passing the finite coercive gap against any vector in that domain supplies the opposite minimizing inequality and strict uniqueness. With compact tail control, uniform stage-output norm and energy bounds pass to R, whose unit-ball images can therefore be approximated by compact responses. R is compact, and the previous variational norm theorem gives operator-norm convergence of the actual inverse sequence. Neither stage nor exact minimizer maps, compact inverses, nor any convergence conclusion are retained as inputs.

The input A is a sequence of actual bounded complex linear maps on a complete complex inner-product space. The strong-limit construction retains symmetry of every A_n, a common quadratic lower bound, a strict real shift, and pointwise monotonicity of quadratic(A_n). The final norm-limit theorem additionally retains B≥0 and the compact tail-control estimate for every positive penalty. It constructs an existential R with symmetry, compactness, exact unique minimization on limitDomain(quadratic∘A), and Tendsto of the actual Ring.inverse sequence in operator norm. The exact form value is the genuine supremum of the same stage quadratics on its proper domain. Density of that domain is not a premise or conclusion, so the abstract object is accurately called a variational resolvent; the theorem does not independently construct a densely defined selfadjoint unbounded operator.

## Consumer and hostile checks

Issue grwtsk/math#1864: removes the finite-stage and exact-resolvent realization assumptions from the final physical interval convergence adapter. The actual window stage operators provide symmetry, quadratic monotonicity, and the lower bound; actual compact Fourier cutoffs provide the tail estimate. The physical gamma domain/value identities then identify the constructed variational inverse with the literal full gamma plus fixed signed form.

The non-dense case is real: A_n=nI gives limitDomain={0} and R=0. The proof remains correct, but R need not be the inverse of a densely defined selfadjoint operator on the whole ambient space; this qualification is preserved. Strong convergence and a compact exact map alone still do not imply norm convergence: the monotone diagonal heads A_n e_k=k e_k for k≤n and 0 otherwise have a compact limiting inverse but inverse norm error 1/s, and violate compact tail control. Individual stage inverses need not be compact. The common coercive gap s-B is fixed and positive throughout. The fixed-head argument proves domain membership rather than evaluating a total real supremum as though every vector had finite energy.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Mathlib pin d13f23b723b8a846827a245b89c10fc7d3f11612. tendsto_atTop_ciInf: Mathlib/Topology/Order/MonotoneConvergence.lean. Filter.Tendsto.cauchySeq and cauchySeq_tendsto_of_complete: Mathlib/Topology/UniformSpace/Cauchy.lean. Metric.cauchySeq_iff: Mathlib/Topology/MetricSpace/Cauchy.lean. ContinuousLinearMap.ofTendstoOfBoundedRange: Mathlib/Analysis/Normed/Operator/Completeness.lean. Local inputs: CoerciveStageInverse.inverse_energy_gap, inverse_energy_value, inverse_opNorm_bound, and inverse_isUniqueMinimizer; MonotoneFormFloor.limit_bound_of_subsequence; LowBandCompactness.isCompactOperator_of_compactApproximation; MonotoneResolventTail.norm_resolvent_convergence_of_tail, in their correspondingly named GRWTSK/FunctionalAnalysis files. The scalar inverse comparison and exact-minimizer construction are local analytic derivations.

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
- `leanchecker GRWTSK.FunctionalAnalysis.MonotoneStageResolvent` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
