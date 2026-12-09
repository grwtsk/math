# Stereographic circle: signed errors, chart poles, and complete loops

Local authorship: grwtsk contributors.

## Mathematical consumer

`StereographicCircle.lean` supplies the geometric map needed to connect signed continued-fraction errors to full circles. The user's new request asks for roots of primes, complete loops, and a sign change at a vanishing point. The clarified interpretation connects **both** error sign and a denominator-zero chart. This module formalizes that geometric connection for an arbitrary real error `e`; the arithmetic origin of the errors and the prime-dependent radii belong to the consuming modules.

The exact map is

\[
U(e)=\frac{1-e^2}{1+e^2}
     +i\frac{2e}{1+e^2}.
\]

Its actual denominator is positive for every real `e`, so the map is continuous at zero. It satisfies `U(0)=1`, has unit norm, and sends positive and negative errors to the upper and lower semicircles respectively. Error negation is complex conjugation:

\[
U(-e)=\overline{U(e)}.
\]

The reciprocal coordinate obeys

\[
\frac{1+\operatorname{Re}U(e)}{\operatorname{Im}U(e)}=\frac1e
\qquad(e\ne0).
\]

At `e=0`, the denominator of this reciprocal chart vanishes while the circle point remains the well-defined point `1`. No real value is assigned to that quotient at zero. A separate continuous periodic parameterization covers the whole circle, including the point `-1` omitted by finite stereographic parameters.

## Source identities

- Repository baseline for the checked subject tree: `grwtsk/math` commit `b3eb8da6e72a3af4e91d2df693715a1d094c6084`.
- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib revision: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Conversation locator C1: the request to use roots of primes and continued fractions to form complete loops with a sign flip at a vanishing point.
- Conversation locator C2: the clarification that both the signed approximation error and the denominator-zero interpretation are intended to be connected.
- Mathlib contributors, [Analysis/Complex/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Basic.lean) and [Analysis/Complex/Norm.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Norm.lean): complex coordinates, squared norm, conjugation, and the continuous linear equivalence with real coordinate pairs.
- Mathlib contributors, [Analysis/Complex/Circle.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Circle.lean): the actual `Circle` type, its unit-norm property, and the continuous exponential `Circle.exp`.
- Mathlib contributors, [Analysis/SpecialFunctions/Complex/Circle.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Complex/Circle.lean): `Circle.exp_surjective`, `Circle.periodic_exp`, `Circle.exp_two_pi`, and the inverse argument construction used to prove surjectivity.
- Mathlib contributors, [Algebra/Order/Field/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Field/Basic.lean): sign rules for division by a positive denominator.

The rational parameterization and its inverse are elementary derived identities with complete arguments below. Their implementation does not assume them as axioms, or cite an unavailable theorem about continued fractions. This module makes no novelty claim.

## Complete primary argument

### A1. Unit direction and signed semicircle

For real `e`, the number `d=1+e²` is strictly positive. The coordinate squares satisfy

\[
\left(\frac{1-e^2}{d}\right)^2
+\left(\frac{2e}{d}\right)^2
=\frac{(1-e^2)^2+4e^2}{d^2}
=\frac{(1+e^2)^2}{d^2}=1.
\]

Thus `U(e)` is a unit direction. Its imaginary part is `2e/d`, whose sign is exactly the sign of `e`. That coordinate vanishes exactly when `e=0`, at which point the real coordinate is one. Replacing `e` by `-e` leaves the real coordinate unchanged and reverses the imaginary coordinate, which is the conjugation identity.

The real and imaginary coordinates are continuous real functions because `d` never vanishes. Combining them through the standard continuous identification `ℝ×ℝ≃ℂ` proves continuity of `U`, including at the vanishing-error point.

### A2. Inverse coordinates and the pole distinction

The identity

\[
1+\operatorname{Re}U(e)=\frac{2}{1+e^2}>0
\]

shows that no finite parameter yields `-1`. It also gives

\[
\frac{\operatorname{Im}U(e)}{1+\operatorname{Re}U(e)}=e.
\]

This exact recovery proves injectivity and proves that `U(e)=1` only when `e=0`.

For nonzero `e`, reversing the numerator and denominator gives the reciprocal coordinate `1/e`. Its denominator is nonzero precisely because `e≠0`. At zero error, that particular chart has numerator two and denominator zero. The finite map `U` itself is still continuous there. The formalization retains the nonzero hypothesis and does not rely on Lean's totalized real division to assign an infinity value.

There is a second chart boundary: recovering `e` from a general circle point uses `y/(1+x)`, which excludes `(-1,0)`. These are distinct boundaries. The vanishing-error point is `1`; the point omitted by finite `e` is `-1`.

