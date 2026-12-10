# External typed ports and exact boundary fibers

Local source attribution: grwtsk contributors. License: MIT.

Maintained source: [ExternalPortFibers.lean](ExternalPortFibers.lean).
Namespace: `GRWTSK.Combinatorics.ExternalPortFibers`.

## Mathematical purpose and consumer

The conversation proposes separate polynomial forests with no intrinsic
transformations between them, ordered by root heights and connected only through
externally defined typed ports and fibers. The user clarified that traversal
requires both positive weights and strict root-height increase.

This module supplies the exact component and interface layer. Its states are
tagged by their component. An intrinsic relation is declared separately inside
each component, and the module proves that every finite intrinsic path retains
the component tag. External connections require actual input/output ports of a
common kind, matching typed boundary values, and a witness from a separately
supplied wiring relation.

The polynomial and positive-traversal consumers supply the actual state labels,
the rooted internal forest structure, a root-height function, and the strict
height and positive-weight conditions. The present source makes none of those
conditions implicit. It proves precisely which transitions come from the given
internal relations and which require an external bridge.

In particular, “no intrinsic transformation” means that the intrinsic transition
structure has no cross-component arrows or finite cross-component paths. It is
not a claim that no set-theoretic function can exist between the carrier types.
The external bridge is a correspondence and can have zero, one, or several
possible targets. A canonical total transport map is not supplied or assumed.

## Exact interfaces

For an index type `I` and component carriers `V i`, the total state type is

\[
S=\coprod_{i\in I}V_i.
\]

An intrinsic step is generated only by a relation `R_i` inside a single `V_i`.
Thus the type of a step retains both the component and its actual two states.

For a type of port kinds `K`, choose a boundary type `B(k)` for each kind. The
externally supplied interface consists of

\[
\begin{aligned}
O(s,k)&=\text{outgoing ports at state }s\text{ of kind }k,\\
J(t,k)&=\text{incoming ports at state }t\text{ of kind }k,\\
o_{s,k}&:O(s,k)\longrightarrow B(k),\\
j_{t,k}&:J(t,k)\longrightarrow B(k).
\end{aligned}
\]

Ports themselves are retained. Their observations need not be injective. The
state-restricted fibers are actual preimages:

\[
O_{s,k,b}=\{o\in O(s,k):o_{s,k}(o)=b\},\qquad
J_{t,k,b}=\{j\in J(t,k):j_{t,k}(j)=b\}.
\]

The global endpoint versions retain the state as well as the port:

\[
O_k=\coprod_{s\in S}O(s,k),\qquad
J_k=\coprod_{t\in S}J(t,k).
\]

Their fibers over `B(k)` therefore contain complete attached endpoints, not only
payload labels.

The externally supplied wiring is a relation

\[
W_{s,t,k}\subseteq O(s,k)\times J(t,k).
\]

A `BridgeData N W s t` value retains a kind `k`, one common boundary `b`, an
outgoing port in `O_{s,k,b}`, an incoming port in `J_{t,k,b}`, and proof that the
wire between those exact ports is enabled. `Bridge N W s t` is the existence of
such full data. The exact characterization is

\[
\operatorname{Bridge}(s,t)
\iff
\exists k,o,j,\quad
W_{s,t,k}(o,j)\ \land\ o_{s,k}(o)=j_{t,k}(j).
\]

The combined candidate-step relation is the disjunction of an intrinsic step
and this externally witnessed bridge.

## Complete ordinary proof

### A1. Component separation and intrinsic paths

Embed a state `v` in component `i` as the dependent pair `(i,v)`. Equality of
two pairs in the same component implies equality of their state values, so each
embedding is injective. Equality of pairs from components `i` and `j` implies
`i=j` by applying first projection. Hence states with distinct component tags
remain distinct in the total state.

The only constructor of `InternalStep R` turns a proof of `R_i(a,b)` into a
step `(i,a)` to `(i,b)`. Its source and target labels are therefore equal by
construction. A finite intrinsic path is the reflexive-transitive closure of
this relation. The empty path preserves its label. Appending an intrinsic step
preserves equality of labels by transitivity. Induction on the path proves
label equality for every finite intrinsic path. Taking the contrapositive
excludes intrinsic steps and paths between distinct components.

This argument does not require the supplied `R_i` to be acyclic. The consumer
that calls these components forests must supply its own actual forest relations.
That separation prevents an arbitrary height order or arbitrary relation from
being silently presented as an undirected forest.

### A2. Exact decomposition into boundary fibers

For any observation function `f:A→B`, the total space of its fibers

