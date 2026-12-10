# Positive weighted traversal with strictly increasing height

Local authorship: grwtsk contributors. License: MIT.

Maintained source: [PositiveHeightTraversal.lean](PositiveHeightTraversal.lean).
Namespace: `GRWTSK.Combinatorics.PositiveHeightTraversal`.

## Purpose and mathematical consumer

The conversation proposes a network of polynomial forests joined by externally
defined typed ports and fibers. The user clarified that strictly positive
traversal means both positive edge weights and strictly increasing root height.
This module proves the traversal facts separately and makes them available for
the consumer's actual admitted-edge quiver.

The quiver supplies permitted directed edges, possibly with multiple distinct
edge witnesses between the same pair of states. Its paths are Mathlib's actual
dependent `Quiver.Path a b`, so every path is composed of permitted typed edges.
This module neither invents inter-forest edges nor assumes that every pair of
states can be connected. The external-port consumer must supply the quiver and
prove its edge-height condition from its admission rule.

Real scores are converted to positive weights by exponentiation. This is an
explicit weighting convention, not a theorem that arbitrary externally supplied
signed weights are positive. The height condition is a separate property of
permitted edges. It gives strict progress along every nonempty path and excludes
nonempty directed cycles. A uniform positive height gap provides a stronger,
quantitative path-length bound.

## Exact sources and attribution

- Repository baseline: `grwtsk/math` commit
  `7cbe136591a0d703f260800a0816bcefba852fd2`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Conversation locator PT1: the request for distinct polynomial forests bound
  through external typed ports and fibers, with positive traversal; subsequent
  clarification explicitly requires positive weights and strict height increase.
- David Wärn, Kim Morrison, Matteo Cipollina, Runtian Zhou, and Mathlib
  contributors, [Combinatorics/Quiver/Path.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Combinatorics/Quiver/Path.lean):
  `Quiver.Path`, `Path.nil`, `Path.cons`, `Hom.toPath`, `Path.comp`,
  `Path.comp_cons`, `Path.length`, `Path.length_cons`, and
  `Path.eq_nil_of_length_zero`. These provide the actual typed path structure and
  its finite length and composition operations.
- Chris Hughes, Abhimanyu Pallavi Sudhir, and Mathlib contributors,
  [Analysis/Complex/Exponential.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Exponential.lean):
  the real exponential and `Real.exp_zero`, `Real.exp_add`, and `Real.exp_pos`.
  The weights in this module use the real, not complex, exponential.
- Johannes Hölzl and Mathlib contributors,
  [Algebra/Order/BigOperators/Group/Finset.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/BigOperators/Group/Finset.lean):
  `Finset.sum_nonneg` and `Finset.sum_pos_iff_of_nonneg`, for the sum of a supplied
  finite family of nonnegative route weights.
- Ordinary real-order transitivity, natural length arithmetic, and field-order
  division by an explicitly positive real number complete the inequalities.

Available SHA256 digests of the exact imported primary files:

| Mathlib source | SHA256 |
| --- | --- |
| `Combinatorics/Quiver/Path.lean` | `6d044522043f91af671000b96ba26e39752afb4d829aa957ace70866b142900b` |
| `Analysis/Complex/Exponential.lean` | `3578b916dce6592c54299ca59a69332acfff2ef5b198b179090a4d53ce7a50d5` |
| `Algebra/Order/BigOperators/Group/Finset.lean` | `17c2e6e0d7b41171e8d023f58f583230da93ae4e8576be56ac8cbb07dd00f478` |

The local path score, exponential weighting interface, and the stated
consequences are authored combinations of these pinned APIs. No new theorem of
exponential analysis or graph theory is claimed. Imported upstream source keeps
its original bylines and Apache license; no upstream file is copied or modified.

## Complete analytical argument

### A1. Scores and positive edge products

Let `V` be a quiver. An edge score is a real number `s(e)` assigned to each actual
edge `e:a→b`, retaining its typed source and target. Define the path score
recursively by

\[
S(\mathrm{id}_a)=0,\qquad
S(\gamma\mathbin{\cdot}e)=S(\gamma)+s(e).
\]

This recursion follows the constructors of the finite path. An induction on the
second path proves

\[
S(\gamma\eta)=S(\gamma)+S(\eta).
\]

For an empty second path the equation reduces to addition by zero. Appending an
edge to the second path reduces the claim to the induction hypothesis followed
by associativity of real addition. Thus the score accounts for every edge once.

Define the path weight

\[
W(\gamma)=\exp(S(\gamma)).
\]

The exponential is strictly positive at every real input, so `W(γ)>0` for every
permitted finite path. The identity path has weight one. The real exponential
addition law gives

\[
W(\gamma\mathbin{\cdot}e)=W(\gamma)\exp(s(e)),
\qquad
W(\gamma\eta)=W(\gamma)W(\eta).
\]

For a single edge, this is exactly the edge weight `exp(s(e))`. Induction using
the append formula therefore identifies the weight with the product of all its
edge weights. No sign assumption on the scores is needed. A negative score
gives a weight between zero and one; it does not produce a negative weight.

### A2. Height progress and exclusion of directed cycles

