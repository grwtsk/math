# GRWTSK.WeilSchurSpectralConvergence.certifiedLower_tendsto

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilSchurSpectralConvergence.lean](../WeilSchurSpectralConvergence.lean), namespace `GRWTSK.WeilSchurSpectralConvergence`.
The source file SHA-256 is `50907fb2b8112cbb7b57f65ae23a69d9642a3177182191f5c958b7adaea6b963`. The exact compiled constant is
`GRWTSK.WeilSchurSpectralConvergence.certifiedLower_tendsto`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] {q x y : ℕ → E → ℝ} {bottom a baseline ε : ℕ → ℝ} {β contact p η E₀ : ℝ},
  (∀ (f : E), Monotone fun J => q J f) →
    (∀ (J : ℕ), Continuous (q J)) →
      GRWTSK.FunctionalAnalysis.MonotoneFormFloor.UnitEnergyCompact q →
        (∀ (J : ℕ), GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUnitBottom (q J) Set.univ (bottom J)) →
          GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUnitBottom
              (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitValue q)
              (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitDomain q) β →
            Filter.Tendsto ε Filter.atTop (nhds 0) →
              (∀ (J : ℕ), bottom J - ε J ≤ a J) →
                (∀ (J : ℕ), a J ≤ E₀) →
                  (∀ (J : ℕ) (f : E), ‖f‖ ^ 2 = x J f ^ 2 + y J f ^ 2) →
                    (∀ (J : ℕ) (f : E),
                        a J * x J f ^ 2 - 2 * (p + η) * x J f * y J f +
                            GRWTSK.WeilSchurSpectralConvergence.complementFloor contact p η J * y J f ^ 2 ≤
                          q J f) →
                      Filter.Tendsto (GRWTSK.WeilSchurSpectralConvergence.certifiedLower contact p η a baseline)
                        Filter.atTop (nhds β)
```

## Primary argument and mathematical comparison

The spectral-floor convergence input of the centered interval consumer is
derived from bounded-energy compactness. Neither a spectral limit nor escape
of the actual complementary floor is an assumption.

Define the complementary lower scalar as the actual one-node high-frequency plateau minus the fixed contact normalization, prime budget, and compact-kernel projection budget. The source refinement module proves that this precise plateau tends to positive infinity, so subtracting the fixed total debt preserves that divergence. Define the certificate by applying the guarded Schur floor with cross budget p+eta. The supplied baseline, orthogonal norm split, and full physical block inequality immediately give an everywhere-valid lower bound through the general Schur theorem. For convergence, use monotonicity and continuity of the supplied forms together with bounded-energy compactness to derive convergence of their variational bottoms. The retained-endpoint approximation and fixed trial bound then permit the Schur squeeze; the actual plateau divergence absorbs the fixed cross budget even if that budget never becomes small. The baseline affects only an initial segment because the complementary floor eventually exceeds the retained endpoint. Finally, if the exact variational bottom is strictly positive, convergence makes the certified lower number positive at some positive cutoff. At that cutoff the already proved full-form lower-bound theorem turns the positive number into an actual positive uniform certificate. Positivity of the exact bottom is a stated premise of this final implication.

The scalar plateau is the literal lowerPlateau J from WeilStieltjesRefinement, corresponding to lowerGamma J, not an assumed spectral edge. The parameter contact here is the positive normalization gamma+log(8*pi)+pi/2 that is subtracted; WeilIntervalSignedOperator.contact is its negative and must not be substituted with the same sign. Physical stageOperator J uses lowerGamma(J+1), so a literal physical block specialization must reindex or prove the conservative estimate it supplies. Physical block inequalities, retained-endpoint accuracy, trial bounds, and baseline validity remain premises. Actual Fourier compactness is now available elsewhere, but this wrapper does not itself derive a finite matrix's full-space residual certificate.

## Consumer and hostile checks

Consumes ConvergentSchur and WeilStieltjesRefinement to provide certifiedLower_le_form, certifiedLower_tendsto, and the explicitly conditional exists_positive_stage. Its intended eventual application is the lower-certificate convergence premise in the centered interval spectral-floor consumer; that application must supply its physical block estimates.

Divergence of the gamma plateau does not by itself imply positivity of the limiting interval bottom: a fixed signed perturbation can still leave a negative low-energy direction. exists_positive_stage therefore explicitly assumes beta>0. certifiedLower_tendsto does not need a valid baseline because it is eventually unused, whereas certifiedLower_le_form and the positive full-form certificate require hbase. The budgets are fixed real constants; the theorem does not cover arbitrarily growing stage-dependent prime or projection debts. An incorrect contact sign or an unadjusted J versus J+1 binding would misidentify the physical complementary floor, although neither mistake occurs in the current conditional statements.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilStieltjesRefinement.lean: lowerPlateau, lowerPlateau_sub_tendsto_atTop; lowerGamma_tendsto_plateau records its scalar source meaning. Local GRWTSK/FunctionalAnalysis/ConvergentSchur.lean: safeSchurFloor, safeSchurFloor_le_form, tendsto_schurFloor_of_unitEnergyCompact, tendsto_safeSchurFloor. Local GRWTSK/FunctionalAnalysis/MonotoneFormFloor.lean: IsUnitBottom, UnitEnergyCompact, limitDomain, limitValue. Local WeilMomentBandTransfer.lean: normalization, with source equality lowerArch_eq_lowerGamma and exactArch_eq_fullGamma proved in WeilStieltjesRefinement. Filter facts: Filter.Tendsto.eventually_const_lt, eventually_ge_atTop, Filter.Eventually.and, Filter.Eventually.exists.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilSchurSpectralConvergence` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
