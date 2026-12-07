# A fixed lower deficit for the arithmetic Weil form suffices on cofinal windows

Local attribution is grwtsk contributors. Let \(Q\) be the conductor-one centered Weil form on \(C_c^\infty(\mathbb R;\mathbb C)\), \(E(f)=\int|f|^2\), and \(\mathcal D_A\) the tests supported in \([-A,A]\). Put
\[
 \lambda(A)=\inf_{0\ne f\in\mathcal D_A} Q(f)/E(f),\qquad
 d(A)=\max(0,-\lambda(A)),\qquad A>0 .
\]
The normalization is physical \(L^2\), the coefficient metric used by the corrected Schur matrices. The signed poles and finite prime translations on each window are bounded on that space, and the transfer part is nonnegative. Thus \(d(A)\) is finite and nondecreasing. The manuscript of R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §§3, 4 and 6, seeks strictly positive margins. The following weaker certificate target also returns to RH. The supplied edition has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Arithmetic diagonal](WeilCenteredArithmetic.lean) · [Whole-window Schur bound](WeilCenteredGalerkinSchur.lean)

**Fixed-deficit criterion.** RH is equivalent to the existence of a finite \(D\ge0\) and an unbounded set \(S\subset(0,\infty)\) such that
\[
                 Q(f)\ge-D E(f)\qquad(A\in S,\ f\in\mathcal D_A).             \tag{1}
\]
Under RH the native square-sum formula gives (1) with \(D=0\). In the reverse direction every compact support lies in a member of \(S\), so the same \(D\) works on the whole test space. The proof below excludes every off-line zero from that uniform lower bound. It uses the actual reflected explicit formula prior to zero exclusion. [Native unordered explicit formula and its RH specialization](WeilCenteredCriterion.lean) · [Hermitian polarization](WeilCenteredHermitian.lean)

## Translation detects an individual zero

Write \(z_\rho=\rho-1/2\) for each distinct nontrivial zeta zero, and \(m_\rho\) for its analytic multiplicity. Suppose there is a zero to the right of the line, and choose one with \(\delta=\Re z_\rho>0\). A zero to the left supplies one to the right by reflection. Choose a real even smooth probability density \(\phi\) supported in \([-a,a]\) so that \(\Phi(z_\rho)\ne0\), where \(\Phi(z)=\int\phi(u)e^{zu}\,du\). One may shrink any nonnegative even smooth unit-mass bump about zero until \(\sup_{|u|\le a}|e^{z_\rho u}-1|<1/2\). Alternatively, take the fixed bump in WFDG-1. Its transform is a normally convergent product of hyperbolic sinc factors, all of whose zeros are imaginary. This second choice detects every off-line zero simultaneously. [Fixed-bump construction, WFDG-1](WeilFixedBumpNegativeDepth.md)

