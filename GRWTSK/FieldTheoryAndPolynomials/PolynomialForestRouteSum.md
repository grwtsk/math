# Original polynomial-forest route sums

Attribution: grwtsk contributors.

## Source and evidence scope

- Maintained source: [`PolynomialForestRouteSum.lean`](PolynomialForestRouteSum.lean).
- Namespace: `GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum`.
- Exact Lean source SHA256: `d1cdb93f5553257fd3d4de6ac92dc3ee46c8a0af1e8e7c13ba2aabb5216b7d42`.
- Mathematical task: continue [math #1875](https://github.com/grwtsk/math/issues/1875)
  by deriving an efficient route sum and returning its formal correctness to the
  actual polynomial-forest network.
- Original network source: [commit `37b682cfca6be3609ed7037f6fe3376ef01d5d0e`](https://github.com/grwtsk/math/commit/37b682cfca6be3609ed7037f6fe3376ef01d5d0e),
  specifically [`PolynomialForestNetwork.lean`](https://github.com/grwtsk/math/blob/37b682cfca6be3609ed7037f6fe3376ef01d5d0e/GRWTSK/FieldTheoryAndPolynomials/PolynomialForestNetwork.lean)
  (`f8cf0428a8910568c54b1fa269e34ca86870799dc51257b3b28bf4010f43991f`)
  and [`PositiveHeightTraversal.lean`](https://github.com/grwtsk/math/blob/37b682cfca6be3609ed7037f6fe3376ef01d5d0e/GRWTSK/Combinatorics/PositiveHeightTraversal.lean)
  (`347159703ac6b8d7a6a6afe14ad35644ace7d7bdd3fc6ff629f6b2db7b1ce159`).
- New dependencies in the same publication: [`PositiveHeightRouteSum.lean`](../Combinatorics/PositiveHeightRouteSum.lean),
  [`PositiveHeightRouteSumComplete.lean`](../Combinatorics/PositiveHeightRouteSumComplete.lean),
  and [`FiniteHeightOrder.lean`](../Combinatorics/FiniteHeightOrder.lean), with their
  adjacent per-declaration records. The original network is imported through
  those modules; none of its definitions or dependency pins is replaced.
- Upstream API source: Mathlib revision
  `d13f23b723b8a846827a245b89c10fc7d3f11612`, including
  [`Quiver.Path` and `Prefunctor.mapPath`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Combinatorics/Quiver/Path.lean),
  [`Fintype.ofEquiv`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Fintype/OfMap.lean),
  and [`Fintype.sum_equiv`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/BigOperators/Group/Finset/Defs.lean).
- Classification: local mathematical consequences and a proved representation
  bridge. This is not attributed as a direct formalization of a paper theorem.
  No prior-art or novelty claim is made. Using upstream APIs is not claimed as an
  independently originated upstream proof.

The source was authored with ChatGPT assistance. Lean provided elaboration and
kernel proof checking. Separate-agent review is a source and mathematical review
within the same assisted workflow, not an independent proof or external peer review.

## Exact theorem and hypotheses

Let `F`, `N`, and `W` be the actual #1875 forest data, typed external interface,
and enabled wiring. Its vertices remain the tagged states `State V`; its arrows
remain the original `Edge F N W`. In particular, distinct external bridge
witnesses are retained even when endpoints and numerical weights agree.

Supply a finite inventory `vertex : Fin n ≃ State V`, sorted in nondecreasing
actual root height. Supply an incoming list for each indexed vertex, containing
**every original typed incoming edge exactly once**. `covers` states completeness;
`nodup` states absence of repeated typed witnesses. Give the original edge score
function, with edge weight `exp(score e)`.

`complete_forest_counted_correct` proves in one statement that the counted sparse
algorithm returns

\[
Z_s(v)=\sum_{p\,\in\,\operatorname{Route}(\mathrm{vertex}(s),\mathrm{vertex}(v))}
\exp\!\left(\sum_{e\in p}\mathrm{score}(e)\right)
\]

and its scalar-operation counter equals

\[
n+2m,
\qquad m=\operatorname{edgeCount}(\mathrm{forestRows},n).
\]

The theorem constructs the needed finite type of **original** routes from the
supplied complete edge lists. It does not assume a path correspondence or a
finite-path instance as an unexplained premise.

The counted operation model charges one scalar addition for each vertex seed,
and one multiplication and one addition for each incoming typed edge occurrence.
It excludes integer-counter arithmetic, input discovery, real exponentiation,
height comparisons, memory representation costs, and scalar bit costs. The
mathematical real-weight bridge is noncomputable; the underlying semiring table
algorithm is separately defined without path enumeration. No concrete-machine
runtime or polynomial bit-complexity theorem is claimed here.

## Complete analytical argument

### 1. Reindexing preserves the actual route space

On `Fin n`, put exactly the old edge type between `vertex i` and `vertex j`.
The restoration prefunctor maps vertex `i` to `vertex i` and maps an edge witness
to itself. Its action on paths is the usual recursive map on the empty path and
on a path with one last edge appended.

This path map is injective. Empty and nonempty paths cannot have equal restored
images. For two nonempty paths with equal images, constructor injectivity first
gives equality of the original penultimate vertices. Injectivity of `vertex`
then gives equality of their indices. Constructor injectivity gives equality of
the last typed edge witnesses and equality of the restored prefixes. Induction
identifies the prefixes, hence the complete indexed paths.

It is surjective as well. Induct on any original route. The empty original route
lifts to the empty indexed route, since its two endpoint indices agree by
injectivity of `vertex`. For a last-edge extension, surjectivity of `vertex`
supplies an index for the original penultimate state. The induction hypothesis
lifts the prefix, and the same actual edge witness extends that lift. Endpoint
transport is equality transport, not a change in the edge relation.

These proofs construct `routeEquiv`. They establish a bijection of actual typed
paths, including all parallel choices; they do not quotient paths by weight,
endpoint pair, root height, or forest label.

### 2. Scores, weights, and lengths are unchanged

Restoration leaves every edge witness fixed. The score of an empty path is zero;
the score of an extension is its prefix score plus the score of that same edge.
Induction therefore preserves the complete score. Applying the real exponential
preserves the exact #1875 weight. The analogous recurrence for path length
preserves the number of edges.

### 3. The sparse recurrence returns the full original route sum

Strict actual-height advance from #1875, combined with nondecreasing index order,
forces every edge to advance in index. The imported typed enumeration partitions
paths into the empty path at the source and disjoint blocks indexed by their
actual last incoming edge. Completeness of the incoming rows includes every
path; duplicate-free rows and constructor injectivity include each path once.

The imported dynamic-program theorem sums these same blocks using distributivity,
reusing already computed predecessor values. It never evaluates the exponential
reference enumeration. Its result is the finite sum over indexed typed paths.
Transporting that finite sum across `routeEquiv`, using exact weight preservation,
gives the sum over the original #1875 `Route` type.

The imported counted implementation is proved equal to the uninstrumented table
and its exact scalar-operation count. Substituting those equalities yields the
combined original-route sum and `n + 2m` theorem.

### 4. Positive residue and finite termination return to the original network

Every original route has a strictly positive exponential weight. A complete
finite positive route sum is positive exactly when an original route exists.
For this existence equivalence, repeated rows can overcount but cannot create
or destroy route existence; duplicate-freedom is therefore not assumed.

Each edge strictly advances the finite index. Induction bounds route length by
the destination index minus the source index. Restoration preserves length, so
every original route has fewer than `n` edges. This bound uses an exhaustive
finite state inventory; it needs no uniform positive real height gap.

Finally, `FiniteHeightOrder.exists_monotone_enumeration` proves existence of a
height-ordered bijection for any finite original state type, retaining tied
heights as distinct vertices. The forest corollary applies that theorem to the
actual root-height function. The existence proof does not assert that arbitrary
real heights can be compared at unit bit cost.

## Per-declaration correspondence

All names below have the namespace
`GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum`.
All are local definitions or local consequences, with exact hypotheses retained
in the Lean source identified above.

| ID | Declaration | Primary source, argument, and mathematical consumer |
| --- | --- | --- |
| FRS0 | `IndexedPath` | Original `Edge` pulled back by the vertex equivalence through `forestQuiver`; path domain of the bridge. |
| FRS1 | `restore` | Identity on actual edge witnesses and `vertex` on vertices; source of the forward path map. |
| FRS2 | `restorePath` | `Prefunctor.mapPath`; restores original tagged states and retained edges. |
| FRS2a | `restorePath_nil` | Definitional empty-path case of `mapPath`; base case for restoration proofs. |
| FRS2b | `restorePath_cons` | Definitional extension case of `mapPath`; recursive case for restoration proofs. |
| FRS3 | `restorePath_injective` | Path constructor injectivity plus injective vertex inventory; prevents multiplicity collapse. |
| FRS4 | `restorePath_lift` | Induction on original paths plus surjective vertex inventory; produces a lift at arbitrary endpoint names. |
| FRS5 | `restorePath_surjective` | Specializes the lift theorem to the indexed endpoint images; prevents omitted original routes. |
| FRS6 | `routeEquiv` | `Equiv.ofBijective` applied to the proved injective and surjective restoration; return bridge for whole path sums. |
| FRS7 | `indexedScore` | Evaluates the original score on the unchanged edge witness; score used by indexed evaluation. |
| FRS8 | `restorePath_score` | Induction using the additive #1875 path-score recurrence; source for weight preservation. |
| FRS9 | `restorePath_weight` | Exponentiation of the exact score equality; identifies the summands on both sides of the bridge. |
| FRS10 | `restorePath_length` | Induction using path-length recursion; returns finite index bounds to original routes. |
| FRS11 | `ForestIncoming` | `Incoming` instantiated with the actual pulled-back forest edge family; finite input interface. |
| FRS12 | `forestRows` | `encodeRows`, actual root-height increase, supplied ordering and original scores; sparse input consumed by the algorithm. |
| FRS13 | `routeFintype` | Complete typed-path enumeration transported with `Fintype.ofEquiv`; proves original route finiteness from input certificates. |
| FRS14 | `forest_table_correct` | `table_eq_sum_paths` and `Fintype.sum_equiv` with weight preservation; full original-route sum under any original-route `Fintype` instance. |
| FRS15 | `complete_forest_table_correct` | Supplies the explicit original-route `Fintype`; self-contained original-route correctness theorem. |
| FRS16 | `forest_table_pos_iff_route` | Typed positive-mass equivalence transported across `routeEquiv`; original-network route-existence characterization. |
| FRS17 | `forest_route_length_le` | Lift original path, preserve its length, apply finite-index length bound; quantitative finite traversal bound. |
| FRS18 | `forest_sorted_vertex_exists` | Applies the finite height-ordering theorem to actual forest heights; proves ordered exhaustive inventory exists for finite states. |
| FRS19 | `forest_route_length_lt` | Endpoint index is below `n`; original routes therefore have length below the finite state count. |
| FRS20 | `complete_forest_counted_correct` | Counted-table equality, self-contained original-route correctness, and exact arithmetic count; combined efficient full-route theorem. |

## Hostile comparisons and remaining boundaries

- An injective but non-surjective inventory can omit an intermediate vertex and
  therefore an original route. The equivalence hypothesis prevents this.
- Finite vertices alone do not imply finitely many typed edges. Two vertices can
  have infinitely many distinct parallel port witnesses. Complete finite incoming
  lists are essential for the finite all-route sum proved here.
- Omitting an incoming edge omits routes. Repeating one witness repeats every
  route ending in it. Coverage and duplicate-freedom address different failures.
- Equal-weight distinct witnesses still contribute separately. The proof never
  deduplicates numerical weights or endpoint pairs.
- An infinite chain with strictly increasing bounded real heights can have
  arbitrarily long finite paths. The finite-state hypothesis, not strict increase
  alone, supplies the `< n` bound.
- Positive edge weights do not establish positivity of an unrelated signed Weil,
  arithmetic, or spectral form. No such transfer is claimed.
- Exact root-height ordering and arbitrary real exponential evaluation have no
  bit-complexity bound here. The proved efficiency concerns scalar arithmetic on
  supplied sparse rows. Fixed-width numeric approximations require a separate
  error and conditioning theorem.
- Forest labels may still repeat or omit polynomials, as in #1875. The inventory
  is exhaustive for the supplied network states, not for all polynomials or all
  possible external wires.

## Verification at the exact source

| Check | Observed status and scope |
| --- | --- |
| Primary analytic argument | COMPLETE, as above, including the original-network return and exact input obligations. |
| Lean elaboration and proof checking | PASS with Lean 4.34.1, compiler commit `5045d0056413266e57c625dcd7c365b10e377c52`, pinned Mathlib above, and warnings as errors. The exact source SHA256 is recorded above. |
| Fresh imported-closure kernel replay | PASS, exit 0, for the final integrated import root; the imported environment contained 425,159 constants. |
| Transitive axiom audit | PASS for all 23 declarations, within the integrated 89-declaration audit. Only `propext`, `Classical.choice`, and `Quot.sound` occur; no missing entries or unexpected axioms. |
| Separate-agent source and mathematical review | PASS for all 23 declarations including FRS20 at the exact final source SHA256 above; no corrective findings. This is same-workflow review by a separate agent, not an independent proof. |
| External mathematical peer review | NOT_PERFORMED. |
| Different kernel implementation | NOT_PERFORMED. |

Compilation, fresh replay, axiom auditing, analytical completion, and independent
review are separate evidence categories. This record does not treat publication
or compilation alone as external mathematical acceptance.


The final replay invoked the exact `replayFromFresh` operation from Lean 4.34.1 `LeanChecker.lean`: import `GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum`, then replay its imported constant environment into `mkEmptyEnvironment` through `Lean.Replay`. Direct invocation avoided the CLI module-discovery scan; it used the same kernel operation and standard handling of declarations. The number above is the imported constant count, not a claim that unsafe or partial runtime declarations are individually submitted to the kernel. Earlier interrupted attempts are not passing evidence. This final source-bound run completed successfully.

All 17 existing GRWTSK dependency-source blobs in the imported local closure were compared with repository revision `9d157d067d488ea278b5d25b960c66fa9d0148eb` and matched. The subsequent disjoint `main` advance to `f322911e08944e62429083a0710f7da0c32aabb0` preserved those files. The exact final four-module source set contains 89 named declarations, including 59 theorems; compilation, axiom inspection, and source/proof-record coverage completed at these hashes.
