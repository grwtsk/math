# GRWTSK.NumberTheory.WeilIntervalConvergence.norm_resolvent_convergence

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalConvergence.lean](../WeilIntervalConvergence.lean), namespace `GRWTSK.NumberTheory.WeilIntervalConvergence`.
The source file SHA-256 is `019f56a95772060edb592bbc272c7a20400806e7c41fb14625835909270479de`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalConvergence.norm_resolvent_convergence`. This record identifies the source by digest; the publication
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
∀ {L : ℝ},
  0 < L →
    ∀
      (B :
        ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2 →L[ℂ] ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2)
      {s : ℝ},
      ‖B‖ < s →
        ∀
          {T :
            ℕ →
              GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L →L[ℂ]
                GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L}
          {R :
            GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L →L[ℂ]
              GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L},
          (∀ (h : GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L) (n : ℕ)
              (f : GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L),
              GRWTSK.NumberTheory.WeilIntervalConvergence.windowStage L B n ((T n) h) +
                  GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h ((T n) h) ≤
                GRWTSK.NumberTheory.WeilIntervalConvergence.windowStage L B n f +
                  GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h f) →
            (∀ (h : GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L),
                GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUniqueMinimizer
                  (fun f =>
                    GRWTSK.NumberTheory.WeilIntervalConvergence.windowExact L B f +
                      GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h f)
                  (GRWTSK.NumberTheory.WeilIntervalConvergence.windowDomain L) (R h)) →
              (∀ (n : ℕ) (x y : GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L),
                  inner ℂ ((T n) x) y = inner ℂ x ((T n) y)) →
                (∀ (x y : GRWTSK.NumberTheory.WeilIntervalConvergence.WindowL2 L), inner ℂ (R x) y = inner ℂ x (R y)) →
                  Filter.Tendsto T Filter.atTop (nhds R)
```

## Primary argument and mathematical comparison

Operator-norm convergence of the physical interval shifted inverses.
The maps must be the symmetric minimizers of the actual finite and exact
signed forms. Existence of those maps is not asserted by this theorem.
Strong convergence and compactness of the exact inverse are derived.

Restrict the literal signed Fourier forms to the closed subspace of complex L² classes supported on the centered interval. The gamma-domain theorem identifies boundedness of all stage energies with integrability of the exact nonnegative gamma density, and identifies the supremum with the actual signed integral on that domain. A normalized compactly supported Schwartz function proves that the unit variational set is nonempty whenever L>0. For each D>0, plateau escape supplies a common late-stage frequency threshold at which the gamma symbol exceeds D. The compact physical Fourier cutoff has squared residual bounded by the Fourier mass outside that band. Multiplying this residual estimate by D and adding the fixed signed-part norm charge gives the abstract compact tail inequality. The canonical floor theorem now proves monotone convergence of the actual norm-one infima. For the inverse result, Fourier conjugation and orthogonal compression supply actual bounded symmetric stage operators with exactly these quadratic forms. The coercive inverse construction and monotone Cauchy argument construct a compact symmetric limit of their shifted inverses in operator norm. Finally the domain and supremum identities transfer its unique-minimizer characterization to the literal physical integral. Substituting the proved selfadjoint signed arithmetic operator retains every active prime power, both pole orientations and the contact coefficient.

These are local consequences for issue #1864, using the genuine complex Lebesgue L² Fourier transform and the supported physical interval, not an abstract coefficient model. The stage numbered J uses lowerGamma(J+1) at (2πξ)². B is fixed across stages. The general floor theorem allows any bounded B because it concerns the real quadratic part; the inverse existence theorem explicitly requires B.IsSymmetric and s>‖B‖. The concrete full-Weil corollaries supply symmetry from signedOperator_selfAdjoint. The older norm_resolvent_convergence interface retains minimizing-map inputs; exists_interval_norm_resolvent and exists_full_weil_norm_resolvent construct those maps and do not retain those inputs.

## Consumer and hostile checks

The interval spectral-floor and operator-convergence continuation of grwtsk/math#1864. The public final declarations full_weil_spectral_floor_convergence and exists_full_weil_norm_resolvent provide the canonical floor limit and the compact exact variational inverse for the complete signed physical interval form. They support subsequent certified Schur lower-bound work without assuming an arithmetic sign.

A zero-length interval has no supported norm-one L² vector, so L>0 is kept in the canonical floor and final physical statements. Exact Bochner integrals are interpreted only on the proved finite-energy domain. The stage operators themselves are bounded approximants of an unbounded form; the operator-norm limit asserted here is for their shifted inverses, not for the operators. The limit is specified as a compact variational resolvent. This package does not additionally construct a densely defined selfadjoint unbounded operator or prove a smooth form-core/density theorem, strict interval nesting, joint interval-length convergence, or an effective numerical rate. Neither exact nor finite-stage unshifted positivity is assumed by the main convergence theorems. A sign theorem or a certified finite Schur block remains a separate mathematical obligation.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilIntervalGammaForms.lean: finiteGammaEnergy_iff_signed_limitDomain, signed_limitValue_eq, continuous_signedStage, signedStage_monotone, signedStage_lower. WeilIntervalGammaNontrivial.lean: exists_unit_finiteGammaEnergy_window. WeilIntervalFourierTails.lean: exists_signed_highBandMass_bound. WeilIntervalFourierCompact.lean: exists_compact_lowBand. WeilIntervalStageOperator.lean: stageOperator_quadratic, stageOperator_isSymmetric, stageOperator_lower, stageOperator_quadratic_monotone. WeilIntervalSignedOperator.lean: signedOperator_selfAdjoint. Same-change GRWTSK/FunctionalAnalysis/MonotoneResolventTail.lean: canonical_floor_convergence_of_tail and norm_resolvent_convergence_of_tail. MonotoneStageResolvent.lean: exists_norm_resolvent_limit. Mathlib/Analysis/InnerProductSpace/Adjoint.lean at d13f23b723b8a846827a245b89c10fc7d3f11612: ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric. All new-source identities are pinned by the SHA-256 digests in the adjacent declaration records.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalConvergence` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
