# GRWTSK.NumberTheory.WeilIntervalStageOperator.stageOperator_quadratic

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalStageOperator.lean](../WeilIntervalStageOperator.lean), namespace `GRWTSK.NumberTheory.WeilIntervalStageOperator`.
The source file SHA-256 is `43052a4b7b3ee462ee12728edc28cb6881ce08ce27d8207736269214653e7158`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalStageOperator.stageOperator_quadratic`. This record identifies the source by digest; the publication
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
∀ (L : ℝ)
  (B : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2 →L[ℂ] ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2)
  (J : ℕ) (f : ↥(GRWTSK.NumberTheory.WeilIntervalSupport.window L)),
  (inner ℂ f ((GRWTSK.NumberTheory.WeilIntervalStageOperator.stageOperator L B J) f)).re =
    GRWTSK.NumberTheory.WeilIntervalGammaForms.signedStage B J ↑f
```

## Primary argument and mathematical comparison

The bounded stage operator realizes the exact physical gamma integral plus
the unchanged bounded signed form on every interval L² vector.

Start with the genuine complex L² Fourier linear isometry equivalence on the real line and view it as a bounded linear map. Conjugate the actual bounded gamma multiplication operator by this Fourier map and its adjoint. The multiplier is symmetric because its almost-everywhere scalar symbol is real: writing both inner products as L² integrals makes the conjugation identity pointwise. The adjoint inner-product identities transfer symmetry through Fourier conjugation. To obtain the interval operator, include the closed supported subspace into full-line L², apply the gamma operator plus the same bounded signed map B, and project orthogonally back onto the supported subspace. Inner-product identities for orthogonal projection show that this compression preserves symmetry when B is symmetric. They also remove the projection from the quadratic pairing of a supported vector. The adjoint identity then identifies the gamma contribution exactly with the Fourier multiplier form already defined in WeilIntervalGammaForms. Thus the full diagonal is the literal signedStage value, with no finite-coefficient surrogate. The nonnegative gamma correction and the bounded-operator estimate for B give the common lower bound minus norm(B) times the squared norm. Pointwise monotonicity of the genuine gamma stage forms transfers directly to monotonicity of these operator quadratic forms.

The displayed operator is Q_I(F* M_J F+B) iota_I on the actual centered complex L² window, where M_J uses lowerGamma(J+1)((2*pi*frequency)^2). Completeness of the supported subspace is obtained from its proved closedness. Symmetry explicitly requires B.IsSymmetric; the real quadratic identity and lower bound remain valid for arbitrary bounded complex-linear B. The physical signed specialization supplies contact, both pole orientations, and all active prime-power shifts through the same B at every stage. This module constructs bounded finite stages and their exact quadratic identities, not the limiting unbounded realization or a smooth form core.

## Consumer and hostile checks

The physical inverse adapter in WeilIntervalConvergence uses stageOperator, stageOperator_isSymmetric, stageOperator_quadratic, stageOperator_lower, and stageOperator_quadratic_monotone to instantiate CoerciveStageInverse and MonotoneStageResolvent with the actual interval stages. WeilIntervalSignedOperator supplies the concrete selfadjoint arithmetic B.

For a nonsymmetric B, the real-part quadratic form still has the stated lower bound, but the displayed operator need not be symmetric; the symmetry theorem correctly retains hB. Finite-stage bounded operators need not be compact, and no such assertion is made. Orthogonal compression imposes zero-extension support rather than periodic or reflected boundary conditions. A zero or negative length gives a degenerate supported space without breaking the operator identities; positive length is required elsewhere for a nontrivial variational sphere. No positivity of the signed prime/pole expression follows from the gamma positivity used here.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local WeilIntervalGammaForms.lean: multiplier, multiplier_apply_ae, signedStage, signedStage_lower, signedStage_monotone. Local WeilIntervalSupport.lean: PhysicalL2, window, supportedSubmodule, completeSpace_supportedSubmodule. Mathlib/Analysis/Fourier/LpSpace.lean: MeasureTheory.Lp.fourierTransformₗᵢ. Mathlib/MeasureTheory/Function/L2Space.lean: MeasureTheory.L2.inner_def. Mathlib/Analysis/InnerProductSpace/Adjoint.lean: ContinuousLinearMap.adjoint_inner_left, ContinuousLinearMap.adjoint_inner_right. Mathlib/Analysis/InnerProductSpace/Projection/Basic.lean: Submodule.orthogonalProjectionOnto, Submodule.inner_orthogonalProjectionOnto_eq_of_mem_right, Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left. Pointwise algebra: RCLike.inner_apply, Complex.conj_ofReal, inner_add_left, inner_add_right.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalStageOperator` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
