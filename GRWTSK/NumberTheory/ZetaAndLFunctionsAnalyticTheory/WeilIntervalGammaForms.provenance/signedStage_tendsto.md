# GRWTSK.NumberTheory.WeilIntervalGammaForms.signedStage_tendsto

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalGammaForms.lean](../WeilIntervalGammaForms.lean), namespace `GRWTSK.NumberTheory.WeilIntervalGammaForms`.
The source file SHA-256 is `794e94d2b3e5ca17533ad1e99e282a7acefc8b9502eafaaec92e7a2beafeb8e8`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalGammaForms.signedStage_tendsto`. This record identifies the source by digest; the publication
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
∀ (B : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2 →L[ℂ] ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2)
  {f : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2},
  GRWTSK.NumberTheory.WeilIntervalGammaForms.FiniteGammaEnergy f →
    Filter.Tendsto (fun J => GRWTSK.NumberTheory.WeilIntervalGammaForms.signedStage B J f) Filter.atTop
      (nhds (GRWTSK.NumberTheory.WeilIntervalGammaForms.signedExact B f))
```

## Primary argument and mathematical comparison

This declaration supplies a source-local step in the following explicit analytic argument; the exact scope is its elaborated type above.

Work in the actual complex Lebesgue L2 space and use Mathlib's Fourier isometry. Since its frequency convention is cycles per unit, feed the scalar gamma family the squared angular frequency (2*pi*xi)^2. Stage J uses lowerGamma(J+1), so every imported positive-cutoff estimate applies. The rational Stieltjes kernels are continuous and nonnegative; frequency monotonicity together with their proved saturation bounds each stage by its finite plateau. This produces an actual L-infinity symbol. Holder's bounded bilinear multiplication map realizes the corresponding operator on frequency L2. Its Fourier quadratic pairing is continuous, and the L2 integral pairing plus the almost-everywhere multiplier identity identifies it with the literal gamma density integral. Pointwise scalar order gives monotone nonnegative stage forms. On the domain where the complete gamma density is integrable, it dominates every stage density; dominated convergence gives convergence of their integrals. Conversely, a common bound on the stage energies bounds the lower integrals of their norms. Fatou's integrability consequence then proves integrability of the limiting density. Thus the genuine finite-energy domain is exactly the abstract bounded-stage domain, and the supremum value is exactly the full Fourier integral. Adding a fixed bounded operator's real quadratic pairing preserves that domain and convergence. Cauchy-Schwarz and the operator norm give the common lower bound minus norm(B) times norm(f)^2.

This module uses PhysicalL2 from the same-change WeilIntervalSupport module, not an abstract replacement Hilbert space, and the actual Fourier transform and one-node symbols. The stage forms are built from bounded multiplication operators rather than postulated quadratic-form data. FiniteGammaEnergy is literal integrability of exactSymbol times the actual Fourier density. finiteGammaEnergy_iff_limitDomain and limitValue_eq_exactForm eliminate a merely formal supremum-domain interpretation. Signed statements keep an arbitrary fixed bounded complex-linear B; selfadjointness is unnecessary for their real-diagonal identities and is proved for the actual arithmetic B in WeilIntervalSignedOperator. The exact form is interpreted only on FiniteGammaEnergy. This module supplies continuity of bounded stages and domain/value identification; it does not alone construct a closed-form operator or its resolvent, prove supported low-band compactness, or assert positivity of the signed form.

## Consumer and hostile checks

The actual interval convergence adapter pulls stageForm or signedStage back to the closed supported window subspace. Its generic MonotoneFormFloor limitDomain and limitValue are identified with the physical exact gamma integral by the two domain/value equivalences and their signed versions. WeilIntervalFourierTails uses stage_integrable, stageForm_eq_integral, stageSymbol_nonneg/monotone, and the signed definition. WeilIntervalGammaNontrivial supplies normalized finite-energy supported vectors using these actual forms. WeilIntervalSignedOperator.signedStage_eq_integrals instantiates B with the complete physical arithmetic operator.

Lean's total Bochner integral returns a default value outside integrability, so no theorem interprets exactForm as the unbounded energy there. Convergence and supremum-value identities explicitly retain FiniteGammaEnergy; the reverse domain theorem proves that condition using Fatou instead of assuming it. Every stage is integrable for every L2 vector because its symbol is bounded, but a general L2 vector need not have finite exact gamma energy. The frequency scale includes 2*pi and must not be silently changed. The bounded perturbation is the same B at every stage; a stage-dependent negative perturbation could destroy monotonicity and the domain argument. Only the gamma correction is proved nonnegative.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local derivation for issue #1864; no paper provenance is asserted.
Repository comparison pin: grwtsk/math@954d1291f53fff12a0a4d505a2795f793193d74e. The maintained Stieltjes objects and normalization enter through WeilStieltjesRefinement and the pinned WeilStieltjesWindowDefect/WeilMomentBandTransfer files named in that module record.
Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilStieltjesRefinement.lean: lowerGamma_monotone, lowerGamma_sandwich, lowerGamma_tendsto, lowerGamma_tendsto_plateau, lowerPlateau.
Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilIntervalSupport.lean: GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2.
Same-change GRWTSK/FunctionalAnalysis/MonotoneFormFloor.lean: limitDomain, limitValue, mem_limitDomain_of_bound, limitValue_le_of_bound, head_le_limit.
Mathlib pin: leanprover-community/mathlib4@d13f23b723b8a846827a245b89c10fc7d3f11612 (Lean 4.34.1).
Mathlib/Analysis/Fourier/LpSpace.lean: MeasureTheory.Lp.fourierTransformₗᵢ and its Fourier/continuous-Fourier instances.
Mathlib/MeasureTheory/Function/Holder.lean: ContinuousLinearMap.holderL and ContinuousLinearMap.coeFn_holder.
Mathlib/MeasureTheory/Function/LpSeminorm/Basic.lean: memLp_top_of_bound. Mathlib/MeasureTheory/Function/L2Space.lean: L2.inner_def, L2.integrable_inner, MemLp.integrable_sq.
Mathlib/MeasureTheory/Integral/Bochner/ContinuousLinearMap.lean: integral_re. Mathlib/MeasureTheory/Integral/Bochner/Basic.lean: ofReal_integral_norm_eq_lintegral_enorm.
Mathlib/MeasureTheory/Integral/DominatedConvergence.lean: MeasureTheory.tendsto_integral_of_dominated_convergence. Mathlib/MeasureTheory/Function/L1Space/Integrable.lean: MeasureTheory.integrable_of_tendsto.
Mathlib/Analysis/InnerProductSpace/Basic.lean: norm_inner_le_norm. Mathlib/Analysis/Normed/Operator/Basic.lean: ContinuousLinearMap.le_opNorm.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaForms` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
