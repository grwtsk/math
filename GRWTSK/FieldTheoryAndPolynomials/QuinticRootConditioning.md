# Actual root separation and quintic angular conditioning

Local source attribution: grwtsk contributors.

## Mathematical consumer and provenance

The maintained source is `QuinticRootConditioning.lean`, in namespace
`GRWTSK.FieldTheoryAndPolynomials.QuinticRootConditioning`. The fully
qualified declarations in the table below use this prefix. Its consumer is
the stable angular-recovery development following
[Math #1870](https://github.com/grwtsk/math/issues/1870).

The conversation derived first-harmonic recovery with error controlled by
the actual gain `|P′(r)|`. It also derived a single-reading inverse on a disk
where the nonlinear remainder has Lipschitz constant below that gain. This
module supplies both quantitative hypotheses from separation of the actual
complex roots of the original quintic. It does not assume a factorization
or a derivative-product identity as an extra certificate.

Repository baseline:
`c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`.
Lean: `leanprover/lean4:v4.34.1`, release commit
`5045d0056413266e57c625dcd7c365b10e377c52`.
Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.

Primary source references:

- [CenteredQuintic.lean](https://github.com/grwtsk/math/blob/c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8/GRWTSK/FieldTheoryAndPolynomials/CenteredQuintic.lean):
  actual monic polynomial, scalar evaluation, `polynomial_monic`,
  `polynomial_natDegree`, and the original centered expansion.
- Local [QuinticAngularHarmonics.lean](QuinticAngularHarmonics.lean):
  `centeredCoefficients`, whose index zero is the gain used by the
  five-rotation decoder.
- Local [QuinticRadialRecovery.lean](QuinticRadialRecovery.lean):
  `linearCoefficient`, the three nonlinear Taylor coefficients,
  `centered_linear_split`, and `nonlinearBound`. The exact bridge
  `gain_eq_linearCoefficient` makes the conditioning result usable by the
  already proved radial inverse inequalities.
- Mathlib contributors,
  [Analysis/Complex/Polynomial/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Polynomial/Basic.lean):
  complex algebraic closure, ultimately from the fundamental theorem of
  algebra. No root existence premise replaces this established result.
- Mathlib contributors,
  [FieldTheory/IsAlgClosed/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/FieldTheory/IsAlgClosed/Basic.lean):
  `IsAlgClosed.splits`.
- Mathlib contributors,
  [Algebra/Polynomial/Splits.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Splits.lean):
  `Splits.natDegree_eq_card_roots`, `Splits.eval_root_derivative`, and
  `Splits.eval_eq_prod_roots_of_monic`. The derivative theorem retains all
  roots with their multiplicities, reducing the retained root's count by one.
- Mathlib contributors,
  [Algebra/Polynomial/Roots.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Roots.lean):
  `Polynomial.mem_roots`, identifying actual root membership.
- Mathlib contributors,
  [Data/Multiset/ZeroCons.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Multiset/ZeroCons.lean)
  and [Data/Multiset/AddSub.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Multiset/AddSub.lean):
  four-element representation, root erasure, membership, and cardinality.

The root-separation application and constants are local consequences of
these primary sources and the conversation's analytical derivation. No
prior-art novelty, unprovided paper provenance, or separate external proof
is asserted.

## Complete analytical argument

### 1. Identify the actual gain and remaining roots

Let `P` be the actual monic quintic represented by `CenteredQuintic`, and
let `r` satisfy its actual scalar equation `P(r)=0`. Define

\[
g=P'(r),\qquad S=P.\mathrm{roots}\setminus\{r\},
\]

where the removal is a **multiset erasure of one occurrence**. The source
defines `gain` from the first harmonic's centered coefficient and proves
that it is exactly the derivative evaluation. Thus the use of `P′(r)`
introduces no different or independently selected calibration object.

The polynomial is monic and has degree five. The fundamental theorem of
algebra supplies splitting over the complex numbers, hence five roots
counting multiplicities. The root equation puts `r` in that multiset;
erasing one occurrence leaves exactly four. Mathlib's derivative-at-a-root
formula then proves

\[
g=\prod_{z\in S}(r-z).
\]

Both the count and the product are conclusions about `P.roots`, not input
assumptions about a proposed list of four numbers.

### 2. Bound the gain from separation

If `Δ≥0` and `Δ≤|r-z|` for every remaining root, multiplication of the four
nonnegative inequalities gives

\[
\Delta^4\le |g|.
\]

The formal proof first establishes the corresponding multiset product
inequality by induction, using multiplicativity of the complex norm. It
then specializes to the proved cardinality four and actual derivative
product. Positive `Δ` also proves `g≠0`.

The direct separation hypothesis includes multiplicity. If the retained
root were repeated, it would still occur in `S`, producing a zero gap.
For the usual formulation that separates only *distinct* roots from `r`,
the source additionally assumes `g≠0`. It proves that this excludes any
remaining occurrence of `r`: such an occurrence would put a zero factor
in the derivative product. Thus the standard distinct-root hypothesis
correctly transfers to the four-factor multiset condition.

### 3. Compare the actual nonlinear coefficients

The four remaining roots can be represented as `z₁,z₂,z₃,z₄`. Put
`d_i=r-z_i`. Evaluating the actual split polynomial proves

\[
P(r+w)=w\prod_{i=1}^4(w+d_i).
\]

The source compares this with `centered_linear_split` on every complex
`w`, uses polynomial extensionality over the infinite field `ℂ`, and
compares coefficients. This yields exactly

\[
\begin{aligned}
g&=d_1d_2d_3d_4,\\
c_2&=d_1d_2d_3+d_1d_2d_4+d_1d_3d_4+d_2d_3d_4,\\
c_3&=d_1d_2+d_1d_3+d_1d_4+d_2d_3+d_2d_4+d_3d_4,\\
c_4&=d_1+d_2+d_3+d_4.
\end{aligned}
\]

These are the same `quadraticCoefficient`, `cubicCoefficient`, and
`quarticCoefficient` used by the local inverse, not new coefficient
variables supplied with assumed equations.

Write `A_i=|d_i|≥Δ≥0`. Each triple product, multiplied by `Δ`, is at most
the full product `A_1A_2A_3A_4`. Each pair product, multiplied by `Δ²`,
obeys the same bound; each individual factor multiplied by `Δ³` does as
well. There are respectively four, six, and four terms. The triangle
inequality therefore gives

\[
\boxed{
\Delta|c_2|\le4|g|,\qquad
\Delta^2|c_3|\le6|g|,\qquad
\Delta^3|c_4|\le4|g|.
}
\]

The real inequality `separated_symmetric_bounds` proves precisely this
elementary counting argument for arbitrary nonnegative separated factors.
The coefficient theorem supplies the actual complex terms to which it
is applied.

### 4. Certify the local radius

The local inverse uses the explicit nonlinear Lipschitz bound

\[
L_R=2|c_2|R+3|c_3|R^2+4|c_4|R^3+5R^4.
\]

Assume `Δ>0`, `0≤R≤Δ/20`, and the actual four-root separation. Combining
the preceding inequalities with `20R≤Δ` and its powers gives

\[
\begin{aligned}
2|c_2|R&\le\tfrac{2}{5}|g|,\\
3|c_3|R^2&\le\tfrac9{200}|g|,\\
4|c_4|R^3&\le\tfrac1{500}|g|,\\
5R^4&\le\tfrac1{32000}|g|.
\end{aligned}
\]

Their sum is

\[
\boxed{
L_R\le\frac{2861}{6400}|g|<\frac12|g|.
}
\]

The strict inequality uses `|g|>0`, proved from positive separation. The
result therefore supplies the required positive contraction margin for
the single-reading inverse. The exact fraction is proved by rational
arithmetic in Lean; it is not a floating-point estimate.

## Comparison and scope

There are two explicit mathematical comparisons. The derivative product
comes from evaluating the derivative of the actual split polynomial at
its retained root. Independently, expanding the centered four-factor
product identifies the same gain as the coefficient of `w`. The source
proves the coefficient comparison through polynomial extensionality and
coefficient evaluation. Both routes share the same actual polynomial and
the same fundamental-theorem-of-algebra premise; they are not claimed as
independent foundational proofs.

Multiplicity is retained throughout. The hypotheses do not silently
replace root separation by separation of a deduplicated set. The result
does not produce a numerical root-isolation algorithm or a coefficient-
independent positive separation constant. It consumes a certified lower
bound `Δ` for the specified retained root. All angular error consequences
also retain the nonzero displacement and noise-to-signal hypotheses of
their respective decoders.

The radius `Δ/20` is a sufficient explicit radius, not a claimed optimal
radius. The five-rotation Fourier recovery does not need this local-radius
restriction; this module's nonlinear margin is specifically for the
single-polynomial-reading inverse.

## Per-declaration correspondence

| Declaration | Exact contribution and proof mechanism |
| --- | --- |
| `gain` | The same first centered coefficient as the harmonic observation. |
| `gain_eq_derivative` | Formal differentiation of the original quintic and exact evaluation. |
| `gain_eq_linearCoefficient` | Exact agreement with the radial inverse coefficient. |
| `remainingRoots` | Actual root multiset with one retained-root occurrence erased. |
| `retained_mem_roots` | Actual root equation implies membership; monicity supplies nonzero polynomial. |
| `remainingRoots_card` | Complex splitting, exact degree five, and one-occurrence erasure give cardinality four. |
| `gain_eq_prod_remaining` | Mathlib's actual split-polynomial derivative-at-root theorem. |
| `norm_prod_sub_ge_pow` | Induction on the multiset and multiplicative complex norm. |
| `gain_norm_ge_separation` | Actual four-root separation gives `Δ⁴≤|gain|`. |
| `gain_ne_zero_of_separation` | Positive separation makes the gain nonzero. |
| `retained_not_mem_remaining` | A repeated retained root would force a zero derivative factor. |
| `gain_norm_ge_distinct_root_separation` | Standard distinct-root separation transferred under the explicit simplicity hypothesis. |
| `exists_four_remaining_roots` | Four actual remaining roots and their explicit gain product. |
| `value_eq_remaining_product` | Actual centered value factored using the remaining roots. |
| `coefficients_of_remaining_four` | Polynomial extensionality and coefficient comparison identify all nonlinear Taylor coefficients. |
| `separated_symmetric_bounds` | Nonnegative elementary symmetric inequalities with counts four, six, and four. |
| `coefficient_norm_bounds` | Triangle inequalities and the actual coefficient comparison give scaled gain bounds. |
| `nonlinearBound_le_of_radius` | Exact `2861/6400` sufficient-radius estimate from `R≤Δ/20`. |
| `nonlinearBound_lt_half_gain` | Positive gain upgrades the preceding bound to a strict half-gain margin. |

## Source-bound evidence

The file contains **19 named declarations: two definitions and 17 theorems**.
Its SHA-256 is
`6fcc3b0a3690fa657ce178d8490a5eaaa33bd1264bebc201f5f88b10dc85ae88`.

- Exact-source elaboration under the pinned Lean toolchain, with warnings
  treated as errors: **PASS**, exit zero, empty diagnostics.
- Development corrections: explicit coefficient simplification prevented
  premature expansion of constant polynomials; explicit norm-add arguments
  resolved two elaborator metavariables. These were actual initial failures,
  corrected without weakening any mathematical statement.
- Full transitive axiom audit and fresh kernel replay: **NOT_RUN in this
  module's authoring subtask**; any integrating execution is recorded at its
  actual exact-source revision.
- Primary analytical argument and comparison: **DOCUMENTED** above.
- Separate-agent analytical review of the exact source digest above:
  **PERFORMED**, with no mathematical correction required. The review checked
  actual-root multiplicities, coefficient comparison, symmetric inequalities,
  and the exact radius constant. This is internal AI-assisted review, not
  external peer review.
- Independent external kernel implementation and external peer review:
  **NOT_RUN**.

No `sorry`, `admit`, added axiom, assumed root factorization, or assumed
nonlinear bound is introduced. Operational logs and exploratory files remain
outside the maintained mathematical source.


## Completed integration verification

The authoring-stage statuses above are historical. The final integration checks
were performed with this exact source unchanged at SHA-256
`6fcc3b0a3690fa657ce178d8490a5eaaa33bd1264bebc201f5f88b10dc85ae88`.

- Combined build of `GRWTSK.FieldTheoryAndPolynomials.RetainedRootAngularRecovery`
  with `--wfail`: **PASS**, exit 0, 2967 build jobs.
- Fresh replay of that target and its full imported constant closure using
  `lake env leanchecker --fresh -v`: **PASS**, exit 0. This includes the present
  module and uses the pinned Lean kernel in a new empty kernel environment.
- Exact declaration/type and transitive axiom audit with `lean --trust=0
  -E warning`: **PASS**, exit 0. All 213 expected named declarations across the
  seven new modules were checked; reported axioms are empty or subsets of
  `propext`, `Classical.choice`, and `Quot.sound`. No `sorryAx` or added axiom
  was reported.
- Internal analytic comparison: **PERFORMED** as detailed in the
  [aggregate verification record](RetainedRootAngularRecovery.md).
- External peer review and an independent external kernel implementation:
  **NOT_RUN**.

The aggregate record contains exact commands, source inventory, and evidence
hashes. The publication commit, final paths, and readback receipt are recorded
in [issue #1883](https://github.com/grwtsk/math/issues/1883).
