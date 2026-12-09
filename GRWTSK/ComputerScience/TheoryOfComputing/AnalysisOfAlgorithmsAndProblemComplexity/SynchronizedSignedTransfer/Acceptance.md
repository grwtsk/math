# Exact acceptance margins for synchronized signed transfers

By grwtsk contributors.

## Mathematical subject and provenance

This note accompanies `Acceptance.lean`. It formalizes the numerical enclosure and
readout argument developed in the project discussion. It does not attribute the
argument to an external paper or claim to formalize the quantum source compiler.
The formalization was prepared with OpenAI ChatGPT assistance; the maintained
source, its explicit hypotheses, and the proof checker determine the mathematical
claim.

The namespace is `GRWTSK.SynchronizedSignedTransfer.Acceptance`. The baseline
repository revision is `fee3cf9fe6867a99118549e114f5a0938c092404`; its build
configuration pins Lean `4.34.1` and mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`. The imported arithmetic infrastructure
comes from [that mathlib revision](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612).
These are local consequences of ordered-field arithmetic, not adaptations of an
identified external paper theorem.

The source-local precursor is **“Effective quadratic separation and certified
scalar evaluation,” 7 December 2026**, archived as
`output/effective_roth_scalar_research/effective_roth_scalar_manuscript.md` in
`constructive_channel_work_residue_packet.zip`. Section 1, equation (1), specifies
the original-height enclosure; section 5, Theorem 3 and equation (9), explains its
normalization and its use at precision four. The fixed source in that note is
`explicit-clifford-t-selected-qubit-v1`. Its exact scalar computation and its
claimed construction cost are not formalized by this module. The explicit
`29/48` and `19/48` promise margins are local numerical consequences supplied
here.

| Source object | SHA-256 of archived bytes |
| --- | --- |
| Scalar manuscript | `80affd8ecbd62520ff1274f35a36ffba72d19b50d358a518e6362a9e5d3bd6f8` |
| Cumulative source archive | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` |

The hashes identify the archived source bytes, including their original
attribution. The maintained files use the repository's collective local byline.
Hash identity is provenance evidence, not semantic or proof evidence.

The discussion uses the original-height scalar

\[
S_C=A_0-A_4+(A_1-A_3)\sqrt 2,
\qquad p_C=\frac{S_C}{2^h},
\]

where the arithmetic weights and original Hadamard count are bound to a specified
source circuit. This Lean file accepts a real scalar `s` and a natural height `h`
as parameters. The identity between those parameters and an actual circuit is an
upstream obligation. In particular, the scalar is **not** incorrectly restricted
to the rational numbers.

## Formal objects and theorem

`RationalInterval` stores exact rational endpoints `lower` and `upper`.
`Encloses I s` means, after embedding the endpoints into the real numbers,

\[
L\le s\le U.
\]

The positive height scale is \(d=2^h\), and `normalize` divides both rational
endpoints by that same positive integer. Thus normalization remains an exact
rational computation, even if the enclosed scalar is irrational.

The formal theorem `normalized_accepts_iff_of_promise` has the following content.
If

\[
L\le s\le U,\qquad U-L\le\frac{2^h}{16},
\qquad
\frac{s}{2^h}\le\frac13\ \text{or}\ \frac23\le\frac{s}{2^h},
\]

then the exact-rational test

\[
\frac12<\frac L{2^h}
\]

returns true exactly on the second promised case. No behavior is specified for
an input outside the stated promise.

The width is deliberately expressed as \(2^h/16\). Lean's natural subtraction
would turn an exponent `h - 4` into zero when \(h<4\), which would express the
wrong bound. The formal theorem covers every natural height, including zero,
without a hidden \(h\ge4\) premise.

## Analytical proof and comparison with the Lean statements

Since \(d>0\), division preserves both enclosure inequalities. Moreover,

\[
\frac Ud-\frac Ld=\frac{U-L}{d}\le\frac1{16}.
\]

These are `normalize_encloses`, `normalize_width`, and `normalize_width_le`.
Let \(l=L/d\), \(u=U/d\), and \(p=s/d\). On a yes instance,

\[
l\ge u-\frac1{16}\ge p-\frac1{16}
  \ge\frac23-\frac1{16}=\frac{29}{48}>\frac12.
\]

On a no instance,

\[
u\le l+\frac1{16}\le p+\frac1{16}
  \le\frac13+\frac1{16}=\frac{19}{48}<\frac12.
\]

