# A quadratic fiber that loses the shifted Möbius sign

Local attribution: grwtsk contributors.

Consumer: the proposed transfer from four-integer quadratic dynamics and Kakeya
encodings to sums containing the actual factor `Λ(n) μ(n+2)`. This file specifies
which observation is insufficient. It does not establish or refute an average
cancellation estimate for that arithmetic sequence.

Maintained source: [QuadraticShiftedMobiusFiber.lean](QuadraticShiftedMobiusFiber.lean).
Coordinating issue: [#1874](https://github.com/grwtsk/math/issues/1874).

## Exact objects and proof

Use the existing natural-number `FourIntegerQuadratic.Label`. For
`q = (a,b,c,d)`, its original polynomial is

\[
f_q(z)=z^2+(a+ib)z+c+id.
\]

The existing affine normalization translates the critical point to zero and
has parameter

\[
\kappa(q)=c+id+\frac{a+ib}{2}-\frac{(a+ib)^2}{4}.
\]

The new arithmetic readout is precisely
\(F(q)=\Lambda(a)\mu(a+2)\), using Mathlib's von Mangoldt and integer Möbius
functions, with the integer Möbius value cast to the reals. It is not a sign
assigned by a geometric convention.

Set

\[
q_-=(3,0,1,0),\qquad q_+=(13,0,36,0).
\]

Direct calculation gives

\[
\kappa(q_-)=1+\frac32-\frac94=\frac14,
\qquad
\kappa(q_+)=36+\frac{13}{2}-\frac{169}{4}=\frac14.
\]

Consequently their entire normalized critical orbits are identical. They are
bounded: `1/4` is one of the previously proved bounded critical parameters;
alternatively the real interval `[0,1/2]` is invariant under `x ↦ x²+1/4`
and contains the initial value zero. Both first coefficients lie in the odd
progression. This progression is admissible for shift two; neither endpoint
is forced to be even.

The primes 3, 5 and 13 satisfy
\(\Lambda(3)=\log3\), \(\Lambda(13)=\log13\),
\(\mu(5)=-1\), and
\(\mu(15)=\mu(3)\mu(5)=1\) by coprimality of 3 and 5. Thus

\[
F(q_-)=-\log3<0<\log13=F(q_+).
\]

For any proposed parameter decoder \(D:\mathbb C\to\mathbb R\), put
\(t=D(1/4)\). The triangle inequality gives

\[
\log3+\log13
\le |t+\log3|+|t-\log13|
\le 2\max\{|t+\log3|,|t-\log13|\}.
\]

The resulting lower bound

\[
\boxed{\max_{q\in\{q_-,q_+\}}|D(\kappa(q))-F(q)|
\ge \frac{\log3+\log13}{2}}
\]

is sharp on these two labels. The midpoint
\(t=(\log13-\log3)/2\) attains equality. Composing the parameter with any
further map cannot improve this lower bound, since both inputs still have
the same observation. In particular there is no exact decoder from the
entire normalized critical orbit to this readout on all labels.

The existing geometric encoding is injective on the full label, so
\(K_{q_-}\ne K_{q_+}\). No claim of information loss is made for access to
the full exact ellipse together with its proved inverse on the image.
Loss occurs when that label is replaced by the normalized quadratic parameter
or by any function of its centered critical orbit. An arithmetic transfer must
therefore retain additional label information, such as the signed cell masses
in the accompanying radial decomposition.

## Declaration correspondence

Every local declaration in this table has namespace
`GRWTSK.NumberTheory.MultiplicativeNumberTheory.QuadraticShiftedMobiusFiber`.

| Declaration | Mathematical content and source |
|---|---|
| `Label` | Alias of the existing four-natural label; no new representation. |
| `negativeLabel`, `positiveLabel` | The explicit natural labels displayed above. |
| `shiftedValue` | The actual shifted von Mangoldt–Möbius readout. |
| `negative_parameter`, `positive_parameter` | Direct rational polynomial calculation using the existing normalization. |
| `same_parameter` | Equality of the two normalized parameters. |
| `same_centered_critical_orbit`, `same_critical_orbit_function` | Substitution in the existing deterministic recurrence, pointwise and as functions. |
| `negative_value`, `positive_value` | Prime-value formulas and multiplicativity of Möbius at coprime 3 and 5. |
| `opposite_signs` | Positivity of real logarithms of numbers greater than one. |
| `same_arithmetic_progression` | Both first coefficients are 1 modulo 2. |
| `both_critical_bounded` | Applies the already proved bounded-parameter classification to the exact candidate `(A,E)=(1,0)`. |
| `arithmetic_gap` | The absolute difference of the two arithmetic values. |
| `parameter_estimator_error` | The displayed triangle-inequality lower bound. |
| `processed_parameter_estimator_error` | Applies the same bound to an arbitrary composition. |
| `no_exact_parameter_decoder` | An exact decoder would equate the opposite signed values. |
| `no_exact_centered_orbit_decoder` | The entire orbit is identical, so the same contradiction applies. |
| `midpoint_estimator_attains_bound` | Exact midpoint calculation proves sharpness on the two-point fiber. |
| `labels_distinct`, `kakeya_regions_distinct` | Different first coordinates and the previously proved injectivity of actual ellipse sets. |

## Pinned dependencies and comparison

The repository base is
[`15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`](https://github.com/grwtsk/math/commit/15b6c17a6593c5c16e35fb9d96c14ec6711a96e1).
The existing local normalization and orbit interfaces are in
[`FourIntegerQuadratic.lean`](https://github.com/grwtsk/math/blob/15b6c17a6593c5c16e35fb9d96c14ec6711a96e1/GRWTSK/DynamicalSystemsAndErgodicTheory/FourIntegerQuadratic.lean),
Git blob `c7c9bea9d9fccefe8510b04c78728360dbb3cfa6`; the actual set injection
is `FourIntegerKakeya.region_injective`, in
[`FourIntegerKakeya.lean`](https://github.com/grwtsk/math/blob/15b6c17a6593c5c16e35fb9d96c14ec6711a96e1/GRWTSK/ConvexAndDiscreteGeometry/FourIntegerKakeya.lean),
Git blob `d22da55c30ce965ce4ccf3782ba18219142df56c`.
These local sources are attributed to grwtsk contributors.

Mathlib is pinned at `d13f23b723b8a846827a245b89c10fc7d3f11612`.
The upstream imports are used through their named interfaces, not copied:

- Bhavik Mehta,
  [`ArithmeticFunction/VonMangoldt.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/ArithmeticFunction/VonMangoldt.lean),
  `ArithmeticFunction.vonMangoldt_apply_prime`;
  source SHA-256 `0eaa8af946dc26bf04adb966c84e808318e7ec61d050a8ce7c981d480e0c2ea1`.
- Aaron Anderson,
  [`ArithmeticFunction/Moebius.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/ArithmeticFunction/Moebius.lean),
  `ArithmeticFunction.moebius_apply_prime` and
  `ArithmeticFunction.isMultiplicative_moebius`;
  source SHA-256 `1d7379bb0f4dee4580f1dc4141575e3459108af202a03d04fcef2ecbb2e8e149`.

The general quantitative principle is already present in
[`ObservationFiberError.lean`](https://github.com/grwtsk/math/blob/15b6c17a6593c5c16e35fb9d96c14ec6711a96e1/GRWTSK/MathematicalLogicAndFoundations/GeneralLogic/ObservationFiberError.lean),
Git blob `a216a2125ca6f993a57820e342f4c22d58bc4e6c`.
The present proof repeats the elementary triangle-inequality step directly
and supplies a new explicit arithmetic instance; it does not claim an
independent new general recovery theorem or a paper-derived formalization.
The interval proof of boundedness and the midpoint calculation are separate
analytic checks of the classification application and the error constant.

## Scope limits and verification

This finite collision rules out exact pointwise recovery through the specified
observation. It is not a counterexample to averaged shifted Möbius cancellation
and does not assert that every geometric observation has the same fibers.
The supplied conversation now identifies Equation (38) with the upper bound
for the fourth-difference energy and identifies its remaining arithmetic
term as the distinct-column, distinct-cofactor remainder \(\mathcal R\).
The present finite collision does not estimate that remainder or the
integrated covariance requested as D17. It shows why the signed arithmetic
information discarded by the normalized parameter requires an additional
proved bridge. No such cancellation estimate is assumed here.

At Lean source SHA-256
`f34fb2d801d07cd8416804a67a073732feb893115f91c95396746a33603f01a1`
and Git blob `a01143e1189f06aea83ddc01239d427c66bf50b6`:

- Direct elaboration/compilation: PASS, exit 0, no diagnostics, Lean 4.34.1
  (release commit `5045d0056413266e57c625dcd7c365b10e377c52`) and the pinned
  Mathlib revision above. The dependency source checkout was read back clean.
- Complete transitive axiom audit: PASS for all 86 public theorems in the
  five-module continuation, including every public theorem in this source.
  The only transitive axioms reported were `propext`, `Quot.sound` and
  `Classical.choice`; no declaration was missing and no additional axiom
  was reported.
- Separate fresh kernel replay: PASS, exit 0, using
  `leanchecker --fresh --verbose ArithmeticContinuationCheck`, in
  558.860673449 seconds. The actual import closure comprised 5,097 modules,
  20,328 object files and 4,150,812,432 bytes. Source and imported-object
  hashes were unchanged across the replay. This was a separate process
  using the same Lean kernel, not an independently implemented checker.
- Separate-agent analytical review: completed, with the exact shared
  parameter, arithmetic signs, midpoint bound and observation scope checked.
- External human review, repository-wide build and a source rebuild of the
  imported cache: NOT_RUN.

The axiom-audit log SHA-256 is
`9c0be226465f93cfc44718ecc681a6c3bdb7b74c53ef5d702437f8cf5c813f3e`;
the fresh-replay log SHA-256 is
`2ad730eb05e5e11660b708b01fe0bf50d8fe886bb1df3bb660288e3183198557`.
These identify the source-bound checks; the coordinating issue records
publication readback separately.
The compiler, imported cache and Lean kernel remain the stated trust boundary;
compilation alone does not establish the missing arithmetic transfer.