Let `H:V→R` be a real-valued height function. The actual edge hypothesis is

\[
\forall e:a\to b,\qquad H(a)<H(b).
\]

For an empty path the two endpoint heights are equal. Appending an edge to a
path whose endpoint height is at least its starting height yields a strictly
larger final height. Induction therefore proves `H(a)≤H(b)` for every path
`γ:a→b`, and considering the final edge gives

\[
\operatorname{length}(\gamma)>0\quad\Longrightarrow\quad H(a)<H(b).
\]

If a nonempty path returned to its starting state, the displayed conclusion
would read `H(a)<H(a)`, contradicting irreflexivity. Hence every closed path has
length zero. Mathlib's path structure then proves that it is the empty path,
not merely a path whose endpoints happen to agree.

The empty path is intentionally retained: it is the identity for composition,
has weight one, and makes no height-changing step. Strict progress is asserted
for nonempty paths. This distinction is required for any compositional path
model with identity paths.

### A3. A uniform edge gap yields a length bound

Suppose additionally that a real number `δ` satisfies

\[
\delta\le H(b)-H(a)
\quad\text{for every permitted edge }a\to b.
\]

For a zero-length path the accumulated inequality is `0≤0`. If it holds for a
path ending at `b`, append an edge from `b` to `c`. Adding the two bounds gives

\[
\begin{aligned}
\delta(\operatorname{length}(\gamma)+1)
&=\delta\operatorname{length}(\gamma)+\delta\\
&\le (H(b)-H(a))+(H(c)-H(b))\\
&=H(c)-H(a).
\end{aligned}
\]

Thus every finite path obeys the telescoping bound

\[
\delta\operatorname{length}(\gamma)\le H(b)-H(a).
\]

This accumulated inequality itself does not require `δ>0`. Positivity is
explicitly required when dividing to obtain

\[
\operatorname{length}(\gamma)
\le\frac{H(b)-H(a)}{\delta}.
\]

If endpoint bounds `L≤H(a)` and `H(b)≤U` are also supplied, then

\[
\boxed{\operatorname{length}(\gamma)\le\frac{U-L}{\delta}.}
\]

The same positive gap assumption supplies the strict edge-height condition,
because `0<δ≤H(b)-H(a)` implies `H(a)<H(b)`. Consequently gap-based length
bounds and cycle exclusion are compatible parts of the same model, while the
stronger hypotheses remain visible in their statements.

### A4. Positivity for a supplied finite route family

Fix endpoints `a,b`, an index type `I`, a function assigning a permitted path
`γ_i:a→b` to each index, and a finite set of selected indices `A`. Define

\[
M(A)=\sum_{i\in A}W(\gamma_i).
\]

Every summand is positive by A1, so the total is nonnegative. If `A` is empty,
the sum is zero. If `A` contains an index `i`, that summand is positive and the
others are nonnegative, making the sum positive. Conversely a positive finite
sum cannot have an empty index set. Therefore

\[
M(A)>0\iff A\ne\varnothing,
\qquad
M(A)=0\iff A=\varnothing.
\]

This is exact for the supplied finite family. Distinct indices may describe the
same path, in which case the indexing convention counts that path more than
once. The theorem does not impose a unique enumeration or sum an unspecified
infinite collection of all paths. It makes no new path exist when the external
port mechanism supplies none.

## Per-declaration provenance

All names below are in the namespace stated above. The T-labels agree with the
source docstrings. Every proof uses actual typed paths or explicitly listed
edge conditions; the desired endpoint or global conclusion is not assumed.

