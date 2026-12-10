# Exact quintic radial kernel and its signed finite error

Authors: grwtsk contributors.

## Source, scope, and consumer

The maintained source is [QuinticRadialKernel.lean](QuinticRadialKernel.lean), namespace `GRWTSK.Analysis.QuinticRadialKernel`. Its SHA-256 is `d1c2b5d4c978f123b54b87a9e337b6ea358085c820448a507134b58bd41ba7b7`; its Git blob is `c2af1b4c5f0f50e6b87547422b1f1850194c5c4c`. The continuation is coordinated in [issue #1876](https://github.com/grwtsk/math/issues/1876).

This local proof formalizes the exact centered fourth difference used in the supplied shift-two arithmetic reduction. The source definition and consumer appear in sections 2 and 8 of [ShiftTwoCofactorReduction.md](../NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorReduction.md), pinned at [revision 85f1d5bc6da50437de75b910bd15938b3b628b79](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorReduction.md), Git blob `5629031fa92394f439bee5575557dba2c1e49086`. The mathematical input is the user-supplied reduction in this conversation. No separate paper edition or external novelty claim is asserted.

The requested [radial-calculus commit f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783](https://github.com/grwtsk/math/commit/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783) requires explicit smoothness for its higher derivative formulas. Here the truncated quintic has a fifth-derivative jump at its knot. The present finite polynomial proof applies across every knot without asserting that derivative exists there. This is a separate algebraic supplier to the arithmetic approximation argument, not an application of an all-order smoothness theorem and not a proof of signed Möbius cancellation.

## Complete analytical argument

For a real number x write x_+ = max(x,0), and for h > 0 define the actual response

$$
Q_h(x)=\frac{(x-2h)_+^5-4(x-h)_+^5+6x_+^5-4(x+h)_+^5+(x+2h)_+^5}{120h^4}.
$$

The formal `response` has exactly this denominator, these shifts, and all five signed coefficients. `unitResponse` is the same expression at h = 1. Its definitions do not contain an error estimate or any arithmetic assumption.

Positive homogeneity of the positive part gives

$$
Q_h(hx)=hQ_1(x),\qquad Q_h(x)=hQ_1(x/h).
$$

The elementary identity \((-x)_+^5=x_+^5-x^5\), substituted into the five shifted terms, gives

$$
Q_1(x)-Q_1(-x)=x.
$$

For x ≤ −2, every positive-part argument is nonpositive and Q_1(x) = 0. Reflection then gives Q_1(x) = x for x ≥ 2. It also proves that the error E_1(x) = Q_1(x) − x_+ is even.

It remains to bound that error on [0,2]. For 0 ≤ x ≤ 1, expand precisely the nonzero positive-part terms:

$$
120E_1(x)=P(x):=3x^5-10x^4+40x^2-60x+28.
$$

The following exact identities have nonnegative terms throughout this interval:

$$
\begin{aligned}
P(x)={}&28(1-x)^5+80x(1-x)^4+80x^2(1-x)^3\\
&+40x^3(1-x)^2+10x^4(1-x)+x^5,
\end{aligned}
$$

$$
\begin{aligned}
28-P(x)={}&60x(1-x)^4+200x^2(1-x)^3\\
&+240x^3(1-x)^2+130x^4(1-x)+27x^5.
\end{aligned}
$$

They prove 0 ≤ P(x) ≤ 28. For 1 ≤ x ≤ 2, the remaining polynomial expansion gives

$$
E_1(x)=\frac{(2-x)^5}{120},
$$

which lies between zero and 1/120. At x = 0 the direct evaluation is Q_1(0) = 7/30. Evenness, the two outer regions, and scaling now prove

$$
\boxed{0\le Q_h(x)-x_+\le\frac{7h}{30}.}
$$

The upper constant is sharp for every positive h because Q_h(0) = 7h/30. The error vanishes whenever x ≤ −2h or x ≥ 2h. In particular Q_h is nonnegative. No estimate is asserted for a negative mesh or for the finite-difference interpretation at h = 0.

### Finite signed weights and arbitrary masks

Let S be any finite index set, a_i any real coefficients, and x_i any real arguments. Define the actual transition subset

$$
J=\{i\in S:-2h<x_i<2h\}.
$$

The error is zero outside J, so the signed equality

$$
\sum_{i\in S}a_i\bigl(Q_h(x_i)-(x_i)_+\bigr)
=\sum_{i\in J}a_i\bigl(Q_h(x_i)-(x_i)_+\bigr)
$$

holds exactly. The triangle inequality and the sharp scalar bound then give

$$
\boxed{
\left|\sum_{i\in S}a_iQ_h(x_i)-\sum_{i\in S}a_i(x_i)_+\right|
\le\frac{7h}{30}\sum_{i\in J}|a_i|.
}
$$

No sign restriction is imposed on a_i. Any arithmetic progression, squarefreeness, coprimality, CRT or clipped-window condition can remain in S or in the original coefficient. The identity does not average or change such a condition. This is a local approximation bound; using absolute values on its right side does not assert cancellation in the retained main sum.

### Return to the original divisor source

For x_d = r − log d, with R = exp(r), the transition subset lies in the thin interval Re^(−2h) < d < Re^(2h). Thus the theorem applies directly to the actual finite divisor sum with a_d = μ(d), and separately to the finite centering sum with a_d = μ(d)/φ(d). It preserves the shift-two source after the external μ(v) and the original coefficients b_(m,n) are restored.

The centering error must still be accounted for separately. Although the individual coefficient error is supported in the thin divisor interval, multiplying the difference of the two centering sums by μ(v) produces a source term for every relevant v. There is no claim that the entire centered error vanishes when v has no divisor in that interval.

To derive the full arithmetic energy error, further estimates on the relevant divisor moments and the short-interval reciprocal-totient sum are needed. Their ordinary analytical proofs are given in the cited reduction. This module does not claim Lean formalizations of those additional moment estimates, nor the bound on the distinct-fiber remainder.

## Per-declaration correspondence

Every declaration below uses the namespace stated above. The source for each is the explicit local analytical argument in the preceding sections; no declaration is attributed to a nonexistent paper theorem. The Lean dependency is Mathlib at revision `d13f23b723b8a846827a245b89c10fc7d3f11612`, using ordinary ordered-field, finite-sum, and polynomial identities.

| Declaration | Exact mathematical content and hypotheses | Consumer |
|---|---|---|
| `positiveFifth` | Defines x_+^5 for every real x. | Actual truncated kernel. |
| `unitResponse` | Defines the complete signed five-point response at mesh one. | Polynomial reduction. |
| `response` | Defines the actual normalized response at arbitrary real h. | Original arithmetic kernel; estimates require h > 0. |
| `positiveFifth_neg` | Reflection identity for the positive fifth power, all real x. | Exact signed reflection. |
| `max_mul_nonneg` | max(hx,0) = h max(x,0) when h ≥ 0. | Positive homogeneity. |
| `positiveFifth_mul` | Fifth-power homogeneity when h ≥ 0. | Mesh normalization. |
| `unitResponse_reflection` | Q_1(x) − Q_1(−x) = x, all real x. | Error symmetry and right outer region. |
| `unitResponse_zero` | Q_1(x) = 0 when x ≤ −2. | Left outer region. |
| `unitResponse_eq_self` | Q_1(x) = x when x ≥ 2. | Right outer region. |
| `unitResponse_center` | Q_1(0) = 7/30. | Sharpness of the constant. |
| `unitError_first_interval` | Exact P(x)/120 formula for 0 ≤ x ≤ 1. | Central interval estimate. |
| `unitError_second_interval` | Exact (2−x)^5/120 formula for 1 ≤ x ≤ 2. | Outer transition interval. |
| `error_polynomial_bernstein` | Polynomial identity for P in nonnegative basis terms. | Lower error bound. |
| `gap_polynomial_bernstein` | Polynomial identity for 28−P in nonnegative basis terms. | Sharp upper error bound. |
| `unitError_nonneg_bound` | Both bounds for Q_1(x)−x when x ≥ 0. | Half-line estimate. |
| `unitError_even` | E_1(−x) = E_1(x), all real x. | Full-line extension. |
| `unitError_bound` | 0 ≤ E_1(x) ≤ 7/30, all real x. | Arbitrary mesh estimate. |
| `response_scaled` | Q_h(hx) = hQ_1(x), h > 0. | Homogeneous source normalization. |
| `response_eq_scaled` | Q_h(x) = hQ_1(x/h), h > 0. | Uniform-in-x bounds. |
| `response_zero` | Q_h(x) = 0 for x ≤ −2h, h > 0. | Divisor cutoff. |
| `response_eq_self` | Q_h(x) = x for x ≥ 2h, h > 0. | Exact interior ramp. |
| `response_error_bound` | Sharp two-sided error for every x and h > 0. | Radial reconstruction error. |
| `response_nonneg` | Q_h(x) ≥ 0 for every x and h > 0. | Coefficient positivity. |
| `response_center` | Q_h(0) = 7h/30 for h > 0. | Attainment of the bound. |
| `response_error_outside` | Zero error for x ≤ −2h or x ≥ 2h, h > 0. | Exact localization. |
| `sum_error_eq_band` | Exact restriction of any finite signed error sum to its transition band. | Retains original masks and coefficients. |
| `abs_sum_error_le_band` | Error bounded by 7h/30 times actual absolute transition mass. | Finite arithmetic approximation. |
| `weighted_response_approximation` | Same bound expressed as the difference of the two original weighted sums. | Direct source-level use. |

## Comparison and evidence

An alternative analytical route writes Q_h as an average of positive parts over the four-dimensional unit cube, using four successive fundamental-theorem-of-calculus identities. Convexity yields the lower bound, and symmetry plus a piecewise-polynomial evaluation yields the same sharp constant. The formal source here uses the finite polynomial route, not that integral representation. The two routes share the same kernel definition; they are not presented as independent implementations or novelty evidence.

A separate agent reviewed the polynomial identities, reflection, interval endpoints, scaling, and source normalization and found no mathematical defect. This is tool-assisted review, not external human review. The finite signed-sum extension uses only support and the triangle inequality; it has no unproved arithmetic premise.

Strict compilation of the exact source passed with Lean 4.34.1 and `-DwarningAsError=true`, exit code 0 and no diagnostics. The source contains 25 public theorems and three definitions. Preliminary drafts produced a redundant-tactic error, an inappropriate integer-arithmetic tactic for a real-order goal, and an unused section-variable diagnostic; those drafts were corrected before the exact-source successful check. None was treated as a passing proof.

Transitive axiom audit and fresh kernel replay: PASS in the completed exact-source aggregate check below. Independent external human review and repository-wide build: NOT_RUN. Historical verification of the requested commit is not a substitute for checking this new module. The completed aggregate evidence is recorded below.

The mathematical disposition is a proved scalar and finite signed-error supplier. It does not resolve the uniform positive upper bound for the arithmetic remainder or establish Equation (38).

## Completed aggregate verification at the frozen sources

This module participated in the five-module continuation checked as `RadialArithmeticAsymptoticsCheck`. Every new Lean source was frozen before the aggregate check; its digest is recorded above. Strict compilation of all five new modules and the aggregate passed with Lean 4.34.1 and warnings promoted to errors.

The transitive axiom audit reported all 146 expected public theorems, with none missing and no axioms beyond `propext`, `Classical.choice`, and `Quot.sound`. The private asymptotic helper is reached through the public theorems that use it.

Fresh replay with `leanchecker --fresh --verbose RadialArithmeticAsymptoticsCheck` passed, exit code 0, in 524.7025059919979 seconds. The bound import closure contains 4,846 modules and 19,348 recorded compiled objects, totaling 3,957,027,616 bytes. Source and compiled-input hashes were unchanged before and after the check. The checker binary SHA-256 is `ccef1bfe9bfeecea65137d94a69033c1a89f360711f50fa3178e7ba3e696fcbe`; its output SHA-256 is `668bc5a3f599a2200c86b59bca4389bf4387e7d8d96f34d1a86889e40bf15cfa`. The axiom-audit output SHA-256 is `dd79d1d9319a16cb7948ef4f6632c8791b0af711014fe0dce9e7f98bb6f28a44`.

This is a fresh process using the same Lean kernel, not a distinct kernel implementation. The pinned upstream compilation cache was reused; a complete rebuild of upstream sources, repository-wide verification, independent external human review, and verification by a different kernel implementation remain NOT_RUN. Unrelated repository candidates are outside this check. The historical incomplete full-closure replay of the requested commit is not relabeled by this successful, separately scoped continuation.

The completed checks establish the displayed formal statements with their exact hypotheses. They do not discharge the stated elementary source suppliers automatically, complete unformalized analytical source identifications, or prove the remaining positive upper bound for the arithmetic remainder.
