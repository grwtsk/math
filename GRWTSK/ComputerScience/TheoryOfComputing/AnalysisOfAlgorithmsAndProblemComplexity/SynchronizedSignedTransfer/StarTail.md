# Eighth-block scalar tail: mathematical provenance and scope

Authors: **grwtsk contributors**

## Maintained source and origin

Maintained source: [StarTail.lean](StarTail.lean).

Namespace: `GRWTSK.SynchronizedSignedTransfer.StarTail`.

This module formalizes the scalar arithmetic underlying the project's optional
one-time coherence truncation at the eighth completed interaction block. Its
consumer is a source-specific proof which separately establishes the exact
coherence recurrence and then needs an all-length scalar budget.

Primary local source: recovered project archive dated 2026-12-08,
`output/channel_work_bound_research/source_residue_theorem.md`, Sections 4 and 5,
especially equations (17) and (18).

Source SHA-256:
`ef2dd9a779e1d2c7d31fdb9057a8c2f9a06bb0fb91d4df809edfebbdaa72e502`.

Recovered archive SHA-256:
`7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.

This is a local direct formalization. It does not import a prior Lean proof and
does not claim a new published result. The archive locator is provenance for the
mathematical statement; the archived Python implementation is not a dependency
of the proof.

## Declaration inventory

All declarations have the namespace prefix above.

| Declaration | Statement |
| --- | --- |
| `abs_q_le_one` | `q² = 1/2` implies `abs q ≤ 1`, for either sign of `q`. |
| `eighth_power_half` | `q² = 1/2` implies exactly `q⁸ / 2 = 1/32`. |
| `abs_power_mul_le` | Repeated multiplication by a scalar with absolute value at most one cannot increase an existing scalar residual. |
| `tail_after_eight` | `abs (q^(8+n) / 2) ≤ 1/32` for every natural `n`. |
| `signedResidual` | Zero for `k < 8`; `q^k / 2` for `k ≥ 8`. |
| `signedResidual_succ` | The recurrence is transport by `q` plus exactly one injection `1/32`, at step eight. |
| `signedResidual_bound` | Every level of this scalar threshold policy has absolute residual at most `1/32`. |

## Primary analytical proof

The explicit hypothesis is `q ∈ ℝ` and `q² = 1/2`. It implies `abs q ≤ 1`.
Raising the equality to the fourth power gives

\[
\frac{q^8}{2}=\frac{(q^2)^4}{2}=\frac{1}{32}.
\]

Repeated multiplication by `q` does not increase absolute value. Therefore

\[
\left|\frac{q^{8+n}}2\right|
=|q^n|\left|\frac{q^8}2\right|
\le\frac1{32}
\quad(n\in\mathbb N).
\]

For the threshold policy let

\[
r_k=\begin{cases}0,&k<8,\\q^k/2,&k\ge8.\end{cases}
\]

If `k < 7`, both consecutive residuals vanish. If `k = 7`, the next residual is
exactly `1/32`. If `k ≥ 8`, the power law gives `r_(k+1) = q r_k`. These three
cases establish

\[
r_{k+1}=q r_k+\mathbf 1_{k+1=8}\frac1{32}.
\]

Thus a single omitted contribution is introduced at the threshold and transported
at every later block. Reinterpreting `1/32` as a fresh omission at every step is
not the recurrence proved here. The global bound follows from the zero case and
the shifted-power inequality.

## Source comparison and unresolved bridges

The motivating circuit is an explicitly addressed all-zero hub-and-leaf source
with initial Hadamards, one specified controlled phase interaction per fresh leaf,
and a final hub readout. Its original research derivation identifies the
conditional overlap with positive `q = 1/√2` and derives the hub coherence `q^k`.
This Lean module starts at the weaker algebraic hypothesis `q² = 1/2`; it does
not reproduce that circuit-to-coherence comparison. Allowing the negative root
does not affect the absolute-value result or the exact positive eighth power.

In particular:

- The index `k` counts completed blocks in the scalar model. The theorem does not
  by itself certify the intermediate primitive gates.
- A complete quantum-source proof must establish that the actual signed readout
  residual equals the displayed scalar, or is bounded by it. It must also prove
  that appending the same fresh state, unitary updates and verified partial trace
  preserve or contract the relevant trace-distance bound between boundaries.
- General controlled blocks with varying overlaps need their own product bound.
  The scalar equality assumed here cannot be transferred to arbitrary blocks.
- A continuation that readdresses an old environment can recover information
  unavailable in the reduced memory. This scalar theorem does not justify
  forgetting for that larger continuation family.
- The rational upper envelope `2^(-floor(k/2)-1)` used in the archived certificate
  implementation is not formalized here. The theorem proves the stronger exact
  scalar formula under its stated hypothesis, but supplies no rational encoder,
  integer parser, final source-bound certificate or algorithmic cost theorem.
- The finite archived numerical checks are separate implementation evidence.
  They are not substituted for the all-length proof and do not establish the
  missing circuit semantic bridge.

As a hostile check, consider injecting `1/32` at every step instead: its residual
after two injections is `(1 + q)/32`, exceeding `1/32` for positive `q`. The exact
indicator in `signedResidual_succ` excludes this incorrect repeated-error model.
Likewise, omitting the contraction hypothesis permits growing tails. These
checks use different examples to test the scope of the claim; they are not
independent formal proofs.

No universal circuit compression, Weil positivity theorem, physical
zero-temperature computation or conclusion `P = BQP` follows from this scalar
result alone.

## Verification status

Target dependencies: Lean `4.34.1`; mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`.

Checked Lean source SHA-256:
`6c4ead055f7cae7b160d74d4dcec87b3fc774937d7c588e700f9ccc2c4484a15`.

| Evidence dimension | Status |
| --- | --- |
| Primary analytical argument | Complete for `q² = 1/2`. |
| Independent hostile statement review | Completed; the single injection and completed-block scope are explicit. |
| Lean elaboration and compilation | `PASS`: exact file compiled with `lake env lean -o ... StarTail.lean`; exit status zero, no diagnostics. |
| Fresh kernel verification | `PASS`: aggregate import with pinned Lean `--trust=0`, exit zero. |
| Transitive axiom audit | `PASS`: every declaration in the five-module namespace audited; only `propext`, `Classical.choice`, and `Quot.sound` occurred. |
| Circuit-to-scalar comparison | Not formalized. |
| Intermediate primitive-gate semantics | Not formalized. |

An initial source attempt correctly rejected executable code generation for a
definition using real division. The maintained `signedResidual` is explicitly
`noncomputable`, as appropriate for its mathematical real-valued semantics, and
the revised file passed compilation. It is not a rational executable encoder.
This resolved failure is not recorded as an unperformed check.

Any later verification result must identify the exact maintained source. Neither
source publication nor the analytical proof establishes a Lean kernel result
without the corresponding check.