\[
\coprod_{b\in B}\{a\in A:f(a)=b\}
\]

is equivalent to `A`. The forward map forgets the separately recorded fiber
label and retains `a`; the inverse maps `a` to `(f(a),a)` with its defining
equality. Both composites are identities. In the first direction, the stored
fiber equality identifies the recorded label with `f(a)`; in the second,
the retained point is exactly the original point.

Applying this proved fiber equivalence to outgoing and incoming observations
gives `outFiberEquiv` and `inFiberEquiv`. A port cannot belong to fibers labeled
by two distinct boundary values: if `f(a)=b` and `f(a)=b'`, then `b=b'`.
This proves the two disjointness theorems. Some boundary fibers may be empty;
exhaustivity means every actual port belongs to the unique fiber of its own
observation, not that every possible boundary value is realized.

The same argument applies to the global endpoint types. Their observation
first reads the endpoint's retained state and port and then applies the
appropriate state-indexed observation. `globalOutFiberEquiv` and
`globalInFiberEquiv` reconstruct all these attached endpoints exactly.

The result preserves information because a fiber retains the entire port or
endpoint. The observation value alone need not recover either. For example,
two distinct ports may intentionally expose the same boundary value and belong
to the same nontrivial fiber.

### A3. A bridge is a typed fiber correspondence

Suppose full bridge data is supplied. Both retained ports have one common kind,
so their observed values inhabit the same boundary type. The outgoing fiber
proves that its value is the stored boundary `b`, and the incoming fiber proves
the same equality. Composing those equalities gives exact matching of the
observations. The structure also contains the enabled-wire proof. Thus a
bridge supplies the right-hand side of `bridge_iff`.

Conversely, suppose a kind `k`, ports `o,j`, an enabled wire, and the equality
of their actual observations are supplied. Set the common boundary to the
outgoing observation. The outgoing port is in this fiber by reflexivity. The
incoming port is in it by symmetry of the matching equality. These two fiber
members and the wire proof form `bridgeDataOfPorts`, hence an actual bridge.

No bridge existence is inferred from the existence of types alone. Port types
can be empty; common boundary fibers can fail to meet; and the relevant wire
can be disabled. Likewise, several incoming ports or states can have the same
kind and boundary value. The theorem describes the exact permitted relation,
without selecting or inventing a target.

### A4. Wiring controls the available external transitions

If every wire between the relevant source and target ports is disabled, any
bridge would nevertheless contain one enabled-wire witness. Applying the
disabled-wire hypothesis to those retained ports is a contradiction. Thus no
bridge exists. Taking the wiring relation to be constantly false gives the
empty-wiring result without any additional assumptions on ports or observations.

If every enabled wire in `W` is also enabled in `W'`, retain all the bridge's
kind, boundary, and ports and map its wire proof through that inclusion. This
constructs a bridge for `W'`. The resulting monotonicity theorem concerns the
addition of allowed wires. Equivalently, restricting the wiring can only remove
available bridges; it never manufactures a new state transition.

### A5. Crossing components requires the external mechanism

The combined step is an intrinsic step or an external bridge. For source and
target with different component labels, A1 excludes the intrinsic case, leaving
an actual external bridge. This proves `step_cross_forest_requires_bridge`.

For empty wiring, A4 excludes the bridge case, so the combined relation is
exactly the intrinsic relation. It therefore has no cross-component steps.
For a finite combined path under empty wiring, replace each step by its
intrinsic case. Monotonicity of reflexive-transitive closure gives an intrinsic
path with the same endpoints. A1 then excludes different component labels.
This proves `no_reach_empty_between_distinct_forests` for every finite path,
including the separate reflexive case.

## Pinned primary sources and exact source identity

- Repository baseline: `grwtsk/math` commit
  `7cbe136591a0d703f260800a0816bcefba852fd2`.