### A3. Exact coverage of the circle

Let `z=x+iy` satisfy `‖z‖=1` and `z≠-1`, so `x²+y²=1`. If `1+x=0`, then `x=-1` and the norm equation forces `y=0`, contradicting `z≠-1`. Thus `1+x` is nonzero.

Put `e=y/(1+x)`. The norm equation gives

\[
1+e^2=\frac{2}{1+x}.
\]

Substituting this identity into the two coordinates of `U(e)` gives `x` and `y` exactly. Therefore every unit-circle point except `-1` is in the finite chart, and adjoining that one point supplies the whole circle:

\[
\operatorname{range}(U)\cup\{-1\}
=\{z\in\mathbb C:\|z\|=1\}.
\]

The proof clears denominators only after establishing the relevant nonzero facts.

### A4. A complete continuous loop

Define `L(θ)=exp(iθ)` using the established `Circle.exp` map. It is continuous and `2π`-periodic, has norm one, and satisfies

\[
L(0)=1,\qquad L(\pi)=-1,\qquad L(2\pi)=1.
\]

Mathlib's `Circle.exp_surjective` supplies every unit-circle point from an angle. Combining that surjectivity with periodicity proves the explicit complete-period statement

\[
L\bigl([0,2\pi]\bigr)
=\{z\in\mathbb C:\|z\|=1\}.
\]

Away from `cos θ=-1`, applying the inverse chart to `L(θ)` identifies it with

\[
U\!\left(\frac{\sin\theta}{1+\cos\theta}\right)=L(\theta).
\]

The full loop therefore agrees with the finite rational chart wherever that coordinate is defined, and includes the missing point continuously. This construction proves complete circle coverage; it does not assert that a sequence of continued-fraction convergents becomes periodic or covers the whole circle.

## Per-declaration correspondence

All names below are in `GRWTSK.ConvexAndDiscreteGeometry.StereographicCircle`. S-labels agree with the source docstrings.

| Label | Declaration | Source / proof mechanism | Exact contribution |
| --- | --- | --- | --- |
| S1 | `direction` | C1–C2; A1; explicit rational coordinates | Defines the error-to-direction map. |
| S2 | `denominator_pos` | A1; nonnegativity of a real square | Establishes the actual denominator is always positive. |
| S3 | `direction_re` | A1; defining first coordinate | Exposes the real formula. |
| S4 | `direction_im` | A1; defining second coordinate | Exposes the imaginary formula. |
| S5 | `direction_normSq` | A1; squared-norm formula, denominator clearing, polynomial identity | Proves squared norm one. |
| S6 | `direction_norm` | A1; S5 and nonnegative norm | Proves unit norm. |
| S7 | `direction_zero` | C2; A1; exact substitution | Identifies zero error with `1`. |
| S8 | `direction_neg_conj` | C2; A1; coordinate equality | Identifies error negation with conjugation. |
| S9 | `direction_im_pos_iff` | C2; A1; division by S2's positive denominator | Transfers positive error to the upper semicircle. |
| S10 | `direction_im_neg_iff` | C2; A1; the corresponding ordered-field rule | Transfers negative error to the lower semicircle. |
| S11 | `direction_im_eq_zero_iff` | C2; A1; nonzero denominator and factor `2` | Locates exactly the zero of the imaginary coordinate. |
| S12 | `one_add_direction_re` | A2; denominator clearing | Gives the inverse-chart denominator explicitly. |
| S13 | `direction_ne_neg_one` | A2; positivity of S12 | Excludes the omitted point from finite parameters. |
| S14 | `recover_parameter` | A2; S4, S12, exact division | Recovers every finite error parameter. |
| S15 | `direction_injective` | A2; apply the decoder S14 to an equality | Proves no information loss in the finite error coordinate. |
| S16 | `direction_eq_one_iff` | C2; A2; S7 and S15 | Locates the vanishing-error point exactly. |
| S17 | `reciprocal_chart` | C2; A2; S4, S12, explicit `e≠0` | Relates the reciprocal circle coordinate to `1/e` without defining a pole value. |
| S18 | `continuous_direction` | A1; continuity of real rational functions, `Complex.equivRealProdCLM` | Proves continuity at all finite errors, including zero. |
| S19 | `direction_inverseChart` | A3; unit-norm equation and nonzero `1+z.re` | Recovers every unit point except `-1`. |
| S20 | `circle_cover` | A3; S6 and S19, with the omitted point separate | Proves exact full-circle coverage after adjoining `-1`. |
| S21 | `loop` | C1; A4; `Circle.exp` | Defines the actual complete traversal. |
| S22 | `continuous_loop` | A4; `Circle.exp.continuous` and continuous coercion | Proves continuity through every circle point. |
| S23 | `loop_norm` | A4; `Circle.norm_coe` | Gives unit norm throughout the traversal. |
| S24 | `loop_periodic` | A4; `Circle.periodic_exp` | Proves period `2π`. |
| S25 | `loop_zero` | A4; `Circle.exp_zero` | Gives the initial point `1`. |
| S26 | `loop_pi` | A4; `Complex.exp_pi_mul_I` | Includes the omitted finite-chart point `-1`. |
| S27 | `loop_two_pi` | A4; `Circle.exp_two_pi` | Proves exact endpoint closure. |
| S28 | `range_loop` | A4; `Circle.exp_surjective` and S23 | Proves complete range over all angles. |
| S29 | `loop_image_Icc` | C1; A4; S24, S28, `Function.Periodic.image_Icc` | Proves a single closed period covers the entire circle. |
| S30 | `direction_trigChart` | A4; S19 applied to the exponential coordinates | Connects the finite error chart and the complete loop off its chart pole. |

