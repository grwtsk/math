# Constructive work for binary channel forests

**Author:** grwtsk contributors
**Maintained source:** [ChannelWork.lean](ChannelWork.lean)
**Namespace:** `GRWTSK.SynchronizedSignedTransfer.ChannelWork`

## Mathematical consumer and scope

This module formalizes the finite tree accounting needed by a signed-transfer
evaluator that conditions independent binary parities and evaluates every
terminal fiber. Once a source compiler supplies component conditioning depths
`D₁, …, D꜀`, the module gives a computable exhaustive scheduler, exact counts of
tree events and created records, and a way to charge newly injected work. These
results expose the quantity that a separate successful-coverage theorem must
bound.

The main source consumer is the research contract identified as
`explicit-clifford-t-selected-qubit-v1`. The connection from an actual addressed
circuit to independently selected conditioning masks, a complete disjoint
partition into fibers, exact fiber values, and the original acceptance
probability is **not formalized in this module**. Neither the source identifier
nor the theorem names supply that missing semantic connection. The mathematical
results apply to any finite forest of full binary conditioning trees.

## Provenance and exact source pins

This is a direct local formalization of a project derivation, not an adaptation
of an external published theorem or an existing Lean proof.

The primary analytical source is the project note **“A constructive budget for
unresolved channel work,” edition 8 December 2026**, archived at
`output/channel_work_bound_research/constructive_work_theorem.md` inside
`constructive_channel_work_residue_packet.zip`. The relevant locators are
section 2, equations (3)–(7), and the distinct resource obligations in sections
3–4. The injection ledger and executable finite-fuel specification are local
consequences developed for this formalization.