- Lean: `leanprover/lean4:v4.34.1`; release commit
  `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Conversation locator E: separate polynomial forests and externally specified
  typed ports/fibers; follow-up clarification requires both positive traversal
  weights and strictly increasing root height.
- Leonardo de Moura, Mario Carneiro, and Mathlib contributors,
  [Logic/Equiv/Sum.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Equiv/Sum.lean):
  `Equiv.sigmaFiberEquiv` supplies the exact two inverse maps of the total fiber
  space. Source-file SHA256:
  `df604983467488d4bc91a59822530bc04cad0ec59a0ca7831e08c5932d9cb791`.
- Johannes Hölzl and Mathlib contributors,
  [Logic/Relation.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Relation.lean):
  the actual `Relation.ReflTransGen` constructors and
  `Relation.ReflTransGen.mono`. Source-file SHA256:
  `d8598513756354380671e64f8b2927fbf82a27b1e244c16ec873c94cf08a5e0c`.
- Jeremy Avigad, Leonardo de Moura, and Mathlib contributors,
  [Data/Set/Disjoint.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Set/Disjoint.lean):
  `Set.disjoint_left`, identifying disjointness with absence of a shared member.
  Source-file SHA256:
  `21e4643bfcae089dbbca262cb9d4b4bad1ad1cd77adf31ae43f4d2f2ab69e492`.

Local source SHA256:
`c1efb054ee0e07e16c965f7e3145e3380c8b5fecb868583851ad21da372763ad`.

The new source imports these upstream definitions and consequences; it does not
copy or relicense their files. Its interface and compatibility relation are
local constructions. No new theorem of category theory or graph classification
is claimed solely from composing these standard definitions.

## Declaration-level correspondence

All names below are in the namespace stated at the start. Labels correspond
one-for-one to source docstrings. The complete ordinary arguments above apply
with exactly the displayed state, kind, boundary, and wiring parameters.

| ID | Declaration | Actual hypotheses and source/argument |
| --- | --- | --- |
| E1 | `State` | Arbitrary index and dependent component types; A1, dependent sum retains tags. |
| E2 | `embedForest` | Index and a state of that component; A1, dependent-pair constructor. |
| E3 | `embedForest_injective` | One fixed index; A1, equality of same-index dependent pairs. |
| E4 | `embedForest_ne_of_ne_indices` | Explicit distinct-index hypothesis; A1, first projection of any claimed equality. |
| E5 | `InternalStep` | Given per-component relations; A1, the sole constructor stays inside one component. |
| E6 | `internalStep_same_forest` | An actual intrinsic-step witness; A1, constructor elimination. |
| E7 | `internalReach_same_forest` | An actual finite reflexive-transitive intrinsic path; A1, induction on `ReflTransGen`. |
| E8 | `no_internalStep_between_distinct_forests` | Different source/target tags; A1, contradiction with E6. |
| E9 | `no_internalReach_between_distinct_forests` | Different source/target tags; A1, contradiction with E7. |
| E10 | `Interface` | Explicit state, kind, dependent boundary types; A2–A3, externally supplied port carriers and observations. |
| E11 | `OutFiber` | Interface, source state, kind, actual boundary value; A2, outgoing observation preimage. |
| E12 | `InFiber` | Interface, target state, kind, actual boundary value; A2, incoming observation preimage. |
| E13 | `outFiber_value` | Actual outgoing fiber member; A2, its stored equality. |
| E14 | `inFiber_value` | Actual incoming fiber member; A2, its stored equality. |
| E15 | `outFiberEquiv` | Fixed state and kind; A2, `Equiv.sigmaFiberEquiv` of the outgoing observation. |
| E16 | `inFiberEquiv` | Fixed state and kind; A2, `Equiv.sigmaFiberEquiv` of the incoming observation. |
| E17 | `outFiber_disjoint` | Two distinct values in the same boundary type; A2, `Set.disjoint_left` and equality transitivity. |
| E18 | `inFiber_disjoint` | Two distinct values in the same boundary type; A2, the same exact preimage argument. |
| E19 | `OutEndpoint` | Interface and kind; A2, retains source state and its outgoing port. |
| E20 | `InEndpoint` | Interface and kind; A2, retains target state and its incoming port. |
| E21 | `outBoundary` | Full outgoing endpoint; A2, reads its retained state/port observation. |
| E22 | `inBoundary` | Full incoming endpoint; A2, reads its retained state/port observation. |
| E23 | `GlobalOutFiber` | Kind and typed boundary value; A2, full outgoing endpoint preimage. |
| E24 | `GlobalInFiber` | Kind and typed boundary value; A2, full incoming endpoint preimage. |
| E25 | `globalOutFiberEquiv` | Fixed kind; A2, `Equiv.sigmaFiberEquiv` of the actual global outgoing observation. |
| E26 | `globalInFiberEquiv` | Fixed kind; A2, the analogous exact incoming endpoint equivalence. |
| E27 | `Wiring` | Interface; A3, externally supplied relation on actual same-kind ports. |
| E28 | `BridgeData` | Interface, wiring, source and target states; A3, retains common kind/value, both fiber members and enabled-wire witness. |
| E29 | `Bridge` | Same explicit data as E28; A3, existence of the full bridge structure. |
| E30 | `bridgeDataOfPorts` | Kind, actual ports, enabled wire, matching observations; A3, constructs the shared fibers at the outgoing observation. |
| E31 | `bridgeData_values_match` | Actual bridge data; A3, compose its two stored boundary equalities. |
| E32 | `bridge_iff` | Arbitrary fixed states/interface/wiring; A3, extract witnesses in one direction and use E30 in the other. |
| E33 | `no_bridge_of_no_wire` | Every proposed wire for those states is disabled; A4, any bridge's enabled-wire field contradicts that hypothesis. |
| E34 | `no_bridge_empty` | Constantly false wiring; A4, E33 with no additional port assumptions. |
| E35 | `bridge_mono` | Explicit pointwise inclusion of one wiring relation into another; A4, retain all port/fiber data and transport only its wiring proof. |
| E36 | `Step` | Per-component relation, interface and wiring; A5, intrinsic-or-external candidate transition. |
| E37 | `step_cross_forest_requires_bridge` | Different tags and an actual candidate step; A5, E8 excludes the intrinsic disjunct. |
| E38 | `step_empty_iff_internal` | Empty external wiring; A5, E34 removes the bridge disjunct. |
| E39 | `no_step_empty_between_distinct_forests` | Empty wiring and different tags; A5, E38 then E8. |
| E40 | `no_reach_empty_between_distinct_forests` | Empty wiring, different tags, finite candidate path; A5, `ReflTransGen.mono` using E38, then E9. |

## Scope and boundary checks

- The module is parametric in the state types. The polynomial consumer supplies
  actual polynomials and a root-height choice; this source does not replace them
  by unproved observations or claim reconstruction from an observation alone.
- The fiber equivalences are type equivalences. They do not establish injectivity
  of the observation maps, canonical state transport, an algebraic isomorphism
  between forests, or a topological identification of their carriers.
- Compatible kinds and matching observations do not create an enabled wire.
  Empty wiring is a proved counterexample to automatic connectivity even if
  every port type and fiber were inhabited.
- An intrinsic relation need not be a forest merely because its states carry
  root heights. The actual parent/forest structure and height compatibility are
  supplied and proved in the consumer.
- The interface has no weight or height field. Positive weights and strict
  height growth must be separately established on admitted transitions. In
  particular, matching boundary values alone does not imply height growth.
- If an application makes every port payload exactly its owner's height, then
  matching payloads forces equal endpoint heights. Such a choice cannot also
  supply a strict height increase across that bridge. An application requiring
  strict increase can use another common typed payload and an independent height
  filter, as the proposed polynomial network does.
- Wires can be added or removed without declaring an intrinsic transformation.
  The combined relation admits the externally enabled bridges as explicit new
  transition witnesses.
- All paths covered by E7, E9 and E40 are finite relation-closure paths. No
  infinite traversal, finite-time termination, or uniform length bound is
  inferred here.

## Actual verification

The source has **40 named declarations, including 19 theorems**. It contains no
`sorry` terms or new axioms.

- Pinned API inspection: **PERFORMED** on the exact primary sources above.
- The original 39-declaration source passed direct
  `lake env lean -E warning GRWTSK/Combinatorics/ExternalPortFibers.lean` with
  exit 0 and empty diagnostics.
- Final warning-as-error module build, including E40: **PASS**, exit 0, 375 jobs,
  using `lake build --wfail GRWTSK.Combinatorics.ExternalPortFibers`.
- Complete ordinary analytic argument: **DOCUMENTED** in A1–A5.
- Separate-agent analytic/source review: **PASS**, no corrective findings;
  all 40 declarations, A1–A5, actual hypotheses and source locators reviewed.
- Integrated consumer build: **PASS**, warnings as errors, exit 0, 3011 jobs.
- Fresh imported-closure kernel replay: **PASS**, exit 0, using
  `lake env leanchecker --fresh -v
  GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork`.
- Transitive axiom audit: **PASS** for all 40 named declarations, within the
  complete 142-declaration audit; only `propext`, `Classical.choice`, and
  `Quot.sound` were permitted, and the checker exited 0.
- External peer review or an independent external kernel implementation:
  **NOT_PERFORMED**.

The first E40 elaboration attempt exposed a field-notation/inference issue in the
call to `ReflTransGen.mono`. The final proof uses its explicit arguments and the
explicit intrinsic relation; the successful final build above includes that
correction. A failed development attempt is not represented as a successful
check. The integrated checks above bind to this frozen source and the consumer
source identified in its adjacent record; issue #1875 records publication. Operational logs and audit programs are kept outside
the maintained mathematical source.
