# Prime square roots, alternating errors, and a vanishing denominator

Authorship: grwtsk contributors. License: MIT, as in the repository root.

## Mathematical consumer and source interpretation

The user asked to use roots of primes with continued fractions that flip sign
at a vanishing point, and clarified that the sign-error and denominator-zero
interpretations are connected. This module supplies the number-theoretic input
to that connection. The selected initial meaning of a prime root is `√p` for
a natural prime `p`.

The approximation sequence is Mathlib's actual continued fraction
`GenContFract.of (Real.sqrt p)`, with the actual `convs` computation. It is not
a hypothetical recurrence with an assumed approximation or sign property.
The error coordinate is explicitly

\[
e_n=c_n-\sqrt p,
\qquad c_n=\operatorname{convs}(\operatorname{of}(\sqrt p),n),
\qquad r_n=\frac1{e_n}.
\]

This module proves the sign alternation, finite nonvanishing, error limit, and
reciprocal norm divergence. A separate geometric or projective consumer can
use these facts to describe its own closed-loop and chart transition model.
No periodicity of complete quotients or of convergents is a premise or a
conclusion of this module.

## Exact main statements

For every natural prime `p`:

\[
\sqrt p\notin\mathbb Q,
\qquad c_n\in\mathbb Q,
\qquad e_n\ne0.
\]

The actual continued-fraction algorithm therefore never terminates. If
`A_n` and `B_n` denote its real-valued continuants, the module specializes
Mathlib's determinant theorem to obtain

\[
A_nB_{n+1}-B_nA_{n+1}=(-1)^{n+1}.
\]

Every `B_n` is strictly positive. For each index the signed error has an exact
representation with a proved positive denominator:

\[
e_n=\frac{(-1)^{n+1}}{D_n},\qquad D_n>0.
\]

Consequently,

\[
(-1)^{n+1}e_n>0,
\qquad e_ne_{n+1}<0,
\qquad e_n\longrightarrow0.
\]

The first error is negative, and successive errors have opposite nonzero
signs. No finite convergent is the vanishing point. The reciprocal coordinate
inherits these signs and satisfies

\[
(-1)^{n+1}r_n>0,
\qquad r_nr_{n+1}<0,
\qquad |r_n|\longrightarrow+\infty.
\]

The denominator tending to zero here is `e_n`. It is not the original
continued-fraction denominator `B_n`, which is proved positive. The full
signed reciprocal sequence is not asserted to have a single one-sided real
infinite limit; the declared limit is for its norm.

## Complete primary argument

Prime-root irrationality is an established Mathlib theorem. Every finite
continued-fraction convergent is rational, so it cannot equal the irrational
root. The algorithm terminates exactly at rational values, hence no stage of
this algorithm terminates.

At position `n`, Mathlib's integer/fractional stream has a state with fractional
part `f_n`. The stream bounds give `0≤f_n<1`. A zero fractional part would make
the next stream state absent, contrary to the proved nontermination. Therefore
`f_n>0`. Mathlib's Fibonacci bound gives `B_n>0`, while the preceding auxiliary
denominator `B_{n-1}` is nonnegative; at `n=0` the latter is the initial zero.

The actual finite-error identity in Mathlib is

\[
\sqrt p-c_n=
\frac{(-1)^n}
 {B_n\bigl(f_n^{-1}B_n+B_{n-1}\bigr)}.
\]

Every factor needed in its denominator is positive or nonnegative as specified
above, so

\[
D_n=B_n\bigl(f_n^{-1}B_n+B_{n-1}\bigr)>0.
\]

Negating the error identity gives the module's stated sign convention. The
successive parity factors multiply to `-1`, proving strict sign alternation.
The same identity also proves positivity after multiplication by the parity
sign. Separately, Mathlib supplies the quantitative bound

\[
|e_n|\le\frac1{B_nB_{n+1}}
\]

