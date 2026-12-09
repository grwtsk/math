# Finite work and energy accounting for the Weil circuit program

Authors: **grwtsk contributors**.

OpenAI ChatGPT contributed mathematical derivation, Lean implementation, source comparison, and audit.

Maintained source: [WeilCircuitWork.lean](WeilCircuitWork.lean).
Namespace: `GRWTSK.Complexity.WeilCircuitWork`.

## Mathematical consumer and scope

This module supplies the finite accounting component needed by the circuit-source comparison program: exact credits for binary refinement trees, a prospective work-potential theorem, a bound on successful energy refinements, and the common terminal probability-error budget. It does not construct a circuit representation from the completed-zeta Weil form. It does not prove that Weil positivity implies a uniformly efficient selector, a circuit-to-geometry compiler, or `P = BQP`.

Every result in this module is an unconditional implication between its displayed finite algebraic hypotheses. For a Weil application, full positivity would be used to establish nonnegative energy; the complete-form identification, source-dependent comparison, normalized atoms, effective selector, coefficient evaluation, and operational bit costs remain separate obligations. These are not introduced as custom axioms. The quadratic update identity is an explicit theorem argument rather than a postulated source-comparison theorem.

The real-valued threshold definitions are marked `noncomputable` because Lean's real-number field operations are noncomputable. These definitions express mathematical bounds. They are not an executable implementation of a selector or a claim of unit-cost real arithmetic. The natural-number tree-credit definitions are executable.

## Source identity and correspondence

This is local project formalization, not adaptation of a pre-existing externally published Lean proof.

Primary project source: *Effective Weil comparison and controlled circuit profiles*, research iteration of December 8, 2026, especially manuscript section 7 (conditional energy-refinement work), section 6 (prospective structural work), and Appendix C, Theorem D (closed-cycle accounting). The finite-tree definitions also preserve the constructive channel/work/residue checkpoint stated in the project conversation.

Recovered source digests:

| Source | SHA-256 | Scope used |
|---|---|---|
| `weil_source_comparison_manuscript.md` | `02797f680bed8ec5c56a75af3a248b91a36f59d3734c01331c3233a74bdfc3fd` | Complete prior manuscript, including appendices |
| `manuscript_body.md` | `c950de01559322dbddc7690674c35dcb2cb8490642b63f0dba1660eaf3d7cd18` | Sections 6–7 and exact numerical constants |
| `topology/audit.md` | `fc0f709522550eda43266bd7d8eb712d01e68fdac0a78c9b58ad20cdbf25b77e` | Theorem D's reversible-cycle argument |
| Original constructive checkpoint archive | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` | Source identity of the tree-credit checkpoint; this module does not claim to replay its executable archive |

No use is made here of an additional Dirichlet or automorphic positivity hypothesis. The analytical Weil criterion, explicit formula, zero-counting statements, and geometric four-sphere theorems are not formalized by this module.

## Complete analytical argument

### 1. Exact pending-tree work

For remaining depth `r`, set

\[
u(r)=2^{r+1}-1.
\]

The elementary identity `u(r) + 1 = 2 * 2^r` proves `u(0)=1`, positivity, and

\[
u(r+1)=1+2u(r).
\]

Thus a split consumes exactly one unit and leaves the credits of its two children. A closure at depth `D` consumes the single remaining unit. The pending prefix definition is `u(D-k)`, and the split theorem explicitly requires `k < D`; truncated natural subtraction is not used to authorize out-of-range splitting.

For a finite source-computed family `D_j`, write

\[
W=1+\sum_j2^{D_j},\qquad V=\sum_j(2^{D_j+1}-1).
\]

The exact subtraction-free balance is

\[
V+|J|+2=2W.
\]

It implies `V ≤ 2 W` and `W ≤ V+1`. This explains why the two work measures are comparable. It does **not** bound `W` by a polynomial in a source length: even one component with `D=N` has exponentially many leaves.

### 2. Prospective potential and complete costs

Assume, for every step before `n`,

\[
\Phi_{t+1}+\kappa_t w_t\le\Phi_t+I_t.
\]

Induction on the finite prefix gives

\[
\Phi_n+\sum_{t<n}\kappa_tw_t\le\Phi_0+\sum_{t<n}I_t.
\]

For a closed cycle the endpoint potentials cancel, so charged work is bounded by injections. For general work, assume terminal nonnegativity, `w_t ≥ 0`, `κ_t ≥ κ_min`, and an a priori bound on initial credit plus injections. Multiplying the lower-rate inequalities by each nonnegative `w_t` and summing gives the total structural-work bound.

For a positive base `b`, if

\[
b^{-r}W_{\rm structural}\le b^a,
\qquad T\le W_{\rm structural}b^c,
\]

then multiplication by `b^r` gives

\[
T\le b^{a+r+c}.
\]

The combined theorem incorporates all these premises. The operational hypothesis `T ≤ W_structural * b^c` must account for scheduling, unsuccessful probes, representation changes, arithmetic, verification, and any zero-structural-work control iterations. No such implementation connection is inferred by the algebraic proof.

### 3. Local energy decrease and actual constants

Let `E`, `E'`, `q`, `u`, and `cross` obey

