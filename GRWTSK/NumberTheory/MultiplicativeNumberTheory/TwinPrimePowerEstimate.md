# Quantitative proper-prime-power correction for the shift-two source

Local authorship: grwtsk contributors. License: MIT. Mathlib results retain their upstream authorship and Apache-2.0 license.

## Source and mathematical purpose

This continuation supplies a quantitative estimate for the complete correction already defined in `TwinPrimePowerBoundary.lean`. It keeps the original translation by two, the original von Mangoldt values, and the original prime-only logarithmic sum. It also permits arbitrary subsets of the inclusive cutoff and arbitrary bounded complex weights, including arithmetic-progression masks and radial windows.

The baseline is `grwtsk/math` commit `15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`. The source route is [issue #260](https://github.com/grwtsk/math/issues/260), its [original formalization packet](https://github.com/grwtsk/math/issues/260#issuecomment-6322565987), and these exact baseline files:

| File | Git blob |
| --- | --- |
| `GRWTSK/Combinatorics/BoundedWitnesses.lean` | `d8454d25454b75ef012e7d3a5a596919c48d4f7c` |
| `GRWTSK/NumberTheory/MultiplicativeNumberTheory/ConfigurationCounts.lean` | `ce58a314fcc4fa5c535377fc419cea864dbdf7d1` |
| `GRWTSK/NumberTheory/MultiplicativeNumberTheory/TwinShiftTwoCRT.lean` | `5e8f34e0f1349a4bcb2819e038d3a7f8ec881e16` |
| `GRWTSK/NumberTheory/MultiplicativeNumberTheory/TwinMangoldtExpansion.lean` | `f0110f813dcce3db5f7f318c43ce7ce362e67e58` |
| `GRWTSK/NumberTheory/MultiplicativeNumberTheory/TwinPrimePowerBoundary.lean` | `396a82620f51fa01224985f13f6ef8299da632a1` |

The new result is an elementary transfer from the existing Chebyshev estimates. The signed divisor residual is a different arithmetic quantity and remains an input to the terminal consumer. In particular, it is not identified with the distinct-column, distinct-cofactor remainder \(\mathcal R\) in the supplied conversation reduction of Equation (38), nor with the integrated covariance requested as D17. The present result discharges the proper-prime-power correction in the repository's separate divisor-source route.

## Exact statements

For a natural number `X`, put `Y=X+2`. The inherited sources are

\[
C(X)=\sum_{1\le n\le X}\Lambda(n)\Lambda(n+2),
\qquad
P(X)=\sum_{\substack{1\le n\le X\\n,n+2\text{ prime}}}
\log n\log(n+2),
\]

and their complete difference is

\[
E(X)=C(X)-P(X)\ge0.
\]

The new pointwise source is

\[
\delta(n)=\Lambda(n)\Lambda(n+2)
-\mathbf1_{n,n+2\text{ prime}}\log n\log(n+2).
\]

The exact positive support is

\[
\mathcal P_X=\{1\le n\le X:
n\text{ and }n+2\text{ are prime powers, but are not both prime}\}.
\]

The source proves the exact finite identity and its first counting bound:

\[
E(X)=\sum_{n\in\mathcal P_X}\delta(n),
\qquad
0\le E(X)\le |\mathcal P_X|(\log Y)^2.
\]

The principal explicit result is

\[
\boxed{E(X)\le 2\log Y\,[\psi(Y)-\theta(Y)]
\le 4\sqrt Y\,(\log Y)^2.}
\]

All these statements include `X=0`; the original sums are empty in that case and the comparison cutoff remains positive.

For every finite set `s` contained in `{1,...,X}`, every complex-valued function `w`, and every real `W>=0` satisfying `|w(n)|<=W` on `s`, the literal weighted correction satisfies

\[
\begin{aligned}
E_{s,w}(X)
&=\sum_{n\in s}w(n)\delta(n)\\
&=\sum_{n\in s}w(n)\Lambda(n)\Lambda(n+2)
-\sum_{n\in s}w(n)\mathbf1_{n,n+2\text{ prime}}
\log n\log(n+2),
\end{aligned}
\]

and

\[
\boxed{|E_{s,w}(X)|\le W E(X)
\le4W\sqrt{X+2}\,[\log(X+2)]^2.}
\]

The same explicit constant therefore works for every modulus and residue class after taking

\[
s=\{1\le n\le X:n\equiv a\pmod q\}.
\]

The Lean progression theorem allows every natural `q`. The usual arithmetic-progression interpretation uses `q>=1`; the `q=0` congruence is equality and the same finite-mask estimate still applies. Uniformity means that the displayed bound does not depend on `q` or `a`. It does not assert an additional factor `1/q`.

For a radial window one may retain

\[
w(n)=\Phi\!\left(\frac{n-R}{H}\right),\qquad H>0,
\]

with any complex-valued `Phi` satisfying `|Phi(t)|<=W` on the sampled arguments. The weighted progression theorem then applies with exactly that weight. Smoothness and derivatives are unnecessary for this particular correction estimate. The window is never replaced by its unweighted value; only its stated supremum bound is used to estimate the error.

Finally, Mathlib's stronger elementary estimate supplies one constant independent of all the parameters:

\[
\exists C\ge0\ \forall X,s,w,W,\qquad
|E_{s,w}(X)|\le C W\sqrt{X+2}\log(X+2),
\]

under the same finite-mask and weight hypotheses. This is the explicit quantified meaning of the `O(W sqrt(X) log(X))` statement here. The theorem gives an existential uniform constant rather than advertising an unevaluated numerical value as explicit.

## Complete ordinary proof

The von Mangoldt function is nonnegative and is positive exactly on prime powers. On a prime `p`, it is `log p`. Consequently the prime-only weight is nonnegative and at most the Mangoldt product. This proves `delta(n)>=0`.

If both integers are prime, the two terms defining `delta(n)` agree and its value is zero. Otherwise the prime-only term vanishes and `delta(n)` equals the Mangoldt product. It is then strictly positive exactly when both integers are prime powers. This proves the exact support characterization and the equality obtained by restricting the finite sum to `P_X`.

For `1<=n<=X`, both inputs `n` and `n+2` lie between `1` and `Y`. The elementary inequality `Lambda(m)<=log m`, followed by monotonicity of the logarithm, gives

\[
0\le\Lambda(n),\Lambda(n+2)\le\log Y.
\]

Dropping the nonnegative prime-only term gives `delta(n)<=log(Y)^2`. Summing over the exact support gives the cardinality estimate.

To improve that estimate, define the original nonprime Mangoldt mass

\[
B(m)=\mathbf1_{m\text{ not prime}}\Lambda(m).
\]

For each `n` in the cutoff,

\[
\delta(n)\le\log Y\,[B(n)+B(n+2)].
\]

When both integers are prime both sides vanish. If only one is nonprime, the other Mangoldt factor is at most `log Y`, proving the inequality. If both are nonprime, the same comparison with either factor proves an even smaller bound and hence the displayed bound.

Both sums of `B` arising here are at most the entire nonprime mass through `Y`. For the first sum this follows from inclusion of the interval. For the shifted sum use the injective map `n -> n+2`; it maps the original interval into `{1,...,Y}`. Every omitted summand is nonnegative. Thus

\[
E(X)\le2\log Y\sum_{1\le m\le Y}B(m).
\]

The latter sum is exactly `psi(Y)-theta(Y)`: subtracting the prime logarithmic mass removes precisely the prime terms from the complete Mangoldt sum. Mathlib proves this identity and the elementary Chebyshev inequality

\[
\psi(Y)-\theta(Y)\le2\sqrt Y\log Y\qquad(Y\ge1).
\]

Substitution proves the displayed `4 sqrt(Y) log(Y)^2` estimate. The stronger supplied estimate `psi(Y)-theta(Y)<=C_0 sqrt(Y)` gives the existential `C sqrt(Y) log(Y)` estimate, choosing `C=max(2 C_0,0)`.

For the weighted result, the triangle inequality, nonnegativity of the correction summands, the weight bound, and the inclusion of `s` give

\[
\left|\sum_{n\in s}w(n)\delta(n)\right|
\le\sum_{n\in s}|w(n)|\delta(n)
\le W\sum_{n\in s}\delta(n)
\le W E(X).
\]

This proves the uniform weighted result without removing its original progression or window from its definition.

## Connection to the existing terminal consumer

The repository's exact divisor decomposition is

\[
C(X)=S(D,X)+R(D,X),
\]

where `S` is `twinSmallDivisorSource` and `R` is `twinSignedDivisorResidual`. If the separately supplied arithmetic bounds are

\[
A\le S(D,X),\qquad |R(D,X)|\le B,
\]

this module proves the quantitative prime-only lower bound

\[
\boxed{P(X)\ge A-B-4\sqrt{X+2}[\log(X+2)]^2.}
\]

In particular,

\[
B+4\sqrt{X+2}[\log(X+2)]^2<A
\quad\Longrightarrow\quad\operatorname{twinCount}(X)>0.
\]

The last result directly invokes the existing consumer `twinCount_pos_of_divisor_residual_bounds` and supplies its previously separate proper-prime-power bound. It still requires the lower bound for the local divisor source and the signed residual estimate. Positivity at one cutoff gives a bounded witness. A lower bound for `P(X)` that grows without bound would imply infinitely many distinct prime pairs because any finite collection has a fixed finite total logarithmic weight. No such growing arithmetic lower bound is proved in this module.

## Declaration correspondence

All 25 explicit declarations are in namespace `GRWTSK.NumberTheory.Primes.TwinPrimePowerEstimate`: six definitions and nineteen theorems.

| Declarations | Mathematical role |
| --- | --- |
| `correctionTerm`, `correctionSupport`, `nonprimeMangoldt` | Literal summand, its exact positive support, and retained nonprime Mangoldt mass. |
| `correctionTerm_nonneg`, `correctionTerm_pos_iff`, `correction_eq_sum_support` | Nonnegativity and exact finite support identity. |
| `mangoldt_le_log_cutoff`, `correctionTerm_le_log_sq`, `correction_le_support_card` | Pointwise log bound and exact-support cardinality bound. |
| `nonprimeMangoldt_nonneg`, `sum_nonprimeMangoldt_eq` | Nonnegative arithmetic source and its identity with `psi-theta`. |
| `correctionTerm_le_nonprime_mass`, `correction_le_chebyshev`, `correction_le_sqrt_log_sq` | The substantive quantitative comparison and its explicit constant. |
| `weightedCorrection`, `weightedCorrection_eq_source`, `weightedCorrection_le_total`, `weightedCorrection_le_sqrt_log_sq` | Complex window and arbitrary finite-mask preservation, with uniform error. |
| `progressionCutoff`, `weightedProgressionCorrection`, `weightedProgressionCorrection_le_sqrt_log_sq` | Literal arithmetic-progression specialization. |
| `exists_correction_sqrt_log_bound`, `exists_uniform_weighted_sqrt_log_bound` | One uniform square-root/logarithm constant, using the stronger upstream estimate. |
| `primeLogCorrelation_lower_of_divisor_residual` | Quantitative lower bound for the actual prime-only correlation. |
| `twinCount_pos_of_divisor_residual_with_prime_power_budget` | Existing terminal consumer with its prime-power correction premise discharged. |

## Upstream attribution and verification status

Pinned Lean: `leanprover/lean4:v4.34.1`. Pinned Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.

The main upstream suppliers are:

- [Mathlib `ArithmeticFunction/VonMangoldt.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/ArithmeticFunction/VonMangoldt.lean), blob `f0587555fbb762fc7283a1c22c7f1be07350c589`: `vonMangoldt_nonneg`, `vonMangoldt_pos_iff`, `vonMangoldt_apply_prime`, and `vonMangoldt_le_log`. Original file author: Bhavik Mehta.
- [Mathlib `NumberTheory/Chebyshev.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/Chebyshev.lean), blob `0c70e9d4de7e8d454df1a5840334ef3e0dcbf777`: `psi_sub_theta_eq_sum_not_prime`, `psi_sub_theta_le`, and `psi_sub_theta_le_mul_sqrt`. File authors: Alastair Irving, Terry Tao, Ruben Van de Velde; the file also credits the PrimeNumberTheoremAnd project for upstreamed parts. The stronger bound uses its Costa-Pereira inequalities.

Private verification on 2026-12-10 UTC:

| Check | Observed result |
| --- | --- |
| Exact dependency byte identity | All five copied repository source files matched their baseline Git blobs. |
| Dependency elaboration | All five exact source files compiled successfully. The two original Mangoldt/boundary modules emitted their existing `if_pos` / `if_neg` deprecation warnings; no dependency source was changed. |
| New module elaboration | **PASS**, exit code 0, using `lean -DwarningAsError=true`; empty diagnostic log. |
| New source SHA-256 | `6e4e97735fa3d5e31ba1e5946e838c03becad4fd09284334ace6861991ab6571`. |
| New source Git blob | `a3ada0dbbc2af594eac173dab2a75a74d4d3c0bb`. |
| Transitive axiom audit | **PASS** for all 86 public theorems in the five-module continuation, including all 19 in this source. Only `propext`, `Quot.sound` and `Classical.choice` were reported; no theorem was missing. |
| Fresh kernel replay | **PASS**, exit 0, for `leanchecker --fresh --verbose ArithmeticContinuationCheck`, in 558.860673449 seconds. |
| Replay closure | 5,097 imported modules, 20,328 object files and 4,150,812,432 bytes; source and object hashes unchanged across the replay. |
| Separate-agent analytical review | Completed for the exact correction support, constants, arbitrary weights and retained terminal hypotheses. |
| Source rebuild of imported cache, external human review and repository-wide build | **NOT_RUN**. |

The source-bound evidence records bind the source hashes, complete command arguments, toolchain and import paths, exit codes, and log hashes. The successful new-module log is empty. The audit log SHA-256 is `9c0be226465f93cfc44718ecc681a6c3bdb7b74c53ef5d702437f8cf5c813f3e`, and the fresh-replay log SHA-256 is `2ad730eb05e5e11660b708b01fe0bf50d8fe886bb1df3bb660288e3183198557`. The fresh process uses the same Lean kernel; it is not an independent checker implementation. Publication and readback are recorded in [issue #1874](https://github.com/grwtsk/math/issues/1874). This note distinguishes analytic comparison, elaboration, fresh replay and transitive-axiom evidence; it does not treat finite numerical examples as mathematical proof.
