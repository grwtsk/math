# GRWTSK.FunctionalAnalysis.MonotoneResolventTail.norm_resolvent_convergence_of_tail

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [MonotoneResolventTail.lean](../MonotoneResolventTail.lean), namespace `GRWTSK.FunctionalAnalysis.MonotoneResolventTail`.
The source file SHA-256 is `d1197e6832bc5400df9c40635240b60827bc36e6dfc01690f0064475f65f3ac9`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.MonotoneResolventTail.norm_resolvent_convergence_of_tail`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] [inst_1 : InnerProductSpace ℂ E] [CompleteSpace E] {q : ℕ → E → ℝ}
  {B s : ℝ} {T : ℕ → E →L[ℂ] E} {R : E →L[ℂ] E},
  0 ≤ B →
    B < s →
      (∀ (f : E), Monotone fun n => q n f) →
        (∀ (n : ℕ), Continuous (q n)) →
          (∀ (n : ℕ), q n 0 = 0) →
            (∀ (n : ℕ) (f : E), -B * ‖f‖ ^ 2 ≤ q n f) →
              (∀ (D : ℝ),
                  0 < D →
                    ∃ K,
                      IsCompactOperator ⇑K ∧
                        ∃ N, ∀ (n : ℕ), N ≤ n → ∀ (f : E), D * ‖f - K f‖ ^ 2 ≤ q n f + B * ‖f‖ ^ 2) →
                (∀ (h : E) (n : ℕ) (f : E),
                    q n ((T n) h) +
                        GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h ((T n) h) ≤
                      q n f + GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h f) →
                  (∀ (h : E),
                      GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUniqueMinimizer
                        (fun f =>
                          GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitValue q f +
                            GRWTSK.FunctionalAnalysis.CompactResolventConvergence.resolventPerturbation s h f)
                        (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitDomain q) (R h)) →
                    (∀ (n : ℕ) (x y : E), inner ℂ ((T n) x) y = inner ℂ x ((T n) y)) →
                      (∀ (x y : E), inner ℂ (R x) y = inner ℂ x (R y)) → Filter.Tendsto T Filter.atTop (nhds R)
```

## Primary argument and mathematical comparison

A compact tail estimate, a common lower bound, and the actual variational
inverse maps imply operator-norm convergence. No strong-convergence or
compactness-of-inverses premise is assumed: those are derived from the stated
energy estimates and uniqueness of the exact shifted minimizers.

The floor theorem first constructs the genuine stage and exact variational bottoms from their infimum definitions. One normalized vector in the exact domain guarantees nonemptiness of every normalized stage domain, while the common lower bound supplies semiboundedness. The compact tail estimate yields UnitEnergyCompact, so the earlier monotone floor theorem applies to these canonical numbers. For resolvents, compare each minimizing output with zero. The lower estimate q_n(u) ≥ -B‖u‖² and the shift s>B imply a uniform norm budget M = 2/(s-B) for right-hand sides in the closed unit ball; the same comparison bounds the energy by 2M. The tail approximation therefore makes the varying stage images asymptotically compact. Since every head vanishes at zero, zero lies in the exact domain with exact value zero. The exact unique-minimizer comparison with zero yields the same norm and energy budgets, using head zero to inherit the exact lower bound. Every head is below the exact value, so the fixed exact map has bounded head energies on its unit ball and is compact. The variational strong-convergence theorem and symmetric operator-norm upgrade now apply. All compactness and strong-convergence properties are derived; the actual minimizing maps remain explicit inputs at this intermediate layer.

The heads are actual continuous real functionals on a complete complex inner-product space, with pointwise monotonicity and q_n(f)≥-B‖f‖². The canonical floor theorem retains a normalized vector in limitDomain and the compact tail-control inequality for every positive penalty D. The resolvent theorem additionally retains q_n(0)=0, s>B, bounded linear maps T_n and R, symmetry of those maps, every-stage minimizing comparisons, and exact unique minimization on the explicitly defined supremum domain. It does not assume strong convergence, compactness of R, or UnitImageCompact. It does not construct physical Fourier kernels or inverse maps. MonotoneStageResolvent later discharges the minimizing-map assumptions from actual bounded symmetric stage operators; the physical interval modules discharge tail control and exact-domain identification.

## Consumer and hostile checks

Issue grwtsk/math#1864: a reusable final bridge from physical compact Fourier-tail estimates to canonical variational floor convergence and norm convergence of characterized shifted inverses. The physical window adapter supplies the gamma plus fixed signed forms. MonotoneStageResolvent uses norm_resolvent_convergence_of_tail after constructing the inverse maps and their exact limiting minimizer.

The lower-bound constant B must pay for the entire fixed signed perturbation, including any pole term; deleting a negative contribution would change the problem. Strict s>B is needed for the denominator in the output budget. Head-zero values and exact-domain membership at zero are proved before using the exact minimizer comparison. The closed-unit-ball version of the budget is essential for compactness of the fixed map, whereas the varying-image bridge needs only unit inputs. Nonemptiness of the normalized exact domain is retained for floors and is later proved by an actual bump in positive physical windows. No unshifted arithmetic positivity is assumed or concluded.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

This is an explicit composition of local proved interfaces: MonotoneFormFloor.IsUnitBottom.of_lower_bound, stageBottom_monotone, tendsto_stageBottom, head_le_limit, mem_limitDomain_of_bound, and limitValue_le_of_bound in GRWTSK/FunctionalAnalysis/MonotoneFormFloor.lean; LowBandCompactness.unitEnergyCompact_of_tail_control, compactApproximation_of_tail_control, unitImageCompact_of_compactApproximation, and isCompactOperator_of_compactApproximation in GRWTSK/FunctionalAnalysis/LowBandCompactness.lean; CompactResolventConvergence.minimizer_norm_energy_bounds and tendsto_of_variational_resolvents in GRWTSK/FunctionalAnalysis/CompactResolventConvergence.lean. Its Mathlib foundation is inherited through those modules at pin d13f23b723b8a846827a245b89c10fc7d3f11612; no external paper formalization is claimed.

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
- `leanchecker GRWTSK.FunctionalAnalysis.MonotoneResolventTail` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