| ID | Declaration | Actual hypotheses and source-to-proof correspondence |
| --- | --- | --- |
| T1 | `EdgeScore` | An arbitrary quiver; real scores on actual edge witnesses. A1, local dependent function type. |
| T2 | `pathScore` | An edge score and a permitted finite path. A1, recursion on `Quiver.Path.nil`/`cons`. |
| T3 | `pathScore_nil` | Any score and vertex. A1, the zero base case of T2. |
| T4 | `pathScore_cons` | A path and an actual edge from its endpoint. A1, defining recursion of T2. |
| T5 | `pathScore_comp` | Two composable paths and a score. A1, induction on the second path, `Path.comp_cons`, and real addition associativity. |
| T6 | `pathWeight` | A score and permitted path. A1, real exponential of the exact score sum. |
| T7 | `pathWeight_nil` | Any score and vertex. A1, T3 and `Real.exp_zero`. |
| T8 | `pathWeight_cons` | A path and actual appended edge. A1, T4 and `Real.exp_add`. |
| T9 | `pathWeight_toPath` | An actual permitted edge. A1, `Hom.toPath`, T7, and T8. |
| T10 | `pathWeight_pos` | Any finite permitted path. A1, `Real.exp_pos`; no sign assumption on scores. |
| T11 | `pathWeight_ne_zero` | Any finite permitted path. A1, T10 and positivity implies nonzero. |
| T12 | `pathWeight_comp` | Two composable paths. A1, T5 and `Real.exp_add`. |
| T13 | `HeightIncreasing` | A real-valued vertex height. A2, the explicit strict inequality for every actual edge. |
| T14 | `height_le` | T13 and a permitted path, including the empty path. A2, induction and order transitivity. |
| T15 | `height_lt_of_length_pos` | T13, path, positive natural length. A2, impossible empty case; T14 followed by the last strict edge inequality. |
| T16 | `endpoints_ne_of_length_pos` | T13 and a positive-length path. A2, equality of endpoints would contradict T15 and `lt_irrefl`. |
| T17 | `closedPath_length_zero` | T13 and a path from a vertex to itself. A2, nonzero natural length is positive, contradicting T16. |
| T18 | `closedPath_eq_nil` | T13 and a closed path. A2, T17 and `Path.eq_nil_of_length_zero`. |
| T19 | `gap_mul_length_le` | Real gap `δ`, lower gap bound on every edge, and a permitted path. A3, induction and telescoping height differences. No positivity premise on `δ`. |
| T20 | `length_le_height_gap` | T19 hypotheses and `δ>0`. A3, divide T19 by the positive gap using `le_div_iff₀`. |
| T21 | `heightIncreasing_of_gap` | Uniform edge gap bound and `δ>0`. A3, positive height difference at every actual edge. |
| T22 | `length_le_of_height_bounds` | T19 hypotheses, `δ>0`, and explicit lower/upper endpoint bounds. A3, telescoping bound and division by the positive gap. |
| T23 | `routeMass` | An indexed family of permitted paths with common endpoints and a finite selected set. A4, the actual finite sum of their weights. |
| T24 | `routeMass_nonneg` | The same finite indexed family. A4, T10 and `Finset.sum_nonneg`. |
| T25 | `routeMass_pos_iff` | The same finite indexed family. A4, `Finset.sum_pos_iff_of_nonneg`; positivity of every selected summand. |
| T26 | `routeMass_eq_zero_iff` | The same finite indexed family. A4, T25 excludes a nonempty zero-sum family; the empty finite sum is zero. |

## Scope and hostile checks

- Positive weight and strict height increase are different properties. A
  one-vertex graph with a loop assigned score zero has edge weight one, so
  positive weights alone permit a nonempty directed cycle. T13 is the extra
  condition used for cycle exclusion.
- Strict real height increase alone does not exclude infinite ascending paths,
  even inside a bounded height interval. For example, a chain with heights
  `1-2^(-n)` has strictly positive increments tending to zero. T20 and T22 retain
  the uniform positive-gap premise rather than deriving it from strictness.
- A strict potential excludes directed cycles; it does not establish an
  undirected forest or unique routes. A directed diamond admits a strictly
  increasing height function while having two routes between its endpoints.
  Any literal forest or unique-parent structure belongs to the consumer's
  separately defined internal components.
- The weighting convention supplies positive real numbers, not normalized
  transition probabilities. No stochastic normalization is asserted.
- Positive edge or path weights do not imply that an adjacency matrix is
  positive definite, or establish positivity of an unrelated signed quadratic
  form. No such matrix or form is introduced in this module.
- The finite-family results do not assert convergence of an infinite path sum,
  total network connectivity, a finite algorithm for enumerating routes, or
  effective decisions about arbitrary real heights. Those require additional
  data and proofs.
- The quiver, permitted edges, scores, and height are distinct inputs. The
  consumer must connect them to actual typed external ports and actual
  polynomial root-height data. These generic path theorems do not themselves
  perform that connection.

## Exact source and verification

Source SHA256:
`347159703ac6b8d7a6a6afe14ad35644ace7d7bdd3fc6ff629f6b2db7b1ce159`.

The module has **26 named declarations, including 21 theorems**. All are proved
with ordinary Lean terms or tactics, with no `sorry`, added axiom, or admitted
global positivity conclusion.

- Pinned primary source/API inspection: **PERFORMED**.
- Direct `lake env lean -E warning
  GRWTSK/Combinatorics/PositiveHeightTraversal.lean`: **PASS**, exit 0, no diagnostics.
- `lake build --wfail GRWTSK.Combinatorics.PositiveHeightTraversal`: **PASS**,
  exit 0, 1554 build jobs.
- Complete ordinary argument A1–A4: **DOCUMENTED**.
- Separate-agent analytic/source review: **PASS**, no corrective findings;
  all 26 declarations, A1–A4, actual hypotheses and source locators reviewed.
- Combined consumer integration: **PASS**, warnings as errors, exit 0,
  3011 jobs.
- Fresh kernel replay of the integrated imported closure: **PASS**, exit 0,
  using `lake env leanchecker --fresh -v
  GRWTSK.FieldTheoryAndPolynomials.PolynomialForestNetwork`.
- Transitive axiom audit: **PASS** for all 26 named declarations, within the
  complete 142-declaration audit; only `propext`, `Classical.choice`, and
  `Quot.sound` were permitted, and the checker exited 0.
- External mathematical peer review or a different kernel implementation:
  **NOT_PERFORMED**.

The integrated checks above bind to this exact source and the consumer source
identified in its adjacent record; issue #1875 records publication. Source elaboration is not reported as fresh imported-closure
replay or as independent mathematical review. Operational logs and check
programs remain outside maintained mathematical source.