and convergence of the actual convergents to their input. Subtracting the input
gives `e_n→0`. Finite nonvanishing strengthens this to convergence through the
punctured neighborhood of zero. In a normed division ring, the inverse norm
tends to infinity through that punctured neighborhood; applying the existing
Mathlib theorem gives `|r_n|→+∞`. Inversion preserves the signs `±1`, so it also
preserves the proved parity and alternating-sign statements.

The exact-error proof and the determinant formula are connected parts of the
standard continued-fraction theory. They are not presented as independent
foundational proofs. This module specializes and combines those existing
results, and proves the required nontermination and positivity hypotheses from
the actual prime root.

## Integer data and scope

`convergent_integer_coordinates` supplies an integer numerator and a positive
natural denominator for every actual convergent, obtained from its canonical
rational representation. These witnesses are not asserted to be definitionally
the same objects as Mathlib's real-valued `nums` and `dens`; the determinant
theorem is stated for those actual continuants directly.

The signed errors and reciprocal errors are real numbers at every finite
stage. Although Lean gives field inversion a total definition, no theorem here
uses an evaluation at the vanishing denominator: primality supplies
`signedError_ne_zero` for every index. The divergence statement is a filter
limit, not an assertion that infinity is a real number.

There is no assumed periodicity certificate, no assertion that the convergents
repeat, and no formalized Lagrange periodicity theorem in this file. A periodic
complete-quotient state and a convergent sequence would be different objects.
The present sign flip is a statement about adjacent convergent errors.

## Declaration-level correspondence

Every declaration has namespace
`GRWTSK.NumberTheory.PrimeRootContinuedFraction`.

| Declaration | Exact source or proof mechanism | Primality required |
| --- | --- | --- |
| `root` | Chosen nonnegative real square-root branch `Real.sqrt`. | No, definition only. |
| `continuedFraction` | Actual `GenContFract.of` on the root. | No. |
| `convergent` | Actual `GenContFract.convs`. | No. |
| `signedError` | Explicit convention: convergent minus root. | No. |
| `reciprocalError` | Real field inverse of the signed error. | No, definition only. |
| `root_irrational` | `Nat.Prime.irrational_sqrt`. | Yes. |
| `continuedFraction_not_terminates` | `GenContFract.terminates_iff_rat` and root irrationality. | Yes. |
| `continuedFraction_not_terminatedAt` | A terminating index would witness `Terminates`. | Yes. |
| `convergent_rational` | `GenContFract.exists_rat_eq_nth_conv`. | No. |
| `convergent_integer_coordinates` | Canonical `Rat.num`, positive `Rat.den`, and `Rat.cast_def`. | No. |
| `convergent_ne_root` | A rational convergent cannot equal the irrational root. | Yes. |
| `signedError_ne_zero` | Subtraction of unequal real values. | Yes. |
| `stream_exists` | Nontermination and `of_terminatedAt_n_iff_succ_nth_intFractPair_stream_eq_none`. | Yes. |
| `stream_fractionalPart_pos` | `nth_stream_fr_nonneg` and `stream_eq_none_of_fr_eq_zero`. | Yes. |
| `denominator_pos` | `succ_nth_fib_le_of_nth_den` and `Nat.fib_pos`. | Yes. |
| `adjacent_determinant` | `SimpContFract.determinant` with the proved nontermination premise. | Yes. |
| `signedError_eq_neg_one_pow_div` | `sub_convs_eq`, fractional-part positivity, and continuant positivity. | Yes. |
| `signedError_signed_pos` | The parity sign squared is one; the error denominator is positive. | Yes. |
| `signedError_alternates` | Adjacent parity signs multiply to minus one. | Yes. |
| `signedError_abs_le` | `GenContFract.abs_sub_convs_le`. | Yes. |
| `signedError_tendsto_zero` | `GenContFract.of_convergence` and subtracting the limiting constant. | No. |
| `reciprocalError_ne_zero` | `inv_ne_zero` applied to actual error nonvanishing. | Yes. |
| `reciprocalError_signed_pos` | Invert a positive signed error; the parity sign is its own inverse. | Yes. |
| `reciprocalError_alternates` | Inversion of the negative adjacent-error product. | Yes. |
| `signedError_tendsto_punctured_zero` | `tendsto_nhdsWithin_iff`, the error limit, and finite nonvanishing. | Yes. |
| `reciprocalError_norm_tendsto_atTop` | `tendsto_norm_inv_nhdsNE_zero_atTop` composed with the punctured limit. | Yes. |

