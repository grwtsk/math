# PositiveHeightRouteSumComplete

Local attribution: grwtsk contributors.

This module completes the typed enumeration boundary of
[`PositiveHeightRouteSum.lean`](PositiveHeightRouteSum.lean), continuing
[#1875](https://github.com/grwtsk/math/issues/1875) and
[#1879](https://github.com/grwtsk/math/issues/1879). Its consumer is the exact sum
of the #1875 weights over **all actual typed paths** of a supplied finite,
height-ordered quiver. The table still evaluates only one scalar per vertex and
one product per incoming edge occurrence; path enumeration is a specification
used to prove what that table computes.

Exact Lean source SHA256: `e38ef3bb946b3885c8bcc9075bcecfb8cab7e76a2cc8dab705a507deab2cdcf0`.

## Sources and exact hypotheses

- Original source candidate:
  [`55495a124ef5f881ad71fd97bac2ff4fc73029b8`](https://github.com/grwtsk/math/commit/55495a124ef5f881ad71fd97bac2ff4fc73029b8),
  `GRWTSK/Combinatorics/PositiveHeightRouteSum.lean`, blob
  `f75f6cdfa969f4d81489f9f3ec50e9a1e0e818d0`. Its R28 proved coverage;
  its companion stated path uniqueness analytically. The current imported
  module supplies the repaired definitions and exact table/list identity.
- #1875 traversal source:
  [`PositiveHeightTraversal.lean` at `37b682cfca6be3609ed7037f6fe3376ef01d5d0e`](https://github.com/grwtsk/math/blob/37b682cfca6be3609ed7037f6fe3376ef01d5d0e/GRWTSK/Combinatorics/PositiveHeightTraversal.lean),
  blob `ba84af2cc3f8304f11b8f43a944e36ad227c1ac4`, T6/T7/T10/T18:
  exponential path weights, identity weight one, strict positivity, and the
  identity as the only closed route.
- Mathlib revision
  [`d13f23b723b8a846827a245b89c10fc7d3f11612`](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612),
  `Mathlib/Combinatorics/Quiver/Path.lean`:
  `heq_of_cons_eq_cons`, `obj_eq_of_cons_eq_cons`,
  `hom_heq_of_cons_eq_cons`; `Mathlib/Data/List/Nodup.lean`:
  `Nodup.append`, `nodup_flatMap`, `Nodup.map`; finite sums and `Fintype`
  from the same pinned dependency. Lean version: 4.34.1.

These are local elementary consequences of the typed path constructors and
finite sums. No external paper formalization or claim of novelty is made.

The vertex type is `Fin n`; the supplied height function is monotone in that
order and strictly increases along every admitted edge. Each incoming list
contains dependent pairs of an actual predecessor and an actual edge witness.
For the full sum, `covers` asserts that every such pair occurs and `hn` asserts
that each list has no duplicate pair. Finiteness of vertices alone does not
give finite edge witness types. The existence of complete finite incoming lists
is a substantive additional input. Equal endpoint pairs, equal scores, and equal
weights never identify distinct witnesses.

## Declaration correspondence and complete argument

Every name below is in namespace
`GRWTSK.Combinatorics.PositiveHeightRouteSum`.

| ID | Declaration | Argument and consumer |
| --- | --- | --- |
| C1 | `cons_path_injective` | Equality of two paths obtained by appending the same edge gives heterogeneous equality of their prefix paths by Mathlib's path constructor lemma; equal prefix types turn this into equality. Used to preserve uniqueness inside a last-edge block. |
| C2 | `incoming_eq_of_cons_eq` | Equality of two nonempty paths determines their predecessor vertex and final edge witness by the two constructor lemmas. Dependent-pair extensionality identifies the incoming witnesses. Used to separate blocks belonging to different edges. |
| C3 | `pathSeed_nodup` | The seed is empty off the source and a singleton identity path at the source. Both lists have no duplicates. |
| C4 | `pathSeed_length_zero` | Membership in the seed forces equality of endpoints and equality with the identity path; its length is zero. Used to distinguish the identity from every appended path. |
| C5 | `typedPaths_nodup` | Strong induction on the target index. Each predecessor has smaller index by core R20. The induction hypothesis and C1 show that every mapped predecessor block has no duplicates. C2 shows disjointness of blocks for distinct incoming witnesses, and `hn` ensures the same incoming witness is not repeated. C3 handles the identity block; C4 separates that block from all nonempty paths. List concatenation therefore has no duplicates. Coverage is not needed for this at-most-once theorem. |
| C6 | `pathFintype` | Make the exact typed list into a finite set using C5. Core R28 supplies membership of every actual typed path from `covers`, completing a `Fintype`. This is an explicit finite path inventory, not a quotient by numerical weights. |
| C7 | `complete_table_correct` | Core R31 identifies the table value with the sum of the typed list's mapped weights. The C6 finite set has exactly that list as its multiset, so the sum is definitionally the sum over every actual path. Each is counted once by C5. |
| C8 | `table_eq_sum_paths` | For any supplied `Fintype` instance on the same path type, coverage makes the typed list's finite set equal to the universal finite set. C5 identifies its finite-set sum with the mapped-list sum, and core R31 gives the table value. Thus the result is independent of the enumeration hidden in the chosen `Fintype` instance. This is the interface used to transport the sum to the original polynomial-forest route type. |
| C9 | `typed_table_pos_iff_route` | Every mapped weight is strictly positive by #1875 T10. Core R18 makes positivity equivalent to a nonempty mapped list, hence a nonempty typed list. Every member has the actual path type; conversely an actual path belongs by coverage. Duplicate-free input is unnecessary for this existence equivalence, because repetitions of positive terms cannot cancel. |
| C10 | `ParallelEdge` | An indexed inductive family with two `channel` constructors, selected by a Boolean, both from vertex zero to vertex one. All other edge types are empty. |
| C11 | `parallelQuiver` | Supplies precisely C10's indexed edge family to the quiver interface. |
| C12 | `parallelIncoming` | Lists both Boolean channels at vertex one and no edges at vertex zero. The dependent list carries the actual edge witnesses. |
| C13 | `parallelIncoming_complete` | Case analysis on the only edge constructor and then on its Boolean proves membership in C12 for every edge. |
| C14 | `parallelIncoming_nodup` | The two channels differ by constructor injectivity and `false ≠ true`; the remaining row is empty. Thus the complete inventory has no duplicate actual edge. |
| C15 | `parallel_height_increasing` | The only edges go from numerical height zero to numerical height one; real arithmetic proves the strict inequality. |
| C16 | `parallel_height_monotone` | Coercing the natural index inequality into the reals proves height monotonicity. |
| C17 | `parallel_table_sum` | With zero scores, both typed edges encode as the same predecessor/weight pair `(0,1)`. Expanding the two table rows and using `exp(0)=1` proves the target value is two. The two equal-weight routes are both retained; deduplicating the scalar pair would incorrectly give one. |
| C18 | `typed_table_zero_iff_no_route` | The table equals a sum of nonnegative path weights. C9 identifies strict positivity with actual reachability. For a nonnegative real number, failure of strict positivity is equivalent to zero. No uniqueness certificate is needed. |
| C19 | `typed_table_diagonal` | Use C6/C8 to express the diagonal entry as a sum over all closed paths. #1875 T18 identifies every such path with the identity. The finite sum therefore has one contribution, whose weight is one by T7. |

This proves the previously missing transition from a supplied occurrence
expansion to the complete path sum. The underlying route constructors retain
all internal/external bridge witnesses. A full return to an original network
with a different vertex type additionally needs a bijective vertex inventory
and a weight-preserving path correspondence; this is not inferred from C8.

## Comparison and hostile checks

The proof partitions routes by their final edge; a disjoint-union view of the
nonempty path type gives the same partition. This is the same analytic argument
expressed as a type equivalence, not an independent mathematical proof.

Two distinct parallel edges with the same score remain different last-edge
blocks by C2. C10–C17 provide a compiled instance with two actual typed channels,
complete and duplicate-free incoming rows, zero scores and target sum two.
Their scalar encodings coincide, and the sum still includes both. Repeating one
identical typed edge violates `hn`: the sparse occurrence
sum can then exceed the once-per-path sum, while C9 remains valid. Omitting a
single available edge can violate `covers` and miss an actual route. These
observations explain why uniqueness and coverage are separate certificates.

Neither C6's exponential-size reference inventory nor its proof is run by the
table evaluator. No polynomial bound in an implicit network description, no
bit complexity for real exponentials, and no unrelated spectral positivity is
asserted. The arithmetic count belongs to the core sparse algorithm and its
explicit input representation.

## Verification

- Lean elaboration with warnings treated as errors: PASS, exit 0, using Lean
  4.34.1 and the pinned Mathlib cache. This included all nineteen declarations,
  including the actual typed equal-weight parallel-edge diagnostic.
- Fresh imported-closure kernel replay: PASS, exit 0, for the final integrated import root; the imported environment contained 425,159 constants.
- Transitive axiom audit: PASS for all explicitly named declarations in this module, as part of the 89-declaration integrated audit. Only `propext`, `Classical.choice`, and `Quot.sound` occur; no missing audit entries or unexpected axioms.
- Separate-agent source/mathematical review: PASS at the exact source hash above; no corrective findings. This is review within the same assisted workflow, not an independent proof.
- External mathematical peer review and a distinct kernel implementation:
  NOT_PERFORMED.

Publication and final source-bound verification observations are recorded in
[#1879](https://github.com/grwtsk/math/issues/1879). No new axioms, `sorry`
placeholders, dependency changes, or root imports are introduced by this module.


The final replay invoked the exact `replayFromFresh` operation from Lean 4.34.1 `LeanChecker.lean`: import `GRWTSK.FieldTheoryAndPolynomials.PolynomialForestRouteSum`, then replay its imported constant environment into `mkEmptyEnvironment` through `Lean.Replay`. Direct invocation avoided the CLI module-discovery scan; it used the same kernel operation and standard handling of declarations. The number above is the imported constant count, not a claim that unsafe or partial runtime declarations are individually submitted to the kernel. Earlier interrupted attempts are not passing evidence. This final source-bound run completed successfully.

All 17 existing GRWTSK dependency-source blobs in the imported local closure were compared with repository revision `9d157d067d488ea278b5d25b960c66fa9d0148eb` and matched. The subsequent disjoint `main` advance to `f322911e08944e62429083a0710f7da0c32aabb0` preserved those files. The exact final four-module source set contains 89 named declarations, including 59 theorems; compilation, axiom inspection, and source/proof-record coverage completed at these hashes.
