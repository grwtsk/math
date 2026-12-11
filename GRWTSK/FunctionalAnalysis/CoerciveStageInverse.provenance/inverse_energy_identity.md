# GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse_energy_identity

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [CoerciveStageInverse.lean](../CoerciveStageInverse.lean), namespace `GRWTSK.FunctionalAnalysis.CoerciveStageInverse`.
The source file SHA-256 is `7a469f293edb147ae315c6f47b6d20f936883dd7f9f1b543cfa9335e3f178fd9`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse_energy_identity`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] [inst_1 : InnerProductSpace ℂ E] [CompleteSpace E] {A : E →L[ℂ] E}
  {B s : ℝ},
  (↑A).IsSymmetric →
    B < s →
      (∀ (x : E), -B * ‖x‖ ^ 2 ≤ GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic A x) →
        ∀ (h v : E),
          GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic A v +
              GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h v =
            -(inner ℂ h ((GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse A s) h)).re +
              GRWTSK.FunctionalAnalysis.CoerciveStageInverse.quadratic
                (GRWTSK.FunctionalAnalysis.CoerciveStageInverse.shifted A s)
                (v - (GRWTSK.FunctionalAnalysis.CoerciveStageInverse.inverse A s) h)
```

## Primary argument and mathematical comparison

Completion of the square for the actual inverse of a symmetric stage.

For an actual bounded complex linear map A, define its real quadratic form by Re⟨x,Ax⟩ and its real shift by A+sI. The lower estimate q_A(x)≥-B‖x‖² implies Re⟨x,(A+sI)x⟩≥(s-B)‖x‖². When s>B, this controls the norm of the corresponding inner product, and Mathlib's coercive-inner-product criterion proves that the shifted map is a unit in the bounded-operator algebra. The defined Ring.inverse therefore satisfies both inverse equations. If A is symmetric, applying shifted symmetry to inverse outputs proves symmetry of the inverse. Expanding the shifted quadratic form at v-u, where u is the inverse applied to h, cancels the cross terms using symmetry and the equation (A+sI)u=h. The resulting completed-square identity gives the exact minimum value and a gap at least (s-B)‖v-u‖². Nonnegativity proves minimization; strict coercivity forces any competing minimizer to equal u. Finally, pairing the inverse equation with u gives (s-B)‖u‖²≤‖h‖‖u‖. Treating u=0 separately and cancelling its positive norm otherwise yields the sharp inverse bound 1/(s-B). Thus all finite-stage minimizing maps are genuine operator inverses, not supplied abstract witnesses.

The definitions are quadratic A x = (inner ℂ x (A x)).re, shifted A s = A+(s:ℂ)•id, and inverse A s = Ring.inverse (shifted A s). The space is a complete complex inner-product space for the inverse construction. The unit and norm-bound theorems retain only the displayed coercive quadratic lower estimate and strict shift; symmetry is additionally retained for inverse symmetry and the minimizing characterization. The inverse theory itself permits a negative lower-bound parameter B; B≥0 is imposed only by later conservative energy-budget applications. The completed-square theorem uses the same resolventPerturbation as the previous convergence modules, preserving the normalization of the real linear term. No spectral functional calculus, unbounded selfadjoint realization, or exact-form convergence is imported into this finite-stage construction.

## Consumer and hostile checks

Issue grwtsk/math#1864: instantiate the finite-stage inverse maps for the actual compressed window operators, whose quadratics have been identified with the physical gamma stage plus the bounded signed arithmetic form. MonotoneStageResolvent consumes the inverse equations, symmetry, energy identity/gap, unique minimization, and uniform inverse norm bound.

Ring.inverse is total and can be zero for nonunits, so the proof explicitly establishes shifted_isUnit before invoking either inverse equation. The strict shift cannot be weakened to s=B: A=-BI makes the shifted operator zero in a nonzero space and destroys invertibility and uniqueness. Symmetry cannot be omitted from the completed-square minimizer characterization; coercivity alone may give an inverse for a nonsymmetric operator, but its inverse does not generally minimize the real quadratic functional stated here. The zero vector is treated separately in norm cancellation. Zero-dimensional Hilbert spaces remain valid. No assumption about positivity of the unshifted spectral floor is introduced.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Mathlib pin d13f23b723b8a846827a245b89c10fc7d3f11612. ContinuousLinearMap.isUnit_of_forall_le_norm_inner_map: Mathlib/Analysis/InnerProductSpace/Positive.lean. Ring.mul_inverse_cancel and Ring.inverse_mul_cancel: Mathlib/Algebra/GroupWithZero/Units/Basic.lean. ContinuousLinearMap.opNorm_le_bound: Mathlib/Analysis/Normed/Operator/Basic.lean. inner_re_symm and re_inner_le_norm: Mathlib/Analysis/InnerProductSpace/Basic.lean. The inverse symmetry, completed-square expansion, coercive uniqueness, and quantitative inverse estimates are direct local analytic derivations.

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
- `leanchecker GRWTSK.FunctionalAnalysis.CoerciveStageInverse` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
