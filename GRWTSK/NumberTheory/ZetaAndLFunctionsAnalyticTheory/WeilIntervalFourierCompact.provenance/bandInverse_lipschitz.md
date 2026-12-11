# GRWTSK.NumberTheory.WeilIntervalFourierCompact.bandInverse_lipschitz

Authors: grwtsk contributors

## Exact declaration and source

Private helper theorem in [WeilIntervalFourierCompact.lean](../WeilIntervalFourierCompact.lean), namespace `GRWTSK.NumberTheory.WeilIntervalFourierCompact`.
The source file SHA-256 is `f65c6e7acbaeeffb86442f8aa9c3fe1cf1f44f3993c1dab30aad55a375c797b9`. The exact compiled constant is
`_private.GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalFourierCompact.0.GRWTSK.NumberTheory.WeilIntervalFourierCompact.bandInverse_lipschitz`. This record identifies the source by digest; the publication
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
∀ (T : ℝ),
  0 ≤ T →
    ∀ (f : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2) (x y : ℝ),
      ‖FourierTransformInv.fourierInv (↑↑((GRWTSK.NumberTheory.WeilIntervalFourierCompact.bandToL1 (-T) T) f)) x -
            FourierTransformInv.fourierInv (↑↑((GRWTSK.NumberTheory.WeilIntervalFourierCompact.bandToL1 (-T) T) f)) y‖ ≤
        2 * Real.pi * T * ‖(GRWTSK.NumberTheory.WeilIntervalFourierCompact.bandToL1 (-T) T) f‖ * |x - y|
```

## Primary argument and mathematical comparison

This declaration supplies a source-local step in the following explicit analytic argument; the exact scope is its elaborated type above.

Construct interval multiplication on the actual full-line L² quotient from an L∞ indicator and the continuous Hölder multiplication map. Its almost-everywhere formula proves contraction, the support property, and identity on supported inputs. Conjugating a finite frequency-band indicator by the genuine L² Fourier isometry defines lowPass. Plancherel and the literal indicator formula identify the squared full-line residual exactly with highBandMass; multiplying back into the physical interval contracts this residual. Compactness is established separately from that estimate. Hölder multiplication by the finite-band indicator sends L² data into L¹. The existing L¹ inverse Fourier continuous linear map gives bounded continuous functions, whose restriction to a compact physical interval is used for Arzelà–Ascoli. The elementary complex-exponential difference estimate bounds all inverse transforms of unit L² inputs by one common Lipschitz modulus; operator-norm boundedness supplies a common compact disk of values. Continuous zero extension from interval continuous functions to full-line L² is built using the interval clamp and indicator. The existing inverse-integral/L² agreement theorem proves that this compact factorization is exactly the previously defined compressed Fourier cutoff. Finally, restrict its domain and codomain to the closed supported submodule. This yields an actual compact interval operator with the required high-frequency mass error bound.

The operator is Q_I F⁻¹ 1_[−T,T] F on physical complex L², restricted to window L. No compact operator, finite-rank approximation, kernel identity, or resolvent convergence is assumed. lowPass_error_sq is an equality before physical compression; compressedLowPass_error_sq_le uses actual support and contraction. Fourier frequencies are Mathlib's cycles-per-unit frequencies, consistent with highBandMass and the gamma symbol evaluated at (2*pi*frequency)^2. The public existential interface uses L>0 and T>0; stronger compactness statements allow nonnegative lengths/bands. The unchanged repository FourierL1L2Bridge source supplies genuine inverse integral versus L² quotient agreement.

## Consumer and hostile checks

WeilIntervalConvergence.hasCompactBandCutoffs directly invokes exists_compact_lowBand. Combined with WeilIntervalFourierTails.exists_signed_highBandMass_bound, it discharges the physical compact-tail premise in LowBandCompactness and the spectral-floor/norm-resolvent adapters.

Scalar multiplier convergence on bounded frequency sets alone does not give operator-norm convergence of multipliers on the whole line. The proof does not use that invalid implication: it proves compactness only after physical interval compression and separately charges the high-frequency tail. Finite-stage Weil operators and their inverses need not themselves be compact. The interval indicator is retained exactly, so no artificial periodic boundary condition is introduced. Almost-everywhere agreement with the inverse integral is proved through the existing bridge, rather than identifying arbitrary L² representatives with pointwise Fourier integrals. Empty or zero-measure bands are consistent with the indicator definitions.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local: WeilIntervalSupport.window, WeilIntervalSupport.isClosed_supportedSubmodule, WeilIntervalSupport.completeSpace_supportedSubmodule; WeilIntervalFourierTails.highBandMass; GRWTSK/MeasureAndIntegration/FourierL1L2Bridge.lean, FourierL1L2BridgeScratch.fourierInv_toLp_ae (unchanged pinned blob 1c0f38c7a27313f642a75b43f32e26a130feb3d7). Mathlib/MeasureTheory/Function/Holder.lean: ContinuousLinearMap.holderL, ContinuousLinearMap.coeFn_holder. Mathlib/Analysis/Fourier/LpSpace.lean: MeasureTheory.Lp.fourierTransformₗᵢ, MeasureTheory.Lp.norm_fourier_eq. Mathlib/Analysis/Fourier/FourierTransform.lean: Real.Lp.fourierTransformInvCLM, Real.fourierInv_eq'. Mathlib/Topology/ContinuousMap/Bounded/ArzelaAscoli.lean: BoundedContinuousFunction.arzela_ascoli. Mathlib/Topology/MetricSpace/Equicontinuity.lean: Metric.equicontinuous_of_continuity_modulus. Mathlib/Analysis/SpecialFunctions/Trigonometric/Bounds.lean: Real.norm_exp_I_mul_ofReal_sub_one_le. Mathlib/MeasureTheory/Function/LpSpace/Basic.lean: Lp.norm_le_norm_of_ae_le, Lp.norm_le_mul_norm_of_ae_le_mul. Mathlib/Analysis/Normed/Operator/Compact/Basic.lean: isCompactOperator_iff_isCompact_closure_image_closedBall, IsCompactOperator.comp_clm, IsCompactOperator.clm_comp, IsCompactOperator.codRestrict.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalFourierCompact` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
