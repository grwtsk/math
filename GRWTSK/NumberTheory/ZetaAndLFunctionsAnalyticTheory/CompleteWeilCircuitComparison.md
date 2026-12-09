# Complete Weil circuit comparison: formalization provenance

Local source attribution: **grwtsk contributors**. OpenAI ChatGPT assisted the
mathematical derivation, Lean implementation, and audit. This record concerns
the adjacent maintained Lean source; it does not promote the research program
to a proof of universal classical quantum simulation.

## Source identity and mathematical consumer

- Local module: `GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.CompleteWeilCircuitComparison`.
- Declaration namespace: `GRWTSK.NumberTheory.CompleteWeilCircuitComparison`.
- Project source: *Effective Weil comparison and controlled circuit profiles*,
  8 December 2026, Appendix A, sections 1–6, and the discussion of full-span
  comparison in section 8. The recovered source packet has SHA-256
  `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
- Earlier frozen constructive checkpoint: SHA-256
  `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
  These are provenance identifiers, not proofs or execution receipts.
- External source: Alain Connes and Caterina Consani, *Weil positivity and Trace
  formula, the archimedean place*, edition dated 4 July 2021, equations (1)–(3)
  and the explicitly restricted scope of Theorem 1.
  <https://alainconnes.org/wp-content/uploads/Selecta.pdf>
- Upstream formal source: mathlib commit
  `d13f23b723b8a846827a245b89c10fc7d3f11612`, in particular
  `NumberTheory/LSeries/RiemannZeta.lean`, `Analysis/Analytic/Order.lean`,
  `Algebra/Order/BigOperators/Ring/Finset.lean`,
  `NumberTheory/Harmonic/EulerMascheroni.lean`,
  `Analysis/Complex/ExponentialBounds.lean`, and `Analysis/Real/Pi/Bounds.lean`.
  <https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib>

The consumer is the circuit research program's source-comparison condition.
The module identifies the intended arithmetic objects, proves the support and
finite-coordinate steps, and makes the missing analytic and algorithmic inputs
visible in theorem types. It does not supply a polynomial-time source compiler.

## Exact definitions and safeguards

`Test` is literally the subtype of functions `ℝ → ℂ` which are infinitely
differentiable over `ℝ` and have compact support. Convolution uses Lebesgue
measure and the involution is `f*(t) = conjugate(f(-t))`. The transform has
the positive exponential convention `F(z) = ∫ f(t) exp(zt) dt`.

The actual entire completion is defined through mathlib's regularized
completion:

\[
\xi(s)=\frac{1+s(s-1)\Lambda_0(s)}2.
\]

This avoids defining the values at 0 and 1 by multiplying a pole's totalized
Lean value by zero. Both values are proved to equal `1/2`. Away from the poles,
the expression is proved equal to `s(s-1)Λ(s)/2`. The function is proved entire.

`ZetaZero` is the actual zero subtype of this entire function. Multiplicity is
`analyticOrderNatAt xi ρ`. Since this natural-valued operation has a default
value in inappropriate cases, `WeilAnalyticInput` explicitly requires finite
analytic order and positive multiplicity at every indexed zero.

The signed formula includes both pole contributions, all pairs `(p,m)` with
`p` prime and `m ≥ 1`, the constant `log(4π)+γ`, and the complete integral over
`t>0`. The prime weight is exactly `log(p) exp(-m log(p)/2)`. No zero-window
truncation, finite prime cutoff, or unrelated positive Hilbert pairing replaces
that form.

`WeilAnalyticInput` is an **unconstructed analytic interface**, not an axiom or
an existence theorem. Its fields require:

1. The stated integrability of convolution, transforms, squared norm, and the
   archimedean kernel.
2. The convolution-transform and autocorrelation-at-zero identities.
3. Summability of the actual complete prime-power terms.
4. Absolute summability and a `HasSum` witness for the actual multiplicity-weighted
   spectral terms, with a specified real value.
5. Equality of that value with the complete signed explicit formula.

Therefore the formal statement does not obtain positivity from the default
value of a nonsummable `tsum` or a nonintegrable integral. The additional
positivity proposition is exactly `HWeil A := ∀ f : Test, 0 ≤ A.value f`.
No declaration proves `HWeil A`, constructs `A`, or replaces it by a finite test.

