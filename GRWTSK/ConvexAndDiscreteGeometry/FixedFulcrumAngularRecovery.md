# Angular recovery from a marked needle point or labeled endpoints

Local source attribution: grwtsk contributors.

## Mathematical consumer and source identity

`FixedFulcrumAngularRecovery.lean` formalizes the geometric observation routes
in the stable-angular-recovery continuation of
[math issue #1870](https://github.com/grwtsk/math/issues/1870). It uses the actual
definition `FixedFulcrumNeedle.point c u t = c + t*u` and the proved sharp
wrapped-angle perturbation lemma in
[`AngularRecovery.lean`](../FunctionsOfAComplexVariable/AngularRecovery.lean).
The center may be any complex point. Substituting the retained quintic root
therefore gives the intended fulcrum application without a second root premise.

Pinned source and tool identities:

- Repository baseline: `c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`.
- Geometry supplier:
  [`FixedFulcrumNeedle.lean`](FixedFulcrumNeedle.lean), baseline blob
  `d0fd1c90ea165f24d9316c246123b52557928f63`, specifically `point`,
  `point_sub_fulcrum`, the signed parameter interval, and the ordered endpoints.
- Analytic supplier: `AngularRecovery.unit_phase_angularDist_le_arcsin`,
  `norm_phase`, and `ne_zero_of_norm_sub_le`, with the complete primary proof
  and upstream source locators in its adjacent provenance record.
- Lean: `leanprover/lean4:v4.34.1`, release commit
  `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- New local source SHA-256:
  `45448582bce0e1c91149916ef7d0b1b72092094c88b4c6fafb84a859b0f2c90d`.

These are local mathematical consequences of the stated geometric model and
complex norm identities. No claim is made to formalize a particular externally
published paper. AI-assisted source construction and actual Lean execution
contributed the implementation and checking; they do not establish novelty.

## Complete primary analytical argument

### A1. A marked point with a measured pivot

For a true unit direction `u`, center `c`, and known nonzero signed displacement
`t`, the true point is `z=c+t*u`. Given observed coordinates `ẑ,ĉ`, use

\[
\widehat u=\operatorname{phase}\bigl((\widehat z-\widehat c)/t\bigr).
\]

The signed divisor is essential: negative `t` is the other arm of the same
oriented needle, and division by `|t|` alone would reverse the recovered
orientation on that arm. For exact data, the quotient is `u`, whose normalization
is itself.

If `|ẑ-z|≤εz` and `|ĉ-c|≤εc`, subtraction gives

\[
\frac{\widehat z-\widehat c}{t}-u
=\frac{(\widehat z-z)-(\widehat c-c)}{t}.
\]

The complex triangle inequality and norm of division imply

\[
\left|\frac{\widehat z-\widehat c}{t}-u\right|
\le\frac{\varepsilon_z+\varepsilon_c}{|t|}.
\]

If the two nonnegative error budgets have sum smaller than `|t|`, this quotient
cannot be zero. Its normalized phase has norm one and the analytic supplier
gives the wrapped angular error

\[
d_{\mathbb S^1}(\widehat u,u)
\le\arcsin\left(\frac{\varepsilon_z+\varepsilon_c}{|t|}\right).
\]

The source proves the coordinate error inequality, nonvanishing implication,
norm-one conclusion, and angular conclusion separately. It does not assume the
desired angular error as a certificate field.

### A2. Labeled endpoints cancel the unknown fulcrum

For relative fulcrum position `b`, the two ordered endpoints are

\[
z_+=c+(1-b)u,\qquad z_-=c-bu.
\]

Direct subtraction gives `z_+-z_-=u`, independently of `c` and `b`. Therefore
the exact decoder `phase(z_+-z_-)` is `u`. For observed endpoints with coordinate
errors at most `εplus,εminus`, the error in their difference is at most their
sum. If that sum is below one, the difference is nonzero, its phase has norm
one, and

\[
d_{\mathbb S^1}\bigl(
\operatorname{phase}(\widehat z_+-\widehat z_-),u\bigr)
\le\arcsin(\varepsilon_++\varepsilon_-).
\]

The unit signal magnitude comes from the true endpoint difference, rather than
from an assumed numerical root value. Neither pivot coordinates nor pivot
measurement error appears in the final bound.

### A3. An admissible radius on the longer arm

For `0≤b≤1`, choose `t=1-b` if `b≤1-b`; otherwise choose `t=-b`.
In either case `t∈[-b,1-b]` and

\[
|t|=\max(b,1-b)\ge\tfrac12.
\]

The last inequality follows because `b+(1-b)=1`, so both arms cannot be shorter
than one half. Under `0≤b≤1`, both arm lengths are at most one. These statements
certify the geometric radius prescription used by the polynomial harmonic
decoder; they do not prescribe a physical sensing apparatus.

### A4. The stationary radial stencil fits the actual needle

For `h≥0` and `3h≤min(b,1-b)`, both inequalities `3h≤b` and `3h≤1-b`
hold. Each parameter in `{h,-h,2h,-2h,3h,-3h}` therefore lies in
`[-b,1-b]`. Substitution in the original existential definition of `needle`
shows that each sampled point is on the same stationary needle. The separate
radial differentiation theorem requires `h≠0`; combining that premise with
`h≥0` gives the positive sampling step used in the analytic protocol.

### Comparison and information-loss checks

The coordinate proof A1 can also be viewed as a disk of possible displacement
vectors with radius `εz+εc` around `t*u`. The tangent-disk argument in
`AngularRecovery.md` produces the same arcsine bound after dividing by `|t|`.
The implemented proof instead explicitly subtracts errors and invokes the
already proved unit-target theorem. This is an analytic comparison of the same
observation model, not independent external peer review.

The ordered endpoint proof provides a different measurement construction: its
algebraic cancellation removes the pivot uncertainty before normalization.
It is not a second proof that noisy single-point data can ignore pivot error.

## Per-declaration provenance

Every declaration below has the namespace prefix
`GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumAngularRecovery`.

| Declaration | Source argument / exact contribution |
| --- | --- |
| `pointDirection` | A1; actual signed-radius decoder. |
| `endpointDirection` | A2; actual ordered-endpoint decoder. |
| `pointDirection_exact` | A1; specializes the original point formula and normalizes a unit direction. |
| `point_direction_error` | A1; triangle inequality for point-minus-pivot errors followed by division. |
| `pointDirection_norm_one` | A1; strict error threshold supplies nonzero input to normalization. |
| `pointDirection_angular_error` | A1; applies the sharp unit-target arcsine theorem. |
| `endpoint_difference` | A2; direct subtraction cancels center and fulcrum position. |
| `endpointDirection_exact` | A2; exact ordered endpoints recover the unit direction. |
| `endpoint_direction_error` | A2; endpoint coordinate errors add. |
| `endpointDirection_norm_one` | A2; total error below the unit length ensures nonzero difference. |
| `endpointDirection_angular_error` | A2; angular error depends only on the summed endpoint errors. |
| `longer_arm_ge_half` | A3; the two arm lengths sum to one. |
| `longer_arm_le_one` | A3; fulcrum-position bounds control both arms. |
| `exists_longer_arm_parameter` | A3; constructs an admissible signed endpoint realizing the maximum radius. |
| `sixPoint_parameter_mem_interval` | A4; every parameter of the six-point stencil is in the actual signed needle interval. |
| `sixPoint_mem_needle` | A4; the six sampled positions belong to the existing needle definition. |

## Hypotheses and precise boundaries

- Unit norm is retained wherever the target is asserted to be a unit orientation.
- The marked-point decoder retains the signed value of `t`. Its stable theorem
  derives `t≠0` from the nonnegative error budgets and strict radial threshold.
- The endpoint decoder retains the endpoint labels. Exchanging them reverses
  the orientation; the unordered segment alone generally gives an axis modulo `π`.
- The algebraic endpoint difference holds for every real `b`. Interpreting the
  fulcrum as lying on the actual unit needle uses the original `0≤b≤1` model.
  Those inequalities are explicitly present in the longer-arm choice theorem.
- For a marked point at `t=0`, the point is the fulcrum in every direction;
  stable orientation cannot be recovered from that observation.
- A retained quintic root is a valid substitution for `c`. The geometric
  theorem uses no radical evaluation, Galois action, or polynomial observation.
  Phase-sensitive polynomial recovery is a separate consumer of the same
  angular perturbation estimate.

## Actual checks

The final file contains 16 named declarations: two definitions and 14 theorems.

- Direct Lean elaboration: **PASS**, exit code zero, no diagnostics.
- Complete exact-source trust-zero audit: **PASS**, exit code zero, all 16
  declaration reports present in source order.
- Transitive axiom dependencies: only `propext`, `Classical.choice`, and
  `Quot.sound`; no `sorryAx`, extra axiom, `sorry`, or `admit`.
- Fresh kernel replay: **NOT_RUN in this module-local record**; a separately
  observed aggregate replay can cover this consumer and its imports.
- Independent external analytic review / independent external kernel:
  **NOT_RUN**. The ordinary primary argument and source comparison are supplied
  above; internal collaboration is not external peer review.

An initial reverse rewrite in the endpoint-error proof also rewrote occurrences
inside the point arguments. Replacing it with an explicit intermediate equality
fixed the elaboration failure without changing the statement. Temporary audit
programs and operational logs are kept outside the maintained source tree.


## Completed integration verification

The authoring-stage statuses above are historical. The final integration checks
were performed with this exact source unchanged at SHA-256
`45448582bce0e1c91149916ef7d0b1b72092094c88b4c6fafb84a859b0f2c90d`.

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
  [aggregate verification record](../FieldTheoryAndPolynomials/RetainedRootAngularRecovery.md).
- External peer review and an independent external kernel implementation:
  **NOT_RUN**.

The aggregate record contains exact commands, source inventory, and evidence
hashes. The publication commit, final paths, and readback receipt are recorded
in [issue #1883](https://github.com/grwtsk/math/issues/1883).