## Scope and separate comparison

The elementary squared-coordinate calculation in A1 and explicit inverse substitution in A3 provide direct checks independent of the implementation through the abstract `Circle` type. The continuous complete loop uses the established circle exponential; the rational chart is verified by algebra. These are documented analytic comparisons by the module author, not an assertion that all imported dependencies have been independently reproved.

- The source accepts any real error. A consuming arithmetic module must prove that its chosen continued-fraction errors have the claimed signs, nonvanishing, or limiting behavior.
- Alternating signs place samples on opposite open semicircles. Exact parameter negation gives conjugation; successive errors are not assumed to be exact negatives, and successive points are neither required to be conjugate nor antipodal.
- A vanishing error is an ordinary point on the circle. A diverging reciprocal coordinate is a coordinate phenomenon, not a singularity or discontinuity of the loop.
- `reciprocal_chart` requires `e≠0`. `direction_inverseChart` requires a unit point different from `-1`. `direction_trigChart` requires `cos θ≠-1`. None of these hypotheses is omitted or replaced by an arbitrary convention for division by zero.
- `circle_cover` is an exact set equality. `loop_image_Icc` is an exact continuous-period coverage statement. Neither says that finitely many convergents close, that all circle points are convergents, or that periodic continued-fraction digits imply periodic convergents.
- The full circle includes both signs and the missing point. A sequence approaching zero error samples directions approaching `1`; its convergence does not by itself traverse a full period of `loop`.
- This module proves neither a projective-line homeomorphism nor a winding-number result. It does not infer signs from determinant parity or identify geometric rotation with a Galois action.
- Primality and square roots are intentionally absent from these general geometric statements. Those hypotheses enter only when another module supplies prime-specific errors or scales the circles by `√p`.

## Verification status

Translation status: **ELABORATED_SOURCE**. All 30 declarations above are defined or proved in the source; none is an unsupported candidate.

The exact final source was checked with the pinned Lean 4.34.1 and Mathlib revision using:

```text
lake env lean -E warning GRWTSK/ConvexAndDiscreteGeometry/StereographicCircle.lean
lake build --wfail GRWTSK.ConvexAndDiscreteGeometry.StereographicCircle
```

The direct invocation exited with status `0` and empty diagnostics. The Lake build exited with status `0`, reported `2070` jobs, and emitted no warnings.

- Pinned Mathlib API inspection: **PERFORMED**.
- Direct Lean elaboration: **PASSED**.
- Warning-as-error module build: **PASSED**.
- Direct analytic comparison A1–A4: **DOCUMENTED**, checked by the same module author.
- Combined integration build: **PASS**, exit 0, for `GRWTSK.NumberTheory.PrimeRootLoops` (2998 jobs).
- Fresh kernel replay: **PASS**, exit 0, through `lake env leanchecker --fresh -v GRWTSK.NumberTheory.PrimeRootLoops`, which includes this exact module and all imported dependencies.
- Transitive axiom audit: **PASS**, exit 0, for all 30 declarations here as part of the complete 114-declaration audit. Only `propext`, `Classical.choice`, and `Quot.sound` occurred; no `sorryAx` or additional axiom appeared.
- Separate-agent analytic review: **PERFORMED** for all 30 declarations and their source correspondence. One companion sentence was corrected to distinguish opposite signs from exact parameter negation; no Lean source correction was needed. This is internal AI-assisted review, not external peer review.

No `sorry`, `admit`, local axiom, or replacement assumption for a missing proof is introduced. The combined exact source hashes and log digests are recorded in [the loop verification evidence](../NumberTheory/PrimeRootLoops.md#verification-evidence). The fresh replay is Lean's own kernel check, not an independent external kernel implementation or external peer review.
