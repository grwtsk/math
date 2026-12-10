# A constructed projected inverse and angular error bound

Local source attribution: grwtsk contributors.

## Mathematical consumer and source identity

The maintained file `QuinticLocalInverse.lean` has namespace
`GRWTSK.FieldTheoryAndPolynomials.QuinticLocalInverse`. It supplies the
single-complex-reading alternative in the stable angular recovery extension
of [issue #1870](https://github.com/grwtsk/math/issues/1870). Its decoder is an
actual constructed fixed point of an explicit iteration, with a finite-iterate
error theorem. No inverse function, feasible noisy image point, or convergence
statement is substituted as an additional premise.

Repository baseline:
`c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`.
Direct local sources are [QuinticRadialRecovery.lean](QuinticRadialRecovery.lean)
for the actual centered coefficients and their disk difference bound, and
[AngularRecovery.lean](../FunctionsOfAComplexVariable/AngularRecovery.lean)
for the proved wrapped-angle perturbation bound.

Upstream source is Mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`:

- [InnerProductSpace/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/Basic.lean):
  the real inner product on the complex plane, Cauchy--Schwarz
  (`real_inner_le_norm`), and its bilinearity and norm identities.
- [MetricSpace/Contracting.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/Contracting.lean):
  `ContractingWith.fixedPoint`, `fixedPoint_isFixedPt`, `fixedPoint_unique`,
  `dist_le_of_fixedPoint`, and `tendsto_iterate_fixedPoint`.
- [UniformSpace/UniformEmbedding.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/UniformSpace/UniformEmbedding.lean):
  completeness of a closed subset through `IsComplete.completeSpace_coe`.

These are applications of the indicated repository proofs, not claimed new
formalizations of an external paper.

## Complete primary analytic argument

### 1. Explicit projection

For `R>=0`, define

\[
\Pi_R(z)=\begin{cases}z,&|z|\le R,\\
                      (R/|z|)z,&|z|>R.
         \end{cases}
\]

Inside the disk, the projection is the identity. Outside it, its norm is
exactly `R`. Thus it maps into the actual closed disk and fixes each point of
the disk.

For every `w` in that disk it satisfies the real-inner-product inequality

\[
\langle z-\Pi_R(z),w-\Pi_R(z)\rangle_{\mathbb R}\le0.
\]

Inside the disk the left side is zero. Outside, put `k=R/|z|`, so `0<=k<=1`.
The left side is

\[
(1-k)(\langle z,w\rangle_{\mathbb R}-k|z|^2).
\]

Cauchy--Schwarz and `|w|<=R` bound the inner product by `|z|R=k|z|^2`, giving
the required sign.

Let `p=Pi_R(z)` and `q=Pi_R(w)`. Apply the variational inequality twice, once
with comparison point `q` and once with comparison point `p`, and add. This gives

\[
|p-q|^2\le\langle z-w,p-q\rangle_{\mathbb R}
          \le |z-w|\,|p-q|.
\]

Nonnegativity of the norms therefore gives `|p-q|<=|z-w|`. This proves
nonexpansiveness of the displayed projection, rather than assuming the
property of an unspecified map.

### 2. Actual contraction

The original centered quintic has the exact splitting

\[
P(r+w)=P(r)+a w+H(w),\qquad a=P'(r).
\]

The imported radial module proves, for `|w|,|v|<=R`,

\[
|H(w)-H(v)|\le L_R|w-v|,
\quad
L_R=2|c_2|R+3|c_3|R^2+4|c_4|R^3+5R^4.
\]

Assume the explicit margin

\[
m=|a|-L_R>0.
\]

This also proves `a!=0` and `q=L_R/|a|<1`. The actual observation-dependent map is

\[
T_y(w)=\Pi_R\left(\frac{y-P(r)-H(w)}a\right).
\]

The subtraction of `P(r)` allows an arbitrary center; at the retained root it
is zero, giving exactly the iteration in the angular-recovery derivation.
Projection nonexpansiveness and the proved bound on `H` imply

\[
|T_y(w)-T_y(v)|\le q|w-v|.
\]

The closed disk is nonempty because it contains zero and is complete because
it is a closed subset of the complex plane. The imported contraction theorem
therefore constructs a unique fixed point `solution y` for every complex `y`.
Iterates beginning at zero converge to that point. No premise requires `y` to
belong to the polynomial image of the disk.

### 3. Exact recovery and noisy displacement error

For a source `w` in the disk, its exact observation satisfies

\[
\frac{P(r+w)-P(r)-H(w)}a=w.
\]

Projection fixes `w`, so `T_{P(r+w)}(w)=w`. Fixed-point uniqueness proves that
the constructed decoder returns this exact source when the reading is exact.

If `|y-P(r+w)|<=epsilon`, nonexpansiveness also gives

\[
|T_y(w)-w|\le\epsilon/|a|.
\]

Applying the contraction residual estimate to the actual fixed point gives

\[
|\widehat w-w|
\le\frac{\epsilon/|a|}{1-q}
=\frac\epsilon m.
\]

The final equality uses `m=|a|(1-q)`. The proof never assumes an exact inverse
at the noisy observation and does not incur a second observation-error term.
This is a proved bound for this constructed decoder; no minimax optimality
for the complete nonlinear observation model is claimed.

### 4. Finite-iteration error

Let `w_0=0`, `w_{n+1}=T_y(w_n)`. For the actual source `w`,

\[
|w_{n+1}-w|\le q|w_n-w|+\epsilon/|a|.
\]

Induction, using `epsilon/|a|=(epsilon/m)(1-q)`, proves

\[
|w_n-w|\le q^n|w|+\frac\epsilon m(1-q^n).
\]

The formal statement uses the inherited metric distance on the disk subtype,
which is the ordinary complex displacement norm. The construction uses the
actual `step` at every iterate, not a sequence postulated to satisfy a
recurrence.

### 5. Angular consumer

For a unit direction `u` and known real `t!=0` with `|t|<=R`, the actual source
`w=t*u` lies in the disk. Divide the recovered displacement by the signed
parameter. The displacement theorem gives

\[
|\widehat w/t-u|\le\frac\epsilon{m|t|}.
\]

If `epsilon<m|t|`, this is less than one. Applying the separately proved sharp
unit-target normalization theorem yields

\[
d_{\mathbb S^1}\!\left(
  \operatorname{phase}(\widehat w/t),u\right)
\le\arcsin\!\left(\frac\epsilon{m|t|}\right).
\]

The source uses the actual wrapped angular distance from `AngularRecovery`.
It does not replace angle by chord distance or by a globally unwrapped real
argument. The sign of `t` remains in the decoder.

## Comparison, hypotheses, and unresolved scope

The primary projection proof uses the variational inequality. The direct
piecewise formula independently verifies membership and exactness on the disk,
so an abstract nearest-point supplier is unnecessary. The noisy fixed-point
bound can also be derived by comparing the noisy and noiseless contraction
maps; the implementation applies the contraction residual estimate at the
actual source. Both calculations involve the same explicitly constructed map
and yield the same `epsilon/m` constant.

All quantitative hypotheses are retained: `R>=0`, `L_R<|P'(r)|`, the actual
source in the disk, the actual complex measurement error, and for angular
recovery a nonzero signed parameter, unit direction, and error below `m|t|`.
The disk may have radius zero for the fixed-point statements; the angular
theorem's nonzero source parameter rules that case out automatically.

The fixed point is a mathematical construction using Mathlib's contraction
theorem and classical choice. The finite iteration is explicitly defined,
but no finite-bit implementation or arithmetic-operation complexity theorem
is asserted. A numerical implementation still needs the selected complex
root/center and coefficients available with controlled precision. No global
inverse of a quintic or smooth global choice of roots is asserted. No Kakeya
estimate is used.

## Per-declaration correspondence

All declarations have the namespace stated above.

| Declaration | Exact mathematical role |
| --- | --- |
| `diskProjection` | The explicit piecewise radial projection. |
| `diskProjection_eq_self` | Identity on the disk. |
| `norm_diskProjection_le` | Projection image lies in the disk. |
| `diskProjection_inner_le_zero` | Variational inequality proved from the formula. |
| `diskProjection_nonexpansive` | Two variational inequalities and Cauchy--Schwarz. |
| `Disk` | Actual subtype of complex points of norm at most R. |
| `diskCompleteSpace` | Completeness from closedness of the norm sublevel set. |
| `zeroDisk` | Constructed initial displacement and nonemptiness witness. |
| `contractionRatio` | Nonnegative real factor `L_R/|a|`. |
| `linear_norm_pos` | Positive margin implies nonzero linear gain. |
| `contractionRatio_lt_one` | The exact contraction threshold. |
| `step` | Actual `Pi_R((y-P(r)-H(w))/a)` map. |
| `step_contracting` | Projection and nonlinear difference bounds compose. |
| `step_exact` | An exact observation fixes its actual source displacement. |
| `step_noise_at` | Divided measurement error bounds the true source's residual. |
| `solution` | Constructed Banach fixed point on the actual disk. |
| `solution_fixed` | The supplied solution satisfies the actual step equation. |
| `solution_unique` | Uniqueness for that step. |
| `solution_exact` | The decoder returns the actual exact source. |
| `solution_error` | Displacement error at most `epsilon/m`. |
| `iterate` | Actual finite iteration starting at zero. |
| `step_error_recurrence` | Geometric propagation plus the divided observation error. |
| `iterate_error_bound` | Explicit geometric transient and accumulated noise floor. |
| `iterate_tendsto_solution` | The actual iterates converge to the constructed solution. |
| `solution_direction_error` | Divided displacement error with signed parameter. |
| `solution_angular_error` | Wrapped arcsine error for the actual normalized decoder. |

## Source-bound verification

- Lean `leanprover/lean4:v4.34.1`, official release commit
  `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Source SHA-256:
  `a425a6bf55ba7db77b23ac50468673edb298ae1f56bfe4a98fe0e7c183276f3c`.
- Named declarations: **26**, including **18 theorems**.
- Exact-source compilation with `--trust=0 -E warning`, producing the module
  object: **PASS**, exit 0, empty diagnostics.
- Initial authoring failures: local elaboration exposed projection norm
  simplification, a deprecated conditional rewrite, reducibility of the disk
  type for inherited instances, notation scope, subtype-distance conversion,
  and rational-denominator normalization issues. All were corrected without
  weakening the stated claims or inserting proof placeholders.
- Fresh imported-kernel replay: **NOT_RUN** in the authoring pass.
- Transitive axiom audit: **NOT_RUN** in the authoring pass.
- Separate-agent analytic review: **PERFORMED** on the exact SHA-256 above.
  The reviewer independently checked the actual projection, completeness and
  nonemptiness of the disk, contraction factor, arbitrary-center constant
  subtraction, noisy residual argument, finite recurrence, and signed angular
  consumer. No mathematical correction was required. This is internal
  AI-assisted review, not external peer review or an independent kernel.
- External peer review and independent external kernel implementation:
  **NOT_RUN**.

Task-level integration, audit, review, and publication receipts belong in the
coordinating issue or aggregate provenance and may supersede these specifically
scoped authoring-pass statuses after execution.


## Completed integration verification

The authoring-stage statuses above are historical. The final integration checks
were performed with this exact source unchanged at SHA-256
`a425a6bf55ba7db77b23ac50468673edb298ae1f56bfe4a98fe0e7c183276f3c`.

- Combined build of `GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery`
  with `--wfail`: **PASS**, exit 0, 2967 build jobs.
- Fresh replay of that target and its full imported constant closure using
  `lake env leanchecker --fresh -v`: **PASS**, exit 0. This includes the present
  module and uses the pinned Lean kernel in a new empty kernel environment.
- Exact declaration/type and transitive axiom audit with `lean --trust=0
  -E warning`: **PASS**, exit 0. All 213 expected named declarations across the
  seven new modules were checked; reported axioms are empty or subsets of
  `propext`, `Classical.choice`, and `Quot.sound`. No `sorryAx` or added axiom
  was reported.
- Internal analytic comparison: **PERFORMED** as detailed in the
  [aggregate verification record](RetainedRootAngularRecovery.md).
- External peer review and an independent external kernel implementation:
  **NOT_RUN**.

The aggregate record contains exact commands, source inventory, and evidence
hashes. The publication commit, final paths, and readback receipt are recorded
in [issue #1883](https://github.com/grwtsk/math/issues/1883).
