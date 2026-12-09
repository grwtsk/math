# Four integer quadratic arithmetic

Local source attribution: grwtsk contributors.

## Source and purpose

Maintained source: `FourIntegerQuadraticArithmetic.lean`.

Namespace: `GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticArithmetic`.

This is a local algebraic and finite-arithmetic derivation for the monic complex
quadratic

\[
f(z)=z^2+(a+ib)z+c+id,\qquad a,b,c,d\in\mathbb Z.
\]

It therefore includes the user's four-whole-number family. All subtraction is
integer subtraction. Its mathematical consumers are the bounded-critical-orbit
classification and the separate geometric encoding by Kakeya ellipses. This
module does not assert an arithmetic cancellation estimate for primes.

The local source is based on `grwtsk/math` revision
`b3eb8da6e72a3af4e91d2df693715a1d094c6084`. Dependency source is mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with Lean `v4.34.1`.
There is no imported paper theorem or claim of novelty for the elementary
translation, residue calculation, or finite enumeration. The mathematical
argument and implementation are given below; no claim of paper-formalization
correspondence is made.

## Exact declarations and arguments

The names below have the namespace above as their full prefix.

| Declaration | Exact content and argument |
| --- | --- |
| `parameter_coordinates` | Computes the centered parameter as \(A/4+iE/2\), where \(A=4c+2a-a^2+b^2\), \(E=2d+b-ab\). Complex extensionality and ring normalization prove the equality. |
| `translation_conjugacy` | The translation \(z\mapsto z+(a+ib)/2\) conjugates the original map to \(w\mapsto w^2+\kappa\). This is an identity for every complex \(z\), not a statement based on sampling. |
| `imaginary_component` | The imaginary component at \(x+iy\) is exactly \(2xy+bx+ay+d\). |
| `coefficients_admissible` | Reducing \(a,b\) modulo four proves that \((A\bmod4,E\bmod2)\) lies in the explicitly allowed classes. No conditions on \(c,d\) beyond integrality are discarded. |
| `disk_coordinate_bounds` | \(A^2+4E^2\le64\) implies \(-8\le A\le8\) and \(-4\le E\le4\). This follows from nonnegativity of squares. |
| `finite_escape_certificate` | Every admissible parameter in that integer disk outside the twelve-element `candidate` list has an exact rational iterate with squared norm greater than four at some index at most six. The proof enumerates the bounded integer ranges and supplies a witness checked by rational arithmetic. |
| `six_step_test_implies_candidate` | The escape certificate contrapositively forces candidate membership when all six initial tests pass. |
| `candidate_passes_six_steps` | Every listed candidate has squared norm at most four for indices zero through six, again by exact rational arithmetic. |
| `first_step_disk` | The first-iterate bound alone implies the integer disk constraint. |
| `six_step_test_iff_candidate` | For an admissible parameter, all six initial tests pass if and only if it is one of the twelve candidates. This is a finite statement. |
| `admissibleGrid_card` | The admissible integer parameter disk has exactly 49 elements. |
| `candidateGrid_card` | Its candidate part has exactly 12 elements. |
| `excludedGrid_card` | Its excluded part has exactly 37 elements. |
| `rationalOrbit_toComplex` | Induction transports the rational coordinate recurrence to the actual complex recurrence. |
| `toComplex_normSq` | The rational squared norm equals the complex squared norm after casting to the reals. |
| `finite_complex_escape` | Transports the escape certificate to the complex iterates, retaining the iteration bound. |
| `complex_six_step_test_iff_candidate` | The exact six-step characterization for the complex recurrence. |
| `coefficients_six_step_test_iff` | Substitutes the proved normalization and residue restriction to give the six-step characterization for every original coefficient quadruple. |
| `lattice_parameter_normSq` | Computes the parameter squared norm as \((A^2+4E^2)/16\). |
| `parameter_disk_integer_bound` | Transfers the complex radius-two bound to the integer disk constraint. |
| `bounded_complexOrbit_implies_candidate` | An orbit confined to radius two lies in the twelve-element candidate list. Its hypothesis is explicit; a separate escape lemma supplies this confinement from boundedness. |

The twelve candidates are

\[
\{-2,-7/4,-3/2,-1,-3/4,-1/2,0,1/4,
  i,-i,1/4+i/2,1/4-i/2\}.
\]

## Scope and comparison checks

The finite criterion is not, by itself, an infinite-time boundedness theorem.
To conclude the complete dynamical classification, a separate proof must show
that all twelve candidates have bounded critical orbit and that a critical
iterate outside the radius-two disk escapes. In particular, a bounded orbit
through six steps is not claimed to characterize arbitrary complex parameters.
The residue restriction and integer lattice are essential hypotheses.

The required infinite-time proofs are supplied by `QuadraticEscape.lean`,
`QuadraticElementaryParameters.lean`, and `QuadraticBoundedParameters.lean`;
`FourIntegerQuadratic.lean` assembles them into the unconditional classification.

The formal complex-orbit transport is the bridge from the finite coordinate
calculation back to the original mathematical object. It prevents the finite
certificate from being merely an unrelated encoding. The original initial
point zero and the critical initial point \(-(a+ib)/2\) are different in general;
this module's normalized recurrence starts at the critical point after
translation. It does not conflate those seeds.

The analytical argument can also be checked by ordinary exact fraction
enumeration, but that repeats the same finite arithmetic route and is not a
distinct conceptual proof. No independent published analytic review or
prior-art novelty claim is made.

## Verification evidence

Final source SHA-256:
`eb8773bb2b72f4f03747461dd2448d9dea8c4131e74cc9b041d558177858fad8`.

Scoped Lean elaboration/typechecking of this exact source: **PASS**, Lean
`4.34.1`, with the dependency revision above, no diagnostics, exit code zero.
Earlier local development checks failed and were corrected; the success applies
to the final bytes identified here. Exact commands and raw execution output
remain operational evidence outside this mathematical-source repository.

The proof uses `norm_num`, `ring`, `omega`, finite case splitting, and ordinary
kernel-reducible `decide` for the three finite cardinalities. It uses no
`native_decide`, `sorry`, added axiom, or unproved boundedness assumption.

Fresh checking of the identified import closure: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.
Transitive axiom audit of all 21 public theorems: **PASS**. Each reported only
Lean's standard `propext`, `Classical.choice`, and `Quot.sound`; none reported
`sorryAx` or an added axiom. This is separate from fresh kernel replay.
Repository-wide build and repository-wide mathematical review:
**NOT_RUN**. Compilation is evidence for the stated formal neighborhood, not
an assertion that unrelated repository mathematics has been verified. The
complete local assembly has its own exact-source record.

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
