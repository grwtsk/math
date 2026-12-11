# GRWTSK.NumberTheory.WeilIntervalSupport.supportedIcc_of_tendsto_endpoints

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [WeilIntervalSupport.lean](../WeilIntervalSupport.lean), namespace `GRWTSK.NumberTheory.WeilIntervalSupport`.
The source file SHA-256 is `ecb0aea950886696f75069c5d8f92d3b0c9a93d731c8ccffeb8fe05557405899`. The exact compiled constant is
`GRWTSK.NumberTheory.WeilIntervalSupport.supportedIcc_of_tendsto_endpoints`. This record identifies the source by digest; the publication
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
∀ {lo hi : ℕ → ℝ} {a b : ℝ} {f : ℕ → ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2}
  {g : ↥GRWTSK.NumberTheory.WeilIntervalSupport.PhysicalL2},
  Filter.Tendsto lo Filter.atTop (nhds a) →
    Filter.Tendsto hi Filter.atTop (nhds b) →
      (∀ (n : ℕ), GRWTSK.NumberTheory.WeilIntervalSupport.SupportedOn (Set.Icc (lo n) (hi n)) (f n)) →
        Filter.Tendsto f Filter.atTop (nhds g) → GRWTSK.NumberTheory.WeilIntervalSupport.SupportedOn (Set.Icc a b) g
```

## Primary argument and mathematical comparison

Strong convergence of physical vectors together with convergence of both
endpoints preserves the limiting interval support. The intervals may expand,
shrink, or alternate.

Work in the actual complex Lebesgue L² quotient on the real line and define support by almost-everywhere vanishing outside a set. The zero, addition, and complex-scalar representative identities show that this condition is a complex submodule. To prove closedness, start with a norm-convergent sequence in a fixed supported submodule. L² convergence implies convergence in measure, from which Mathlib extracts an almost-everywhere convergent subsequence. Intersect the countably many full-measure support conditions with the subsequence convergence condition. Outside the permitted set, every subsequence value is zero, so uniqueness of the pointwise limit makes the limiting representative zero. Sequential closedness gives topological closedness, and the closed subspace of complete L² is complete. For moving endpoints, extract the same kind of subsequence and transport convergence of both endpoint sequences along its strictly increasing index map. Each point strictly outside the limiting closed interval is eventually outside all subsequence intervals. The corresponding values are eventually zero, which again forces the limiting value to vanish. Specializing the endpoints to minus one-half and plus one-half of the length gives the centered-window theorem. Inclusion of centered windows follows directly from the order of their lengths.

PhysicalL2 is literally MeasureTheory.Lp ℂ 2 volume on ℝ; supportedSubmodule and window are submodules of this common ambient quotient, not coefficient vectors or functions with chosen pointwise boundary values. supportedOn_of_tendsto needs no measurability assumption on the fixed support set. supportedIcc_of_tendsto_endpoints assumes strong L² convergence and ordinary convergence of both endpoints, without nesting or monotonicity of the intervals. The module proves the support step for changing windows, not a complete varying-window resolvent theorem or a weighted-form core theorem.

## Consumer and hostile checks

WeilIntervalFourierCompact uses the complete supported Hilbert space and actual window membership; WeilIntervalStageOperator and WeilIntervalConvergence use window as their physical domain. mem_window_of_tendsto is the support-limit input for a future joint endpoint/stage convergence theorem.

Point evaluation is not continuous on L², so a pointwise limit cannot be inferred from norm convergence of the whole sequence. The proof uses an almost-everywhere convergent subsequence and a countable intersection instead. Endpoint equality causes no problem: support is asserted outside the closed limiting interval, and no trace or boundary value is imposed. The window definition remains meaningful for zero and negative lengths; the positive-length requirement for a nonzero test vector is imposed elsewhere. This result does not claim operator-norm continuity of interval projections or compressed translations.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Mathlib/MeasureTheory/Function/ConvergenceInMeasure.lean: MeasureTheory.tendstoInMeasure_of_tendsto_Lp; MeasureTheory.TendstoInMeasure.exists_seq_tendsto_ae. Mathlib/MeasureTheory/Function/LpSpace/Basic.lean: MeasureTheory.Lp.coeFn_add, MeasureTheory.Lp.coeFn_smul, MeasureTheory.Lp.eq_zero_iff_ae_eq_zero. Mathlib/Topology/Sequences.lean: IsSeqClosed.isClosed. Mathlib/Topology/UniformSpace/UniformEmbedding.lean: IsClosed.completeSpace_coe. Filter/sequence infrastructure used explicitly: ae_all_iff, StrictMono.tendsto_atTop, Filter.Tendsto.eventually_lt_const, Filter.Tendsto.eventually_const_lt, tendsto_nhds_unique.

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
- `leanchecker GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilIntervalSupport` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
