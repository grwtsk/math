# Finite decision for the original zero seed

Local source attribution: grwtsk contributors.

## Source and purpose

Maintained source: `GaussianQuadraticOrbit.lean`.

Namespace:
`GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit`.

This module determines whether the orbit starting at the original point zero
is bounded for

\[
 f(z)=z^2+(a+ib)z+c+id,\qquad a,b,c,d\in\mathbb N_0.
\]

It imports the actual polynomial, label type, original-seed recurrence, and
boundedness predicate from `FourIntegerQuadratic.lean`. It does not replace the
original zero seed by the critical point. Its consumer is the separate
original-orbit decision promised alongside the critical-orbit classification.

This is a local elementary derivation, using the finite pigeonhole principle
and standard norm inequalities. No imported paper formalization or novelty
claim is asserted. The base repository revision is
`b3eb8da6e72a3af4e91d2df693715a1d094c6084`, with Lean `v4.34.1` and mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Analytical proof

Let

\[
 R=a+b+c+d+2,\qquad N=(2R+1)^2.
\]

Every original orbit state is a Gaussian integer. The exact integer recurrence
is

\[
 (x,y)\longmapsto
 (x^2-y^2+ax-by+c,\;2xy+bx+ay+d).
\]

The complex embedding is proved to commute with this recurrence and to equal
the original complex orbit for every index. Thus all later finite calculations
concern the intended polynomial and seed.

Writing \(r=|z|\), the triangle inequalities give

\[
 |f(z)|\ge r^2-(a+b)r-(c+d).
\]

If \(r\ge R\), the right side is at least \(2r\): subtracting
\(2r\) leaves

\[
 r\bigl(r-a-b-c-d-2\bigr)+(c+d)(r-1)\ge0.
\]

Subsequent norms remain above the threshold. The formal proof uses the linear
lower bound \((n+1)R\) to contradict any proposed finite upper bound. It does
not extrapolate an observed numerical trajectory.

If no threshold escape occurs through index \(N\), the \(N+1\) states
at indices \(0,\ldots,N\) all lie in the integer square
\([-R,R]^2\), which has exactly \(N\) elements. The finite pigeonhole
principle gives equal states at indices \(i<j\le N\).
Determinism makes their tails equal. Strong induction reduces every later
state to an index below \(j\), so the whole orbit is bounded by the finite
sum of the first \(j\) norms.

This proves both alternatives completely: threshold escape implies
unboundedness, and repetition implies boundedness. The alternatives exhaust
all inputs within the stated finite bound.

## Declaration correspondence

All names below carry the namespace above as prefix.

| Declaration | Content |
| --- | --- |
| `embed_step`, `embed_orbit` | Exact correspondence of integer states to the complex polynomial and the complete original zero-seed orbit. |
| `radius_ge_two` | Positivity of the chosen threshold. |
| `norm_polynomial_lower` | The reverse triangle lower bound. |
| `norm_polynomial_doubles` | Reaching the threshold forces norm doubling. |
| `originalOrbit_add` | Splits an orbit into a prefix and the orbit of its later state. |
| `not_bounded_of_threshold`, `not_bounded_of_threshold_at` | Infinite-time unboundedness from threshold escape at the seed or a later index. |
| `repeat_tails`, `repeat_range`, `bounded_of_repeat` | A repeated state gives equal tails, a finite range, and boundedness. |
| `square_card` | The exact square cardinality \((2R+1)^2\). |
| `state_mem_square_of_norm_lt` | An orbit state below threshold lies in that finite integer square. |
| `escape_or_repeat` | Threshold escape or repetition by index \(N\). |
| `bounded_zero_iff_repeat` | Boundedness is equivalent to the finite repetition certificate. |
| `bounded_zero_iff_finite_no_escape` | Boundedness is equivalent to avoiding threshold escape through index \(N\). |
| `norm_sq_eq_integer`, `threshold_iff_integer` | The real norm test is exactly an integer squared-norm test. |
| `bounded_zero_iff_integer_test` | The finite criterion stated entirely in integer arithmetic. |
| `zeroBoundedDecision_correct` | The executable `zeroBoundedDecision` Boolean is true if and only if `FourIntegerQuadratic.BoundedOriginal q 0`. |

The final Boolean enumerates `Fin (N+1)` and compares integer squares. It
does not compute real square roots or make approximate complex comparisons.
No claim is made that this bound is efficient in the binary input length;
it depends on the numerical coefficient magnitudes. The current `decide` over
all finite indices may recompute earlier iterates; no streaming implementation
or polynomial bit-complexity claim is made.

## Scope and comparison

The critical point is generally \(-(a+ib)/2\), whereas this module starts
at zero. These seed choices can have different boundedness outcomes. The
finite-state proof uses the Gaussian-integer property of the original seed;
it is not a decision theorem for arbitrary complex coefficients or starting
points, nor a general Mandelbrot-set membership algorithm.

The exact embedding, norm comparison, finite cardinality, and deterministic
tail argument are all proved bridges. No infinite boundedness premise is
inserted into the decision theorem. A second agent reviewed the exact embedding, threshold algebra, finite-state
count, off-by-one indices, and Boolean correspondence and found no omitted
hypothesis. This is a separate source review, not an independent proof-kernel
implementation or external human review. No novelty assessment was performed.

## Verification

Source SHA-256:
`c1818dbf5cc1f1fe35208002144cf440b4c08db63eb23993ba942575fbe979a4`.

Scoped Lean elaboration/typechecking: **PASS**, Lean `4.34.1`, exit zero, no
diagnostics, with the pinned dependency above. Earlier development failures
were corrected; this result applies to the exact final bytes. Operational
commands and raw execution output are retained outside this mathematical-source
repository.

Transitive axiom audit of all 20 public theorems: **PASS**. Each reported only
the standard `propext`, `Classical.choice`, and `Quot.sound`; no `sorryAx` or
added axiom appeared.
Fresh checking of the identified import closure: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.
Repository-wide compilation, repository-wide review, and external human review: **NOT_RUN**.
The source contains no `sorry`, added axiom, or `native_decide`.

## Aggregate publication verification

The nine-module source set was checked together before publication. The
aggregate axiom probe reported all 140 public theorems, with only the three
standard axioms listed above. Fresh replay of the final `GaussianQuadraticOrbit`
module and its complete imported constant environment exited zero after
555.886 seconds. The local Lean source and compiled-object hashes were
unchanged before and after both checks. The replay uses the same Lean kernel
in a separate process, not a different proof-kernel implementation.

This result is scoped to the identified sources and their import closure.
The existing dependency cache was not rebuilt from source. Repository-wide
builds and external human review are not claimed. Publication identity and
exact source hashes are recorded in [issue #1871](https://github.com/grwtsk/math/issues/1871).
