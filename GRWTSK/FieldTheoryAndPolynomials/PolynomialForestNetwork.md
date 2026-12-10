# Polynomial forests with external typed ports and positive traversal

Local authorship: grwtsk contributors. License: MIT.

Maintained source: [PolynomialForestNetwork.lean](PolynomialForestNetwork.lean).
Namespace: `GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork`.

## Mathematical consumer and exact scope

This module formalizes the conversation's family of polynomial forests, their
external typed port fibers, and permitted positive traversals. The user supplied
both strict conditions: every permitted step has a positive weight and strictly
increases root height. The user then defined root height to be the greatest
distance of an actual root from its forest's fulcrum.

The result is a concrete construction connecting four maintained interfaces:
actual polynomial root height, tagged internal forest structure, witnessed
external port correspondences, and finite weighted paths. It also connects every
vertex label to the preceding complete typed-loop polynomial representation.
The three generic layers have their own source-local records:

- [PolynomialRootHeight.md](PolynomialRootHeight.md): actual roots, sorted radial
  profiles with multiplicity, and maximum radial height.
- [ExternalPortFibers.md](../Combinatorics/ExternalPortFibers.md): exact boundary
  preimages, full port witnesses, explicit wires, and component separation.
- [PositiveHeightTraversal.md](../Combinatorics/PositiveHeightTraversal.md): typed
  paths, positive exponential weights, strict height progress, and gap bounds.
- [PrimeLoopPolynomial.md](PrimeLoopPolynomial.md): the complete polynomial
  representation through typed circle and prime-shell root inventories.

The forests are supplied as distinct tagged components. A selected parent map
and a natural grading determine their actual internal edges; height order alone
does not select a parent. External channels preserve their ports and wire
witnesses. They can join or merge paths, so the full external network is a
directed acyclic network, while its internal components have the separate
rooted-forest structure proved here.

Every vertex label is a nonzero complex polynomial. A nonzero constant has no
roots and receives the explicit empty-root height zero. The zero polynomial
retains its separate case in the preceding complete polynomial representation,
but is excluded from these forest labels: its algebraic zero set is all of
the complex plane and has no finite greatest distance from a fulcrum. No
finite-height convention for zero is used as a bound on that full zero set.

The polynomial labeling is not required to be injective or surjective. Distinct
vertices or forests may carry the same polynomial, and a supplied family need
not contain every nonzero polynomial. The preceding decomposition equivalence
covers all complex polynomials; this network construction retains that exact
encoding for each label actually supplied. Exhaustive coverage by a chosen
forest family is separate data, not a consequence of the port interface.

## Exact sources and attribution

Development baseline: `grwtsk/math` commit
`7cbe136591a0d703f260800a0816bcefba852fd2`. The later concurrent commit
`85f1d5bc6da50437de75b910bd15938b3b628b79` adds disjoint sources and is preserved
as the publication base. Lean is `leanprover/lean4:v4.34.1`, corresponding to
upstream source `5045d0056413266e57c625dcd7c365b10e377c52`. Mathlib is pinned at
`d13f23b723b8a846827a245b89c10fc7d3f11612`.

Conversation locators:

- PF1: separate polynomial forests with no intrinsic transformations, joined
  through externally defined typed ports and fibers.
- PF2: the explicit clarification that positive traversal means both positive
  edge weights and strict increase in root height.
- PF3: the explicit clarification that height is the greatest root distance
  from the forest's fulcrum.
- PF4: the preceding request to type individual loops and families of loops,
  and retain a complete polynomial decomposition.

These locators record the construction's motivation and chosen semantics;
they are not citations to published theorems or evidence of mathematical novelty.

The direct local dependencies and available source digests are:

| Source | SHA256 | Exact return used here |
| --- | --- | --- |
| `PolynomialRootHeight.lean` | `16037bea0a76625ec39daa81a7c035c52d5ae045d7ac92561bff640bca73b717` | `height`, `height_nonneg`, and `height_linear`, using actual complex roots. |
| `ExternalPortFibers.lean` | `c1efb054ee0e07e16c965f7e3145e3380c8b5fecb868583851ad21da372763ad` | `State`, `InternalStep`, component preservation, `Interface`, `Wiring`, `BridgeData`, and `bridgeDataOfPorts`. |
| `PositiveHeightTraversal.lean` | `347159703ac6b8d7a6a6afe14ad35644ace7d7bdd3fc6ff629f6b2db7b1ce159` | Finite path weight, strict endpoint progress, cycle exclusion, and uniform-gap path length. |
| `PrimeLoopPolynomial.lean` | `e247cbd83e39c2da945be8602d127142f55948a556e9e54fb1b5c0fd53b2085e` | `DecomposedData`, `decomposedEquiv`, and `decomposed_decode_encode` at the development baseline. |

