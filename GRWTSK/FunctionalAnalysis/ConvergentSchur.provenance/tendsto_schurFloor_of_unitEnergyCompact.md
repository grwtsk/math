# GRWTSK.FunctionalAnalysis.ConvergentSchur.tendsto_schurFloor_of_unitEnergyCompact

Authors: grwtsk contributors

## Exact declaration and source

Public theorem in [ConvergentSchur.lean](../ConvergentSchur.lean), namespace `GRWTSK.FunctionalAnalysis.ConvergentSchur`.
The source file SHA-256 is `1a3c48b7dc375536b1a76e0fdfb8682a96fcfc55bcd3e2f7039447c979cf19f5`. The exact compiled constant is
`GRWTSK.FunctionalAnalysis.ConvergentSchur.tendsto_schurFloor_of_unitEnergyCompact`. This record identifies the source by digest; the publication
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
∀ {E : Type u_1} [inst : NormedAddCommGroup E] {q x y : ℕ → E → ℝ} {bottom a c ε : ℕ → ℝ} {β d E₀ : ℝ},
  (∀ (f : E), Monotone fun n => q n f) →
    (∀ (n : ℕ), Continuous (q n)) →
      GRWTSK.FunctionalAnalysis.MonotoneFormFloor.UnitEnergyCompact q →
        (∀ (n : ℕ), GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUnitBottom (q n) Set.univ (bottom n)) →
          GRWTSK.FunctionalAnalysis.MonotoneFormFloor.IsUnitBottom
              (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitValue q)
              (GRWTSK.FunctionalAnalysis.MonotoneFormFloor.limitDomain q) β →
            Filter.Tendsto ε Filter.atTop (nhds 0) →
              Filter.Tendsto c Filter.atTop Filter.atTop →
                (∀ (n : ℕ), bottom n - ε n ≤ a n) →
                  (∀ (n : ℕ), a n ≤ E₀) →
                    (∀ (n : ℕ) (f : E), ‖f‖ ^ 2 = x n f ^ 2 + y n f ^ 2) →
                      (∀ (n : ℕ) (f : E), a n * x n f ^ 2 - 2 * d * x n f * y n f + c n * y n f ^ 2 ≤ q n f) →
                        Filter.Tendsto (fun n => GRWTSK.FunctionalAnalysis.ConvergentSchur.schurFloor (a n) (c n) d)
                          Filter.atTop (nhds β)
```

## Primary argument and mathematical comparison

Combining compactness of bounded-energy sequences with convergent Schur
certificates supplies the missing lower-bound convergence input of the
interval spectral-floor consumer. Neither convergence nor positivity of the
finite-stage bottoms is assumed.

For retained and complementary energy coordinates u and v, complete the square in the full two-block lower estimate. When c>a, subtracting the proposed floor a-d²/(c-a) from the block expression leaves the sum of two nonnegative quantities: (du-(c-a)v)²/(c-a) and d²v²/(c-a). A supplied orthogonal norm splitting and full block inequality therefore turn that scalar identity into a lower bound on every ambient vector. An already proved baseline handles early stages for which c<=a. Near-minimizing unit vectors show that any genuine full-space lower bound lies below the actual variational bottom. For convergence, a fixed trial bound a_J<=E0 makes c_J-a_J at least c_J-E0 eventually. The Schur loss is then at most d²/(c_J-E0), which tends to zero as the complementary floor escapes to infinity. The near-endpoint estimate bottom_J-epsilon_J<=a_J gives a matching asymptotic lower bound, while the full-space certificate supplies the upper comparison with bottom_J. Squeezing proves convergence, and eventual equality shows that guarding the initial stages changes no limit. The final theorem derives convergence of the finite-stage bottoms from monotonicity, continuity, and bounded-energy compactness before applying this Schur argument.

This is an abstract quadratic-block theorem on a normed additive group. The actual form q, norm splitting, full block estimate, retained endpoint error, fixed trial bound, and variational-bottom specifications remain explicit premises. The scalar algebra does not require separate sign assumptions on d, epsilon, or the energy coordinates: its stated hypotheses suffice. A retained finite-matrix lower bound alone is not substituted for the full block estimate. The convergence theorem neither assumes a positive limiting bottom nor requires the fixed cross budget d to tend to zero.

## Consumer and hostile checks

GRWTSK.WeilSchurSpectralConvergence supplies the actual one-node complementary plateau and uses tendsto_schurFloor_of_unitEnergyCompact and tendsto_safeSchurFloor. The intended further consumer is the certified lower-bound convergence input of the centered interval spectral-floor continuation.

The matrix diag(1,-10) has a positive retained one-dimensional floor but a negative full-space floor; the omitted complementary block would invalidate a certificate. The hblock and hsplit premises prevent that omission. The formula has no lower-bound interpretation when a>=c, and safeSchurFloor explicitly uses the baseline there. A small or vanishing projection residual alone is not enough unless the noncompact prime block is charged in the cross/complementary budgets. If no unit vectors exist, the IsUnitBottom near-minimizer premise cannot be supplied, so the theorem does not silently assign a meaningful spectral floor to an empty unit sphere.

The pivotal Fourier compactness, inverse construction, and Schur/compression
arguments received internal cross-review during this change. This was not an
independent external or human review, and it is not claimed as a second proof.
The exact Lean proof and its explicit hypotheses remain the formal claim.

## Upstream source correspondence

Local GRWTSK/FunctionalAnalysis/MonotoneFormFloor.lean: IsUnitBottom, IsUnitBottom.near, UnitEnergyCompact, limitDomain, limitValue, tendsto_stageBottom. Mathlib ordered-field/filter infrastructure used explicitly: div_le_div_of_nonneg_left; Filter.Tendsto.const_div_atTop; Filter.Tendsto.eventually; eventually_ge_atTop; eventually_gt_atTop; tendsto_of_tendsto_of_tendsto_of_le_of_le'; Filter.Tendsto.congr'. The completed-square identity is proved directly with field_simp and ring, rather than imported from an external spectral or numerical reference.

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
- `leanchecker GRWTSK.FunctionalAnalysis.ConvergentSchur` replay of this module against its imported environment: **PASS**.
- Transitive axiom audit of this exact constant: **PASS**; axioms: `propext`, `Classical.choice`, `Quot.sound`.
- Fresh kernel reconstruction of the entire imported dependency closure: **NOT_RUN**.
- Independent external/human mathematical review: **NOT_RUN**.

The imported environment is part of the verification boundary. Targeted module
replay is not represented as a fresh replay of all Mathlib imports. No new axiom,
`sorryAx`, or unchecked admission appears in the audited dependency set. Source
publication and kernel checking do not assert arithmetic positivity, effective
certificate production, broader draft results, or repository-wide acceptance.
