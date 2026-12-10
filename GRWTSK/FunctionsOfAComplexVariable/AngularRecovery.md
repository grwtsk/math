# Stable complex angular recovery

Local source attribution: grwtsk contributors.

## Mathematical consumer

`AngularRecovery.lean` supplies the analytic estimate used by the retained-quintic
angular decoder developed from [math issue #1870](https://github.com/grwtsk/math/issues/1870).
For a true nonzero complex signal `w` and an observed `z` with
`‖z-w‖ ≤ ε < ‖w‖`, it proves the wrapped angular error bound

\[
d_{\mathbb S^1}(z,w)\le\arcsin\bigl(\varepsilon/|w|\bigr).
\]

The same estimate holds after normalizing either observation to unit phase.
The module also proves product, conjugation, and power error rules, so that
several recovered harmonics can be combined through integer exponent identities.
It introduces no polynomial, observation, simplicity, or separation premise:
the polynomial consumer must supply its actual signal-error inequality.

## Source identities and roles

- Repository baseline: `c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`.
- Local motivating formalization:
  [`RetainedRootFulcrum.lean`](../FieldTheoryAndPolynomials/RetainedRootFulcrum.lean),
  `directional_factorization`, at the baseline above; the established identity
  `P(r+tu)=(tu) Q̃_r(tu)` gives the harmonic consumer's exact signal.
- The mathematical statement and tangent-disk argument were developed in the
  source conversation requesting stable angular recovery, followed by the
  instruction to prove it in `grwtsk/math`. This is a local consequence, not
  an asserted formalization of a newly identified research paper.
- Lean: `leanprover/lean4:v4.34.1`, release commit
  `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Mathlib contributors,
  [complex argument](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Complex/Arg.lean):
  `arg_of_re_nonneg`, `arg_mul_coe_angle`, `arg_div_coe_angle`,
  `arg_conj_coe_angle`, `arg_pow_coe_angle`, `arg_mul_real`, and `abs_arg_le_pi`.
- Mathlib contributors,
  [angles](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Trigonometric/Angle.lean)
  and [the norm on additive circles](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Group/AddCircle.lean):
  the actual quotient `Real.Angle = ℝ/(2πℤ)` and
  `AddCircle.norm_coe_eq_abs_iff`.
- Mathlib contributors,
  [complex norms](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Norm.lean):
  `Complex.sq_norm`, `normSq_apply`, `abs_re_le_norm`, and norm identities.
- Mathlib contributors,
  [inverse trigonometric functions](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Trigonometric/Inverse.lean):
  oddness, sign preservation, and monotonicity of `Real.arcsin`.

The upstream results are imported and applied. Their import does not constitute
a separate local proof of those upstream theorems or a claim of mathematical
novelty. AI-assisted source construction and local compilation contributed the
new proofs; the collective local attribution remains as stated above.

## Complete primary argument

### A1. The metric really is wrapped angular distance

Define `phase z = z / |z|`, with Lean's division convention giving zero at zero.
Define

\[
d(z,w)=\|[\arg z]-[\arg w]\|_{\mathbb R/(2\pi\mathbb Z)}.
\]

The norm on this quotient is circular distance from zero. Since a principal
argument lies in `(-π,π]`, the quotient norm of its class is its absolute value.
For nonzero `z,w`, the argument class of `z/w` is the difference of their
argument classes. Thus `d(z,w)=|arg(z/w)|`. In particular, this metric compares
directions modulo a complete turn rather than subtracting principal arguments
without wrapping. The quotient-group norm supplies symmetry and the triangle
inequality.

### A2. Normalization and products

Dividing a nonzero complex number by its positive real norm preserves its
argument. Its normalized norm is one. Consequently normalization does not
alter `d`. Norm multiplicativity gives phase compatibility with products,
conjugation, and powers, including the documented zero convention.

For nonzero factors, argument classes add under multiplication. Apply the
norm triangle inequality to the sum of the two argument differences to bound
the product's error by the sum of the errors. Conjugation negates the argument
class and preserves its norm. Raising to the natural power `n` multiplies the
class by `n`, and the norm is at most `n` times the original norm. Wrapping can
decrease the error, so the power statement is an inequality.

### A3. A sharp algebraic perpendicular-distance estimate

Let `z=x+iy` be nonzero, set `N=|z|²=x²+y²`, and set `D=|z-1|²`.
The exact identity

\[
ND-y^2=(N-x)^2\ge0
\]

implies `|y|/|z| ≤ |z-1|`. The Lean proof expands the two squared complex
norms and proves the displayed identity by ring normalization, then compares
nonnegative squares. No unproved projection or trigonometric bound is assumed.

Suppose now `|z-1|≤δ<1`. The real-coordinate estimate
`|Re z-1|≤|z-1|` implies `Re z>0`. Thus

\[
\arg z=\arcsin(\operatorname{Im}z/|z|).
\]

Oddness and monotonicity of arcsine give

\[
|\arg z|
=\arcsin(|\operatorname{Im}z|/|z|)
\le\arcsin\delta.
\]

### A4. Rescale the actual observation

If `0≤ε<|w|` and `|z-w|≤ε`, then `w≠0`. If `z=0`, the error would be
`|w|`, contradicting the strict inequality, so `z≠0` as well. The ratio satisfies

\[
|z/w-1|=|z-w|/|w|\le\varepsilon/|w|<1.
\]

Apply A3 to the ratio and A1 to its argument. A2 then transfers the estimate
to the normalized orientations. If the true target is already a unit vector,
its phase is itself and the denominator becomes one.

### A5. Sharpness witnesses and an analytic comparison

Let `u` have norm one and positive real part, and let
`z=(Re u)u`. This is the perpendicular projection of the point one onto the
line with direction `u`. Direct expansion gives `|z-1|=|Im u|`, and positivity
gives `phase z=u`. Hence

\[
d(\operatorname{phase}z,1)=\arcsin|z-1|.
\]

These equalities are formalized as `tangent_error_norm`, `tangent_phase`, and
`tangent_angular_error`. They witness attainment of the estimate along the
positive-half-plane tangent family. The equivalent geometric argument draws
a tangent from the origin to the observation's error disk; the tangent triangle
has sine equal to error radius divided by signal magnitude. This provides an
analytic comparison with the squared-coordinate proof, not an assertion of
independent external verification.

## Declaration correspondence

Every name below is prefixed by the fully qualified namespace
`GRWTSK.FunctionsOfAComplexVariable.AngularRecovery`.

| Declaration | Source argument and exact role |
| --- | --- |
| `phase` | A2; actual complex normalization, zero convention explicit. |
| `angularDist` | A1; norm on the quotient of real angles by `2π`. |
| `norm_arg_angle` | A1; principal argument's quotient norm equals its absolute value. |
| `angularDist_eq_abs_arg_div` | A1; ratio formula with both nonzero hypotheses. |
| `angularDist_le_pi` | A1; wrapped error is at most `π` for nonzero inputs. |
| `angularDist_nonneg` | A1; nonnegativity of a norm. |
| `angularDist_triangle` | A1; norm triangle inequality on argument classes. |
| `angularDist_comm` | A1; norm symmetry. |
| `angularDist_mul_le` | A2; product error with all four factors nonzero. |
| `angularDist_conj` | A2; conjugation negates both argument classes. |
| `angularDist_pow_le` | A2; natural-power error bounded by the exponent. |
| `arg_phase` | A2; positive real rescaling preserves the principal argument. |
| `angularDist_phase` | A2; actual normalized error equals original directional error. |
| `norm_phase` | A2; normalized nonzero input has norm one. |
| `phase_of_norm_one` | A2; normalization fixes a unit vector. |
| `phase_mul` | A2; norm multiplicativity. |
| `phase_conj` | A2; conjugation preserves the real norm. |
| `phase_pow` | A2; induction from product compatibility. |
| `abs_im_div_norm_le_norm_sub_one` | A3; exact squared-coordinate perpendicular-distance bound. |
| `abs_arcsin` | A3; oddness and sign preservation of inverse sine. |
| `abs_arg_le_arcsin_of_norm_sub_one_le` | A3; error disk centered at one stays in the positive real half-plane. |
| `ne_zero_of_norm_sub_le` | A4; a sub-signal-size perturbation cannot annihilate the signal. |
| `angularDist_le_arcsin_of_norm_sub_le` | A4; sharp bound for arbitrary nonzero signal magnitude. |
| `phase_angularDist_le_arcsin` | A4; same bound on the normalized orientations. |
| `unit_phase_angularDist_le_arcsin` | A4; unit-target interface for calibrated harmonic consumers. |
| `tangent_error_norm` | A5; exact residual of the tangent construction. |
| `tangent_phase` | A5; the tangent observation normalizes to its prescribed direction. |
| `tangent_angular_error` | A5; formal equality witness for the arcsine estimate. |

## Scope and counterexamples

- The strict bound `ε<|w|` is retained. At `ε=|w|`, the observation can be
  zero, which has no physical orientation.
- The metric has a total Lean definition at zero through the argument convention.
  The main nontrivial recovery theorems prove their observations are nonzero;
  they do not interpret the junk value as a recovered direction.
- This result concerns complex, phase-sensitive observations. It cannot restore
  angular information removed by an intensity-only observation or missing labels.
- The positive-half-plane restriction is used only after rescaling the noisy
  observation near one. The true direction itself can have any angle.
- The sharpness witnesses concern this normalization estimate. They do not
  establish minimax optimality for every algorithm receiving additional data.
- No Kakeya estimate, Galois interpretation of rotations, root-selection
  continuity, numerical root isolation, or runtime complexity is asserted here.

## Actual verification

The file contains 28 explicitly named declarations: two definitions and
26 theorems. Its SHA-256 is
`cd34be448202447f8ed704a0adbc3bdb302bc79d8a61107565551a4f94dbc65e`.

- Direct Lean elaboration of the final source: **PASS**, exit code zero, no
  diagnostics, using the pinned Lean and Mathlib versions above.
- Exact-source checking at trust level zero: **PASS**, exit code zero. The audit
  contains the complete final source followed by `#print axioms` for every
  named declaration. All 28 reports appeared in declaration order.
- Transitive axiom boundary: only `propext`, `Classical.choice`, and `Quot.sound`.
  No `sorryAx`, additional axiom, `sorry`, or `admit` was introduced.
- Fresh kernel replay: **NOT_RUN in this module-local record**; the aggregate
  publication record can supply a separately observed replay of this module and
  its consumers.
- Independent external analytic review and independent external kernel
  implementation: **NOT_RUN**. The tangent comparison is documented above and
  is not relabeled as independent external review.

Initial attempts exposed a conjugation-notation rewrite mismatch and an
incorrectly explicit argument to an implicit norm lemma; these were corrected
without changing the mathematical statements. An exploratory `leanchecker
--help` invocation did not perform a replay and reported a missing default
package target; it supplies no successful verification evidence. Operational
logs and generated audit programs remain outside the maintained source tree.


## Completed integration verification

The authoring-stage statuses above are historical. The final integration checks
were performed with this exact source unchanged at SHA-256
`cd34be448202447f8ed704a0adbc3bdb302bc79d8a61107565551a4f94dbc65e`.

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