Pinned primary upstream sources, all used through imports rather than copied:

- Johannes Hölzl and Mathlib contributors,
  [Logic/Relation.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Relation.lean):
  `Relation.ReflTransGen`, its empty path and `tail` constructor. SHA256
  `d8598513756354380671e64f8b2927fbf82a27b1e244c16ec873c94cf08a5e0c`.
- Floris van Doorn, Leonardo de Moura, Jeremy Avigad, Mario Carneiro, and Mathlib
  contributors,
  [Data/Nat/Init.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Nat/Init.lean):
  `Nat.strong_induction_on`. SHA256
  `eee03f2d5c9ca11039b1964b28cffd936a05e9c57b695c13ba0dd908b0ee89f4`.
- Chris Hughes, Johannes Hölzl, Kim Morrison, Jens Wagemaker, and Mathlib
  contributors,
  [Algebra/Polynomial/Monic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Monic.lean):
  `Polynomial.monic_X_sub_C`. SHA256
  `6d71b7b0c3ee79b9a07a377e390fefd0f10dea8a0fe0eebbad8c96b2f8207e1c`.
- The same polynomial-source authors,
  [Algebra/Polynomial/Degree/Defs.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Degree/Defs.lean):
  `Polynomial.Monic.ne_zero`, with the nontrivial coefficient field ℂ. SHA256
  `d42eb484a3c896fb6de7d48403f6660c0aefc7aca797aefea963574fee122bd7`.
- David Wärn, Kim Morrison, Matteo Cipollina, Runtian Zhou, and Mathlib
  contributors,
  [Combinatorics/Quiver/Path.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Combinatorics/Quiver/Path.lean):
  actual dependent paths, empty paths, edge extension, and natural length.
  SHA256 `6d044522043f91af671000b96ba26e39752afb4d829aa957ace70866b142900b`.
- Chris Hughes, Abhimanyu Pallavi Sudhir, and Mathlib contributors,
  [Analysis/Complex/Exponential.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Exponential.lean):
  the real exponential, its positivity, addition law, and value at zero. SHA256
  `3578b916dce6592c54299ca59a69332acfff2ef5b198b179090a4d53ce7a50d5`.

Upstream files retain their original Apache 2.0 licenses and public bylines.
The local definitions and arguments are authored combinations of these pinned
interfaces. No new result about solvability by radicals, Galois groups, Kakeya
measure estimates, or transcendence is asserted by this construction.

## Complete primary analytical argument

### A1. Tagged polynomial states and actual root height

Let `I` be the forest index set, `V_i` its local vertex types, and

\[
S=\coprod_{i\in I}V_i.
\]

A state `s=(i,v)` retains both its forest tag and local identity. The forest data
supply a nonzero polynomial `P_i(v)` over ℂ, a fulcrum `c_i`, a proposed partial
parent map `q_i:V_i→Option V_i`, and a natural grading `r_i:V_i→N`.
Define the actual height by

\[
H(i,v)=\max\bigl(\{0\}\cup
 \{|z-c_i|:P_i(v)(z)=0\}\bigr).
\]

For a nonzero complex polynomial of positive degree, its finite multiset of
roots is nonempty, and the cited root-height layer proves that the maximum is
attained at an actual root. All radii are nonnegative, so adjoining zero does
not change this maximum. For a nonzero constant the finite root set is empty,
and the displayed value is zero by the explicit convention.

The height uses each state's own forest fulcrum, so cross-forest comparison is
comparison of these specified real-valued radii. Distinct polynomials may have
the same height. Therefore height comparison gives a total preorder, not a
polynomial-identifying order. Full roots with multiplicity and coefficients
remain in `P_i(v)` and its separate typed inventory.