The strict distance from either certified interval to the threshold is at least
\(5/48\). The corresponding Lean theorems are `lower_margin_of_yes` and
`upper_margin_of_no`. The Boolean theorems then transfer the real inequalities
back to the exact rational order used by `accepts`. The proof uses the existing
ordered-field arithmetic infrastructure and exact rational arithmetic tactics.

No probability-range premise \(0\le p\le1\) is necessary for these numerical
implications. Circuit semantics ordinarily supply that premise separately.

Two counterexamples explain the retained hypotheses. A zero-width interval
\([0,0]\) produces a false threshold answer when the actual probability is
\(2/3\); width alone cannot replace sound enclosure. Also, at height zero the
intended scalar width is \(1/16\), whereas natural exponentiation with exponent
`0 - 4` yields \(2^0=1\). The quotient normalization in this source avoids that
change of statement.

## Consumer and unresolved interfaces

The following declaration groups use the namespace stated above.

| Declarations | Scope |
| --- | --- |
| `RationalInterval`, `heightScale`, `heightScale_pos` | Exact endpoint data and positivity of the normalization. |
| `RationalInterval.Encloses`, `RationalInterval.width`, `RationalInterval.normalize`, `RationalInterval.accepts` | Enclosure, width, exact endpoint normalization, and executable threshold. |
| `RationalInterval.lower_le_upper`, `RationalInterval.normalize_lower`, `RationalInterval.normalize_upper` | Endpoint order and compatibility with real division. |
| `RationalInterval.normalize_encloses`, `RationalInterval.normalize_width`, `RationalInterval.normalize_width_le` | Complete scalar-to-probability interval normalization. |
| `RationalInterval.lower_margin_of_yes`, `RationalInterval.upper_margin_of_no` | Exact promised-case margins. |
| `RationalInterval.accepts_eq_true_of_yes`, `RationalInterval.accepts_eq_false_of_no`, `RationalInterval.accepts_iff_of_promise` | Conditional threshold correctness. |
| `RationalInterval.normalized_accepts_iff_of_promise` | Composed original-height numerical contract. |

The intended consumer supplies a source-bound scalar interval with the original
height and the two enclosure inequalities. These theorems then justify its final
threshold decision without changing the endpoint values or increasing the error
budget. They can therefore be used after any sound representation-selection or
residue algorithm that establishes the same input contract.

This file supplies none of the following:

| Interface | Required independent result |
| --- | --- |
| Source binding | The claimed scalar and height come from the fixed target source and its selected acceptance event. |
| Scalar semantics | The circuit acceptance probability equals `s / heightScale h`. |
| Interval construction | A deterministic procedure actually constructs the rational endpoints. |
| Certificate replay | An implemented verifier soundly checks the source binding, bounds, and complete residue. |
| Uniform coverage | Every required circuit succeeds under one representation-selection procedure. |
| Resource bound | Construction, all updates and conversions, verification, and readout obey one polynomial bound in an explicit machine model. |
| Analytic bridge | Any proposed Weil, Selmer, or Frobenius theorem supplies the above interfaces effectively. |

An arbitrary function assigning a natural-number cost to each circuit would not
establish the resource row. Likewise, packaging enclosure proofs into a record
would not establish an algorithm for finding those proofs. The readout theorem
must not be relabeled as a proof of `P = BQP` or as an implication from Weil
positivity alone.

## Validation scope

The source contains no `sorry`, added `axiom`, or `native_decide`. The following
statuses must be updated only from actual source-bound checks, independently of
the analytical proof above or finite numerical checks of a source implementation.

| Check | Status for the checked source |
| --- | --- |
| Lean parsing and elaboration | `PASS`: compiled with Lean `4.34.1` and the pinned mathlib revision; exit zero with no diagnostics. |
| Transitive axiom inspection | `PASS`: only `propext`, `Classical.choice`, and `Quot.sound` across the complete five-module namespace. |
| Fresh kernel check in a separate process | `PASS`: pinned Lean aggregate import with `--trust=0`, exit zero. This uses the same Lean implementation. |
| Hostile analytical and scope review | Completed by a separate reviewing agent: normalization, endpoint types, promise margins, low-height behavior, and the unproved source/cost interfaces were checked. This is not an independent source-compiler proof. |

The checked Lean source has SHA-256
`29a69762559becb726dae47d457742eb8309dbf87eca218a3f9594cdb6e47838`.
Earlier candidate attempts failed on rational-cast elaboration and on an absent
additional cached import. The final source corrects the cast proof using the
imported ring-homomorphism power lemma and does not use the additional import.
Those corrected candidate failures are distinct from the successful check of
the exact source identified here.