## Declaration-by-declaration correspondence

Every declaration below has the namespace prefix
`GRWTSK.NumberTheory.CompleteWeilCircuitComparison.`. Names identify the exact
local declarations, not claims that the cited paper contains Lean code.

| Declaration | Source and argument | Retained hypotheses and result |
|---|---|---|
| `xi_zero` | Local regularization check using the displayed definition | Proves `xi 0 = 1/2`; no positivity assumption |
| `xi_one` | Same regularization check | Proves `xi 1 = 1/2`; no positivity assumption |
| `xi_eq_completed` | mathlib `completedRiemannZeta_eq`; field algebra | Requires `s ≠ 0` and `s ≠ 1`; does not extend a meromorphic formula across poles by totalization |
| `xi_differentiable` | mathlib `differentiable_completedZeta₀`, closure under polynomial arithmetic | Proves complex differentiability everywhere |
| `xi_analyticAt` | Existing differentiability-to-analyticity theorem over `ℂ` | Proves analyticity at each point |
| `zero_ne_zero` | `xi_zero` and the zero subtype | Excludes 0 from the actual zero index |
| `zero_ne_one` | `xi_one` and the zero subtype | Excludes 1 from the actual zero index |
| `normSq_nonneg` | Nonnegativity of the integral of a square | The integral is a definition; intended norm identification also requires the integrability field of `A` |
| `value_eq_spectral_sum` | `HasSum.tsum_eq` applied to the specified actual spectral terms | Requires `A`; convergence is not omitted |
| `value_unique` | Uniqueness of a `HasSum` value | Any two valid analytic input records give the same value for every test |
| `value_eq_signed_terms` | Real part of `A.explicit_formula` and `A.autocorrelation_zero` | Keeps the signs of every complete-form term |
| `autocorrelation_zero_outside_window` | Project Appendix A, support-difference observation; pointwise proof of vanishing integrand | Requires the actual test support in an interval of length `a` and `a < abs t`; no analytic interface or positivity assumption |
| `log_two_le_primeLogCoordinate` | Prime `p ≥ 2`, power `m ≥ 1`, and monotonicity of log | Gives the exact separation of nontrivial prime-power coordinates from zero |
| `primePowerTerm_zero_of_short_support` | Previous two declarations | Every prime-power term vanishes when the test support length is less than `log 2` |
| `primeSum_zero_of_short_support` | Infinite sum of the pointwise zero sequence | Proves vanishing of the full prime sum, not merely its initial segment |
| `shortWindow_coercivity` | Project Appendix A, Theorem 1; assembly by ordered-ring arithmetic | Requires `A` and `ShortWindowEstimates f a`; the remaining pole/interior/exterior estimates are explicit premises |
| `normSq_le_value_of_shortWindow` | Multiply the numerical coefficient bound by a nonnegative squared norm | Requires the concrete window estimates and `1 ≤ coercivityCoefficient a` |
| `one_le_coercivityCoefficient_small` | Exact logarithm identities, existing explicit log-two/pi/Euler bounds, monotonicity of exp | Proves the numerical coefficient bound at `a=1/128`; does not prove integral estimates |
| `normSq_le_value_small` | Previous two declarations | Unit coercivity at `1/128`, with `A` and the window estimates explicit |
| `finiteNormSq_nonneg` | Finite sum of squares | Applies to real finite vectors |
| `finite_readout_comparison` | mathlib `Finset.sum_mul_sq_le_sq_mul_sq` and an explicit lower comparison | Requires a map `J` into `Test` and the lower inequality for every finite vector; no construction of `J` is claimed |
| `finite_sum_comparison` | Previous declaration with the all-ones readout | Gives the explicit `Fintype.card` factor |
| `dimension_le_dual_constant` | Test the asserted readout inequality on the all-ones vector | Requires positive dimension, `K ≥ 0`, and the stated upper comparison; yields `D ≤ K Θ` |
| `dimension_div_le_dual_constant` | Divide by positive `Θ` | Yields `D/Θ ≤ K`; no inverse-matrix oracle or classical running-time lower bound |