### A2. A genuine parent structure and finite root ancestry

Retain the proposed parent `u=q_i(v)` precisely when

\[
r_i(u)+1=r_i(v)
\quad\text{and}\quad H(i,u)<H(i,v).
\]

If no parent is proposed, or either condition fails, the retained parent is
absent. Unfolding this definition yields `parent_eq_some_iff`; it is an exact
test, without adding new proposed edges. Because the parent is a partial
function, two retained parents of the same vertex must be equal. The grading
condition prevents a vertex from being its own parent.

Every vertex has a finite ancestry beginning at a parentless root. Prove this
by strong induction on its natural grading. If the retained parent is absent,
the vertex itself is the root and the ancestry path is empty. If its retained
parent is `u`, then `r_i(u)+1=r_i(v)`, so `r_i(u)<r_i(v)`. Apply the induction
hypothesis to `u`, obtaining a root and a finite chain to `u`; append the
retained parent edge `u→v`. This constructs a root-to-vertex chain rather than
assuming one.

The natural grading need not equal depth: a parentless root may have positive
grading. It bounds backward ancestry, and decreases by one along each backward
parent step. Unique parents and finite ancestry give the intended rooted
forest structure. For comparison, an arbitrary strictly increasing directed
graph can have a diamond and multiple parents; height strictness alone does
not establish this forest property.

Internal edges are the tagged embeddings of these parent edges. Each internal
edge and each finite internal path preserves the forest tag. Thus there is no
designated intrinsic route between different forests. This statement concerns
the defined transition system; it does not assert that no set-theoretic
function or abstract isomorphism can exist between their underlying sets.

### A3. Return to the complete typed polynomial decomposition

For each state `s=(i,v)`, encode its polynomial using the inverse of the earlier
equivalence

\[
\operatorname{decomposedEquiv}_{c_i}:
\operatorname{DecomposedData}\simeq\mathbb C[X].
\]

This stores the leading coefficient and finite multiplicities of its full
root codes, including the fulcrum point and the typed circle/prime-shell
pieces. Applying the forward equivalence recovers `P_i(v)` exactly, by the
inverse law. Height is an additional observable of this retained polynomial;
it does not replace the complete root data or recover root angles from radii.

The local equivalence is noncomputable classical mathematics over arbitrary
complex coefficients. It is not a finite encoding of every complex polynomial
by an integer, a computable radical solution, or a proof that a quintic root is
transcendental.

### A4. External typed fibers and witnessed network edges

Supply a port-kind type `K`, boundary-value types `B_k`, and, for each state and
kind, types of outgoing and incoming ports. Observation maps send each actual
port to a value of `B_k`. At a fixed boundary value `b`, the outgoing and
incoming fibers are the exact preimages

\[
O(s,k,b)=\{o:\operatorname{OutPort}(s,k):\operatorname{outValue}(o)=b\},
\]

\[
I(t,k,b)=\{j:\operatorname{InPort}(t,k):\operatorname{inValue}(j)=b\}.
\]

An independently supplied wiring predicate `W(s,t,k,o,j)` states that the
external channel is enabled. `BridgeData` retains the kind, common value,
actual port in each fiber, and the wire witness. Different port pairs can
therefore remain different channels between the same source and target.
Matching observations alone neither enables a wire nor identifies two states.

An admitted network edge is either an actual internal forest edge or the pair
of full `BridgeData` with a proof of `H(s)<H(t)`. Every internal edge already
satisfies strict height increase by A2, so every admitted edge does. If its
forest tags differ, it cannot be an internal edge by tag preservation; hence
it carries actual external bridge data. If `H(t)≤H(s)`, the strict condition
is impossible and the edge type is empty.

Boundary values are independent interface data. In particular, the construction
does not set both boundary observations to the owner's height: that choice
would force matching heights and prevent an increasing external edge. Common
payloads can match while their owners' actual polynomial heights increase.

### A5. Positive finite traversal, directed acyclicity, and length bounds

Use `Edge` as the hom type of the network quiver. A `Route s t` is the actual
finite `Quiver.Path s t`; no unwitnessed sequence of vertices is promoted to a
path. Assign any real score `a(e)` to each actual edge and define

