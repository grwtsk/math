# Conserved signed residue: mathematical provenance and scope

Authors: **grwtsk contributors**

## Maintained source and mathematical consumer

Maintained source: [Residue.lean](Residue.lean).

Namespace: `GRWTSK.SynchronizedSignedTransfer.Residue`.

The consumer is a signed-transfer algorithm which represents a mathematical
value as a resolved part plus a residual and must justify retirement, conversion
and final readout against an explicitly declared continuation family. The module
supplies the algebraic conservation law and the associated readout-error calculus.
It does not supply an algorithm for finding a small representation.

This is a local formalization of direct arguments recorded in the research
materials, not an adaptation of a published Lean proof. The motivating sources,
recovered from the project archive dated 2026-12-08, are:

| Source locator inside the archive | Exact source digest (SHA-256) | Correspondence |
| --- | --- | --- |
| `output/circle32_channel_research/conserved_residue_refinement_note.md` | `0fcbc8280e71159fc654566249cf249e3bf8250e1f7504717b3fca9550a581d1` | Current signed residue, exact resolution and future-family dependence. |
| `output/circle32_channel_research/circle32_error_theorem.md` | `ef1c3d68582955ee0c9c4c6e136c098ba74ab4a108b51b834c255e6fc81ecb64` | Amplification and fresh defect bookkeeping. |
| `output/channel_work_bound_research/source_residue_theorem.md`, Sections 2, 3 and 4 | `ef2dd9a779e1d2c7d31fdb9057a8c2f9a06bb0fb91d4df809edfebbdaa72e502` | Exact retirement for declared futures, one truncation defect and later transport. |

