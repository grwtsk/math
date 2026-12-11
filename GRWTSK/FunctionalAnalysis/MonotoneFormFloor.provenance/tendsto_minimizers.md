# GRWTSK.FunctionalAnalysis.MonotoneFormFloor.tendsto_minimizers

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [MonotoneFormFloor.lean](../MonotoneFormFloor.lean), namespace `GRWTSK.FunctionalAnalysis.MonotoneFormFloor`.
The source file SHA-256 is `249d4fde54f56cde44fa6d2e3025f2368d7ca997afb97a66556956efd4c05543`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.MonotoneFormFloor.tendsto_minimizers`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] {q : ℕ → E → ℝ} {r : E → ℝ} {u : ℕ → E} {exact : E},
  (∀ (f : E), Monotone fun n => q n f) →
    (∀ (n : ℕ), Continuous (q n)) →
      Continuous r →
        (∀ (n : ℕ), q n (u n) + r (u n) ≤ q n exact + r exact) →
          GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUniqueMinimizer
              (fun f => GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitValue q f + r f)
              (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitDomain q) exact →
            (∀ (j : ℕ → ℕ),
                Filter.Tendsto j Filter.atTop Filter.atTop →
                  ∃ φ, StrictMono φ ∧ ∃ v, Filter.Tendsto (fun n => u (j (φ n))) Filter.atTop (nhds v)) →
              Filter.Tendsto u Filter.atTop (nhds exact)
```

## Primary argument and mathematical comparison

Compactness of the varying minimizer outputs and their variational
characterization prove strong convergence. Strong convergence is not assumed.
For resolvents, the compactness hypothesis follows from bounded-energy Fourier
tails; the exact minimizer is supplied by the closed shifted form.

Define the exact domain as the vectors for which the increasing real head values are bounded above, and define the exact value as their real supremum on that domain. A canonical unit bottom is the infimum of actual normalized values. Nonemptiness and a lower bound give both its lower-bound property and arbitrarily close competitors. Monotonicity compares stage bottoms and places them below the exact bottom. If they stayed below a fixed number strictly below the exact bottom, choose normalized stage competitors with a common energy bound. The explicit UnitEnergyCompact hypothesis supplies a strongly convergent subsequence. Norm continuity preserves normalization. For every fixed head K, sufficiently late indices dominate K, so fixed-head continuity passes its energy bound to the limit. Taking the supremum then puts that limit in the exact domain with energy below its bottom, a contradiction. The minimizer declarations use the same fixed-head argument with a common continuous perturbation. Every convergent subsequence of stage minimizers minimizes the exact functional; exact uniqueness identifies its limit. A subsequence chosen from any alleged failure of convergence therefore contradicts that failure. These are direct local analytic arguments; the module does not invoke a paper theorem or presume spectral convergence.

The Lean objects are real functionals on a normed additive group, explicit sets of admissible vectors, actual norms, sInf, and sSup. The theorem is deliberately more general than quadratic Hilbert-space forms: it assumes neither a spectral representation nor form homogeneity. The floor theorem retains continuity of each fixed head, pointwise monotonicity, UnitEnergyCompact for normalized sequences whose nth energy is bounded, and genuine IsUnitBottom data; the canonical constructors discharge the latter from nonemptiness and ordinary semiboundedness. The minimizer theorem retains an exact unique minimizer, finite-stage comparison with that minimizer, continuity of the common perturbation, and strong subsequential compactness along escaping stage indices. Its exact-domain supremum is interpreted only on limitDomain. These premises are supplied by subsequent compact-tail and bounded-operator modules, rather than silently identified with physical Fourier facts here.

## Consumer and hostile checks

Issue grwtsk/math#1864: fixed-window variational floor convergence and the minimizer identification step. LowBandCompactness supplies UnitEnergyCompact; MonotoneResolventTail constructs the canonical floor data and consumes tendsto_stageBottom. CompactResolventConvergence consumes tendsto_minimizers. The physical interval adapter identifies the abstract supremum with the literal full gamma form plus its fixed bounded signed part.

Strong-resolvent convergence alone is insufficient even for monotone bounded stages and a compact limiting resolvent: on l² with basis e_k, let A_n e_k = k e_k for k ≤ n and 0 otherwise. Every stage bottom is 0, whereas the limiting weighted diagonal form has bottom 1. The vectors e_(n+1) violate UnitEnergyCompact. The definition of a real sInf on an empty normalized domain does not justify a variational bottom; the canonical constructors explicitly require a normalized vector. The positivity corollary requires a positive exact bottom and proves only eventual stage positivity. No arithmetic positivity is derived.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Mathlib pin d13f23b723b8a846827a245b89c10fc7d3f11612. csInf_le, exists_lt_of_csInf_lt, le_csSup, and csSup_le: Mathlib/Order/ConditionallyCompleteLattice/Basic.lean (some infimum declarations are generated by order duality). le_of_tendsto and ge_of_tendsto': Mathlib/Topology/Order/OrderClosed.lean. These provide ordered-limit and infimum/supremum interfaces; the compactness contradiction and minimizer argument are local derivations.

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
- `leanchecker GRWTSK.FunctionalAnalysis.MonotoneFormFloor` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
