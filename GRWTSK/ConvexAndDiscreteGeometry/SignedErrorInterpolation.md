# Signed error interpolation through a projective chart crossing

Local authorship: grwtsk contributors. License: MIT.

## Mathematical consumer and source interpretation

The user requested: **“now use the roots of primes to make complete loops such that their continued fractions flip the sign at vanishing point”**. The subsequent clarification connects the sign of the approximation error with a vanishing projective denominator.

This module supplies one precise part of that construction. Given two actual signed errors `a` and `b` with `a*b<0`, it joins them by the explicitly added affine interpolation

\[
E_{a,b}(t)=(1-t)a+tb.
\]

The formula is a derived mathematical construction, not a formula supplied verbatim by the speaker. The opposite-sign premise must be supplied by the arithmetic consumer. The generic module does not assume that a continued-fraction sample is zero, prove a continued-fraction sign theorem, or assert a periodic continued-fraction orbit. It proves the unique real interpolation parameter at which the error becomes zero and proves reciprocal sign reversal on the two punctured sides.

The geometric consumer may use this same interpolated error as its projective denominator and in its regular circle parameterization about the retained fulcrum. That specialization connects the arithmetic samples with the geometric crossing. The interpolation itself is additional continuous data between discrete samples; it is not another continued-fraction algorithm step.

## Exact mathematical statement

For `a,b ∈ ℝ` with `ab<0`, define

\[
\tau=\frac{a}{a-b}.
\]

Then

\[
0<\tau<1,
\qquad
E_{a,b}(t)=0\quad\Longleftrightarrow\quad t=\tau.
\]

The interpolation is continuous, begins at `a`, ends at `b`, and has exactly one zero in the open unit interval. Its strict signs satisfy

\[
t<\tau\ \Longrightarrow\ E_{a,b}(t)a>0,
\qquad
t>\tau\ \Longrightarrow\ E_{a,b}(t)b>0.
\]

If `s<τ<t`, then

\[
E_{a,b}(s)E_{a,b}(t)<0,
\qquad
\frac1{E_{a,b}(s)}\frac1{E_{a,b}(t)}<0.
\]

The reciprocal is continuous at every real parameter other than `τ`. All reciprocal sign claims have strict side hypotheses, so their denominators are nonzero. No analytic value at the pole is assigned using Lean's total field convention `0⁻¹=0`.

## Complete ordinary proof

If `a=b`, then `ab=a²≥0`, contradicting `ab<0`. Hence `a-b≠0` and the displayed division defining `τ` has a nonzero denominator.

There are two endpoint-sign cases. If `a>0>b`, then `a-b>a>0`, giving `0<a/(a-b)<1`. If `a<0<b`, then `a-b<a<0`; both numerator and denominator are negative and the denominator has larger absolute value, again giving `0<a/(a-b)<1`.

Expanding the interpolation and using `(a-b)τ=a` gives the exact factorization

\[
E_{a,b}(t)=a-(a-b)t=(a-b)(\tau-t).
\]

The first factor is nonzero, so this expression vanishes exactly at `t=τ`. Together with `0<τ<1`, this proves existence and uniqueness of the interior zero.

For the first-side sign,

\[
(a-b)a=a^2-ab>0.
\]

When `t<τ`, multiplying this positive number by `τ-t>0` proves `E(t)a>0`. Similarly,

\[
(b-a)b=b^2-ab>0,
\]

and for `t>τ` the identity `E(t)=(b-a)(t-τ)` proves `E(t)b>0`. These arguments establish the exact endpoint sign on each side without choosing an arbitrary positive orientation.

For `s<τ<t`, factor both values:

\[
E(s)E(t)=(a-b)^2(\tau-s)(\tau-t)<0.
\]

The square is strictly positive, the first signed distance is positive, and the second is negative. Inversion preserves the sign of a nonzero real number, so the reciprocal coordinates have the same respective signs and their product is negative.

Finally, `E` is a polynomial function of the real parameter, hence continuous. At a parameter other than `τ`, the already proved zero characterization gives a nonzero denominator. Continuity of inversion there proves continuity of the reciprocal chart on its stated domain.

## Declaration-level correspondence

All declarations are in
`GRWTSK.ConvexAndDiscreteGeometry.SignedErrorInterpolation`.
The I-labels match the source docstrings.