Recovered archive SHA-256:
`7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
These locators identify the original mathematical records; they are not claims
that the archive or its executable checks are maintained by this Lean module.

## Definitions and declaration inventory

All declarations below have the namespace prefix above.

| Declarations | Exact role |
| --- | --- |
| `FutureEquivalent`, `continuationKernel` | Equality under a set of additive real-valued readouts; subgroup of residuals invisible to that same set. |
| `futureEquivalent_iff_sub_mem`, `retire_iff` | Equality under every declared readout is equivalent to the difference, or the proposed retired residual, lying in the continuation kernel. |
| `ReadoutBound` | The current residual satisfies `abs (φ r) ≤ E` for every declared readout. |
| `TransferCompatible` | Every future readout pulls back into the preceding family under the exact additive transfer. |
| `TransferDominated` | Every future readout pulls back to a scalar multiple of a preceding readout, with an explicit bound on that scalar's absolute value. |
| `exact_transfer_resolution` | `A (x + r) = (A x + d) + (A r - d)`. |
| `transfer_futureEquivalent`, `transfer_readoutBound` | Pullback compatibility preserves future equivalence and the same current radius. |
| `TransferCompatible.dominated` | Compatibility gives domination with factor one. |
| `dominated_transfer_readoutBound` | Domination with factor `κ` changes a nonnegative current radius `E` to `κ * E`. |
| `zero_readoutBound`, `add_readoutBound` | Zero residual and the triangle rule for two contributions; probabilistic independence is not assumed. |
| `readout_error_bound`, `resolution_readout_bound` | Readout errors are bounded by the current residual, including a newly certified `r - d` after resolution. |
| `readout_interval`, `readout_interval_width` | The exact real readout lies in its symmetric interval; radius at most `1/32` gives width at most `1/16`. |
| `evolveResidual`, `errorBudget`, `errorBudget_nonneg` | Exact residual recurrence, explicit scalar budget recurrence and nonnegativity under nonnegative input bounds. |
| `evolveResidual_bound` | Every finite level is bounded with all transfer amplification and fresh defects included. |
| `errorBudget_unit`, `evolveResidual_compatible_bound` | Unit amplification gives the initial radius plus the finite sum of fresh defect radii. |
| `evolveResidual_no_fresh_error` | Exact compatible transport with no new defect preserves the initial certificate at every level. |

## Hypotheses and primary analytical argument

The represented spaces are arbitrary additive commutative groups. Each readout is
an additive homomorphism into the real numbers. Additivity is sufficient for these
conservation arguments; no dimension, basis, positivity or tensor structure is
assumed.

Let `F` be the actual declared family of readouts. Its continuation kernel is

\[
K_F=\{r:\varphi(r)=0\text{ for every }\varphi\in F\}.
\]

Additivity shows that this is a subgroup. Also
`φ (x - y) = φ x - φ y`, so equality of every future readout is equivalent to
membership of the difference in `K_F`. In particular, discarding a residual `r`
is exact for the family precisely when `r` is in this kernel.

For an additive transfer `A` and an exactly resolved contribution `d`,

\[
A(x+r)=(Ax+d)+(Ar-d).
\]

The two occurrences of `d` cancel. Hence transferring and resolving a pending
term is an exact change of representation; it creates no fresh numerical error.
A numerical approximation enters only when an actual contribution is omitted
and a suitable bound for its readout is separately established.

For nonamplifying transport, the precise sufficient hypothesis is

\[
\varphi\in F_{t+1}\Longrightarrow\varphi\circ A_t\in F_t.
\]

Applying the preceding readout certificate to this pullback proves the same
bound at the next level. The more general domination hypothesis supplies, for
each future `φ`, a preceding `ψ` and a real scalar `c` such that

\[
\varphi(A_t x)=c\psi(x),\qquad |c|\le\kappa_t.
\]

If `E ≥ 0` and `|ψ(r)| ≤ E`, then `|φ(A_t r)| ≤ κ_t E` by multiplication of
nonnegative inequalities. This explicit pullback decomposition is a structural
hypothesis on the transfer and readout family; it is not a restatement of the
desired residual bound.

For genuinely fresh defects `e_t`, the exact residual and the budget obey

\[
r_{t+1}=A_t r_t+e_t,\qquad
B_{t+1}=\kappa_t B_t+\eta_t,\qquad B_0=E_0.
\]

The triangle inequality, the domination theorem and induction prove
`ReadoutBound (F t) r_t B_t` at every finite `t`, provided the initial bound,
fresh-defect certificates and nonnegativity hypotheses hold. Analytically,
expanding this recursion gives

\[
B_n=E_0\prod_{j=0}^{n-1}\kappa_j+
\sum_{i=0}^{n-1}\eta_i\prod_{j=i+1}^{n-1}\kappa_j.
\]

The Lean declaration retains the equivalent recurrence; the displayed general
product expansion is explanatory and is not a separate formalized declaration.
When every factor is one, the Lean theorem proves the closed finite sum
`E₀ + ∑ i < n, η i`. With no fresh defects, the same one initial radius remains.
A better current certificate replaces the old certificate for that same
residual. It is not an additional error term.

Finally, additivity gives `φ x - φ xhat = φ r`. The two sides of the absolute
value inequality give the interval endpoints. Its width is `2 E`, so `E ≤ 1/32`
gives width at most `1/16`.

## Comparison, hostile checks and limitations

- A two-dimensional full quantum state and its acceptance probability are not
  additive in the same sense: pure-state acceptance is quadratic in amplitudes.
  To use this module for acceptance, a source-specific bridge must choose an
  additive representation such as density matrices or signed path pairs and
  prove that its selected functional is the intended probability.
- The declared family matters. A family containing only the current readout does
  not justify retirement for a later continuation that revisits an environment.
  The Lean theorem requires actual membership of every pulled-back future
  functional. Defining a large enough family does not prove it is computable.
- `ReadoutBound` is vacuous if the declared family is empty. It does not itself
  impose `0 ≤ E`. The amplification theorem explicitly requires a nonnegative
  radius, and final readout theorems explicitly require the chosen readout to
  belong to the family.
- If `A` doubles a real residual and the family contains the identity readout,
  keeping the previous radius without an amplification charge is unsound. The
  dominated theorem charges factor two; the nonamplifying compatibility
  hypothesis fails for that one-member family.
- Adding an additional fresh defect of radius `ε` at every level generally
  produces a growing bound. The no-fresh-error theorem explicitly has zero fresh
  defect; it cannot be used for repeated independent omissions. No probabilistic
  independence is needed for the triangle inequality.
- An exact pending signed residual may be large. The conservation identity alone
  is not a small-error certificate. Conversely a small current readout residual
  is not a bound on the complexity of representing it.
- The real-valued definitions are mathematical. Rational endpoints, effective
  approximation of real scalars, source-bound proof generation and verification
  costs need their own encodings and algorithms. This module claims none of
  those costs are polynomial.
- The source circuit grammar, original normalization exponent, selected-qubit
  acceptance observable, source binding, full matrix semantics, trace-distance
  contraction and primitive-gate readout preservation are not formalized here.
  Neither Weil positivity nor an implication to `P = BQP` is asserted.

The principal hostile check was independent review of the statements for hidden
amplification, double counting of a current radius, vacuous families and the
distinction between scalar algebra and circuit semantics. This is a second
analytical review, not an independent proof or a kernel audit.

## Verification status

Target dependencies: Lean `4.34.1`; mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`.

Checked Lean source SHA-256:
`ee9347abde5bfe5ae5b597dd4e1f8ee20a0326e3b9a60b7cfbeee2019fb3e267`.

| Evidence dimension | Status |
| --- | --- |
| Primary analytical argument | Complete for the explicit hypotheses above. |
| Independent hostile statement review | Completed; no missing amplification premise identified. |
| Lean elaboration and compilation | `PASS`: exact file compiled with `lake env lean -o ... Residue.lean`; exit status zero, no diagnostics. |
| Fresh kernel verification | `PASS`: aggregate import with pinned Lean `--trust=0`, exit zero. |
| Transitive axiom audit | `PASS`: every declaration in the five-module namespace audited; only `propext`, `Classical.choice`, and `Quot.sound` occurred. |
| Source-to-circuit semantic bridge | Not formalized. |
| Universal efficient representation selection | Not established. |

An initial source attempt failed on an outdated triangle-inequality identifier;
the maintained source uses the pinned dependency's `abs_add_le` and passed the
subsequent compilation. This resolved failure is not recorded as an unperformed
check.

Later verification must refer to the exact maintained source revision. Source
publication and the absence of textual proof holes do not by themselves establish
that the Lean source elaborates or that a physical source satisfies its hypotheses.
