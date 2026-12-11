# GRWTSK.NumberTheory.WeilIntervalFourierTails.exists_signed_highBandMass_bound

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalFourierTails.lean](../WeilIntervalFourierTails.lean), namespace `GRWTSK.NumberTheory.WeilIntervalFourierTails`.
The source file SHA-256 is `278141807dcde0f1c088d915b2922105ada9e8f863532d7f4fe51d03a934cc73`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalFourierTails.exists_signed_highBandMass_bound`. This record identifies the source by digest; the publication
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
  (D : ℝ),
  ∃ N T,
    0 < T ∧
      ∀ (n : ℕ),
        N ≤ n →
          ∀ (f : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2),
            D * GRWTSK.NumberTheory.WeilIntervalFourierTails.highBandMass T f ≤
              GRWTSK.NumberTheory.WeilIntervalGammaForms.signedStage B n f + ‖B‖ * ‖f‖ ^ 2
```

## Primary argument and mathematical comparison

The actual signed stages satisfy the Fourier-tail estimate used by the
compact-approximation theorem. Compactness of the supported low-band map is
a separate operator fact and is not assumed or asserted in this declaration.

Fix any requested real frequency penalty D. The actual stage plateaux tend to positive infinity, so choose a cutoff N whose plateau exceeds D by at least one. The already proved high-frequency limit of this fixed stage gives a real threshold X beyond which its scalar value is larger than D. Choose the cycles-per-unit band radius T=max(1,X). If absolute xi is at least T, then xi^2 is at least absolute xi and (2*pi*xi)^2 is at least xi^2; thus the squared angular frequency exceeds X. The fixed stage consequently exceeds D outside this band. Monotonicity in the stage index preserves this inequality at every n>=N. Multiply it by the nonnegative actual Fourier density norm(Fourier f)^2 and integrate over the complement of the closed band. L2 integrability of the density and boundedness of the stage multiplier justify both restricted integrals. Nonnegativity of the stage density then bounds its restricted integral by the full stage form. This proves a uniform high-frequency mass estimate for every physical L2 vector. Finally, Cauchy-Schwarz and the operator norm bound the negative part of any fixed bounded perturbation's real quadratic pairing. Charging norm(B) times norm(f)^2 therefore recovers the nonnegative gamma energy and gives the signed tail estimate used by compact approximation.

The quantified N and T come from the actual one-node plateau divergence and fixed-stage saturation, not an assumed coercivity function. highBandMass is the integral of the actual Fourier L2 density outside Icc(-T,T), in the same cycles-per-unit convention as GammaForms. The theorem allows any real D, while compact-approximation consumers use D>0; its construction always gives T>0. The signed version retains one fixed bounded operator B and explicitly includes its norm charge. No support hypothesis is needed for the tail inequalities. Physical support and compactness of the corresponding low-band approximation are separate facts supplied by WeilIntervalSupport and WeilIntervalFourierCompact. The tail estimates alone do not assert compactness on the full real-line L2 space.

## Consumer and hostile checks

WeilIntervalFourierCompact.exists_compact_lowBand bounds the residual of an actual compact supported low-band map by highBandMass. Combining that residual estimate with exists_signed_highBandMass_bound supplies the hypotheses of GRWTSK.FunctionalAnalysis.LowBandCompactness.compactApproximation_of_tail_control and the final actual-window energy compactness argument. This supplies the compactness input needed to turn monotone form convergence into spectral-floor and uniform resolvent conclusions.

A single finite stage has a finite plateau and cannot control arbitrarily large D; the existential cutoff N and requirement n>=N are essential. The band may depend on D, but is common to all later stages and all vectors. Endpoint frequencies cause no ambiguity: outside the closed band implies absolute xi>T, while the pointwise coercivity lemma already accepts equality. Nonnegative gamma density is what allows replacement of the restricted stage integral by its full integral. The signed form alone may be negative, which is why its norm(B) norm(f)^2 charge cannot be dropped. Without common bounded physical support, translations of one nonzero vector preserve energy and Fourier tails but need not have a norm-convergent subsequence.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local derivation for issue #1864; no paper theorem is claimed. Repository comparison pin: grwtsk/math@954d1291f53fff12a0a4d505a2795f793193d74e.
Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilStieltjesRefinement.lean: lowerPlateau_tendsto_atTop and lowerGamma_tendsto_plateau.
Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilIntervalGammaForms.lean: angularSquare, stageSymbol, stageSymbol_monotone, stageSymbol_nonneg, stage_integrable, stageForm_eq_integral, signedStage.
Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilIntervalSupport.lean: PhysicalL2.
Mathlib pin: leanprover-community/mathlib4@d13f23b723b8a846827a245b89c10fc7d3f11612 (Lean 4.34.1).
Mathlib/MeasureTheory/Function/L2Space.lean: MemLp.integrable_sq; applied to the norm of the actual Fourier L2 class.
Mathlib/MeasureTheory/Integral/Bochner/Set.lean: setIntegral_mono_on and setIntegral_le_integral.
Mathlib/Analysis/InnerProductSpace/Basic.lean: norm_inner_le_norm. Mathlib/Analysis/Normed/Operator/Basic.lean: ContinuousLinearMap.le_opNorm.
Mathlib/Analysis/SpecialFunctions/Trigonometric/Basic.lean: Real.two_le_pi; used with elementary ordered-field inequalities to translate the squared-angular-frequency threshold to a positive physical Fourier band.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalFourierTails` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