Let \(T_b\phi(u)=\phi(u-b)\), let \(B\) be the polarized form, conjugate-linear in its first input, and set \(K(t)=B(\phi,T_t\phi)\), \(q=Q(\phi)\), \(e=E(\phi)>0\). The covariance of the transform, multiplicity symmetry under \(\rho\mapsto1-\bar\rho\), and the reality and evenness of \(\phi\) give
\[
 K(t)=\sum_{\rho}m_\rho\Phi(z_\rho)^2 e^{t z_\rho},\qquad
 B(T_b\phi,T_c\phi)=K(c-b).                                            \tag{2}
\]
Here \(\Phi(z_\rho)^2\) is the complex square. Conjugation symmetry makes \(K(t)\) real. Repeated integration by parts on the fixed bump gives arbitrary inverse powers of \(1+|\Im\rho|\), uniformly for \(|\Re z_\rho|\le1/2\). The classical zero count \(N(T)=O(T\log(T+2))\) makes the coefficients absolutely summable, including multiplicities. For \(\Re w>1/2\), termwise Laplace transformation is therefore valid and gives
\[
 \int_0^\infty e^{-wt}K(t)\,dt
       =\sum_{\rho}\frac{m_\rho\Phi(z_\rho)^2}{w-z_\rho}.               \tag{3}
\]
On any compact set avoiding the divisor, the denominators are bounded away from zero, and the series converges normally. The right side continues meromorphically with nonzero residue \(m_\rho\Phi(z_\rho)^2\) at the chosen zero. If \(|K(t)|=O(e^{\sigma t})\) for some \(0\le\sigma<\delta\), the integral is holomorphic on \(\Re w>\sigma\). Uniqueness of continuation on that half-plane with its discrete poles removed contradicts the residue. This proves unboundedness of \(e^{-\sigma t}|K(t)|\) arbitrarily far out, regardless of cancellation by the rest of the divisor. [WFDG-3, equation (13)](WeilFixedBumpNegativeDepth.md) · [Masatoshi Suzuki, *Weil’s quadratic form via the screw function*, v3, §1](https://arxiv.org/abs/2606.09096v3)

Under (1) the shifted Hermitian form \(B_D=B+D\langle\cdot,\cdot\rangle_2\) is positive semidefinite. Its Cauchy–Schwarz inequality applied to the translates gives
\[
 |B_D(\phi,T_t\phi)|\le q+De .
\]
For \(t>2a\) their physical inner product vanishes. Thus \(|K(t)|\le q+De\), contrary to (3) with \(\sigma=0\). This proves (1) implies RH.

## Growth of the negative physical edge

For \(t>2a\) the translates \(T_{-t/2}\phi,T_{t/2}\phi\) lie in \(\mathcal D_{a+t/2}\). Their energy Gram matrix is \(eI\) and their form matrix has diagonal \(q\) and off-diagonal \(K(t)\). Choosing the lower eigenvector gives
\[
 d(a+t/2)\ \ge\ (|K(t)|-q)_+/e.                                         \tag{4}
\]
In particular an off-line zero forces \(\lambda(A)\to-\infty\) by nesting. If \(\Theta=\sup_\rho |\Re z_\rho|\), then
\[
 \limsup_{A\to\infty}\frac{\log(1+d(A))}{2A}\ge\Theta.                    \tag{5}
\]
For every \(0\le\sigma<\Theta\), choose a zero with real displacement exceeding \(\sigma\) on the right. Equations (3) and (4) give unbounded \(e^{-2\sigma A}d(A)\) along a sequence. Under RH one has \(d(A)=0\). Consequently a subexponential bound on \(d(A)\) at **all** large radii also implies RH.

The earlier WFDG-3 establishes equality in (5) using \(\|f\|_2^2+\|f'\|_2^2\) as denominator. Its upper estimate integrates by parts in the test. The derivative cost can grow arbitrarily at fixed energy under modulation. In physical \(L^2\) a direct upper estimate is
\[
 d(A)\le |c_\Gamma|+2(\sinh A-A)
                 +2\sum_{n\le e^{2A}}\Lambda(n)/\sqrt n=O(e^A)
 \quad(A\ge1).
\]
Here \(c_\Gamma\) is the real contact coefficient. The pole loss is the exact negative eigenvalue in magnitude, and Chebyshev’s upper bound for \(\sum_{n\le X}\Lambda(n)\) gives the last estimate by partial summation. This puts the limsup in (5) between \(\Theta\) and \(1/2\). The following sufficient condition gives a matching physical upper bound for intermediate \(0<\Theta<1/2\). [Exact pole and prime bounds](WeilCenteredComplement.md) · [H¹ negative depth and its proof](WeilFixedBumpNegativeDepth.md)

**A physical upper bound from local concentration of the exceptional divisor.** Write \(\delta_\rho=\Re z_\rho\), \(\gamma_\rho=\Im z_\rho\). Suppose
\[
 U_2=\sup_{y\in\mathbb R}\sum_{|\gamma_\rho-y|\le1}m_\rho\,\delta_\rho^2<\infty .
\]
Then \(d(A)\ll U_2(1+A)^4 e^{2\Theta A}\), so the limsup in (5) equals \(\Theta\). This includes any finite exceptional divisor. To see the bound, put \(F(z)=\int f(x)e^{zx}dx\). The reflected factor at \(z_\rho=\delta+i\gamma\) uses \(-\delta+i\gamma\). The inequality \(-\Re(a\bar b)\le|a-b|^2/4\) and the fundamental theorem of calculus along this horizontal segment bound the negative of the real product by
\[
 \delta^2\max_{|u|\le |\delta|}|F'(u+i\gamma)|^2 .
\]
For each zero apply the area mean-value inequality for \(|F'|^2\) on the disk of radius \(r=(1+A)^{-1}\) centered at a maximizer. At any point \(u+iv\) the total weight \(m_\rho\delta_\rho^2\) of disks covering it is at most \(U_2\), because \(|\gamma_\rho-v|\le r\le1\). All disks lie in \(|u|\le\Theta+r\). Tonelli and Plancherel on each vertical line give
\[
 -Q(f)\le\frac{U_2}{\pi r^2}
       \int_{-\Theta-r}^{\Theta+r}\int_{\mathbb R}|F'(u+iv)|^2\,dv\,du
 \le \frac{4 U_2(\Theta+r)}{r^2} A^2 e^{2(\Theta+r)A}E(f).
\]
The derivative here inserts the spatial factor \(x\), bounded by \(A\) on the physical support. Since \(rA\le1\), this proves the claim. The usual unit-height zero count has upper bound of order \(\log(2+|y|)\); it supplies no such uniform control on the squared horizontal displacements by itself. This comparison isolates a sufficient extra input for the matching bound. [Native reflected pairing](WeilCenteredCriterion.lean)

## Sparse radii and actual zeta zero density

**Cofinal growth criterion.** For the physical negative depth of the actual Riemann divisor,
\[
       \liminf_{A\to\infty}\frac{\log(1+d(A))}{2A}\ \ge\ \Theta.          \tag{8}
\]
In particular, RH is equivalent to the existence of any sequence \(A_j\to\infty\) of whole-window floors \(-D_j\), \(D_j\ge0\), with \(\liminf_j\log(1+D_j)/(2A_j)=0\). More generally, those floors on any such sequence imply
\[
     |\Re\rho-1/2|\le \liminf_j\frac{\log(1+D_j)}{2A_j}
             \qquad\text{for every nontrivial }\rho.                         \tag{9}
\]
Arbitrarily large gaps between the radii are allowed. Equation (8) uses information about the actual divisor beyond local finiteness. The repository’s earlier short-window prime-ramp argument uses Ingham’s reciprocal-ordinate summability and positive two-atom convolution in a different observable. Here the even product is applied to the **physical test itself**, retaining nonzero energy and the same Weil pairing. [Prime-ramp argument, equations (2)–(3), source blob `4605b5bc0faa1bb87359980dcd14338a346ad639`](XiPrimeRampShortWindows.md) · [Local two-atom cancellation identity](XiPrimeRampShortWindows.lean)

Choose any particular zero \(z_*=d_*+i\gamma_*\), \(d_*>0\), \(\gamma_*>0\) in centered coordinates. Conjugation and reflection allow this choice for any attained absolute displacement. Ingham’s zero-density estimate for \(s=1/2+d_*\) gives \(N(s,T)\ll T^{3(1-s)/(2-s)}(\log T)^5\). The exponent is strictly less than one. Partial summation or dyadic summation gives
\[
  \sum_{\substack{z_j=d_j+i\gamma_j\ \mathrm{distinct}\\d_j>d_*,\ \gamma_j>0}}
       \gamma_j^{-1}<\infty .
\]
The contribution below any fixed height is finite, since the zeta divisor is locally finite and has no real zero in the open critical strip. Multiplicities can only increase the counting upper bound. [A. E. Ingham, *On the estimation of N(σ,T)*, 1940](https://doi.org/10.1093/qmath/os-11.1.201) · [Shashi Chourasiya and Aleksander Simonič, *An explicit form of Ingham’s zero density estimate*, v2, §§1–2.1](https://arxiv.org/html/2507.15184v2)

For each such \(j\) take \(a_j=\pi/(2\gamma_j)\) and the two probability measures on \(\{-a_j,a_j\}\) with Laplace transforms
\[
   L_{j,\pm}(z)=\frac{\cosh(a_j(z\mp d_j))}{\cosh(a_jd_j)} .
\]
The weights at \(a_j,-a_j\) are \(e^{\mp a_jd_j},e^{\pm a_jd_j}\) divided by \(2\cosh(a_jd_j)\). Convolution of the two measures is even, costs support radius \(2a_j\), and kills \(\pm d_j\pm i\gamma_j\). The infinite convolution is a probability measure on \([-2\sum a_j,2\sum a_j]\), obtained as the law of the absolutely bounded sum of independent variables from these measures. Its transform is the product of the \(L_{j,+}L_{j,-}\), by bounded convergence on this common support. On compact \(z\)-sets each factor pair equals \(1+O(a_j^2)\) as \(j\to\infty\), uniformly since \(d_j<1/2\). The product is nonzero at \(z_*\). Every individual zero of a factor has real part \(d_j\) or \(-d_j\), different from \(d_*\), and the sum of the absolute deviations of the tail factors from one converges. Extra zeros of the factors at odd harmonics cause no loss at the selected displacement.

Convolve this probability with the target-detecting even smooth bump used above. Denote the result by \(\psi\), its finite support radius by \(b\), its centered-variable Laplace transform by \(\Psi(z)=\int\psi(u)e^{zu}du\), and its two-translate interaction by \(K_\psi(t)\). It remains a real even smooth unit-mass compact test, has \(0<E(\psi)<\infty\), detects \(z_*\), and annihilates all actual zeros farther right than \(d_*\). The coefficients \(c_\rho=m_\rho\Psi(z_\rho)^2\) are absolutely summable by the same integration by parts and zero count as in (2). Therefore
\[
 e^{-d_*t}K_\psi(t)=P(t)+o(1),\qquad
 P(t)=\sum_{\Re z_\rho=d_*}c_\rho e^{i\gamma_\rho t}\qquad(t\to+\infty).
\]
Indeed each term from a strictly smaller real part tends to zero after this scaling, dominated in total by \(\sum |c_\rho|\). On the selected vertical line distinct zeros have distinct ordinates. The mean of \(P(t)e^{-i\gamma_*t}\) on \([0,X]\) tends to \(c_*\ne0\) by dominated convergence. Choose \(t_0\) with \(|P(t_0)|>0\).

There exist \(c>0\) and \(L<\infty\) such that every interval of length \(L\) contains a point \(t\) with \(|P(t)|\ge c\). To verify this directly, approximate \(P\) uniformly within \(|P(t_0)|/8\) by a finite exponential sum. The orbit of its finitely many phases has compact group closure. Choose an identity neighborhood small enough that multiplying by any of its elements changes the finite sum by less than \(|P(t_0)|/4\). Finitely many translates by orbit elements cover the closure, so, from every time \(s\), a time differing from \(s\) by one of finitely many fixed offsets returns all the phases to that neighborhood. Translating these returns by \(t_0\) proves the bounded-gap assertion.

For every sufficiently large \(A\), choose such a \(t\) in \([2(A-b)-L,2(A-b)]\). Then \(t>2b\), \(|K_\psi(t)|\ge (c/2)e^{d_*t}\), and both translated bumps fit in the requested window at that very radius. Inserting them into (4) gives \(d(A)\ge c_*'e^{2d_*A}\) for all sufficiently large \(A\), with constants depending on the selected zero and filter. Taking the supremum of the attained displacements proves (8), including when no rightmost zero exists. When \(\Theta=0\), (8) holds by nonnegativity of its left side. Because \(d(A_j)\le D_j\), (9) and the cofinal criterion follow immediately. The constructed filter uses the locations of hypothetical exceptional zeros in a contradiction argument. It is neither needed nor computed by the arithmetic verifier.

For arbitrary growing deficits \(D_j\) on radii \(A_j\uparrow\infty\), nesting gives \(d(A)\le D_{j+1}\) for \(A_j<A\le A_{j+1}\). Thus \(\log(1+D_{j+1})=o(A_j)\) suffices for RH. This includes bounded-ratio radii with \(\log(1+D_j)=o(A_j)\), and fixed deficits with arbitrarily sparse radii. Sparsity matters when the losses grow. For example, set \(A_1=2\), \(A_{j+1}=A_j^2\) and take a nondecreasing model function equal to \(e^{A_j}\) on \((A_j,A_{j+1}]\). The logarithm of its value is \(o(A_j)\) at the listed radii but is comparable to \(A\) just after them. This exhibits the limitation of nesting and (5) alone. The density and convolution argument is what upgrades the sampling statement for the actual zeta divisor.

## The signed arithmetic inequality needed by a Schur proof

Write \(C_f(u)=\int\overline{f(x)}f(x+u)\,dx\), \(P_0(f)=2\Re(F_f(1)\overline{F_f(0)})\), \(I_\Gamma(f)\) for the full nonnegative shift energy. With \(c_\Gamma=-(\gamma_E+\log(8\pi)+\pi/2)\), hypothesis (1) is exactly
\[
 2\sum_{2\le n<e^{2A}}\frac{\Lambda(n)}{\sqrt n}\Re C_f(\log n)
       \ \le\ (c_\Gamma+D) E(f)+P_0(f)+I_\Gamma(f)                        \tag{6}
\]
for all complex smooth tests on the stated cofinal windows. The touching endpoint has zero correlation. Replacing \(I_\Gamma\) by any proved lower truncation \(I_{\Gamma,M}\) on the right gives a sufficient stronger arithmetic inequality. The generator can seek a whole-window positive-semidefinite certificate for \(H_{A,M}+DI\). In the scalar gate of Martone (6.3)–(6.5), put \(\mu=-D\), certify \(d_0=\alpha-p-\eta+D>0\), and prove \(J-(\epsilon+\eta-D+p^2/d_0)G\succeq0\). The square-completion proof uses the positivity of \(d_0\) for this signed margin. This charges every coefficient vector, the prime mixed-block coupling and the complementary space. The [arithmetic search](../../../scripts/search_centered_weil_schur.py) accepts a fixed rational signed target through its `--floor` option. [Complete arithmetic window identity](WeilCenteredArithmetic.lean) · [Galerkin block estimates](WeilCenteredGalerkinSchur.lean) · [Manuscript comparison](WeilCenteredSchurExhaustion.md)

One consequence tests just the two separated translates above. With \(h=\phi*\phi\), \(M=\Phi(1/2)^2\), for \(t>2a\) one has
\[
 K(t)=M e^{t/2}-\sum_n\frac{\Lambda(n)}{\sqrt n}h(\log n-t)
       -\int h(v)\frac{e^{-5(t+v)/2}}{1-e^{-2(t+v)}}\,dv.                \tag{7}
\]
Support kills the contact and the negative-lag evaluations, and the leading \(e^{-(t+v)/2}\) part of the gamma kernel cancels the pole \(M e^{-t/2}\) exactly. The residual integral decays as \(O_\phi(e^{-5t/2})\) for large \(t\). Thus a fixed deficit forces a bounded **absolute** centered prime discrepancy for this bump on every sufficiently large translated window. Conversely a subexponential absolute bound on this discrepancy, for the WFDG-1 bump at all large \(t\), already gives RH by (3). Equation (6) requires control of arbitrary tests and retains their signed correlations. For that fixed probe, RH is therefore equivalent both to boundedness of the discrepancy and to its subexponential absolute growth at all large translations. [Exact arithmetic interaction, WFDG-2](WeilFixedBumpNegativeDepth.md)

The scalar prime ramp in the Rubinstein-directed *Alpöge–Claude proof of the Riemann hypothesis explained for the Riemann zeta function*, working draft 21 November 2026, §§I.1, II.4.3 and II.6.10, has a different positive-part kernel. Even with positive masses on prime-power sites, ramp order does not preserve the prime-correlation order in (6). For \(\mu_1=\delta_3\), \(\mu_2=(\delta_2+\delta_4)/2\), convexity gives \(\int(x-t)_+d\mu_1(t)\le\int(x-t)_+d\mu_2(t)\) for every \(x\). Choose \(f(u)=b(u)+b(u-\log3)\) with a nonzero real bump \(b\) supported in a sufficiently small neighborhood of zero. Then \(C_f(\log3)=E(b)>0\), while \(C_f(\log2)=C_f(\log4)=0\). The ordering reverses for \(\int\sqrt t\,\Re C_f(\log t)\,d\mu(t)\), exactly the functional corresponding to the source measure with masses \(\Lambda(n)/n\). The model weights exhibit the failed inference. The draft’s prime inequality (M) uses its theta and lattice inputs, and its final return uses Landau zero exclusion. An independent proof of (6) on cofinal windows remains an arithmetic premise. [Original pointwise arithmetic input and comparison with (M)](AlpogeWindowSourceTransport.md) · [Native one-sided window comparisons](XiAlpogeOrdinaryPrimeWindows.md)

The fixed-deficit equivalence, the weighted upper estimate and the lower growth bound at every sufficiently large radius have written analytical proofs. The [native translate module](WeilCenteredSchurTranslates.lean) supplies transform covariance, diagonal invariance, the cofinal-to-global floor and a uniform bound for the complex translated pairing at every displacement. The meromorphic pole exclusion, the Ingham-based selection of a compact test and the weighted-divisor upper estimate are analytical deductions. A second reading checked the density exponent, compact support of the infinite convolution, nonvanishing at the selected zero, bounded-gap recurrence and physical energy in (8)–(9). End-to-end Lean verification of (3)–(9) and independent external mathematical review are `NOT_RUN`. The argument for the reverse implication of (1) uses no external RH theorem.