\[
E'=E-2\,\mathrm{cross}+u^2q,
\quad q\le1,
\quad u^2-u\eta\le\mathrm{cross}.
\]

Multiplying `q ≤ 1` by `u² ≥ 0` and substituting yields

\[
E-E'\ge u^2-2u\eta.
\]

For a real approximate correlation `c`, the bound `|z-c| ≤ η` gives

\[
c^2-|c|\eta\le cz
\]

by applying the absolute-value inequality to `c(z-c)`. The real-correlation specialization is proved. The generic `cross` theorem also supports complex applications once the intended real cross-term estimate and quadratic identity are independently proved.

If `u ≥ θ ≥ 0` and `η ≤ θ/4`, expand

\[
(u-\theta)(u+\theta-2\eta)\ge0
\]

and use `θ(θ/4-η) ≥ 0` to obtain `u²-2uη ≥ θ²/2`.

At fixed probability radius `ε=1/32`, the definitions are exactly

\[
\eta=\frac1{256B},\quad
\theta=\frac1{64B},\quad
\kappa=\frac1{8192B^2}.
\]

All their use requires `B>0`. A successful local refinement then satisfies `E'+κ ≤ E`. The prospective normalized potential `E/κ` is nonnegative when `E ≥ 0`, drops by at least one per successful refinement, and has initial credit

\[
\frac A\kappa=8192AB^2.
\]

Telescoping the actual finite sequence and using terminal nonnegative energy proves

\[
n\le8192AB^2.
\]

This is a bound on successful refinements under the hypotheses. It neither bounds a selector's search nor supplies a source-uniform estimate for `AB²`.

Finally, a terminal correlation bound of `θ+η` contributes `5/256` to the probability radius. A comparison tail at most `1/128` and rounding contribution at most `1/256` bring the entire bound to `1/32`. This is one shared budget rather than separate bounds that can be spent repeatedly.

## Declaration correspondence

Each name below is fully qualified by `GRWTSK.Complexity.WeilCircuitWork`. Every theorem is proved in the maintained Lean file. Source tags: **Tree** means the original project tree-credit checkpoint; **Work** means the finite work-potential argument; **Cycle** means prior Appendix C, Theorem D; **Energy** means prior manuscript section 7. Definitions introduce the exact displayed mathematical objects rather than external facts.