\[
w(e)=\exp(a(e)),\qquad
W(\gamma)=\exp\!\left(\sum_{e\in\gamma}a(e)\right)
           =\prod_{e\in\gamma}w(e).
\]

The sum counts edge occurrences along the finite path, including repeated
occurrences when discussing the generic path definition. The real exponential
is positive, so every finite route has positive weight. The empty route has
weight one and length zero. The path layer proves the composition law by
induction and the exponential addition law.

Induction on permitted edges gives `H(s)≤H(t)` for every route. If its length
is positive, there is a final edge, and the weak increase up to that edge
followed by the strict final increase gives `H(s)<H(t)`. Consequently

\[
|\gamma|>0\ \Longrightarrow\
\bigl(W(\gamma)>0\ \land\ H(s)<H(t)\bigr).
\]

This is the combined `positive_traversal` theorem. A closed route of positive
length would imply `H(s)<H(s)`, an impossibility. Thus every closed route has
length zero. The exclusion follows from the actual height condition; positive
weights by themselves would allow cycles.

For a quantitative bound, additionally suppose a uniform number `δ>0` satisfies
`δ≤H(t)-H(s)` on every admitted edge. Adding this inequality along the path
telescopes, giving

\[
\delta |\gamma|\le H(t)-H(s),\qquad
|\gamma|\le\frac{H(t)-H(s)}{\delta}.
\]

If the endpoints lie between supplied bounds `L` and `U`, the generic path
layer further gives `(U-L)/δ`. The uniform gap and endpoint bounds are additional
hypotheses, not consequences of strict real increase. This distinction also
separates finite backward forest ancestry from potentially infinite forward
network traversal.

### A6. An explicit nonempty external crossing

Take two `Bool`-indexed singleton forests. Their polynomial labels are `X-C 1`
and `X-C 2`, their fulcrums are zero, their gradings are zero, and neither has a
proposed parent. Both polynomials are monic, hence nonzero. The linear-height
identity computes their actual heights as `‖1-0‖=1` and `‖2-0‖=2`. Both
components are parentless singletons, and no intrinsic path changes their tags.

Use one `Unit` port kind, `Unit` boundary, and concrete incoming and outgoing
`Unit` ports at each state. Every observation is `()`. Enable precisely the wire
whose source tag is `false` and target tag is `true`. The actual two ports have
equal observations, and the forward wiring predicate has a concrete witness.
`bridgeDataOfPorts` packages this into a full `BridgeData` value.

The bridge and `1<2` construct an external edge. Append it to the empty path
to construct a route of length exactly one. With edge scores zero its weight
is `exp(0)=1`. Apply the general combined theorem to this actual positive-length
route to obtain both required strict properties. Conversely a reverse edge
would require `2<1`; the height-based emptiness theorem excludes it.

This exhibits a nonempty interface and actual successful traversal. It does
not assume connectivity of arbitrary supplied ports or arbitrary forest pairs.

## Per-declaration provenance

Each name below is prefixed by the namespace at the start of this record. The
F-labels match the source docstrings. A1–A6 are the complete ordinary arguments
above; local and upstream source pins are listed explicitly above.