The definitions `Test`, `additiveConvolution`, `involution`, `autocorrelation`,
`transform`, `autocorrelationTransform`, `xi`, `ZetaZero`, `zeroMultiplicity`,
`spectralTerm`, `PrimePower`, `primeLogCoordinate`, `primePowerWeight`,
`primePowerTerm`, `primeSum`, `polePair`, `archimedeanConstant`,
`archimedeanKernel`, `archimedeanIntegral`, `explicitFormula`, `normSq`,
`WeilAnalyticInput`, `HWeil`, `supportedInWindow`, `archimedeanInterior`,
`archimedeanExterior`, `exteriorLog`, `coercivityCoefficient`,
`ShortWindowEstimates`, `finiteNormSq`, and `finiteReadout` are the local
formalization interface. They are not additional proved existence statements.

## Primary argument and unresolved analytical work

If two nonzero factors occur in the autocorrelation integrand, their arguments
both lie in the support interval. Subtracting its endpoint inequalities gives
`|t| ≤ a`. Thus outside that difference interval the integrand is identically
zero. A prime-power coordinate is at least `log 2`, so every prime term is zero
on the stipulated short window. These two steps are proved directly in Lean.

The remaining analytic argument in the manuscript bounds the signed pole pair
below by `-2 a exp(a/2) q`, bounds the interior archimedean integral above by
`(a/2) exp(a/2) q`, and computes the exterior exactly as
`-q log(coth(a/2))`, where `q=‖f‖²`. `ShortWindowEstimates` retains all these
specific premises, the integral split, and the logarithmic lower estimate.
The algebraic assembly proves the coefficient

\[
\log(2/a)-(\log(4\pi)+\gamma)-\tfrac{5a}{2}e^{a/2}.
\]

The formal numerical bound at `1/128` uses `log 256 = 8 log 2`,
`log(4π) < 4 log 2`, `exp(1/256) < 2`, `log 2 > 2/3`, and
`γ < 2/3`. The pole/interior/exterior identities are not discharged by these
numerical facts. Their universal analytic construction, and construction of
`WeilAnalyticInput`, remain explicit formalization obligations.

The finite comparison is deliberately stated for real coordinate vectors.
It does not claim the manuscript's full complex Gram eigenvalue theorem has
been kernel-checked. It proves that a lower comparison gives the expected
finite Cauchy--Schwarz bound and that any upper comparison still forces a
dimension-dependent sum-readout constant. Thus spectral conditioning alone
does not establish efficient source conversion.

Not formalized here: the smooth bump's normalization/derivative estimates, the
all-dimensional logarithmic Gram upper bound, full Weil-criterion equivalence,
Conrey's simple-zero input, Jensen/Fourier uniqueness for strict definiteness,
termination/bit-cost of the general interval matrix search, or a geometric
realization of arbitrary quantum gates. None is introduced as a custom axiom.

## Evidence scope

The exact local toolchain is Lean `4.34.1`, with mathlib pinned as above.
Compilation, per-theorem transitive axiom reporting, and independent kernel
replay statuses are recorded below only after their actual execution.

- Source SHA-256:
  `d4808246bb1c04d56ce52c83f007d32f6b77953bf84f805d04310e6c8d576425`.
- Source compilation: **PASS**, exact pinned targeted `lake build`.
- Transitive axiom audit: **PASS** for all 24 named theorems; only
  `propext`, `Classical.choice`, and `Quot.sound` occur.
- Local-declaration kernel replay: **PASS**, `leanchecker` on the exact module
  relative to its imported environment.
- Empty-environment transitive kernel replay (`leanchecker --fresh`): **NOT_RUN**
  for this individual module; any later combined replay must identify its own
  exact aggregate source and evidence scope.
- Independent mathematical review: **NOT_RUN**.

Finite numerical Gram diagnostics in the source packet remain numerical
evidence. The packet's exact circuit checks are distinct from formal proofs of
these analytic definitions and inequalities. No universal source-comparison or
`HWeil ⇒ P=BQP` theorem is asserted by this module.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](../../QuantumTheory/QuantumComputation/WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
