# GRWTSK.NumberTheory.WeilIntervalGammaNontrivial.exactSymbol_le_quadratic

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalGammaNontrivial.lean](../WeilIntervalGammaNontrivial.lean), namespace `GRWTSK.NumberTheory.WeilIntervalGammaNontrivial`.
The source file SHA-256 is `53d2b9c442befe40c72298ba053d5d68f14cc7d0d5a95bade387b288f1d78774`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalGammaNontrivial.exactSymbol_le_quadratic`. This record identifies the source by digest; the publication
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
∀ (ξ : ℝ),
  GRWTSK.NumberTheory.WeilIntervalGammaForms.exactSymbol ξ ≤
    |GRWTSK.WeilStieltjesRefinement.lowerPlateau 1| +
      2 * GRWTSK.WeilStieltjesWindowDefect.mass 1 * GRWTSK.NumberTheory.WeilIntervalGammaForms.angularSquare ξ
```

## Primary argument and mathematical comparison

A fixed one-node head and its actual third-moment tail give a global
quadratic bound for the exact gamma symbol.

First dominate the exact nonnegative gamma symbol by a constant plus a quadratic polynomial in frequency. This follows from the actual cutoff-one lower symbol, its bounded plateau, and the proved exact-minus-lower tail estimate; no logarithmic asymptotic is needed for this purpose. For a Schwartz function f, its Fourier transform g is again Schwartz. The Fourier L¹ bound controls the supremum of g, allowing the square of its norm to be bounded by that constant times its norm. Consequently, every finite-stage gamma density is dominated by one integrable envelope consisting of a constant multiple of the norm of g and a constant multiple of frequency squared times that norm. The existing bounded-stage/Fatou criterion therefore gives finite exact gamma energy to the actual L² class of f. For a positive centered window, choose a smooth real bump with inner radius L/4 and outer radius L/2, convert it to a complex Schwartz function, and prove its L² class vanishes outside the window. Its value at the origin is one, so injectivity of the Schwartz-to-L² map makes its L² class nonzero. Scaling the Schwartz function by the inverse of that class's norm preserves both support and finite energy and gives an actual unit vector.

The witness is an actual Schwartz function on ℝ admitted to complex Lebesgue L²; finite energy means integrability of the full gamma density from WeilIntervalGammaForms. The proof uses the existing one-node source family and the same Fourier normalization. The positive-length hypothesis is essential for the displayed bump. This file proves existence of one normalized finite-energy window vector, and membership of all Schwartz vectors in the full-line finite-energy domain. It does not prove density of the supported finite-energy domain or establish a smooth form core.

## Consumer and hostile checks

WeilIntervalConvergence.windowDomain_nontrivial uses exists_unit_finiteGammaEnergy_window. That actual unit witness supplies the nonempty admissible sphere required by the canonical variational-bottom and spectral-floor convergence theorems.

An L² representative being nonzero at one point would not prove that its quotient class is nonzero. The argument first obtains a nonzero continuous Schwartz function and then uses the injective Schwartz-to-L² map, which incorporates the positive-measure topology of Lebesgue measure. For L<=0 the centered window cannot contain the same nonzero bump; the theorem correctly assumes L>0. The polynomial envelope is used only to prove integrability for Schwartz inputs, not to assert a polynomially coercive exact gamma weight or to replace its true logarithmic high-frequency behavior.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local: WeilStieltjesRefinement.fullGamma_sub_lowerGamma_le; WeilIntervalGammaForms.stageSymbol_le_plateau, stageSymbol_le_exact, stage_integrable, finiteGammaEnergy_of_bounded_stages; WeilIntervalSupport.window. Mathlib/Analysis/Fourier/LpSpace.lean: SchwartzMap.toLp_fourier_eq. Mathlib/Analysis/Distribution/SchwartzSpace/Fourier.lean: SchwartzMap.norm_fourier_apply_le_toLp_one. Mathlib/Analysis/Distribution/SchwartzSpace/Basic.lean: SchwartzMap.integrable, SchwartzMap.integrable_pow_mul, HasCompactSupport.toSchwartzMap, SchwartzMap.injective_toLp, SchwartzMap.toLpCLM, SchwartzMap.coeFn_toLp. Mathlib/Analysis/Calculus/BumpFunction/InnerProduct.lean and its imports: ContDiffBump, ContDiffBump.hasCompactSupport, ContDiffBump.contDiff, ContDiffBump.one_of_mem_closedBall, ContDiffBump.zero_of_le_dist. Mathlib/Analysis/Normed/Module/RCLike/Basic.lean: norm_smul_inv_norm.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalGammaNontrivial` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
