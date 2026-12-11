# GRWTSK.WeilStieltjesRefinement.lowerGamma_succ_sub

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilStieltjesRefinement.lean](../WeilStieltjesRefinement.lean), namespace `GRWTSK.WeilStieltjesRefinement`.
The source file SHA-256 is `9722fa73748a6c18b7eb6a073e213c8447959d9ce5e9fd5ab58cc87056cfd8fa`. The exact compiled constant is
`GRWTSK.WeilStieltjesRefinement.lowerGamma_succ_sub`. This record identifies the source by digest; the publication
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
∀ (J : ℕ) {x : ℝ},
  0 ≤ x →
    GRWTSK.WeilStieltjesRefinement.lowerGamma (J + 1) x - GRWTSK.WeilStieltjesRefinement.lowerGamma J x =
      2 * GRWTSK.WeilStieltjesWindowDefect.weight J 0 * GRWTSK.WeilStieltjesWindowDefect.mass (J + 1) /
              (GRWTSK.WeilStieltjesWindowDefect.weight J 0 + GRWTSK.WeilStieltjesWindowDefect.mass (J + 1)) *
            (GRWTSK.WeilStieltjesWindowDefect.node J 0 - GRWTSK.WeilStieltjesWindowDefect.meanNode (J + 1)) ^ 2 *
          x ^ 3 /
        ((1 + x * GRWTSK.WeilStieltjesWindowDefect.node J 0) *
            (1 + x * GRWTSK.WeilStieltjesWindowDefect.meanNode (J + 1)) *
          (1 + x * GRWTSK.WeilStieltjesWindowDefect.meanNode J))
```

## Primary argument and mathematical comparison

Exact increment of the physical one-node family when the cutoff increases by one.

Use the maintained Stieltjes atoms alpha(J,i)=2(J+i)+1/2, weights alpha(J,i)^(-3), nodes alpha(J,i)^(-2), and kernel x/(1+xu). Exact reindexing splits both tail mass and first moment into the first atom plus the remaining tail. Summability at J=0 follows by removing its first atom and using the maintained J=1 estimates. The old mean is therefore the mass-weighted mean of the removed node and the new tail mean. Clearing positive denominators proves the exact two-atom refinement remainder: 2wW/(w+W), multiplied by (u-v)^2 x^3 and divided by the three kernel denominators. For x>=0 this is nonnegative. Adding the unchanged exact head gives the exact successive increment and monotonicity of lowerGamma. Summable series reindexing identifies head plus exact tail with fullGamma. The maintained Jensen-defect identity yields the sandwich, while kernel<=x bounds the error on 0<=x<=X by 2 mass(J) X. Reindexed summable tails tend to zero, proving pointwise and bounded-band uniform convergence. The existing seventh-moment estimate supplies the stronger cubic-in-x defect bound. At high frequency the kernel tends to the reciprocal node, giving the exact plateau headPlateau(J)+2 mass(J)^2/firstMoment(J). Its head dominates the ordinary harmonic partial sums; hence the plateaux escape to infinity even after subtraction of any fixed constant.

This is a local derivation for issue #1864, not an adaptation attributed to a paper. Every scalar uses the maintained alpha/weight/node/mass/firstMoment/meanNode/gammaTail/compressedTail definitions and the maintained gammaHead. lowerArch_eq_lowerGamma and exactArch_eq_fullGamma explicitly match the existing cutoff 100000 and normalization; no prime or pole term is changed. The generic two-atom identity requires positive masses and nonnegative nodes/frequency. The imported defect and sandwich estimates retain J>=1, while the refinement monotonicity itself is proved for all natural cutoffs. Uniform convergence is only on bounded squared-frequency bands. These scalar declarations do not by themselves supply physical compactness, resolvents, spectral-floor convergence, or positivity. The sharper asymptotic claim 2 mass(J)^2/firstMoment(J)->1 is not formalized or needed here.

## Consumer and hostile checks

WeilIntervalGammaForms uses lowerGamma_monotone, lowerGamma_sandwich, lowerGamma_tendsto, and lowerGamma_tendsto_plateau to construct actual bounded Fourier multiplier forms. WeilIntervalFourierTails combines lowerPlateau_tendsto_atTop with fixed-stage saturation to prove frequency coercivity. WeilSchurSpectralConvergence uses the actual escaping plateaux for the exterior Schur budget. The cutoff-100000 matching theorems connect these general-cutoff results to the maintained WeilMomentBandTransfer interface.

The positive-denominator hypotheses are indispensable: negative squared frequency could meet a kernel pole and invalidate the displayed sign argument. J=0 is not passed illicitly into a maintained theorem requiring J>=1; its summability is proved by a separate first-atom split. X<0 gives an empty Icc 0 X, so bounded-band uniform convergence remains correctly vacuous. The same physical atom is used in both mass and first-moment reindexing. Each finite stage has a finite high-frequency plateau; therefore bounded-band convergence must not be promoted to uniform convergence on all frequencies or operator-norm convergence of the unbounded multipliers. Plateau escape is proved without assuming spectral positivity or RH.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local proof source: issue #1864 derivation recorded in interval_operator_convergence.md; no external paper theorem is claimed.
Maintained repository pin: grwtsk/math@954d1291f53fff12a0a4d505a2795f793193d74e.
GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilStieltjesWindowDefect.lean (blob 2d0d36d103bad81a738a9d1fa2048a806733e175): GRWTSK.WeilStieltjesWindowDefect.{alpha,weight,node,mass,firstMoment,meanNode,kernel,gammaTail,compressedTail,summable_weight,summable_first,weight_pos,node_pos,kernel_nonneg,kernel_le_frequency,gammaTail_sub_compressed,atomDefect_nonneg}.
GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilMomentBandTransfer.lean (blob 0c4aa43c9e0f6c10fa5955e8e12faac0f72561be): GRWTSK.WeilMomentBandTransfer.{gammaHead,normalization,lowerArch,exactArch,tail_gap_le_seventh,seventh_moment_bound}.
Mathlib pin: leanprover-community/mathlib4@d13f23b723b8a846827a245b89c10fc7d3f11612 (Lean 4.34.1).
Mathlib/Topology/Algebra/InfiniteSum/NatInt.lean: summable_nat_add_iff, Summable.tsum_eq_zero_add, Summable.sum_add_tsum_nat_add, tendsto_sum_nat_add; these additive declarations are generated from the corresponding product declarations where applicable.
Mathlib/Analysis/PSeries.lean: Real.tendsto_sum_range_one_div_nat_succ_atTop.
Mathlib/Topology/MetricSpace/Pseudo/Basic.lean: Metric.tendstoUniformlyOn_iff.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesRefinement` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
