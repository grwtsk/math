# FiniteHeightOrder

Local attribution: grwtsk contributors. Continuation of [#1875](https://github.com/grwtsk/math/issues/1875); route-sum coordination [#1879](https://github.com/grwtsk/math/issues/1879).

## Source and consumer

Source: `GRWTSK/Combinatorics/FiniteHeightOrder.lean`; namespace `GRWTSK.Combinatorics.FiniteHeightOrder`. Source SHA256: `dee5d77e7f21f5cf3e549105dbd8bcc376ef83dc255e8440efa5bc0d94ba057e`. This is an elementary local consequence of finite linear-order enumeration, not an asserted novel result or a paper adaptation. The consumer is the height-compatible finite vertex ordering used by `PositiveHeightRouteSum` and its polynomial-forest return. It proves that the ordering certificate exists whenever the state space is finite; it does not construct a finite inventory from an implicit or infinite network.

Primary imported source: Mathlib revision [`d13f23b723b8a846827a245b89c10fc7d3f11612`](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612), Lean `v4.34.1`.

- Mario Carneiro, [`Mathlib/Data/Fintype/EquivFin.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Fintype/EquivFin.lean), `Fintype.equivFin`: a finite index for each vertex.
- Mario Carneiro, [`Mathlib/Data/Fintype/Sort.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Fintype/Sort.lean), `monoEquivOfFin`: increasing enumeration of a finite linear order.
- Kim Morrison and Minchao Wu, [`Mathlib/Data/Prod/Lex.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Prod/Lex.lean), lexicographic linear order and `Prod.Lex.monotone_fst`; [`Mathlib/Order/Basic.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Order/Basic.lean), `LinearOrder.lift'`.

## Declaration correspondence and complete argument

All declaration names below have prefix `GRWTSK.Combinatorics.FiniteHeightOrder.`

| Declaration | Statement, proof, and retained hypotheses |
| --- | --- |
| `exists_monotone_enumeration_of_card_eq` | For `Fintype V`, real height `H`, and `Fintype.card V = n`, produce `e : Fin n ≃ V` with monotone `H ∘ e`. Choose any bijective finite index `index`. The map `v ↦ (H v, index v)` into the lexicographic product is injective because its second coordinate is injective. Pull back its linear order to `V`; enumerate that finite linear order with `monoEquivOfFin`. Lexicographic increase implies weak increase of the first coordinate, giving height monotonicity. Distinct vertices of equal height remain distinct through the second coordinate. |
| `exists_monotone_enumeration` | Specialize the previous theorem to `n = Fintype.card V` and reflexive cardinality equality. |
| `exists_monotone_permutation` | Specialize to `V = Fin n`, using `Fintype.card_fin n`. This provides a permutation of any supplied finite indexed inventory. |

The argument covers the empty type and constant heights. No injectivity of `H`, positive uniform height gap, quiver edges, or root-height computation is assumed. When combined with strict edge-height increase, equal-height vertices cannot have an admitted edge between them, so breaking ties cannot invalidate the dynamic-programming order.

## Comparison and boundaries

One can alternatively sort a finite list of all states using a stable comparison of their heights; tie-breaking is necessary for a bijective ordering even when the height map is not injective. This describes the same elementary finite ordering fact, not an independent formal proof. A constant height on two states is a hostile check against an unjustified assumption that heights themselves identify states. An infinite increasing family has no finite-cardinality conclusion, and finitely many vertices can still have infinitely many typed parallel edges; this module settles neither edge finiteness nor edge discovery.

The Lean proof uses classical finite enumeration and the linear order on mathematical real numbers. It proves existence of an ordering certificate. It is not an implementation or complexity claim for computing arbitrary exact real heights or comparisons. Sorting cost, any oracle for real comparisons, and construction of finite complete edge lists must be stated separately from the route evaluator's arithmetic count.

## Evidence

At the source hash above: direct Lean elaboration with warnings treated as errors **PASS**, exit 0, using Lean `4.34.1` and the pinned Mathlib cache. Transitive axiom audit: **PASS**, including all three declarations as part of the integrated 89-declaration audit; only `propext`, `Classical.choice`, and `Quot.sound` occur. Separate-agent source/mathematical review: **PASS** at the source hash above, with no corrective findings. Fresh imported-closure kernel replay: **PASS**, exit 0, for the final integrated import root (425,159 loaded constants). External mathematical peer review and a different kernel implementation: **NOT_PERFORMED**. No custom axiom, `sorry`, `admit`, `native_decide`, dependency change, or root import is introduced.


The final replay invoked the exact `replayFromFresh` operation from Lean 4.34.1 `LeanChecker.lean`: import `GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum`, then replay its imported constant environment into `mkEmptyEnvironment` through `Lean.Replay`. Direct invocation avoided the CLI module-discovery scan; it used the same kernel operation and standard handling of declarations. The number above is the imported constant count, not a claim that unsafe or partial runtime declarations are individually submitted to the kernel. Earlier interrupted attempts are not passing evidence. This final source-bound run completed successfully.

All 17 existing GRWTSK dependency-source blobs in the imported local closure were compared with repository revision `9d157d067d488ea278b5d25b960c66fa9d0148eb` and matched. The subsequent disjoint `main` advance to `f322911e08944e62429083a0710f7da0c32aabb0` preserved those files. The exact final four-module source set contains 89 named declarations, including 59 theorems; compilation, axiom inspection, and source/proof-record coverage completed at these hashes.
