# GRWTSK.NumberTheory.WeilIntervalSignedOperator.signedStage_eq_integrals

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalSignedOperator.lean](../WeilIntervalSignedOperator.lean), namespace `GRWTSK.NumberTheory.WeilIntervalSignedOperator`.
The source file SHA-256 is `1417d7005dd213bca8757bf3599e3998b4d9d06d04a81cc76787c301edc2b0ca`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalSignedOperator.signedStage_eq_integrals`. This record identifies the source by digest; the publication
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
∀ (L : ℝ) (J : ℕ) (f : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2),
  GRWTSK.NumberTheory.WeilIntervalSupport.SupportedOn (GRWTSK.NumberTheory.WeilIntervalSignedOperator.supportInterval L)
      f →
    GRWTSK.NumberTheory.WeilIntervalGammaForms.signedStage
        (GRWTSK.NumberTheory.WeilIntervalSignedOperator.signedOperator L) J f =
      (∫ (ξ : ℝ), GRWTSK.NumberTheory.WeilIntervalGammaForms.stageSymbol J ξ * ‖↑↑(FourierTransform.fourier f) ξ‖ ^ 2) +
        (GRWTSK.NumberTheory.WeilIntervalSignedOperator.contact * ‖f‖ ^ 2 +
            2 *
              ((∫ (x : ℝ), ↑↑f x * ↑(Real.exp (1 / 2 * x))) *
                  (starRingEnd ℂ) (∫ (x : ℝ), ↑↑f x * ↑(Real.exp (-(1 / 2) * x)))).re -
          2 *
            ∑ n ∈ GRWTSK.NumberTheory.WeilIntervalSignedOperator.activeIntegers L,
              GRWTSK.NumberTheory.WeilIntervalSignedOperator.primeWeight n *
                (∫ (x : ℝ), ↑↑f (x + Real.log ↑n) * (starRingEnd ℂ) (↑↑f x)).re)
```

## Primary argument and mathematical comparison

Every finite stage has the actual Fourier gamma integral and the complete signed
physical arithmetic expression.

Define translations as the continuous linear maps induced by Lebesgue-measure-preserving addition on actual complex L2 classes. Their almost-everywhere action is literal translation. Translation invariance of the integral identifies the adjoint with the opposite translation, so the sum of a shift and its adjoint is selfadjoint and contributes twice the real autocorrelation. Define the finite arithmetic inventory using a ceiling of exp(L), then prove that membership is exactly n>=2 and log(n)<L. The inequality n<exp(L) proves completeness of the finite range. Keep the von Mangoldt weight for every such integer; the prime-power identity follows from the maintained Mathlib arithmetic function. For the pole terms, cut the real exponential profiles off on the actual centered interval. Their squared norms are integrable by continuity on a compact interval, so they define L2 vectors. The two rank-one orientations are adjoints and produce twice the real product of the two signed exponential moments. On supported vectors these moments equal their full physical integrals. Likewise the shift pairing equals the autocorrelation integral. When displacement is at least the interval length, simultaneous support is impossible except at one null endpoint, so the correlation vanishes even at equality. Combine both signed pole orientations, subtract the complete prime operator, and add the unchanged maintained contact constant. Algebra gives the exact quadratic expression and its combination with the actual Fourier gamma stage.

The constructed B_L is an actual bounded complex-linear operator on PhysicalL2, replacing an arbitrary perturbation parameter when the final interval adapter specializes GammaForms. Its contact is exactly minus WeilMomentBandTransfer.normalization. The pole profiles use Icc(-L/2,L/2) and exponents plus/minus 1/2. Arithmetic weights are Lambda(n)/sqrt(n), including every active higher prime power, and both physical translation orientations are proved rather than presumed. The quadratic integral formulas retain the supported-vector hypothesis; selfadjointness and the operator construction themselves hold for every real L. No evenness, reality, or nonnegative pole cross term is assumed. This module identifies the maintained prime/pole/contact expression, not a new equivalence between that expression and zeta-zero positivity. It does not assert RH, positivity of B_L, all-window positivity, or continuity as L varies.