| Source object | Exact identity |
|---|---|
| Archived research note, original bytes | SHA-256 `a3a9a78741d51f4566b1e0d68bdebf53da13b95b071dee55f42b5d13bd854ef0` |
| Cumulative source archive | SHA-256 `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` |
| Repository source baseline inspected | [`fee3cf9fe6867a99118549e114f5a0938c092404`](https://github.com/grwtsk/math/tree/fee3cf9fe6867a99118549e114f5a0938c092404) |
| Lean toolchain declared by the repository | `leanprover/lean4:v4.34.1` |
| Mathlib dependency | [`d13f23b723b8a846827a245b89c10fc7d3f11612`](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612) |
| Lean source checked at the status below | SHA-256 `b249420e0b6c0dd43d73d22fceefc7e96e14f5edc978653aeee2466f860a7b56` |

The source-note digest identifies the archived pre-redaction bytes. This record
uses the repository's collective local attribution and does not reproduce the
archived personal byline. A digest is provenance evidence, not proof evidence.

## Definitions and retained hypotheses

A pending record stores a natural number `d`, its remaining binary depth. Its
complete future event budget is defined recursively:

\[
T(0)=1,\qquad T(d+1)=2T(d)+1.
\]

A frontier is a finite list of such depths. The potential and number of terminal
fibers are the finite sums

\[
\Phi([d_1,\ldots,d_c])=\sum_{j=1}^{c}T(d_j),\qquad
B([d_1,\ldots,d_c])=\sum_{j=1}^{c}2^{d_j}.
\]

There are exactly two tree events: replacing one positive-depth record by its
two children of depth one less, and removing one zero-depth record after its
numerical evaluation. The relation `Run first last splits closes` records both
counts and allows the chosen record to appear in any list context. It does not
model an uncharged discard, an approximate merge, or a source operation that
changes a remaining depth.

For a tree of total depth `D`, `prefixCredit D k` is `T(D-k)`. Its physical
prefix interpretation requires `k ≤ D`. Natural subtraction makes the function
total even outside that range, but the split theorem explicitly requires
`k < D`; no semantic interpretation of an overlong prefix is claimed.

`prefixSum f n` is the executable finite sum `f 0 + … + f (n-1)`. The general
ledger uses natural-valued potential, charged work, injected credit, and cost.
It retains each of the following as an explicit hypothesis when needed:

- `potential (t+1) + work t ≤ potential t + injection t` for every event;
- positive charged work at every iteration when deriving an iteration bound;
- `cost t ≤ unitCost * work t` when deriving a complete cost bound;
- polynomial upper bounds on both total available credit and per-event cost
  when deriving a polynomial numerical envelope.

## Primary analytical proof

Induction on `d` proves `T(d)+1 = 2^(d+1)`: the base is `1+1=2`, and
`T(d+1)+1=2(T(d)+1)`. Hence

\[
T(d)=2^{d+1}-1.
\]

When a positive-depth record is split, its previous credit is `2T(d)+1` and
the two children carry `2T(d)`. Exactly one credit is spent. A zero-depth
closure spends its sole credit. Each split preserves the number of eventual
leaves and increases the number of live records by one; a closure decreases
both quantities by one. Induction on an arbitrary-context run therefore gives

\[
\begin{aligned}
\Phi_{\mathrm{last}}+s+q&=\Phi_{\mathrm{first}},\\
B_{\mathrm{last}}+q&=B_{\mathrm{first}},\\
|\mathrm{last}|+q&=|\mathrm{first}|+s,
\end{aligned}
\]

where `s` is the number of expansions and `q` the number of closures. On
exhaustion, the final list is empty, so

\[
q=B,\qquad s+c=B,\qquad s+q=\Phi,
\qquad c+2s=\Phi.
\]

The last identity counts all records ever created, including the initial `c`
roots. Independently, summing `T(d)+1=2·2^d` over the forest proves

\[
\Phi+c=2B.
\]

The function `advance` acts on the head of the frontier: it removes a leaf or
replaces a positive depth by two smaller depths. It leaves the empty frontier
unchanged. Thus

\[
\Phi(\operatorname{advance}(F))=\Phi(F)-1
\]

with truncated natural subtraction. Induction on finite fuel yields

\[
\Phi(\operatorname{execute}(n,F))=\Phi(F)-n.
\]

Every nonempty frontier has positive potential because each record has positive
credit. Consequently the explicit scheduler is empty exactly when
`Φ(F) ≤ n`. A second induction constructs its counted `Run` for each prefix
before exhaustion. Taking `n = Φ(F)` supplies an actual exhaustive run and the
exact counts above. Termination is therefore supplied by a concrete scheduler,
not assumed as a premise of the count theorem.

For injected work, concatenate the new pending roots and add their full subtree
credits. More generally, summing the one-event ledger inequalities cancels all
interior potentials:

\[
\Phi_n+\sum_{t<n}w_t
\le \Phi_0+\sum_{t<n}i_t.
\]

Dropping the nonnegative final potential gives the work bound. Positive
`w_t ≥ 1` gives the iteration bound. Summing the distinct premise
`cost_t ≤ K w_t` gives

\[
\sum_{t<n}cost_t
\le K\left(\Phi_0+\sum_{t<n}i_t\right).
\]

If the parenthesized budget is at most `base^a` and `K ≤ base^b`, multiplying
those two supplied bounds gives `base^(b+a)`. This final algebra does not
establish either input bound.

## Declaration correspondence

Every declaration below is in
`GRWTSK.SynchronizedSignedTransfer.ChannelWork`. Entries grouped in one row
share the specified source correspondence and analytic argument.

| Declarations | Mathematical role and source correspondence |
|---|---|
| `subtreeWork`, `subtreeWork_zero`, `subtreeWork_succ` | Recursive event budget; note §2, equations (3)–(4). |
| `subtreeWork_add_one`, `subtreeWork_eq`, `subtreeWork_pos` | Closed form and strict positivity; direct induction. |
| `prefixCredit`, `prefixCredit_eq`, `prefixCredit_leaf`, `prefixCredit_split` | Prefix form, terminal credit, and exact one-credit split with `k < D`; note equations (3)–(4). |
| `Frontier`, `frontierWork`, `frontierLeaves` | Finite forest, unresolved event sum, and terminal-fiber sum; note equations (1), (5). |
| `frontierWork_nil`, `frontierWork_cons`, `frontierLeaves_nil`, `frontierLeaves_cons` | Defining finite-sum equations. |
| `frontierWork_append`, `frontierLeaves_append` | Additivity under joining forests. |
| `frontierWork_eq_zero_iff` | No zero-credit nonempty frontier. |
| `frontierWork_add_length`, `frontierWork_eq_twice_leaves_sub_length` | Exact forest budget `Φ+c=2B`; note equations (1), (7). |
| `Run` | Any finite sequence of allowed events, with separate expansion and closure counts. |
| `Run.accounting`, `Run.work_accounting`, `Run.leaf_accounting`, `Run.record_accounting` | Three conserved balances for arbitrary event order; note equations (6)–(7). |
| `Run.events_le_initial_work` | Partial-run event bound from nonnegative remaining credit. |
| `Run.exhausted_counts`, `Run.exhausted_splits`, `Run.exhausted_created_records` | Exact complete counts, including all child births and initial roots; note equation (7). |
| `advance`, `execute`, `execute_nil` | Explicit deterministic finite-fuel scheduler; local constructive realization. |
| `frontierWork_advance`, `frontierWork_execute` | Exact credit after one event and after arbitrary fuel. |
| `execute_eq_nil_iff`, `execute_initial_work`, `execute_has_run`, `exists_exhaustive_run` | Actual scheduler exhaustion and a matching counted run. |
| `injected_frontier_work` | Charge newly added roots by their complete future work. |
| `prefixSum`, `prefixSum_zero`, `prefixSum_succ` | Executable finite time-indexed sums. |
| `amortized_ledger`, `total_work_le_initial_add_injections` | Telescoping inequality allowing explicit credit injections. |
| `iterations_le_work`, `iterations_le_initial_add_injections` | Iteration bounds retaining positive-progress hypotheses. |
| `prefix_cost_le`, `total_cost_le_initial_add_injections` | Cost bounds retaining a complete per-event cost hypothesis. |
| `polynomial_cost_from_explicit_bounds` | Conditional addition of exponents; distinct from a successful-coverage theorem. |

## Comparison, boundary cases, and limitations

The module stores remaining depths rather than full parity prefixes, source
identifiers, masks, coefficient heights, or residue values. This quotient is
appropriate for counting the specified tree events. A source-level theorem must
separately prove that each real event corresponds to the formal event and that
the finite list contains every pending source branch exactly once.

The empty forest has zero work and zero leaves. A depth-zero component is one
leaf with one closure and no split. A single depth-`D` root has a one-record
initial frontier but `2^(D+1)-1` complete events. This last example directly
refutes any inference from small frontier size to polynomial total work. A
finite description of a large credit also does not make the permitted work
small.

The ledger permits zero work only when no iteration bound is requested. If
`work t = injection t = potential t = 0` forever, the ledger remains true for
arbitrarily many iterations. The positive-progress hypothesis therefore cannot
be removed from the iteration theorem. Similarly, a large uncharged search,
conversion, numerical leaf evaluation, or readout can preserve the tree credit
while taking substantial time. Such work must satisfy the explicit cost premise
or receive a separately included charge.

Initial source parsing, root creation, selector trials including failures,
integer bit lengths, numerical fiber evaluation, certificate serialization,
verification, and final readout are not supplied by this module's event count.
The abstract cost lifting can consume independently proved bounds for those
operations; it does not prove them merely because a tree closes. No actual bit
complexity bound for the Lean implementation is asserted.

In particular, the fuel recursion continues on an empty frontier when surplus
fuel was supplied. Those recursive calls create no tree events but are not
claimed to have zero runtime. The exact-budget invocation uses the initial
credit and has no surplus fuel.

There is no Weil-positivity assumption, Frobenius comparison theorem, physical
energy identification, approximation-error claim, or universal polynomial
quantum-circuit simulation theorem in this file. In particular, this
formalization does not establish `P = BQP`. Source-specific residue and readout
contracts require their own proofs. The source note's conditional
`O((N+b+2)^8 W_C)` evaluator bound is not independently certified here.

The recursive conservation argument and the direct full-binary-tree count are
two ways to inspect the same combinatorial structure. They share the premise
that each positive-depth record has exactly two complete children; they are
not independent evidence for the circuit compiler's semantic correctness.

## Evidence status

| Evidence item | Status and scope |
|---|---|
| Primary analytical proof | Supplied above for the finite combinatorial and numerical claims. |
| Source comparison | Original note inspected; statement changes and missing circuit bridge disclosed above. |
| Independent hostile review | Initial static mathematical and scope review completed; it confirmed the accounting and explicit cost/progress premises, and identified the surplus-fuel implementation distinction now documented above. This is not a Lean or source-compiler verification result. |
| Lean parsing | Passed as part of the pinned-toolchain compilation of the exact source digest above, 9 December 2026. |
| Lean elaboration / compilation against the pinned dependencies | Passed: `lake env lean -o <module-output>.olean <module-source>.lean`, exit code `0`, with no reported warnings or errors. The declared Lean and mathlib pins above were used. |
| Fresh kernel checking of the exact maintained source | `PASS`: aggregate import with pinned Lean `--trust=0`, exit zero. |
| Transitive axiom audit | `PASS`: every declaration in the five-module namespace audited; only `propext`, `Classical.choice`, and `Quot.sound` occurred. |

The source has the compilation, fresh pinned-kernel import, and axiom evidence
stated above. The aggregate audit inspected 226 declarations, including generated
auxiliary declarations, across the five modules. These checks do not certify any
unformalized source-compiler claim or constitute a second mathematical proof.
