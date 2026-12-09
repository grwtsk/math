# Scalar interval contracts and promised decision separation

Maintained source: [ScalarInterval.lean](ScalarInterval.lean).
Namespace: `GRWTSK.QuantumComputation.ScalarInterval`.
Local authorship: **grwtsk contributors**. OpenAI ChatGPT assisted mathematical derivation, Lean implementation, and audit. Project direction and human manuscript authorship: **R.A. Jacob Martone**.

## Mathematical consumer and exact scope

The consumer is the proposed all-circuit deterministic scalar supplier. This file formalizes the requested certificate interface, normalizes exact rational endpoints by the original source denominator, and proves the fixed-gap decision arithmetic. It also proves composition of supplied source-generation and evaluation cost bounds. It does not construct a supplier, verify an operational cost model, or define and identify the complexity classes `P` and `BQP`.

Primary project source: *Effective Weil comparison and controlled circuit profiles*, December 8, 2026, sections 1 and 7, Appendix B.1, and the explicit sufficient interval target in the project conversation. The proofs are local consequences of the given interval, promise, and cost inequalities. They are not an adaptation of an independently published `P=BQP` theorem, and no such theorem is claimed.

| Source identity | Value |
|---|---|
| Coordination | [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866) |
| Initial repository revision | `fee3cf9fe6867a99118549e114f5a0938c092404` |
| Full research packet SHA-256 | `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c` |
| Original constructive checkpoint SHA-256 | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` |
| Frozen exact source reference SHA-256 | `5c5729fc24782fe859894f292dacf3b46e68551b78ad66e57552f405310cfcc0` |
| Lean source SHA-256 | `9e39d233752da02228fdc67d85d102d4f4821c6bc121c6ba8f4b46eb5ba2fd7a` |
| Exact environment | Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` |

The frozen reference supplies project provenance for the scalar contract. Its implementation is not silently identified with any of the abstract procedure fields.

## Complete finite argument

An interval consists of two exact rational endpoints. `Contains I x` requires both inequalities `lower ≤ x ≤ upper`; in particular, any such containing interval has correctly ordered endpoints. `WidthAtMost` states the endpoint difference bound. These requirements are proved properties, not unchecked constructor flags.

For the original Hadamard count `h`, division by the positive rational `2^h` preserves both endpoint inequalities. A scalar width of at most `2^h/16` becomes a probability width of at most `1/16`. This works also at `h=0`; no subtraction on natural exponents is used to misinterpret `2^(h-4)`.

If a probability `p≥2/3` lies in an interval of width at most `1/16`, then

\[
L\ge p-1/16\ge29/48>1/2.
\]

For `p≤1/3`, the same containment and width bound give

\[
U\le p+1/16\le19/48<1/2.
\]

The actual Boolean decision function compares the rational lower endpoint with the rational `1/2`. Its correctness proof casts that exact comparison into the real inequalities; it does not request an exact-real comparison oracle.

`VerifierSoundness A` quantifies over **every** typed source, supplied interval, and supplied certificate accepted by the verifier. `SuccessfulProduction A` separately requires acceptance of the producer's output for every source. Their conjunction suffices for the interval correctness theorem. The fixed-polynomial component is separate:

\[
\exists K,a\in\mathbb N\ \forall C,\quad
T_{\mathrm{construction}}(C)+T_{\mathrm{verification}}(C,I_C,\pi_C)
+|\pi_C|\le a\bigl(N(C)+2\bigr)^K.
\]

Here the three costs and `N` are mathematical input functions. The theorem does not prove that they count actual bit operations or source bits. The exponents and coefficient are outside the universal source quantifier, as required by a uniform bound.

For a supplied input-to-source generator and an explicitly promised yes/no gap, `promised_language_decision` proves equivalence between the Boolean decision and language membership. Independently, suppose `N+2≤(length+2)^g`, source evaluation costs at most `a(N+2)^K`, and generation costs at most `c(length+2)^e`. The finite cost theorem proves

\[
T_{\mathrm{generation}}+T_{\mathrm{source}}
\le(c+a)(length+2)^{\max(e,gK)}.
\]

This is an explicit composition inequality. Additional compilation, rational normalization, decision, serialization, and verification costs must be included in an implementation's charged quantities or bounded separately before a machine-level conclusion.

## Individual declaration correspondence

All names have prefix `GRWTSK.QuantumComputation.ScalarInterval`. Generated structure projections belong to their indicated structure rows.