| ID | Declaration | Actual hypotheses and source-to-proof correspondence |
| --- | --- | --- |
| F1 | `ForestData` | A type of tags and local vertex types; records nonzero polynomial labels, local fulcrums, proposed parents and natural grading. A1–A2, local data structure. |
| F2 | `State` | Dependent sum of the actual forest-indexed vertex types. A1, `ExternalPortFibers.State`. |
| F3 | `polynomial` | Forest data and a tagged state; select its retained polynomial. A1, dependent record projection. |
| F4 | `height` | Forest data and state; apply actual radial maximum at that state's local fulcrum. A1, `PolynomialRootHeight.height`. |
| F5 | `height_nonneg` | Any forest data and state. A1, `PolynomialRootHeight.height_nonneg`. |
| F6 | `parent` | A proposed parent, natural grading and actual height; keep only rank-plus-one and strict-height proposals. A2, explicit partial function with classical real comparison. |
| F7 | `parent_eq_some_iff` | Forest, tag, prospective parent and child. A2, case analysis on the proposed parent and the conjunction tested in F6. |
| F8 | `parent_rank` | An actual retained parent equality. A2, project the grading equality from F7. |
| F9 | `parent_height` | An actual retained parent equality. A2, project strict actual height from F7. |
| F10 | `parent_unique` | Two retained-parent equalities for one child. A2, equality transitivity and injectivity of `Option.some`. |
| F11 | `parent_not_self` | Any vertex. A2, F8 would imply `n+1=n`, contradicted by natural arithmetic. |
| F12 | `exists_root_ancestor` | Any vertex with the supplied natural grading. A2, strong induction on that grading and `ReflTransGen.tail` on the constructed parent chain. |
| F13 | `Internal` | Embed precisely the retained parent relation at each fixed tag. A2, `ExternalPortFibers.InternalStep`. |
| F14 | `internal_same_forest` | An actual intrinsic edge. A2, `internalStep_same_forest`. |
| F15 | `internal_height` | An actual intrinsic edge. A2, cases on its within-forest constructor and F9. |
| F16 | `no_intrinsic_crossing` | Distinct forest tags. A2, the generic no-crossing theorem for a reflexive-transitive intrinsic path. |
| F17 | `vertexData` | A tagged state's actual polynomial and local fulcrum. A3, the inverse of `PrimeLoopPolynomial.decomposedEquiv`. |
| F18 | `vertexData_decode` | The same state. A3, the exact `decomposed_decode_encode` inverse law. |
| F19 | `Edge` | Forest data, external interface and supplied wiring. A4, two constructors: actual internal edge, or full bridge data plus strict actual height. |
| F20 | `networkQuiver` | The same data. A4, set the quiver hom type to F19; retain parallel external channels. |
| F21 | `Route` | Actual tagged endpoints and the admitted network. A5, `Quiver.Path` in F20. |
| F22 | `edge_height` | An actual admitted edge. A4, F15 for an internal edge or the external constructor's strict-height witness. |
| F23 | `cross_forest_requires_bridge` | An actual edge and distinct source/target tags. A4, F14 excludes the internal constructor; retain the actual external bridge. |
| F24 | `no_edge_of_height_le` | Target height at most source height. A4, F22 would contradict real-order asymmetry, yielding `IsEmpty` of the edge type. |
| F25 | `route_height` | An actual admitted route with positive natural length. A5, `height_lt_of_length_pos` using F22 for every network edge. |
| F26 | `closed_route_length_zero` | An actual route with identical endpoints. A5, `closedPath_length_zero` using F22. |
| F27 | `routeWeight` | A real score on each actual edge and a finite route. A5, `PositiveHeightTraversal.pathWeight` in the concrete quiver. |
| F28 | `routeWeight_pos` | Any real edge scores and finite route, including the empty route. A5, generic exponential path positivity. |
| F29 | `positive_traversal` | Scores and a permitted route of positive length. A5, conjoin the proved F28 and F25 conclusions. |
| F30 | `route_length_bound` | A permitted route, `δ>0`, and the explicit edgewise lower height-gap bound. A5, `length_le_height_gap` on this exact quiver. |
| F31 | `exampleForests` | Closed two-component construction. A6, monic linear labels imply nonzero; zero fulcrums/gradings and no proposed parents. |
| F32 | `exampleInterface` | Closed concrete interface. A6, one actual kind and boundary and explicit `Unit` ports. |
| F33 | `exampleWiring` | Closed wiring predicate. A6, enable precisely a false-tagged source and true-tagged target. |
| F34 | `example_heights` | Closed exact height identities. A6, `height_linear` and checked complex-norm arithmetic. |
| F35 | `example_parent_none` | Either concrete tag and its local vertex. A6, unfold the absent proposals. |
| F36 | `example_no_intrinsic_crossing` | Closed non-reachability statement. A6, F16 and the distinct Boolean tags. |
| F37 | `exampleBridge` | Closed full forward bridge. A6, `bridgeDataOfPorts` with actual ports, equal unit payloads and a proved forward wire. |
| F38 | `exampleEdge` | Closed forward edge. A6, `Edge.external`, F37 and F34's strict inequality. |
| F39 | `exampleRoute` | Closed actual typed path. A6, the empty `Quiver.Path` extended by F38. |
| F40 | `exampleRoute_length` | Closed length equality. A6, definitional path-length reduction to one. |
| F41 | `exampleRoute_positive` | Closed all-zero-score computation and both strict traversal properties. A6, score recursion, `Real.exp_zero`, F40 and F29. |
| F42 | `example_no_reverse_edge` | Closed reverse-edge emptiness statement. A6, F24 and the actual decreasing heights in F34. |

