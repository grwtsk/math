# Exact radial recovery and certified local differences

Local source attribution: grwtsk contributors.

## Maintained source and consumer

The maintained source is `QuinticRadialRecovery.lean`, in namespace
`GRWTSK.FieldTheoryAndPolynomials.QuinticRadialRecovery`.
It supplies the stationary-needle alternative to the angular recovery protocol
derived from [issue #1870](https://github.com/grwtsk/math/issues/1870).
Its exact output is the complex angular signal `P'(r) * u`; applying the
separate angular perturbation theorem converts its complex error budget into
an angular error budget. The disk difference estimates are consumed by the
projected local inverse construction.

The source baseline is `grwtsk/math` commit
`c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`. The direct mathematical dependency is
[CenteredQuintic.lean](https://github.com/grwtsk/math/blob/c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8/GRWTSK/FieldTheoryAndPolynomials/CenteredQuintic.lean),
in particular its `Coefficients`, `polynomial`, and `value` definitions.
The source continues to evaluate that actual monic quintic. It does not replace
the observations by an unrelated formal polynomial.

## Complete primary mathematical argument

Write `P(r+w)=P(r)+c1*w+c2*w^2+c3*w^3+c4*w^4+w^5`. Expanding the original
quintic identifies `c1=P'(r)`, and yields the displayed `c2,c3,c4` definitions.
These are exact identities at every complex center; the fulcrum root condition
sets `P(r)=0`, but is not necessary for the cancellation arguments below.

### Six signed readings

For `f(s)=P(r+s*u)` and real `h != 0`, the functional

\[
D_h f=\frac{45(f(h)-f(-h))-9(f(2h)-f(-2h))
                 +(f(3h)-f(-3h))}{60h}
\]

has value `P'(r)*u`. Reflection cancels the constant and even powers. The
linear, cubic and quintic remaining numerators respectively have coefficients
`60h`, `0`, and `0`. This is polynomial exactness, with no limiting process or
truncation remainder.

For six arbitrary measurement errors bounded in complex norm by `epsilon`,
each opposite pair has difference norm at most `2*epsilon`. The weighted
numerator has norm at most `(45+9+1)*2*epsilon=110*epsilon`. Division by the
denominator norm `60*abs(h)` gives exactly `11*epsilon/(6*abs(h))`. The theorem
places assumptions only on these six observations, not on the complete
unobserved function.

In the geometric needle model all six probes are admissible when `h>0` and
`3h <= min(b,1-b)`. This geometric restriction is a condition on using the
functional with a finite needle; the algebraic functional is defined on a
function on all real parameters. The main stencil theorems themselves do not
claim probe admissibility at an endpoint pivot.

### Endpoint observations

The labeled endpoints are `r+(1-b)u` and `r-bu`. Subtracting them gives `u`
exactly, so an unknown common pivot cancels. The triangle inequality shows that
two endpoint error budgets add under this subtraction. Normalizing that
complex difference is a separate angular-recovery operation.

### A disk certificate

For complex `w,v` with norms at most `R>=0`, induction on the power gives

\[
|w^{n+1}-v^{n+1}|\le(n+1)R^n|w-v|.
\]

One step writes the next difference as
`w*(w^(n+1)-v^(n+1))+(w-v)*v^(n+1)` and bounds its two terms.

For `H(w)=c2*w^2+c3*w^3+c4*w^4+w^5`, define

\[
L_R=2|c2|R+3|c3|R^2+4|c4|R^3+5R^4.
\]

Applying the power estimate to the four actual terms yields
`|H(w)-H(v)| <= L_R*|w-v|`. Subtracting the two exact centered expansions and
using the triangle inequality then yields

\[
(|c1|-L_R)|w-v|\le |P(r+w)-P(r+v)|.
\]

If `L_R<|c1|`, division by that positive margin gives the inverse Lipschitz
bound and hence injectivity on the entire disk. Nonzero derivative at one
point alone is not substituted for this quantitative condition.

## Mathematical comparison and limitations

The direct expansion and the derivative calculation independently describe the
same linear coefficient of the same polynomial. For the six-point identity,
checking the functional on the six monomials `1,s,...,s^5` supplies an alternative
finite-dimensional analytic argument; the Lean proof expands the actual
quintic instead. For the disk estimate, factoring each difference into a
geometric sum supplies a second elementary route to the inductive power bound.
These comparisons are analytic comparisons, not claims of independent formal
implementations or external review.

The nonzero-step hypothesis is necessary for derivative recovery. A positive
inverse margin is necessary for the stated division bound. No normalization,
global root-selection continuity, Kakeya estimate, numerical complexity claim,
or independence of noisy measurements is assumed. No claim is made that the
six equally spaced probes minimize deterministic noise amplification among all
possible sampling designs.

## Per-declaration correspondence

Every declaration below has the namespace given above.

| Declaration | Mathematical role / source argument |
| --- | --- |
| `linearCoefficient` | Exact first centered coefficient of the original quintic. |
| `linearCoefficient_eq_derivative` | Differentiate the actual `polynomial`, evaluate, and collect terms. |
| `radialProfile` | Compose the actual `value` with the signed needle parameterization. |
| `sixPoint` | The displayed six-observation functional. |
| `sixPoint_sub` | Linearity under subtraction; field identity. |
| `sixPoint_radialProfile` | Exact monomial cancellation after expansion, with `h != 0`. |
| `sixPoint_eq_derivative` | Substitute the proved polynomial derivative identity. |
| `norm_pair_sub_le` | Triangle inequality for each opposite error pair. |
| `sixPoint_norm_le` | Sum the six weighted norms and divide by `60*abs(h)`. |
| `sixPoint_error_le` | Apply linearity and the six-error bound to the actual profile. |
| `endpoint_difference` | Exact cancellation of the common center and pivot position. |
| `endpoint_error_le` | Triangle inequality on the two endpoint errors. |
| `quadraticCoefficient` | Exact coefficient of displacement degree two. |
| `cubicCoefficient` | Exact coefficient of displacement degree three. |
| `quarticCoefficient` | Exact coefficient of displacement degree four. |
| `nonlinearPart` | The four higher-degree displacement terms. |
| `centered_linear_split` | Exact expansion with constant, linear, and nonlinear terms. |
| `norm_pow_sub_pow_le` | Inductive difference estimate on the actual disk. |
| `nonlinearBound` | Sum of the four coefficient-dependent power bounds. |
| `nonlinearBound_nonneg` | Positivity of each summand for nonnegative radius. |
| `nonlinearPart_sub_le` | Apply the power-difference estimate to each term. |
| `centered_difference_lower` | Reverse triangle estimate using the exact splitting. |
| `centered_inverse_bound` | Divide the lower estimate by the explicit positive margin. |
| `centered_injective_on_disk` | Equal observations force zero displacement difference. |

## Source pins and observed verification

- Lean `leanprover/lean4:v4.34.1`, release commit
  `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Primary upstream APIs: complex norm identities; polynomial formal derivative;
  triangle inequalities; finite-dimensional algebra tactics. These are adapted
  library proof tools, not new external-paper formalizations.
- Source SHA-256:
  `fe20cd6ecf23aedfedb80e197b03ae510783f0ac0254f398705793998ccdebb4`.
- Named declarations: **24**, including **16 theorems**.
- Direct elaboration with `-E warning`: **PASS**, exit 0, empty diagnostics.
- Exact source compilation with `--trust=0 -E warning`, producing its module
  object: **PASS**, exit 0, empty diagnostics.
- Initial authoring failures: the first draft required corrections to an
  addition-monotonicity application, numeral norm normalization, a rewrite that
  replaced the endpoint direction too broadly, and successor-power/callable
  simplification. All were corrected without weakening the statements.
- Fresh imported-kernel replay: **NOT_RUN** in the module authoring pass.
- Transitive axiom audit: **NOT_RUN** in the module authoring pass.
- External peer review and independent external kernel implementation:
  **NOT_RUN**.

Task-level integration, audit, and publication evidence may be recorded in the
coordinating issue and aggregate provenance after those checks actually run.


## Completed integration verification

The authoring-stage statuses above are historical. The final integration checks
were performed with this exact source unchanged at SHA-256
`fe20cd6ecf23aedfedb80e197b03ae510783f0ac0254f398705793998ccdebb4`.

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