| Label | Declaration | Source / proof mechanism | Exact contribution |
| --- | --- | --- | --- |
| I1 | `affine` | Derived interpolation from the speaker's connected sign/crossing request. | Defines `(1-t)*a+t*b`. |
| I2 | `crossingParameter` | Solve the affine zero equation algebraically. | Defines `a/(a-b)`; nonzero denominator is established under `ab<0`. |
| I3 | `affine_zero` | Substitute `t=0`. | First endpoint is exactly `a`. |
| I4 | `affine_one` | Substitute `t=1`. | Second endpoint is exactly `b`. |
| I5 | `affine_eq_sub` | Ring expansion. | Gives constant slope `b-a`. |
| I6 | `continuous_affine` | Continuity of real addition, subtraction, and multiplication. | Continuity of the interpolating path. |
| I7 | `sub_ne_zero_of_mul_neg` | Equal endpoints would have a nonnegative square product. | Proves `a-b≠0` from the actual sign premise. |
| I8 | `crossingParameter_mem_Ioo` | Division inequalities in the two possible sign cases. | Proves the crossing lies strictly between zero and one. |
| I9 | `affine_factor` | I5 and cancellation using I7. | Factors the error as `(a-b)*(τ-t)`. |
| I10 | `affine_eq_zero_iff` | I9 and nonzero-factor cancellation. | Characterizes every real zero exactly. |
| I11 | `affine_crossingParameter` | I10 at the proposed parameter. | Proves the proposed parameter really is a zero. |
| I12 | `existsUnique_zero_in_Ioo` | I8, I10, and I11. | Existence and uniqueness of an interior zero. |
| I13 | `affine_mul_left_pos` | `(a-b)*a=a²-ab>0` and I9. | The first endpoint's sign holds strictly before the crossing. |
| I14 | `affine_mul_right_pos` | `(b-a)*b=b²-ab>0` and I9. | The second endpoint's sign holds strictly after the crossing. |
| I15 | `affine_mul_neg_across` | Product of I9's two factorizations. | Opposite strict signs across the crossing. |
| I16 | `reciprocal_mul_left_pos` | I13 and the sign of the inverse of a nonzero real. | First-side reciprocal sign with the pole excluded. |
| I17 | `reciprocal_mul_right_pos` | I14 and the sign of the inverse of a nonzero real. | Second-side reciprocal sign with the pole excluded. |
| I18 | `reciprocal_mul_neg_across` | I15 and inversion of the nonzero product. | Reciprocal sign reversal across the excluded parameter. |
| I19 | `continuousAt_reciprocal` | I6, I10, and continuity of inversion away from zero. | Continuity of the reciprocal chart at every other parameter. |

## Scope controls

- The strict hypothesis `ab<0` excludes a zero endpoint, a constant path, and same-sign endpoint data. Without it, the conclusion of a unique zero strictly between the endpoints is not valid in general.
- The factorization and sign results hold on the whole real parameter line. The interior-zero theorem explicitly identifies the one crossing inside `[0,1]` used to connect the two samples.
- A nonzero discrete error remains nonzero at its original sample index. The new zero belongs to the added real interpolation, not to the continued-fraction sequence.
- Reciprocal sign reversal is proved only at nonzero denominators. No continuous real-valued extension of the reciprocal through its pole is claimed. This module does not prove a one-sided infinite limit or introduce a projective compactification; those are separate statements if needed by a consumer.
- Continuity of this real interpolating path is not a Kakeya local-smoothing estimate. The module proves no Galois, radical-expressibility, or transcendence conclusion.
- This path between two samples is not itself a complete traversal of a circle. A geometric consumer must supply and verify its full closed-loop parameterization separately.

## Pinned sources and actual verification

- Repository baseline: `grwtsk/math` commit `b3eb8da6e72a3af4e91d2df693715a1d094c6084`, root tree `2052ee53a3bc22c2148280ba42c8ca9d1a1d2017`.
- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib revision: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Primary APIs: [ordered-field division inequalities](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Field/Basic.lean), [strict product-sign rules](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Ring/Unbundled/Basic.lean), and the real topology supplied through [Topology/Instances/Real/Lemmas.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Instances/Real/Lemmas.lean).

The source contains **19 explicitly named declarations, including 17 theorems**.
Its SHA-256 is
`9ffb77603da10cbcb8d170971602b02fcac0bda2161850b79330db9231f658c5`.

Verification on 2026-12-09:

| Check | Observed result |
| --- | --- |
| Temporary-source elaboration with warnings treated as errors | **PASS**, exit code 0 with no diagnostics, using `lake env lean -E warning ../tmp/SignedErrorInterpolationDraft.lean`. |
| Promotion to the maintained source | **CHECKED**: the maintained source bytes are identical to the successful draft. |
| Maintained module build | **PASS**, exit code 0 with `lake build --wfail GRWTSK.ConvexAndDiscreteGeometry.SignedErrorInterpolation`; 1,576 jobs in the import closure. |
| Combined integration build | **PASS**, exit code 0, for `GRWTSK.NumberTheory.PrimeRootLoops` (2998 jobs). |
| Fresh kernel replay | **PASS**, exit code 0, through `lake env leanchecker --fresh -v GRWTSK.NumberTheory.PrimeRootLoops`, including this exact module and its dependencies. |
| Transitive axiom audit | **PASS**, exit code 0, for all 19 declarations here as part of the complete 114-declaration audit; only `propext`, `Classical.choice`, and `Quot.sound`, with no `sorryAx` or additional axiom. |
| Independent analytic peer review | **PERFORMED** by a separate agent in the same AI-assisted session. All 19 declarations and their I1-I19 source correspondence were checked; no missing assumption or mathematical correction was identified. This is not external peer review. |

The first draft exposed proof-script issues in square substitution, equality simplification order, and the inverse-sign theorem name. These were corrected without changing the mathematical statements or hypotheses. The successful maintained source has no proof placeholder or new axiom. The direct algebraic argument above is the module author's analytic comparison, not an external peer review or an independent implementation of the proof kernel.

The combined exact source hashes and log digests are recorded in [the loop verification evidence](../NumberTheory/PrimeRootLoops.md#verification-evidence). The fresh replay is Lean's own kernel check; no independent external kernel implementation or external peer review was performed.
