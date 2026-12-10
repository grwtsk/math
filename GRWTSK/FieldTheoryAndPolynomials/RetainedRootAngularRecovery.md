# Stable angular recovery at the retained quintic fulcrum

Local source attribution: grwtsk contributors.

## Mathematical consumer and source identity

[`RetainedRootAngularRecovery.lean`](RetainedRootAngularRecovery.lean) is the
consumer of the actual retained complex root constructed in
[`RetainedRootFulcrum.lean`](RetainedRootFulcrum.lean). It answers the continuation
of [issue #1870](https://github.com/grwtsk/math/issues/1870): derive stable angular
recovery and prove it in this repository. The coordinating publication and
verification issue is [#1883](https://github.com/grwtsk/math/issues/1883).

The mathematical observations are five labelled, phase-sensitive complex values
of the original rational quintic at the actual needle points. The displacement
is signed, and the relative rotations are prescribed fifth turns. These are
five rotated needle configurations, not five radial positions on a stationary
needle. The stationary alternative is formalized separately and connected here.

Starting repository revision:
`c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`, complete root tree
`7491a2002dcd99ac0a09f824da84d78664a22102`.

The source uses Lean `leanprover/lean4:v4.34.1`, release commit
`5045d0056413266e57c625dcd7c365b10e377c52`, and Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`.

The derivation is a local mathematical consequence of #1870 and standard complex
geometry, polynomial algebra, finite Fourier orthogonality, and the contraction
theorem. No claim of prior-art novelty or direct formalization of a new research
paper is made. The conversation supplies the task and analytic derivation; the
maintained source was developed with automated assistance and reviewed internally.

## Primary analytic argument

### A1. Use the actual retained root and derivative

Let `P` be the original monic rational quintic and `r = fulcrum a` its selected
complex realization. The existing construction proves `P(r)=0` from the quotient
relation. Define `gain a = P′(r)`. Direct polynomial differentiation proves its
displayed coefficient expression. If the original polynomial is separable, its
derivative cannot vanish at a root. Irreducibility over the rationals supplies
separability in characteristic zero. These implications prove nonvanishing,
without assuming a numerical lower bound.

The fourth Taylor coefficient is `5r+a4`. If it vanished, `r=-a4/5` would lie in
the rational image. An irreducible polynomial of degree five cannot vanish at
such a point. Thus the fourth/fifth alternative is available under irreducibility
as well as the first channel.

### A2. Calibrated signals and wrapped angular error

For a complex gain `g`, observation `y`, and unit orientation `u`, the decoder is
`phase (y/g)`. The algebraic identity

\[
\left|\frac yg-u\right|=\frac{|y-gu|}{|g|}
\]

transfers a bounded complex error to a unit-signal error. The companion
[`AngularRecovery.md`](../FunctionsOfAComplexVariable/AngularRecovery.md) proves
the actual circular-distance estimate

\[
d_{S^1}(\operatorname{phase}z,\operatorname{phase}w)
\le\arcsin(\varepsilon/|w|)
\]

under `|z-w|≤ε<|w|`. The distance is the norm of the difference in
`Real.Angle = ℝ/(2πℤ)`; it is also the absolute principal argument of the ratio
for nonzero signals. Hence a branch-cut jump is not treated as an angular error.
The strict noise margin proves that the observed signal is nonzero and that its
normalization has norm one. Tangent witnesses in that module prove attainment
of the scalar arcsine bound. This is not a minimax claim for all five-channel
decoders.

### A3. Connect the Fourier model to the original needle

The actual probe is the existing geometric function

\[
\operatorname{point}(r,u\omega^j,t)=r+t u\omega^j,
\qquad \omega=\exp(2\pi i/5).
\]

The observations use `aeval` of the original rational polynomial at those
points. The formal scalar-extension identities and the proved root relation
identify this array with the centered Fourier profile. A unit input direction
and the proved unit norm of `ω` give exact distance `|t|` from the retained
fulcrum. An admissible `t∈[-b,1-b]` puts every probe on its corresponding needle.

Write `P(r+w)=Σ(k=1..5) c_k w^k`, with `c_5=1`. The companion
[`QuinticAngularHarmonics.md`](QuinticAngularHarmonics.md) proves the Fourier
selector from the actual primitive fifth root, rather than assuming it:

\[
H_k=\frac15\sum_{j=0}^4\omega^{-kj}P(r+t u\omega^j)
=c_k t^k u^k.
\]

The Lean index is zero-based: `Fin 5` index `k` means degree `k.val+1`. Index
zero is the first channel; index four is the fifth/DC channel. In particular,
`H_1=tP′(r)u` and `H_5=t^5u^5`.

Each channel has operator norm at most one for per-sample sup error: its five
weights each have magnitude `1/5`. Thus errors bounded individually by `ε` give
channel error at most `ε`. No stochastic independence or averaging gain beyond
that deterministic bound is assumed.

### A4. First-channel recovery and global separation

Apply A2 with `g=tP′(r)` to obtain

\[
d_{S^1}(\widehat u,u)
\le\arcsin\frac{\varepsilon}{|t|\,|P′(r)|},
\quad \varepsilon<|t|\,|P′(r)|.
\]

No small-radius condition occurs. Applying the norm-one Fourier functional to
the difference of two observation arrays proves

\[
|t|\,|P′(r)|\,|u-v|\le\delta
\]

whenever every corresponding reading differs by at most `δ`. This proves
global observation injectivity when both the signed radius and derivative gain
are nonzero.

### A5. Multiple roots and the exact obstruction

The five channels determine every nonzero-coefficient angular power. Since
the fifth coefficient is one, any nonzero lower coefficient combines with
the fifth power through the explicit integer identities
`5-2*2=1`, `2*3-5=1`, and `5-4=1`. The corresponding formulas are

\[
u=u^5\overline{u^2}^{\,2}
=(u^3)^2\overline{u^5}
=u^5\overline{u^4}.
\]

Normalize the recovered modes before applying these formulas. Multiplication
adds wrapped angular errors at most, conjugation preserves them, and raising
to a natural power multiplies them by at most that power. The resulting bounds
are respectively `β5+2β2`, `2β3+β5`, and `β5+β4`, where
`βk=arcsin(ε/(|c_k||t|^k))` and each used denominator exceeds `ε`.
No first-derivative hypothesis is substituted for these channel-specific margins.

The original-polynomial predicate `PureFifth a` is the assertion
`∀w, P(r+w)=w^5`. Polynomial extensionality and coefficient comparison prove
that this is exactly vanishing of all four lower coefficients. Therefore the
actual five-reading map on the oriented unit circle is injective if and only
if `¬PureFifth a`, at every nonzero signed radius. In the exceptional case,
the actual fifth-turn rotation leaves all observations unchanged.

### A6. Calibration and common-center perturbations

If the true gain differs from the calibrated gain by at most `δ`, then
`|y-ghat*u|≤ε+δ`. Applying A2 proves the calibrated bound, with its actual
strict signal margin.

At any common center `s`, the first harmonic is exactly `tP′(s)u`, even if
`P(s)≠0`: the constant only enters the fifth/DC channel. If `s=r+h`, then direct
differentiation of the centered expansion gives

\[
P′(r+h)-P′(r)=2c_2h+3c_3h^2+4c_4h^3+5h^4.
\]

For `|h|≤d`, its norm is at most
`B(d)=2|c2|d+3|c3|d²+4|c4|d³+5d⁴`. Combining this bound with a calibration
error `δa` and per-reading error `ε` proves the end-to-end angle bound with
numerator `ε+|t|(B(d)+δa)` and denominator `|t||ahat|`.

The fifth/DC channel at an off-root center contains `P(s)+t^5u^5`. The first-channel
offset theorem does not silently remove this term from a higher-mode decoder.

### A7. Stationary observations and the actual local inverse

The exact six-point functional in
[`QuinticRadialRecovery.md`](QuinticRadialRecovery.md) extracts `P′(r)u` with
noise amplification `11ε/(6|h|)`. The source here identifies its linear
coefficient with the derivative of the original rational polynomial and applies
the same scalar recovery theorem. The six sample error hypotheses concern the
six actual values only. The geometric companion proves membership in the unit
needle under `h≥0` and `3h≤min(b,1-b)`.

For one observation, write `P(r+w)=P(r)+aw+H(w)` and define
`L_R=2|c2|R+3|c3|R²+4|c4|R³+5R⁴`. The radial module proves

\[
(|a|-L_R)|w-v|\le|P(r+w)-P(r+v)|
\]

on the radius-`R` disk. With `m=|a|-L_R>0`,
[`QuinticLocalInverse.md`](QuinticLocalInverse.md) constructs the actual disk
projection and proves it nonexpansive. Its explicit iteration is a contraction
for every complex reading `y`; the noisy reading need not lie in the polynomial
image. The unique fixed point has displacement error `≤ε/m`, and the actual
finite iterates satisfy the geometric convergence/noise-floor estimate.

`localSolution` specializes that constructed solution to the retained root.
Dividing by the signed `t` and applying A2 gives
`arcsin(ε/(m|t|))`. The exact limit uses mathematical choice; this is not a
finite-precision executable or a bit-complexity theorem.

### A8. Actual root separation as a numerical certificate

[`QuinticRootConditioning.md`](QuinticRootConditioning.md) uses the actual root
multiset of the original complex polynomial. Algebraic closure and degree five
prove that erasing one retained-root occurrence leaves four roots, counting
multiplicity. The derivative product is deduced from splitting and monicity:

\[
P′(r)=\prod_{z\in\mathrm{roots}(P)\setminus\{r\}}(r-z).
\]

Thus an actual lower bound `|r-z|≥Δ≥0` gives `|P′(r)|≥Δ^4`. This source
transfers that certificate to the retained-root derivative and obtains the
first-channel angular bound `arcsin(ε/(|t|Δ^4))`, with its explicit noise margin.
Simplicity and root separation are not inferred from the root-existence theorem.

The same conditioning module derives the centered coefficient identities from
the actual four remaining roots and proves
`Δ|c2|≤4|P′(r)|`, `Δ²|c3|≤6|P′(r)|`, and `Δ³|c4|≤4|P′(r)|`.
For positive `Δ`, these prove the concrete sufficient local radius

\[
0\le R\le\Delta/20
\quad\Longrightarrow\quad
L_R\le\frac{2861}{6400}|P′(r)|<\frac12|P′(r)|.
\]

This certificate supplies the positive inverse margin used by the actual
single-reading solver. No Taylor coefficient bound is substituted as a premise.

## Comparison, counterexamples, and boundaries

The polynomial/finite-sum route and the geometric argument have different roles.
Finite Fourier orthogonality establishes the actual observable signal; Euclidean
normalization establishes its sharp angular stability. The stationary finite
difference route obtains the same derivative signal from a different observation
protocol. The local projected inverse checks recovery against the full original
polynomial rather than assuming a favorable observed scalar inverse.

The pure-fifth case is an exact collision witness. At `t=0`, all actual observations
are the retained root value and carry no direction; the quantitative margins
exclude that case. Phase and rotation labels are mathematical input data. A
generic magnitude-only or unlabelled protocol is not substituted for them.
The source does not apply a Kakeya estimate, identify rotations with Galois
automorphisms, choose roots smoothly across coefficients, or claim a radical
formula. All appearances of the retained root use the same existing complex
realization. Additional numerical root isolation/calibration is needed for a
finite-precision implementation.

The primary proof and source comparison were internally reviewed by a separate
agent. This is internal analytical review, not external peer review or an
independent external kernel implementation. Formal execution outcomes and exact
source hashes are recorded below separately from this mathematical assessment.

## Per-declaration correspondence

All declarations in the following table have the namespace prefix
`GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery`.
Each referenced A-section contains the complete primary argument; the `.lean`
statement is authoritative for all parameters and hypotheses.

| Declaration | Kind | Analytic correspondence |
| --- | --- | --- |
| `gain` | def | A1 |
| `gain_eq` | theorem | A1 |
| `gain_ne_zero_of_separable` | theorem | A1 |
| `gain_ne_zero_of_irreducible` | theorem | A1 |
| `fourthGain` | def | A1 |
| `fourthGain_ne_zero_of_irreducible` | theorem | A1 |
| `recover` | def | A2 |
| `recover_exact` | theorem | A2 |
| `norm_calibrated_error` | theorem | A2 |
| `recover_error` | theorem | A2 |
| `norm_recover` | theorem | A2 |
| `probe` | def | A3 |
| `observations` | def | A3 |
| `coefficients` | def | A3 |
| `coefficient_first` | theorem | A1 |
| `coefficient_fourth` | theorem | A1 |
| `coefficient_fifth` | theorem | A1 |
| `observations_eq_samples` | theorem | A3 |
| `probe_distance` | theorem | A3 |
| `probe_mem_needle` | theorem | A3 |
| `harmonic_observations` | theorem | A3 |
| `modeGain` | def | A3 |
| `harmonic_signal` | theorem | A3 |
| `first_harmonic` | theorem | A3 |
| `fifth_harmonic` | theorem | A3 |
| `harmonic_error` | theorem | A3 |
| `recoveredMode` | def | A4 |
| `recoveredMode_error` | theorem | A4 |
| `norm_recoveredMode` | theorem | A4 |
| `first_angular_recovery` | theorem | A4 |
| `orientation_separation_le` | theorem | A4 |
| `observations_injective` | theorem | A4 |
| `observations_injective_of_irreducible` | theorem | A4 |
| `observations_injOn_unit_iff` | theorem | A5 |
| `PureFifth` | def | A5 |
| `pureFifth_iff` | theorem | A5 |
| `observations_injOn_unit_iff_not_pureFifth` | theorem | A5 |
| `pureFifth_observations_rotate` | theorem | A5 |
| `recover_error_with_calibration` | theorem | A6 |
| `unit_mul_conj` | theorem | A5 |
| `two_five_identity` | theorem | A5 |
| `three_five_identity` | theorem | A5 |
| `four_five_identity` | theorem | A5 |
| `two_five_error` | theorem | A5 |
| `three_five_error` | theorem | A5 |
| `four_five_error` | theorem | A5 |
| `recoverTwoFive` | def | A5 |
| `recoverThreeFive` | def | A5 |
| `recoverFourFive` | def | A5 |
| `two_five_angular_recovery` | theorem | A5 |
| `three_five_angular_recovery` | theorem | A5 |
| `four_five_angular_recovery` | theorem | A5 |
| `radial_gain` | theorem | A1 |
| `radial_sixPoint_exact` | theorem | A7 |
| `radial_angular_recovery` | theorem | A7 |
| `derivative_calibration_drift` | theorem | A6 |
| `first_harmonic_at_center` | theorem | A6 |
| `angular_recovery_with_pivot_and_calibration_error` | theorem | A6 |
| `gain_norm_ge_root_separation` | theorem | A8 |
| `first_angular_recovery_of_root_separation` | theorem | A8 |
| `localSolution` | def | A7 |
| `local_angular_recovery` | theorem | A7 |

## Source-bound verification

The seven new mathematical modules contain **213 explicitly named declarations,
including 173 theorems**. The maintained additions are these seven Lean files
and their seven adjacent provenance records. Existing root imports, dependency
pins, and unrelated mathematical source are preserved.

| Module | Named declarations | Theorems | SHA-256 of exact Lean source |
| --- | ---: | ---: | --- |
| [AngularRecovery](../FunctionsOfAComplexVariable/AngularRecovery.lean) | 28 | 26 | `cd34be448202447f8ed704a0adbc3bdb302bc79d8a61107565551a4f94dbc65e` |
| [FixedFulcrumAngularRecovery](../ConvexAndDiscreteGeometry/FixedFulcrumAngularRecovery.lean) | 16 | 14 | `45448582bce0e1c91149916ef7d0b1b72092094c88b4c6fafb84a859b0f2c90d` |
| [QuinticAngularHarmonics](QuinticAngularHarmonics.lean) | 38 | 33 | `f0afb660d62f5194e29e63cde87f1c1f89073a679aecf86475a19397a6740dbd` |
| [QuinticRadialRecovery](QuinticRadialRecovery.lean) | 24 | 16 | `fe20cd6ecf23aedfedb80e197b03ae510783f0ac0254f398705793998ccdebb4` |
| [QuinticLocalInverse](QuinticLocalInverse.lean) | 26 | 18 | `a425a6bf55ba7db77b23ac50468673edb298ae1f56bfe4a98fe0e7c183276f3c` |
| [QuinticRootConditioning](QuinticRootConditioning.lean) | 19 | 17 | `6fcc3b0a3690fa657ce178d8490a5eaaa33bd1264bebc201f5f88b10dc85ae88` |
| [RetainedRootAngularRecovery](RetainedRootAngularRecovery.lean) | 62 | 49 | `45397dcd75d4303efea81f3b89c7eb38606ae3b550be6225781d24c438f3368b` |

### Observed checks

- Combined build with warnings treated as failures: **PASS**, exit 0,
  `lake build --wfail GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery`.
  The selected import closure completed with **2967 build jobs**.
- Exact declaration/type and transitive axiom audit: **PASS**, exit 0, under
  `lean --trust=0 -E warning`. All **213** expected `#print axioms` reports
  appeared in exact source order, with their type checks. Axiom dependencies
  are empty or subsets of `propext`, `Classical.choice`, and `Quot.sound`.
  Universe parameters on those names are preserved in the raw log. No `sorryAx`,
  additional axiom, warning, or error appeared. Final source bytes were compared
  to the hashes above after the audit and were unchanged.
- Fresh imported-kernel replay: **PASS**, exit 0, using
  `lake env leanchecker --fresh -v GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery`.
  The official Lean replay imported the selected target and replayed its full
  imported constant closure into an empty kernel environment. This includes all
  seven new modules. This is a fresh replay by the pinned Lean kernel, not an
  independent implementation of that kernel.
- Separate-agent analytical review: **PERFORMED** against the exact source.
  The root consumer, finite Fourier extraction, projected inverse, and actual
  root-conditioning certificates received separate-agent review. The integrating
  author additionally checked the angular/geometry sources and radial inequalities.
  No mathematical correction was required by the final reviews.
- External peer review and independent external kernel implementation:
  **NOT_RUN**. Lean's own replay is not an independent kernel implementation.

Initial elaboration problems were corrected during authoring and are described
in the relevant companions. A validation-log parser initially retained universe
suffixes on the standard axiom names; correcting that parser did not alter the
Lean source, audit output, or mathematical evidence.

### Evidence digests

- `angular_aggregate_build.log`: `f03ebd9cb0d464501fd070d82f0d33ebe4b1d90e20887f0332bd3da1ec8dd2a3`.
- `angular_axiom_audit.log`: `5ea0f38e31ef576ae306edec45c79968f51be1d858088db4aa05c8ba465fa4ae`.
- `angular_fresh_kernel.log`: `c9846407c6f897d2145c4ddf85a9cf02998961686e060a42a531f02b4abf051c`.

Operational logs, generated audit programs, and intermediate attempts are outside
this mathematical source tree. Publication and exact file readback are recorded
in issue #1883 after the authenticated complete-tree update succeeds.