## Consumer and hostile checks

The final physical interval convergence adapter specializes WeilIntervalGammaForms.signedStage and signedExact with signedOperator L. signedOperator_selfAdjoint provides the selfadjoint bounded perturbation; signedOperator_quadratic_integral and signedStage_eq_integrals give reviewable identities with the complete physical signed arithmetic expression. mem_activeIntegers_iff and primeWeight_prime_pow certify inventory completeness. moment_eq_integral and correlation_eq_zero_of_support identify the interval moments and justify the strict displacement cutoff, including its touching endpoint.

Replacing von Mangoldt by a prime indicator would incorrectly omit higher powers; the inventory and prime-power theorem rule that out. Replacing the pole cross term by its absolute value or discarding one orientation would alter the signed quadratic form; both rank-one terms remain. Complex conjugation is controlled by the actual convention inner(x,y)=y*conj(x), and shift_adjoint proves the orientation rather than relying on a sign guess. Supported moments cannot be identified with full exponential integrals for arbitrary unsupported L2 vectors, so that hypothesis remains explicit. At r=L the overlap can be a singleton, which is removed by Lebesgue's null-singleton property. Zero or negative interval lengths are allowed algebraically; no nonzero supported unit vector is inferred in those cases.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local derivation for issue #1864; no external paper provenance is asserted.
Maintained repository pin: grwtsk/math@954d1291f53fff12a0a4d505a2795f793193d74e. GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilMomentBandTransfer.lean (blob 0c4aa43c9e0f6c10fa5955e8e12faac0f72561be): GRWTSK.WeilMomentBandTransfer.normalization.
Same-change GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilIntervalSupport.lean: PhysicalL2, SupportedOn, window. Same-change WeilIntervalGammaForms.lean: signedStage and stageForm_eq_integral.
Mathlib pin: leanprover-community/mathlib4@d13f23b723b8a846827a245b89c10fc7d3f11612 (Lean 4.34.1).
Mathlib/MeasureTheory/Function/LpSpace/Basic.lean: Lp.compMeasurePreservingₗᵢ and Lp.coeFn_compMeasurePreserving.
Mathlib/MeasureTheory/Group/Measure.lean: measurePreserving_add_right (the additive declaration generated from measurePreserving_mul_right). Mathlib/MeasureTheory/Group/Integral.lean: integral_add_right_eq_self (generated from integral_mul_right_eq_self).
Mathlib/MeasureTheory/Function/LpSeminorm/Indicator.lean: memLp_indicator_iff_restrict. Mathlib/MeasureTheory/Function/L2Space.lean: memLp_two_iff_integrable_sq_norm, L2.inner_def, L2.integrable_inner. Mathlib/MeasureTheory/Function/LocallyIntegrable.lean: ContinuousOn.integrableOn_Icc.
Mathlib/Analysis/InnerProductSpace/LinearMap.lean: InnerProductSpace.rankOne and rankOne_apply. Mathlib/Analysis/InnerProductSpace/Adjoint.lean: InnerProductSpace.adjoint_rankOne, ContinuousLinearMap.eq_adjoint_iff, isSelfAdjoint_iff', adjoint_adjoint, adjoint_inner_right, adjoint_id.
Mathlib/NumberTheory/ArithmeticFunction/VonMangoldt.lean: ArithmeticFunction.vonMangoldt_nonneg, vonMangoldt_apply_pow, vonMangoldt_apply_prime.
Mathlib/MeasureTheory/Measure/QuasiMeasurePreserving.lean: QuasiMeasurePreserving.ae. Mathlib/MeasureTheory/Integral/Bochner/Basic.lean: integral_eq_zero_of_ae.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalSignedOperator` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