## Pinned primary sources

- Repository baseline for this addition: `grwtsk/math` commit
  `b3eb8da6e72a3af4e91d2df693715a1d094c6084`.
- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib revision: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- [Prime square-root irrationality](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/Real/Irrational.lean).
- [Actual continued-fraction computation](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/ContinuedFractions/Computation/Basic.lean)
  and [continuant recurrence](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/ContinuedFractions/ContinuantsRecurrence.lean).
- [Termination and rationality](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/ContinuedFractions/Computation/TerminatesIffRat.lean).
- [Alternating determinant](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/ContinuedFractions/Determinant.lean).
- [Exact error formula and bounds](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/ContinuedFractions/Computation/Approximations.lean)
  and [convergence](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/ContinuedFractions/Computation/ApproximationCorollaries.lean).
- [Inverse-norm divergence near zero](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Field/Lemmas.lean).

These APIs and their hypotheses were inspected at the pinned revision before
the module was implemented. The existing Mathlib results are adaptations and
specializations, not new proofs of the foundational continued-fraction theory.

## Observed verification status

Local checks were performed on 2026-12-09. The source has 26 named declarations,
including 21 theorems, and SHA-256
`91336f7b893b6970ffc52b8c4da5a2219f4f2c43fdbf8f2cf1970bc14cc84abe`.

- Warning-clean build: **PASS**, exit code 0, with
  `lake build --wfail GRWTSK.NumberTheory.PrimeRootContinuedFraction`;
  1971 jobs completed successfully and the module object file was produced.
- Exact-source checking at trust level zero: **PASS**, exit code 0, with
  `lake env lean --trust=0 ../tmp/PrimeRootContinuedFractionAxiomAudit.lean`.
- Transitive axiom audit: **PASS** for all 26 named declarations. The replay
  input began with the exact final source, followed by all declaration axiom
  queries. Every expected name was present in order. Dependencies were empty
  or drawn only from `propext`, `Classical.choice`, and `Quot.sound`;
  no `sorryAx` appeared.
- Independent analytic peer review: **PERFORMED** by a separate agent against
  the final Lean source and the companion's mathematical content. The review
  checked all 26 declaration correspondences, the actual continued-fraction
  objects and indices, strict parity, denominator positivity, canonical rational
  coordinates, and the norm-only reciprocal limit. No correction was identified.
  This was a mathematical source review, not an independent kernel implementation.

The replay log SHA-256 is
`7477173caffa1a48d11d3ecf818127e124eb0442dacfdf9331b94cf54e13ed63`.
The first elaboration found two proof-expression issues: simplification had
already reduced an inverse-positivity goal to denominator positivity, and the
limit goal needed an explicit lambda expansion. Both were corrected without
changing statements or adding hypotheses.

These exact-source checks are local Lean verification. The separate aggregate
fresh kernel replay and complete axiom audit are recorded in
[the loop verification evidence](PrimeRootLoops.md#verification-evidence).
The separate-agent review is internal AI-assisted review; it is not external
peer review or an independent implementation of Lean's kernel.

Combined validation subsequently completed on the unchanged source:

- Integration build: **PASS**, exit code 0, for `GRWTSK.NumberTheory.PrimeRootLoops` (2998 jobs).
- Fresh kernel replay: **PASS**, exit code 0, with `lake env leanchecker --fresh -v GRWTSK.NumberTheory.PrimeRootLoops`, including this exact module and its imported dependencies.
- Complete transitive axiom audit: **PASS**, exit code 0, for all 114 new declarations, including all 26 here, with exact-name coverage. Only `propext`, `Classical.choice`, and `Quot.sound` occurred; no `sorryAx` or additional axiom appeared.
