# The centered Riemann Weil form and its RH criteria

Local attribution is grwtsk contributors. The source edition is R.A. Jacob Martone, *Weil positivity from signed transfer slices*, December 5, 2026, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The arithmetic normalization comes from Masatoshi Suzuki, *On the Hilbert space derived from the Weil distribution*, equation (3.3). The test space, original form and verification records are linked below. [Suzuki](https://www.cambridge.org/core/journals/canadian-journal-of-mathematics/article/on-the-hilbert-space-derived-from-the-weil-distribution/FD33EBD117A6B448053450DD8D62ADB6) · [Exact-source issue](https://github.com/grwtsk/math/issues/1864)

The root-build entry point imports the arithmetic, spectral, Sobolev, Gram, Schur and hat results together. The cross-environment Fourier comparison has its own build. [Native Lean entry point](WeilCenteredRHPaths.lean) · [Isolated comparison package](../../../docs/adaptations/environments/anthropic-math/zeta23-centered/README.md)

## The arithmetic and spectral evaluations

For a smooth compactly supported complex function on the real line put

\[
 F_f(s)=\int f(x)e^{(s-1/2)x}\,dx,\quad h_f(u)=\int\overline{f(x)}f(x+u)\,dx,
 \quad E(f)=\int|f|^2,\quad \Delta_f(u)=E(f(\cdot+u)-f).
\]

The conductor-one arithmetic form is

\[
 Q(f)=\int_0^\infty\frac{e^{-u/2}\Delta_f(u)}{1-e^{-2u}}\,du
 -(\gamma_E+\log(8\pi)+\pi/2)E(f)+2\Re(F_f(1)\overline{F_f(0)})
 -2\sum_{n\ge2}\frac{\Lambda(n)}{\sqrt n}\Re h_f(\log n).
\]

For support in \([-A,A]\), the prime sum agrees with the repository's `LowSchur.activePrimePowers A`. Every integer with nonzero von Mangoldt weight is counted up to the support cutoff. At a shift of exactly \(2A\), the two supports meet on a null set. The contact constant is the value of the native parity-zero gamma constant. For real odd tests the two exponential moments have opposite signs, so the pole term is \(-2|F_f(1)|^2\). [Definition and window identities](WeilCenteredArithmetic.lean)

The weights can also be read off from the local factor of the point over a finite field. There is one point over every extension, giving local factor \((1-p^{-s})^{-1}\). Its negative logarithmic derivative contributes \((\log p)p^{-rs}\) for each \(r\ge1\). At the center this recovers exactly \(\Lambda(p^r)/\sqrt{p^r}\). The degree-one traces of an elliptic curve belong to its own Euler factor. A circular, thermal, or physical realization must identify its test functions, signed mixed correlations, and discarded directions with this zeta observable. The repository's coherent translation readout already identifies the signed prime contribution on its window. [Coherent arithmetic readout](WeilCoherentWindowReadout.lean)

The conductor-one explicit formula identifies the complex embedding of \(Q(f)\) with the unordered sum of \(m_\rho F_f(\rho)\overline{F_f(1-\bar\rho)}\), weighted by the analytic orders of the actual zeta zeros. On the critical line each term is a nonnegative square. Conversely, a nontrivial off-line zero lies in the open strip. The native divisor count and compact odd isolation theorem supply a smooth real odd test with negative sum. Uniqueness of the sum gives a negative arithmetic value on that same test. These arguments prove \(Q\ge0\) on all such tests if and only if Mathlib's `RiemannHypothesis` holds. An application that assumes RH can obtain positivity immediately. [Native criterion](WeilCenteredCriterion.lean) · [Divisor witness](WeilPrimitiveCompactOddSpectralReturn.lean)

The RH atlas uses a sesquilinear form conjugate-linear in the first slot. Its diagonal is \(Q\), and its mixed entries are recoverable by complex polarization of \(Q\). The isolated Zeta23 arithmetic pairing uses the opposite slot convention. The comparison swaps the arguments, identifies the analytic multiplicities, and preserves the entire complex evaluation. It also identifies the literal real odd restriction. The root test class is \(C_c^\infty\), while the isolated Fourier criterion works on \(C_c^2\). [Atlas form](WeilCenteredHermitian.lean) · [Fourier comparison](WeilCenteredExplicitFormula.lean) · [Isolated build](../../../docs/adaptations/environments/anthropic-math/zeta23-centered/README.md)

## Which finite observations imply positivity

Set \(a_j=2j+1/2\). Expanding the geometric kernel on \(u>0\) and integrating each \(e^{-a_ju}\Delta_f(u)\) over the full half-line gives \(Q_M\) by keeping the first \(M\) integrals and every signed term. In the stable filter description \(z'_a+a z_a=f\), the Fourier multiplier of \(z'_a\) has squared modulus \(t^2/(a^2+t^2)\). Multiplication by \(2/a\) recovers the slice energy by Plancherel. A spatial cutoff would lose the nonzero disjoint-support energy \(2E(f)\) in every omitted lag. [Arithmetic transfer](WeilCenteredTransfer.lean)

Integration of the derivative along the shift and Cauchy–Schwarz give \(\Delta_f(u)\le u^2 E(f')\). Since \(\int_0^\infty u^2e^{-a u}du=2/a^3\), summing the majorants yields

\[
 0\le Q(f)-Q_M(f)\le \frac{8M+18}{(4M+1)^3}E(f')\le \frac{3}{8M^2}E(f')\quad(M\ge1).
\]

On the line an \(H^1\) test has a locally absolutely continuous representative with square-integrable derivative. The interval fundamental theorem applies also at a hat vertex through an integrated derivative. The coefficient is uniform on bounded derivative balls and applies to coherent complex sums with all interference terms. [Sobolev extension](WeilCenteredSobolevTransfer.lean) An upper endpoint below zero refutes global positivity. Conversely, RH is equivalent to asking that for each smooth test and each \(\delta>0\), some signed truncation exceed \(-\delta\). For the forward direction the truncations converge to the nonnegative diagonal. For the converse every truncation is bounded above by the full form. This allows tests with zero limiting margin. [Remainder proof](WeilTransferRemainder.lean) · [Exact transfer and height criteria](WeilCenteredRHPaths.lean)

On a fixed support window the bilinear form is bounded in \(H^1\). For the slices use polarized Cauchy–Schwarz and the derivative estimate. For primes use translation isometry in \(L^2\), and for poles use Cauchy–Schwarz against both exponential functions on the window. The same bounds hold uniformly after truncation. Cell averages of the derivative of an \(H^2\) test give the derivative of its nodal interpolant. Interval Poincaré and the zero endpoint errors give \(\|I_h f-f\|_{H^1}\le 2h\|f''\|_2\) when \(h\le1\). Applying the polarized continuity bound to the two terms in the diagonal difference gives the interpolation contribution in (4.4). On the finite hat span, expanding each integral of a product of finite sums gives a Hermitian matrix, with entries fixed by polarization. The Lean constructor exposes the finite coordinate identity and the interpolation estimate as inputs. Its transfer-tail charge, mesh schedule, lower-matrix test and limiting implication are formalized. [Dyadic hats](WeilCenteredHatHierarchy.lean) · [Window criteria](WeilCenteredWindowCriteria.lean)

In the Schur approach, a positive complementary block leaves an exceptional finite block coupled to it. An approximate solve \(X\) overestimates the exact Schur complement by \(R_X^* A_1^{-1} R_X\). For a certified complement floor \(\delta I\), observation error \(\eta\), and \(R_X^*R_X\preceq D\), the test is \(J-\eta I-\delta^{-1}D\succeq0\). Already in dimension two, \(K=0,B=1,A_1=1,X=0\) gives a zero trial value and exact Schur complement \(-1\). A family of successful, source-matched certificates on exhausting windows implies RH. The paper leaves these all-window certificates open. Likewise the forest route requires realization of the arithmetic diagonal by its kernel and certificates at every requested accuracy. [Positive complement and its Fourier hypotheses](WeilCenteredComplement.md) · [Residual-corrected Schur test](WeilCenteredWindowCriteria.lean) · [Gram and forest consumers](WeilCenteredGram.lean)

On a finite height range, a certified location error \(|\gamma_j-t_j|\le\delta_j\) changes the transform by at most \(\delta_j\int |x f(x)|\,dx\). Factoring a difference of squares and summing gives a total cost of \(2\|f\|_1\|xf\|_1\sum_j m_j\delta_j\). On \([-A,A]\), Cauchy–Schwarz bounds this by \(4A^2 E(f)\sum_jm_j\delta_j\). This estimate uses the complete signed height list and its original multiplicities when applied to a divisor head. The native omitted-height estimate uses a dyadic count with a strict height cutoff. The paper's (11.2)–(11.4) use a different count and put the boundary in the head. [Location error](WeilCenteredPhaseLocation.lean) · [Native height budget](WeilCenteredRHPaths.lean)

For a finite basis, enclose the row of centered transform evaluations at each midpoint by a Gaussian-rational row. If its Euclidean norm is at most \(R_j\) and the row error is at most \(e_j\), the change in any unit coefficient vector’s quadratic value is bounded by \(\sum_jm_j(2R_j+e_j)e_j\). This follows from Cauchy–Schwarz on the two rank-one terms in the difference. Forming the matrix as \(\widehat V^*\operatorname{diag}(m_j)\widehat V\) preserves exact positive semidefiniteness for every coefficient vector. To compare this matrix with the full arithmetic form under RH, add the omitted-height, location, and row-rounding budgets. [Exact Gram rounding](WeilCenteredGramRounding.lean)

## Reproduced scope

The short-window estimate has an analytic step before the scalar computation. At diameter \(D=3/10<\log 2\) all prime correlations vanish. Writing \(m=\int f\), the constant part of the pole kernel gives \(2|m|^2\). Its nonconstant part costs at most \((4\sinh(D/2)-2D)E(f)\) by the integral row bound. The disjoint-support tail is exact, and \(\int_0^D \Delta_f(u)du=2D E(f)-|m|^2\). Subtracting the constant kernel value \(k(D)<2\) leaves a nonnegative mean coefficient. On the band \(D/(j+1)<u<D/j\), translation by \(u\) decomposes the interval into chains of at most \(j+1\) points. The top eigenvalue of the symmetric path shift is \(\cos(\pi/(j+2))\). Applying that bound to each complex chain and integrating it on the first four bands gives equation (5.6). [Related all-shift chain argument](WeilFiniteChainPrimeBound.md)

For the hats, translation of one cubic autocorrelation determines the full Toeplitz matrix. Integrating its truncated cubic powers against each exponential includes every spatial lag, even beyond the support of the autocorrelation. The fixture adds the finite signed prime and pole contributions, subtracts the contact mass, and checks positivity by interval LDL and by outward rational leading principal minors. Both checks see the same analytic entries. The uniform H¹ estimate then transfers the lower matrix bound to the full form on all complex coefficients.

| Observation in the supplied edition | Exact reach |
|---|---|
| §5, four displacement bands | \(Q(f)\ge 10^{-2}E(f)\) for smooth complex tests on an interval of length at most \(3/10\). The fixture checks the numerical coefficient in the analytical estimate. |
| §6, five hats on \([-1,1]\) | The mass margin of \(10^{-5}\) on their span uses 1,024 rates and prime powers 2, 3, 4, 5 and 7. The mollifier budget yields half the margin for the specified smoothed family. |
| §7, zeros through height 50 | Indexed isolation plus counting exhausts ten positive zeros. The five-hat lower matrix dominates the Gram matrix of all twenty signed heights. |
| §8.1, radius \(1/4\) | The low-frequency leakage bound for 168 vanishing moments gives a unit lower floor on the complementary subspace. The exceptional block still enters the Schur test. |

The [finite verification fixture](../../../scripts/verify_centered_weil_certificates.py) reconstructs these inputs from the formulas. It uses python-flint 0.9.0 at 192 bits for analytic enclosures and exact rational interval arithmetic for finite algebra. It is a new calculation from the supplied edition. The fixture uses the supplied formulas without requiring the companion archive. The zero-count results are finite, and the published external verification of Alpöge's RH theorem uses a separate dependency environment. [Lean community statement](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/) · [MIT verification record](https://math.mit.edu/~drew/grh/)

The native entry point and its constituent modules compiled with Lean v4.34.1 and root Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Kernel replay against the imported environments passed. Across 88 audited native declarations and seven isolated Fourier-comparison theorems, the axiom lists contained only `propext`, `Classical.choice`, and `Quot.sound` or subsets thereof. The finite Arb calculations ran separately from Lean. Fresh kernel replay of the entire dependency closure and independent mathematical review are `NOT_RUN`. [Verification issue](https://github.com/grwtsk/math/issues/1864)

## Subsequent Schur exhaustion

The next manuscript gives an all-radius construction using a strict gap obtained from the external RH theorem. Whole-window certificates can be checked directly on the arithmetic side. The later source includes the arbitrary-radius search, finite residual matrices with active prime translations, and reproduced margins. [Schur construction, its dependency and executed windows](WeilCenteredSchurExhaustion.md)
