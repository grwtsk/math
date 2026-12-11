# GRWTSK.FunctionalAnalysis.LowBandCompactness.exists_subsequence_of_compactApproximation

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [LowBandCompactness.lean](../LowBandCompactness.lean), namespace `GRWTSK.FunctionalAnalysis.LowBandCompactness`.
The source file SHA-256 is `91fe17e784a33350eb67fe30e83035acd19f44674cafc39074821b43d4cd06eb`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.LowBandCompactness.exists_subsequence_of_compactApproximation`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] [inst_1 : NormedSpace ℂ E] [CompleteSpace E] {q : ℕ → E → ℝ},
  GRWTSK.FunctionalAnalysis.LowBandCompactness.CompactApproximation q →
    ∀ {u : ℕ → E} {j : ℕ → ℕ} {M C : ℝ},
      0 ≤ M →
        Filter.Tendsto j Filter.atTop Filter.atTop →
          (∀ (n : ℕ), ‖u n‖ ≤ M) →
            (∀ (n : ℕ), q (j n) (u n) ≤ C) →
              ∃ φ, StrictMono φ ∧ ∃ f, Filter.Tendsto (fun n => u (φ n)) Filter.atTop (nhds f)
```

## Primary argument and mathematical comparison

A strongly convergent subsequence follows from the explicit low-band
approximation property and completeness of the ambient normed space.

CompactApproximation states that, for every norm budget, energy budget, and positive error tolerance, all sufficiently late stages admit one compact linear approximation that is uniformly accurate on the corresponding bounded-energy vectors. To cover a sequence with escaping stage indices, choose approximation error half the requested covering radius. The compact image of the ambient norm ball has a finite cover by balls of the remaining half-radius. Every sufficiently late sequence vector is close to this compact image, so the triangle inequality covers the tail. The finitely many early vectors are included separately as cover centers. This proves total boundedness without claiming compactness of any fixed-stage energy ball. Completeness then makes the closure compact and supplies a strongly convergent subsequence. An arbitrarily strong tail inequality yields CompactApproximation by choosing D = (max(C + B M², 0) + 1)/ε²; its strict margin handles all signs of the energy budget. Applied to unit inverse inputs, the subsequence theorem supplies UnitImageCompact. For one fixed response map whose whole unit ball has uniformly bounded energy at every head, the compact maps K composed with that response approximate it in operator norm. Closedness of the set of compact operators then proves compactness of the response itself.

This module operates on actual complex normed spaces and compact continuous linear maps. The raw total-boundedness theorem assumes only CompactApproximation, a nonnegative norm bound, a scalar energy bound, and stage indices tending to infinity; it does not assume head continuity, monotonicity, or quadratic identities. Completeness is used for compact closure, subsequences, and norm closure of compact operators. The tail-control bridge retains B≥0 and, for every D>0, a compact K and a threshold N with D‖f-Kf‖² ≤ q_n(f)+B‖f‖² for every n≥N and every f. The fixed-response compactness theorem requires energy bounds at every head, while the varying-response theorem requires only the matching stage energies. Actual Fourier cutoff operators and their error estimates are not constructed here; the physical interval modules provide them.

## Consumer and hostile checks

Issue grwtsk/math#1864: convert actual compact time-compressed Fourier cutoffs and high-frequency coercivity into the no-escape hypothesis for spectral floors and the image compactness needed for resolvent norm convergence. MonotoneResolventTail and MonotoneStageResolvent use its tail, UnitEnergyCompact, UnitImageCompact, and fixed-response compactness bridges.

A single fixed positive tail penalty does not imply arbitrary approximation accuracy; the theorem needs every D>0. Divergence of the stage indices is necessary so that the approximation threshold eventually applies. The finite initial segment is explicitly retained, preventing an unjustified uniform late-stage assertion about early vectors. Fixed bounded-stage energy balls can be noncompact in infinite dimension; none is assumed compact. The formula with max(C+B M²,0)+1 handles negative C and M=0 without division by an uncontrolled quantity. Without completeness, total boundedness still follows but a subsequential limit need not lie in the ambient space.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Mathlib pin d13f23b723b8a846827a245b89c10fc7d3f11612. Metric.totallyBounded_iff: Mathlib/Topology/MetricSpace/Pseudo/Basic.lean. IsCompactOperator.isCompact_closure_image_closedBall and isClosed_setOfPred_isCompactOperator: Mathlib/Analysis/Normed/Operator/Compact/Basic.lean. isCompact_iff_totallyBounded_isComplete: Mathlib/Topology/UniformSpace/Cauchy.lean. IsCompact.tendsto_subseq: Mathlib/Topology/Sequences.lean. ContinuousLinearMap.opNorm_le_of_unit_norm: Mathlib/Analysis/Normed/Operator/Basic.lean. The finite-prefix cover construction and selection of the tail penalty are local analytic derivations.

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
- `leanchecker GRWTSK.FunctionalAnalysis.LowBandCompactness` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
