# Elementary bounded quadratic parameters

Local source attribution: grwtsk contributors.

## Source and consumer

Maintained source: `QuadraticElementaryParameters.lean`.

Namespace:
`GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticElementaryParameters`.

The source supplies ten bounded cases required by the four-integer quadratic
classification. It imports the exact `complexOrbit` recurrence from
`FourIntegerQuadraticArithmetic.lean`. It uses no attracting-basin theorem,
Mandelbrot universality statement, numerical approximation, or hypothesis that
already asserts the desired boundedness.

The base repository revision is
`b3eb8da6e72a3af4e91d2df693715a1d094c6084`, with mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612` and Lean `v4.34.1`.
These are local elementary derivations. No external paper is being imported or
claimed as newly formalized, and no novelty claim is made.

## Analytical argument and declaration correspondence

All declaration names below carry the namespace above as prefix.

1. `complexOrbit_ofReal` proves by induction that real parameters give the
   real recurrence, regarded as complex numbers.
2. `realOrbit_interval` and `complexOrbit_real_interval` prove that
   \([-r,r]\) is invariant whenever \(r\ge0\), \(-r\le\kappa\), and
   \(r^2+\kappa\le r\). For \(|x|\le r\), nonnegativity of
   \((r-x)(r+x)\) supplies \(x^2\le r^2\).
3. `real_nonpositive_bounded` proves boundedness for every real
   \(\kappa\in[-2,0]\). For \(\kappa\in[-2,-1]\), choose
   \(r=-\kappa\); for \(\kappa\in[-1,0]\), choose \(r=1\).
4. `quarter_bounded` treats \(\kappa=1/4\) using the invariant interval
   \([0,1/2]\).
5. `imaginary_unit_orbit` proves that the critical orbit at \(\kappa=i\)
   stays in the explicit four-state set \(\{0,i,-1+i,-i\}\).
   The transitions are
   \(0\mapsto i\mapsto-1+i\mapsto-i\mapsto-1+i\).
   `imaginary_unit_bounded` bounds their squared norms by four.
6. `complexOrbit_conj` proves conjugation commutes with the recurrence.
   `negative_imaginary_unit_bounded` therefore proves the case \(-i\).
7. `elementary_candidate_bounded` combines those facts for every parameter
   in the twelve-element arithmetic candidate list except
   \(1/4\pm i/2\). That exception is explicit in the theorem statement;
   those two parameters require the separate parabolic-region proof.

The exact general consumer theorem takes the arithmetic pair \((A,E)\),
retains its candidate membership, and proves

\[
  \forall n,\quad \left|F_{A/4+iE/2}^{\circ n}(0)\right|\le2
\]

when \((A,E)\ne(1,1),(1,-1)\). This is an infinite-time statement proved
by invariance and induction, separate from the six-step arithmetic certificate.

## Scope, comparisons, and evidence

The real interval proof and the explicit periodic-orbit proof are distinct
analytical methods for different cases. Neither alone covers the non-real
parabolic cases. No independent analytic review or prior-art novelty assessment
has been completed. A finite numerical orbit check would not replace the
invariant-region induction here.

Final source SHA-256:
`3443005d64359d38e27a0dd69f62eef117101df6e4325f9945a114dc6dd04186`.

Scoped Lean elaboration/typechecking and canonical module compilation of these
exact bytes: **PASS**, Lean `4.34.1`, exit code zero, no diagnostics, with the
dependency revision above. Earlier development failures were corrected; the
success applies only to this identified final source. Exact commands and raw
execution output remain operational evidence outside the mathematical-source
repository.

Transitive axiom audit of all ten public theorems: **PASS**. The declarations
reported only standard `propext`, `Classical.choice`, and `Quot.sound`; no
`sorryAx` or added axiom appeared. Fresh checking of the identified import closure: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.
Repository-wide compilation and repository-wide mathematical review are **NOT_RUN**. No `sorry`, new axiom, or `native_decide` occurs in the source.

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
