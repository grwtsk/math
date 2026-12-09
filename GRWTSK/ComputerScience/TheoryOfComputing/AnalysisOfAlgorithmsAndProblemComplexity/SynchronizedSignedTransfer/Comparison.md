# Exhausting comparisons for a fixed signed form

**Author:** grwtsk contributors.
**Origin:** local mathematical derivation from the project-g discussion.
**Consumer:** the proposed complete Weil/Frobenius comparison and the conversion of a certified quadratic residue estimate into a scalar readout bound.

## Source and exact declarations

The maintained source is [Comparison.lean](Comparison.lean). All declaration names below have prefix `GRWTSK.SynchronizedSignedTransfer.Comparison.`:

| Declaration | Mathematical role |
| --- | --- |
| `VanishesOnTail` | Nonnegativity and the explicit tail quantifiers for an error bound tending to zero. |
| `lower_bound_of_comparison` | Transfers a lower bound through an absolute comparison error. |
| `nonnegative_of_exhausting_comparison` | Positivity of one fixed target from exhausting windows and vanishing total comparison/Schur defect. |
| `nonnegative_of_nonnegative_models` | The special case of exactly nonnegative finite models. |
| `readout_bound_of_quadratic_certificate` | Converts a complete squared error certificate to an absolute readout bound. |

These are local consequences, not adaptations of a theorem attributed to an external paper. The discussion requested a comparison reproducing the **complete signed Weil form** and a corrected Schur inequality on exhausting support windows. The preceding continuation prompt has SHA-256 `467a95d2bf50a12589561aff2897622acfbdff30e75fc4c9ef8e9a962a1f89c5`. The accompanying constructive packet has SHA-256 `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`. Those digests identify the prior source artifacts; neither digest certifies their mathematics.

The inspected repository baseline was `fee3cf9fe6867a99118549e114f5a0938c092404`, with Lean `leanprover/lean4:v4.34.1` and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Publication and exact-source evidence are coordinated in [issue #1868](https://github.com/grwtsk/math/issues/1868). The definitions do not import an existing zeta, RH, or provider adaptation.

## Complete analytical proof

Let `W` be the fixed target, `M_n` a finite model, `e_n` its comparison radius, and `d_n` its certified negative defect. Whenever a test belongs to window `n`, suppose

\[
|W(f)-M_n(f)|\le e_n(f),\qquad M_n(f)\ge-d_n(f).
\]

The first inequality gives `W(f) >= M_n(f) - e_n(f)`. Substitution yields

\[
W(f)\ge -\bigl(e_n(f)+d_n(f)\bigr).
\]

Every fixed test must belong to all sufficiently late windows. The predicate `VanishesOnTail` requires a nonnegative sequence. For each positive epsilon the **sum** `e_n(f)+d_n(f)` must be at most epsilon at every sufficiently late index. Choose an index beyond both thresholds. If `W(f)<0`, set epsilon to `-W(f)/2`; the lower bound then gives `W(f)>=W(f)/2`, a contradiction. Thus `W(f)>=0` for every test in the stated type. Taking `d_n=0` proves the nonnegative-model corollary. The contradiction itself needs only the eventual upper bound; retaining nonnegativity makes the predicate describe actual convergence to zero rather than allowing arbitrary negative sequences.

For the readout theorem, the supplied inequalities give `r^2 <= epsilon^2`. With `epsilon>=0`, either `r>epsilon` or `r<-epsilon` would give `r^2>epsilon^2`. Therefore `|r|<=epsilon`. The Lean argument proves those two inequalities directly in the ordered field of real numbers.

An alternative hostile check uses the constant negative target `W=-1` and nonnegative models `M_n=0`. Their discrepancy is exactly one. They cannot satisfy the vanishing-radius premise, so positivity of the models cannot certify that target. Similarly, a test omitted from all sufficiently late windows has no coverage witness. These examples expose the two essential bridges without relying on implementation behavior.

## Retained hypotheses and boundaries

`Test` is explicit but abstract. Instantiating it for Weil positivity requires the exact admissible test class and the target normalization, including the gamma contribution, poles, and signed prime-power terms. The module supplies neither that definition nor an equality between an arithmetic source and a finite model. It also supplies no intrinsic Selmer/Frobenius spectral theorem, no corrected Schur estimate for such a model, and no effective modulus for the vanishing error.

The theorem is pointwise in each required test. It does not infer uniformity over an unbounded class from pointwise convergence. A computable application must separately construct window thresholds, comparison radii, and source-bound certificates at the necessary precision. A representation-dependent negative defect cannot be omitted from the total radius.

The quadratic readout lemma assumes the domination estimate and the complete numerical budget. It does not manufacture a readout representer, identify a physical heat energy with a Weil form, or bound the condition factor. Positivity alone gives none of those constructions.

## Verification disposition

Primary analytical derivation: complete for the displayed hypotheses. A separate reviewing agent checked the signed lower bound, exhaustion, quadratic implication, and missing source bridges. That review exposed the original one-sided error predicate; the maintained definition now explicitly requires nonnegativity. A distinct-source independent mathematical proof remains `NOT_RUN`. No novelty claim is made.

The exact checked source has SHA-256 `61deac7acb5f5671818321a74b465d75de6a7b4d227f456a8f29b4298ec4fc56`.

| Check | Outcome |
| --- | --- |
| Parsing, elaboration and compilation | `PASS`: pinned Lean and Mathlib, exit zero, no diagnostics. |
| Fresh kernel check | `PASS`: aggregate import with the pinned Lean `--trust=0`, exit zero. |
| Transitive axiom audit | `PASS`: all 226 declarations in the complete five-module namespace inspected; only `propext`, `Classical.choice`, and `Quot.sound` occurred. |
| Instantiation for the complete Weil form | `NOT_RUN`: the required source comparison and Schur suppliers are not formalized here. |

The kernel check uses the same Lean implementation in a fresh process, not an independent proof checker. An initial aggregate-audit harness had natural-number type inference and rational-reduction errors; its corrected version passed. Those harness failures did not concern the mathematical source declarations. Exact publication evidence is recorded in issue #1868.