| Declaration | Kind | Source/consumer and retained hypotheses |
|---|---|---|
| `RationalInterval` | Structure | Exact rational lower and upper endpoints; validity is proved separately. |
| `Contains` | Definition | Both inequalities bounding the specified real scalar. |
| `WidthAtMost` | Definition | Complete endpoint difference bounded by the supplied real width. |
| `normalize` | Definition | Divide both rational endpoints by the original positive `2^h`. |
| `normalize_contains` | Theorem | Any containing interval remains containing after the common positive division. |
| `normalize_width` | Theorem | Scalar width `2^h*width` yields normalized width `width`. |
| `source_normalize` | Theorem | Original source scalar contract yields containment and probability width `1/16`. |
| `yes_lower` | Theorem | Containment, width `1/16`, and `p≥2/3` imply lower endpoint at least `29/48`. |
| `no_upper` | Theorem | Containment, width `1/16`, and `p≤1/3` imply upper endpoint at most `19/48`. |
| `decideInterval` | Definition | Executable exact rational comparison `1/2 < lower`. |
| `decideInterval_yes` | Theorem | The declared comparison returns true under the yes-side hypotheses. |
| `decideInterval_no` | Theorem | The same comparison returns false under the no-side hypotheses. |
| `ScalarProcedure` | Structure | Producer, verifier, and declared construction, verification, and certificate-size quantities. |
| `VerifierSoundness` | Definition | Every accepted supplied certificate entails the complete scalar containment and width contract. |
| `SuccessfulProduction` | Definition | The producer supplies an accepted interval/certificate for every typed source. |
| `totalDeclaredCost` | Definition | Sum of construction, verification on the produced data, and certificate length. |
| `FixedPolynomialCost` | Definition | One pair of fixed natural constants `K,a` bounds all declared source costs. |
| `UniversalIntervalContract` | Definition | Soundness, successful production, and the fixed polynomial, separately retained. |
| `certified_probability_interval` | Theorem | Soundness plus successful production give a valid normalized interval for each source. |
| `sourceDecision` | Definition | Produce the scalar interval, normalize by original `h`, and perform the rational comparison. |
| `promised_language_decision` | Theorem | Correctness for a supplied generator and language whose declared source probabilities satisfy the yes/no promise. |
| `generated_cost_bound` | Theorem | Supplied source-size, source-cost, and generation-cost inequalities imply the displayed composed polynomial. |

## Missing bridges and hypothesis discipline

The source quantity comes from [CircuitSource.lean](CircuitSource.lean); the finite Born-pairing result in [PathAmplitude.lean](PathAmplitude.lean) is a further source lemma. Refinement to an independently specified unitary circuit interpreter, faithful source parsing, and actual classical bit-operation accounting are still required for a standard machine-based language-class conclusion.

Neither an inhabitant of `ScalarProcedure` nor its cost fields establish executability or efficiency by themselves. The theorem deliberately does not existentially produce a procedure satisfying `UniversalIntervalContract`. A promised input family is not identified automatically with every uniform `BQP` circuit family. The circuit-generation theorem, finite-gate compilation construction and approximation error, measurement deferral, reversible classical controls, ancilla accounting, and the standard inclusion `P⊆BQP` remain outside this file.

This module concerns the fixed width `1/16`. It asserts no universal arbitrary-precision algorithm. The all-source interval contract is a sufficient proposed algorithmic target, not a definition equivalent to every formulation of `P=BQP`.

No result uses Weil positivity. A future theorem deriving this contract must name every additional analytic, algorithmic, and operational premise, including any unresolved source-comparison lemma. This file provides no proof of `H_Weil → P=BQP`.

## Verification scope

- Exact pinned targeted build: **PASS**, with no warnings emitted for this module.
- Transitive theorem-axiom audit of all 10 named theorems: **PASS**; every dependency set is contained in `propext`, `Classical.choice`, and `Quot.sound`. No new custom axiom, `sorryAx`, or native-decision trust extension occurs in those proofs.
- Separate fresh transitive kernel replay: **NOT_RUN** in this module-specific record; an aggregate check may be recorded separately.
- Internal AI-assisted semantic cross-review: **PERFORMED**, including universal verifier quantifiers, original denominator, fixed width, rational decision, and declared-cost limitations.
- Independent external verifier and independent external mathematical review: **NOT_RUN**.
- Executable universal supplier, faithful runtime refinement, and complexity-class equality: **NOT_FORMALIZED** or **UNPROVED**, as described above.

Finite implementation evidence from the preserved packet is a separate source of evidence. It is neither needed for these conditional algebraic proofs nor a substitute for constructing the universal supplier.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
