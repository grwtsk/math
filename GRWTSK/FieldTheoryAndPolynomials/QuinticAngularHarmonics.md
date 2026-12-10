# Five-view quintic harmonic recovery

Local source attribution: grwtsk contributors.

## Mathematical consumer and source identity

The maintained source is `QuinticAngularHarmonics.lean`. Its namespace is
`GRWTSK.FieldTheoryAndPolynomials.QuinticAngularHarmonics`; every declaration
in the table below has this prefix. Its consumer is stable angular recovery
at the retained quintic fulcrum from [Math #1870](https://github.com/grwtsk/math/issues/1870).
The user requested a derivation and then its proof in `grwtsk/math`. The finite
harmonic calculation is the analytical derivation in that conversation; it is
not attributed to an unprovided paper or asserted as a novel Fourier theorem.

Baseline repository revision:
`c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8`.
Lean: `leanprover/lean4:v4.34.1`, release commit
`5045d0056413266e57c625dcd7c365b10e377c52`.
Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.

Primary source dependencies:

- [CenteredQuintic.lean](https://github.com/grwtsk/math/blob/c8ac12ac3c39d0ea71a65f9ffb44f4b5eb1c43d8/GRWTSK/FieldTheoryAndPolynomials/CenteredQuintic.lean),
  especially `Coefficients`, `value`, `centered_expansion`, and
  `centered_factor_of_root`. The local `centered_profile` proves the exact
  comparison with the original scalar evaluation rather than assuming it.
- Mathlib contributors,
  [RootsOfUnity/Complex.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/RingTheory/RootsOfUnity/Complex.lean):
  `Complex.isPrimitiveRoot_exp`, `IsPrimitiveRoot.norm'_eq_one`.
- Mathlib contributors,
  [RootsOfUnity/PrimitiveRoots.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/RingTheory/RootsOfUnity/PrimitiveRoots.lean):
  `IsPrimitiveRoot.pow_eq_one`, `pow_eq_one_iff_dvd`, and `ne_one`.
- Mathlib contributors,
  [Algebra/Field/GeomSum.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Field/GeomSum.lean):
  the finite geometric-series formula `geom_sum_eq`.
- Mathlib contributors,
  [Analysis/Complex/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Basic.lean):
  `Complex.inv_eq_conj` for unit complex directions. Finite sum norm bounds,
  field cancellation, and finite-index enumeration supply the remaining standard APIs.

## Complete primary analytical argument

Let `ω=exp(2πi/5)`. Mathlib's exponential root theorem supplies its exact
primitive-root property, and that property supplies `|ω|=1`. For any
nonnegative integer `n`, the five-term geometric sum of `ω^(nj)` is `5` when
`5` divides `n`, and zero otherwise. If the ratio is not one, its fifth power
is one and the geometric-series numerator vanishes. This proves the selector;
it is not an additional premise of the recovery theorem.

Write `F(w)=sum(i=0..4) c_i w^(i+1)`. The coefficient array is indexed by
`Fin 5`; index zero denotes the linear term, and index four denotes the fifth
power. Observe `Y_j=F(w ω^j)` at the five labelled relative rotations. The
channel of index `k` is

\[
H_k(Y)=\frac15\sum_{j=0}^4\omega^{(4-k)j}Y_j.
\]

Since `ω^5=1`, this weight is the usual `ω^(-(k+1)j)`. Substitution of `F`
and interchange of the two finite sums reduce every coefficient contribution
to the proved geometric selector. The five frequencies `1,2,3,4,5` have
distinct residues modulo five. Thus

\[
H_k(Y)=c_k w^{k+1}.
\]

`centeredCoefficients` records the five Taylor coefficients already displayed
by `CenteredQuintic`. Expanding by the binomial theorem proves
`profile c w = P(r+w)-P(r)`. Hence at a retained root these are the actual
original quintic readings. At an arbitrary center the extra constant occurs
only in index four, the average/DC channel. In particular the first channel
has no constant-term contamination even away from the exact root.

For arbitrary sample errors `e_j` with `|e_j|≤ε`, every complex weight has
norm one, so the triangle inequality gives `|H_k(e)|≤(5ε)/5=ε`. Linearity
then gives the difference-of-observations bound and its actual-quintic
specialization. The statement does not assume statistically independent
noise and does not claim a `1/sqrt(5)` deterministic noise reduction.

If the fifth coefficient is nonzero, equal observation arrays have equal
fifth powers. Any nonzero lower coefficient additionally yields equal powers
of degree `1`, `2`, `3`, or `4`. Degree one is immediate; the other cases use
the exact identities

\[
u=\frac{u^5}{(u^2)^2},\qquad
u=\frac{(u^3)^2}{u^5},\qquad
u=\frac{u^5}{u^4}.
\]

For nonzero `u` these are field cancellation. The zero case is checked
separately, using Lean's totalized division. On unit directions inverse
powers may equivalently be written using complex conjugation. These
identities give global injectivity on all complex displacements, and hence
on oriented unit directions scaled by any nonzero radius.

If every lower coefficient vanishes, the profile is `c_4 w^5`. Multiplying
the displacement by `ω` leaves every reading unchanged. The two unit
directions `1` and `ω` are distinct because `ω` is primitive. This supplies
an explicit counterexample to injectivity even after restricting to the
unit circle. Both directions of the injectivity criterion are therefore
proved, not merely a sufficient simple-root result.

## Comparison, hypotheses, and boundaries

The finite sum proof compares the actual sampled polynomial with its actual
Taylor coefficients. It does not replace the observation by a separately
assumed decoder. An independent algebraic check is to expand the five sums
and reduce powers using `ω^5=1` and `1+ω+ω²+ω³+ω⁴=0`; the same selectors
result. Exact symbolic calculations in the source conversation checked the
selector matrix, but these calculations are not a substitute for the Lean
proof here. The inverse identities also provide a distinct direct check of
the gcd/Bézout interpretation.

The source uses full complex readings, known rotation labels, and a fixed
common center. A complete degree-five profile is essential: an unmodelled
sixth-degree term would alias into the first channel. The pure-fifth-power
counterexample retains the center and radius exactly; its information loss
cannot be repaired by smoothing. Multiple roots alone do not imply that
counterexample, because another lower channel may remain nonzero.

This module proves exact extraction, deterministic channel error, and exact
identifiability. Normalizing a nonzero noisy channel and converting its
complex error into a wrapped angular bound are consumers in the angular
recovery modules. No continuity of a globally selected quintic root, radical
formula, Kakeya smoothing estimate, or optimality among all noisy decoders
is claimed here.

## Per-declaration correspondence

| Declaration | Exact role and proof source |
| --- | --- |
| `fifthRoot` | Explicit prescribed complex rotation. |
| `fifthRoot_isPrimitive` | Mathlib exponential primitive-root theorem at degree five. |
| `norm_fifthRoot` | Primitive-root complex norm theorem. |
| `profile` | Centered degree-five coefficient model. |
| `samples` | Five labelled rotations of one displacement. |
| `harmonic` | Degree-indexed inverse Fourier weight; fifth mode is DC. |
| `sum_power` | Geometric-series proof of frequency selection. |
| `orthogonality` | All 25 coefficient/channel selectors, from `sum_power`. |
| `harmonic_samples` | Finite-sum interchange and `orthogonality`. |
| `harmonic_sub` | Exact subtraction linearity. |
| `harmonic_add` | Exact addition linearity. |
| `harmonic_constant` | Constant-term contribution only to the DC channel. |
| `norm_harmonic_le` | Norm-one weights, triangle inequality, five-term average. |
| `norm_harmonic_sub_le` | Difference error bound from linearity and the norm estimate. |
| `harmonic_fifth` | Definition specialized to the unweighted average. |
| `centeredCoefficients` | Explicit coefficients of the original quintic translated by `r`. |
| `centered_profile` | Direct binomial expansion comparing the profile with actual evaluation. |
| `samples_eq_values` | Original-polynomial observations at a root. |
| `harmonic_values` | All five channels for the original polynomial at a root. |
| `harmonic_values_at_center` | Exact DC offset at an arbitrary center. |
| `first_harmonic_values` | First channel with no root premise and no constant contamination. |
| `fifth_harmonic_values` | Monic fifth displacement power at a retained root. |
| `harmonic_values_error` | Actual-quintic per-reading error transferred to each channel. |
| `recover_from_two_five` | Exact quotient identity from `5-2*2=1`, including zero case. |
| `recover_from_three_five` | Exact quotient identity from `2*3-5=1`, including zero case. |
| `recover_from_four_five` | Exact quotient identity from `5-4=1`, including zero case. |
| `unit_recover_two_five` | Second/fifth identity expressed with conjugation on the unit circle. |
| `unit_recover_three_five` | Third/fifth identity expressed with conjugation on the unit circle. |
| `unit_recover_four_five` | Fourth/fifth identity expressed with conjugation on the unit circle. |
| `eq_of_two_five` | Equal second/fifth powers imply equality. |
| `eq_of_three_five` | Equal third/fifth powers imply equality. |
| `eq_of_four_five` | Equal fourth/fifth powers imply equality. |
| `powers_eq_of_samples_eq` | Extract and cancel one nonzero coefficient. |
| `samples_injective_of_lower_mode` | Fifth channel plus one lower channel imply global injectivity. |
| `profile_of_lower_zero` | Exact pure-fifth-power specialization. |
| `samples_rotate_of_lower_zero` | Explicit fifth-turn observational symmetry. |
| `samples_injective_iff` | Exact nonzero-lower-mode criterion for global injectivity. |
| `scaled_samples_injOn_unit_iff` | Same necessary and sufficient criterion on oriented unit directions at nonzero radius. |

## Source-bound evidence

The file has **38 named declarations: five definitions and 33 theorems**.
Its SHA-256 is
`f0afb660d62f5194e29e63cde87f1c1f89073a679aecf86475a19397a6740dbd`.

- Direct elaboration of the exact source under Lean 4.34.1 with warnings
  treated as errors: **PASS**, exit zero, empty diagnostics.
- Earlier development attempts exposed changed finite-sum API names,
  reassociation issues, and conjugation notation mismatches. They were
  corrected without weakening any statement; they are not reported as
  unperformed checks.
- Fresh kernel replay and complete transitive axiom audit: **NOT_RUN in this
  module's authoring subtask**; the integrating task records any subsequent
  exact-source checks.
- Analytical argument and counterexample: **DOCUMENTED** above.
- Separate-agent analytical review of this exact source: **NOT_RUN in this
  module's authoring subtask**. Prior conversation review established the
  mathematical formulas but is not an independent check of this Lean file.
- Independent external kernel implementation and external peer review:
  **NOT_RUN**.

No `sorry`, `admit`, local axiom, or substitute hypothesis for an unfinished
Fourier proof is introduced. Operational logs and exploratory checks are not
maintained mathematical source.


## Completed integration verification

The authoring-stage statuses above are historical. The final integration checks
were performed with this exact source unchanged at SHA-256
`f0afb660d62f5194e29e63cde87f1c1f89073a679aecf86475a19397a6740dbd`.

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