| Declaration | Kind | Correspondence and retained scope |
|---|---|---|
| `treeCredit` | Definition | Tree: `2^(remaining+1)-1` |
| `pendingCredit` | Definition | Tree: depth-indexed credit `treeCredit (D-k)` |
| `routeWork` | Definition | Tree: `1+∑2^D` for an actual finite indexed family |
| `routeNodes` | Definition | Tree: sum of complete tree credits |
| `correlationTolerance` | Noncomputable real definition | Energy: `1/(256 B)` |
| `selectionThreshold` | Noncomputable real definition | Energy: `1/(64 B)` |
| `refinementDrop` | Noncomputable real definition | Energy: `1/(8192 B²)` |
| `treeCredit_zero` | Theorem | Tree: closure costs exactly one unit |
| `treeCredit_balance` | Theorem | Tree: exact subtraction-free credit identity |
| `treeCredit_pos` | Theorem | Tree: remaining credit is positive |
| `treeCredit_succ` | Theorem | Tree: split consumes one unit and leaves two child credits |
| `pendingCredit_closure` | Theorem | Tree: credit at original dimension/depth equality is one |
| `pendingCredit_split` | Theorem | Tree: prefix split identity, with `depth < dimension` |
| `route_balance` | Theorem | Tree: `V+card(J)+2=2W` |
| `routeNodes_le_twice_work` | Theorem | Tree: upper comparison of structural nodes to route work |
| `leaves_le_treeCredit` | Theorem | Tree: the credit includes all leaves |
| `work_le_nodes_add_one` | Theorem | Tree: reverse comparison `W≤V+1` |
| `potential_telescoping` | Theorem | Work: all finite-step inequalities and injections are included |
| `closed_cycle_work` | Theorem | Cycle: endpoint equality cancels the potential |
| `uniform_charge_bound` | Theorem | Work: nonnegative work, rate lower bound, terminal nonnegativity, and initial/injection budget are premises |
| `polynomial_total_cost` | Theorem | Work: explicit paid-work and total-cost premises yield exponent `a+r+c` |
| `polynomial_potential_cost` | Theorem | Work: combines local potential hypotheses and the explicit total-cost relation |
| `real_correlation_lower` | Theorem | Energy: real correlation-error inequality, without an analytic oracle |
| `quadratic_energy_drop` | Theorem | Energy: atom bound, quadratic identity, and cross-term estimate are explicit arguments |
| `real_quadratic_energy_drop` | Theorem | Energy: real approximate-correlation specialization |
| `threshold_decrement` | Theorem | Energy: threshold slack yields a strictly controlled decrement when threshold is positive |
| `correlationTolerance_eq_quarter` | Theorem | Energy: exact relation between selected constants, assuming `B>0` |
| `refinementDrop_eq_half_threshold_sq` | Theorem | Energy: exact decrement constant, assuming `B>0` |
| `refinementDrop_pos` | Theorem | Energy: strict positivity of decrement, assuming `B>0` |
| `selected_energy_drop` | Theorem | Energy: combines explicit quadratic and threshold premises |
| `normalized_potential_drop` | Theorem | Energy: one unit of normalized potential per successful step |
| `normalized_potential_nonneg` | Theorem | Energy: nonnegative energy gives a nonnegative normalized potential |
| `initial_refinement_credit` | Theorem | Energy: prospective credit identity `A/κ=8192AB²` |
| `fixed_precision_refinement_bound` | Theorem | Energy: bounds the length of every finite valid refinement sequence using terminal positivity |
| `terminal_error_budget` | Theorem | Energy: comparison, complete tail, and rounding bounds share radius `1/32` |

## Hostile checks and unresolved bridges

The exact tree balance leaves exponential source dimensions visible. The cycle theorem rejects a strictly decreasing endpoint-only potential on reversible positive-work cycles without injections. The cost theorem requires the complete cost relation and therefore cannot conceal arbitrarily many iterations with zero charged structural work. The refinement theorem keeps `AB²` explicit; no uniform source bound or efficient dictionary search is assumed implicitly. These are mathematical scope checks, not an independent second proof of the whole circuit program.

The primary proof here is elementary induction, finite summation, ordered-field algebra, and the explicitly stated quadratic expansion. The scalar real-correlation calculation is an additional direct route to the cross-term estimate; it shares the quadratic identity and does not constitute an independent analytical derivation from Weil positivity. No prior-art novelty claim is made.

Remaining obligations for the universal circuit consumer include the actual source-to-test map, full-form comparison with signed tails, complete suffix accounting, effective selector, coefficient heights and evaluation, source-bound implementation soundness, and fixed polynomial coverage. The independent mathematical implications from a fully implemented interval contract to language-class equality require a separate uniform computational model and compilation theorem.

## Verification status at the authored source

Lean source SHA-256: `16158f7bf940d84f89caa81f8a8203ded2cd1d8b890fa41db144a12ce279d9e6`.

Environment: Lean `v4.34.1`; Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`, preserving the repository pins.

| Check | Observed status |
|---|---|
| Elaboration/typechecking of the maintained source | **PASS**, exit 0, no warnings |
| Transitive `#print axioms` for all 28 theorems | **PASS**; only subsets of `propext`, `Classical.choice`, `Quot.sound` |
| New `sorry`, custom axioms, `native_decide`, or unsafe declarations | None |
| Separate `leanchecker` replay | **NOT_RUN** at this source record; any later repository-level run must identify this exact source |
| Independent external analytical review of this Lean module | **NOT_RUN**; self-audit and internal AI-assisted source comparison are recorded above |
| Complete Weil-to-source analytical bridge | **UNPROVED** |
| Operational polynomial bound for the Python implementations | Not formalized by this module |

The axiom audit proves the dependencies of these Lean statements; it does not validate that an external implementation or arithmetic/geometric model satisfies their hypotheses. Source publication alone is not a claim of universal simulation.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](../../QuantumTheory/QuantumComputation/WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