## Comparison, hostile checks, and remaining boundaries

The construction exposes each premise at the layer that supplies it. In
particular, F22 reads the admission rule; F25 then propagates that local rule
over an arbitrary finite typed path. F12 constructs root ancestry from natural
grading; it does not accept finite ancestry as an input. F18 returns to the
actual polynomial, while the scalar observable F4 intentionally forgets root
angles and multiplicities.

The following checks distinguish the result from stronger unsupported claims:

- The distinct nonzero constant polynomials 1 and 2 both have height zero.
  Therefore equality of height is not equality of polynomial or state, and
  neither can be a strict-height successor of the other at those heights.
- A proposed parent with equal or decreasing height is discarded, even if
  its rank condition holds. A compatible port pair with no enabled wire is
  not an external bridge. A fully wired bridge with equal or decreasing
  height is not an admitted network edge.
- A one-vertex directed cycle with weight one is a counterexample to inferring
  acyclicity from positive weights alone. Here acyclicity uses the separately
  proved strict-height condition.
- A diamond can have strictly increasing height but two different paths. The
  external network therefore has no asserted unique-path or undirected-forest
  theorem. Literal parent structure is confined to the selected local forests.
- A chain with heights `1-2^(-n)` is strictly increasing and bounded, with gaps
  tending to zero. Thus strictness alone cannot prove forward termination or
  the uniform positive gap used in F30. Natural rank proves finite backward
  ancestry inside each forest; it is not a global ranking for external routes.
- The earlier complete root circles and continued-fraction sample signs are
  coordinates carried by roots. A fixed-radius circular return is compatible
  with that representation. It is not a nonempty closed permitted network
  route: F26 forbids such a route when every step must raise height.
- An external bridge matches a chosen observation. That observation need not
  be injective and does not by itself supply an invertible polynomial map,
  a change-of-fulcrum identification, or a canonical transport between forests.
- Exponential scoring is the supplied positive-weight construction. It does
  not establish positivity for an unrelated signed arithmetic form or provide
  an algorithm deciding comparisons of arbitrary complex-root data.

The analytical arguments are direct structural and order arguments using the
actual retained mathematical objects. Independent source review is recorded
separately from kernel checks. No novelty claim or external peer-review claim
is made.

## Exact source and verification

Source SHA256:
`f8cf0428a8910568c54b1fa269e34ca86870799dc51257b3b28bf4010f43991f`.

This module has **42 named declarations, including 25 theorems**. The complete
four-module addition has **142 named declarations, including 92 theorems**.
The source contains no `sorry`, admitted theorem or new axiom declaration.

- Primary pinned API/source inspection and complete argument A1–A6:
  **PERFORMED**.
- Exact integrated `lake build --wfail
  GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork`: **PASS**, exit 0,
  3011 jobs, no warnings or errors on the final source.
- The concrete example fragment was independently elaborated with
  `lake env lean -E warning` before incorporation: **PASS**, exit 0 and no
  diagnostics; the final integrated build above covers the maintained bytes.
- Separate-agent source and analytical review: **PASS**, no corrective
  findings; all 42 declarations, A1–A6, provenance records, exact source
  digests and stated limits independently inspected.
- Fresh imported-closure kernel replay: **PASS**, exit 0, using
  `lake env leanchecker --fresh -v
  GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork`; the compiled
  declaration closure was freshly replayed by the pinned Lean checker.
- Transitive axiom audit of all 142 named declarations: **PASS**, exit 0;
  every transitive axiom was among `propext`, `Classical.choice`, and
  `Quot.sound`. This includes every named definition, abbreviation, structure,
  inductive type and theorem in all four new modules.
- External mathematical peer review or a different kernel implementation:
  **NOT_PERFORMED**.

These observations bind to the frozen source digests above. Separate-agent
review covered the mathematical content before these verification results were
updated; those status edits introduce no new proof claim. Source elaboration, fresh replay, axiom dependency inspection and
mathematical review are distinct evidence. Operational programs and logs remain
outside maintained mathematical source.
