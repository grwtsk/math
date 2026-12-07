# A positive local prime kernel for the principal ramp

grwtsk contributors

Write \(x=e^t\), \(R(t)=e^{-t/2}G(e^t)\), where
\[
 G(x)=\sum_{j\le x}\Lambda(j)(x/j-1)-x\log x+(1+\gamma_E)x.
\]
Let \(H=3\cdot10^{12}\), \(a=3/H=10^{-12}\), \(k=a\coth(a/2)-2\). There are explicit even continuous functions \(0\le K_n\le1\), supported in \([-na,na]\), for which, with \(n=\lceil t/2\rceil\), every fixed \(A>0\) gives
\[
 R(t)=n k\sqrt{x}-2-
       \sum_{|\log p-t|\le na}\frac{\log p}{\sqrt p}\,K_n(\log p-t)
       +O_A(t^{-A})\qquad(t\longrightarrow\infty).                    \tag{1}
\]
The sum is over ordinary primes. Its endpoints lie within
\([e^{-a}x^{1-5\cdot10^{-13}},\,e^ax^{1+5\cdot10^{-13}}]\); in particular it can use primes above \(x\). The finite verified height fixes the width. The estimates hold for every sufficiently large real \(t\), including changes of \(n\). The same kernels give \(2P_+(v)/v<0.01\) for \(12.5\le v\le66.5\), where \(P_+(v)=\int_v^{3v/2}(R(t))_+\,dt\).

## Exact localized identity

Put \(m=\sinh(a/2)/(a/2)\), let \(\mu\) have constant density \(1/(2am)\) on \([-a,a]\), and set \(\nu_n=\mu^{*n}\) for each positive integer \(n\). The mass of \(\mu\) is \(1/m<1\). Its bilateral Laplace transform \(M(z)=\sinh(az)/(azm)\) satisfies \(M(1/2)=M(-1/2)=1\). For \(g(u)=e^{-|u|/2}\), define \(K_n=g-g*\nu_n\). Evenness and the exponential moment give, for \(u\ge0\),
\[
 K_n(u)=\int_{y>u}2\sinh((y-u)/2)\,d\nu_n(y).
\]
Indeed \(g(u)=\int e^{-(u-y)/2}d\nu_n(y)\), and the two exponentials agree for \(y\le u\). Thus \(K_n\) is continuous, nonnegative, decreases for \(u\ge0\), vanishes for \(u\ge na\), and satisfies \(K_n\le g\). Its total variation is at most 2.

For \(L=\partial_t^2-1/4\), the derivative jump of \(g\) gives \((-L)K_n=\delta_0-\nu_n\). For each \(j\), the term \(\Lambda(j)(e^{t/2}/j-e^{-t/2})\mathbf1_{t\ge\log j}\) in \(R\) is continuous and its derivative jumps by \(\Lambda(j)/\sqrt j\). The remaining term \((1+\gamma_E-t)e^{t/2}\) has \(L\)-image \(-e^{t/2}\). Hence \(LR=\sum_j(\Lambda(j)/\sqrt j)\delta_{\log j}-e^{t/2}dt\) on the real line. Convolution with the compact kernel gives, pointwise by continuity,
\[
 R(t)=(\nu_n*R)(t)+n k e^{t/2}
       -\sum_{|\log j-t|\le na}\frac{\Lambda(j)}{\sqrt j}K_n(\log j-t).
                                                                         \tag{2}
\]
In fact \(\int e^{zu}K_n(u)\,du=(1-M(z)^n)/(1/4-z^2)\), initially for \(|\Re z|<1/2\) by the transform of \(g\), then everywhere by continuation. At \(z=0\) this gives \(4(1-m^{-n})\), and at \(z=1/2\) it gives \(nM'(1/2)=n(a\coth(a/2)-2)\). This accounts for the positive continuous charge in (2). The sign can also be checked on the forcing equation \(L(te^{t/2})=e^{t/2}\). [Prime-ramp distribution identity](WeilCenteredOrdinaryPrimeRampTransfer.md#testing-the-signed-ordinary-prime-discrepancy)

## Suppression of the averaged ramp

The integrated explicit formula is \(R(t)=C(t)+E(t)\) on \(t>0\), with \(C(t)=\sum_\rho q_\rho e^{z_\rho t}\), \(z_\rho=\rho-1/2\), \(q_\rho=m_\rho/[\rho(1-\rho)]\) for distinct nontrivial zeros, and \(0\le E(t)\le\log(2\pi)e^{-t/2}\). The coefficients are absolutely summable, and \(C\) is locally uniformly convergent. Convolution multiplies each exponential by \(M(z_\rho)^n\). Since \(t-na>0\) eventually for \(n=\lceil t/2\rceil\), the convolved error is at most \(\log(2\pi)e^{-t/2} M(1/2)^n\). [Integrated explicit formula, equation (2)](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

For \(|\Im\rho|\le H\), the verified zeros have \(\Re z_\rho=0\), so \(|M(z_\rho)|\le1/m\). For every remaining zero, \(|az_\rho|\ge3\) and \(|\sinh(az_\rho)|\le\cosh(a/2)\). Consequently
\[
 |M(z_\rho)|\le\frac{(a/2)\coth(a/2)}{3}<0.334,\qquad 0<k\le a^2/6.
\]
For the inequalities use \(1<s\coth s\le1+s^2/3\) for \(s>0\). The lower bound follows by differentiating \(s\cosh s-\sinh s\). In the upper bound the coefficient of \(s^{2j+1}\) in \((1+s^2/3)\sinh s-s\cosh s\) is \(4j(j-1)/(3(2j+1)!)\) for \(j\ge1\), and the linear coefficient vanishes. Thus the high-zero factors are bounded by \(e^{t/2}(0.334)^{t/2}\le e^{-0.04t}\). Summing the coefficients gives \(|(\nu_n*R)(t)|\ll e^{-\kappa t}\) with \(\kappa=\min(0.04,\tfrac12\log m)>0\). At each \(t\) equation (2) is applied with its own fixed integer \(n\). [Platt and Trudgian, *The Riemann hypothesis is true up to \(3\cdot10^{12}\)*, Theorem 1](https://arxiv.org/pdf/2004.09765#page=2)

## Extraction of ordinary primes

For squares the contribution in (2) is \(\int y^{-1}K_n(2\log y-t)\,d\vartheta(y)\), where \(\vartheta(y)=\sum_{p\le y}\log p\). Replacing \(d\vartheta(y)\) by \(dy\) gives \(\tfrac12\int K_n=2(1-m^{-n})\). To bound the error use the unconditional \(\vartheta(y)=y+O_A(y/\log^A y)\). On the support \(\log y\asymp t\). Partial summation against \(f(y)=y^{-1}K_n(2\log y-t)\) costs at most \(O_A(t^{-A})\int y|df(y)|\). The endpoint values vanish and the last integral is at most \(\tfrac12\int K_n+\operatorname{Var}(K_n)\le4\). This bound is uniform in \(n=\lceil t/2\rceil\). For powers \(p^j\) with \(j\ge3\), the lower support endpoint gives the total bound
\[
 e^{-(t-na)/12}\sum_{p,\,j\ge3}(\log p)p^{-5j/12}\ll e^{-(t-na)/12}.
\]
The series converges since \(3\cdot5/12>1\). Substitution in (2) proves (1), including the square correction \(-2\). [Fiori, Kadiri and Swidinsky, *Sharper bounds for the Chebyshev function* \(\psi(x)\), Theorem 1.2 and Corollary 1.4](https://arxiv.org/pdf/2204.02588v3#page=2)

Write \(U(t)\) for the explicit ordinary-prime expression on the right of (1) before its error. With \(B>0\), cofinal \(N\) satisfying \(0\le\vartheta(N)-N<1\), \(X=N^{3/2}(\log N)^{B+1/2}\), \(v=\log X\), and \(D_N\) as in the large-prime reduction, integration with \(A=B+2\) gives
\[
 \int_v^\infty |D_N(t)-U(t)|\,dt\ll_B(\log N)^{-B}.
\]
The same bound controls the difference of the integrals of their positive parts on every interval contained in \([v,\infty)\). Thus the positive mass still to be bounded is the deficiency of an explicitly positive, local ordinary-prime sum below \(n k\sqrt x-2\). An independent cofinal subexponential bound on that deficiency would imply RH. The replacement and the upper bound below use the unconditional strip, the verified finite height, and the prime number theorem. They supply no such cofinal lower estimate for the local primes. [Half-line comparison, equation (1)](WeilCenteredRampLargePrimeBand.md) · [Positive-mass criterion](WeilCenteredRampPositiveMass.md)

## A finite upper bound from positivity

In (2) fix \(n=27\) throughout \(v\le t\le3v/2\) and discard the nonnegative prime-power sum. For \(v\ge12.5\), the entire averaging interval lies in \(t>0\). The known head estimate \(\alpha v+\beta\), \(\alpha=0.004057136,\ \beta=0.004336149\), bounds the integrated positive part of the averaged zero sum through \(H\). Indeed \(0\le M(i\gamma)^{27}\le1\) there since \(a|\gamma|\le3<\pi\). On the first 29 positive ordinates the original bound before linearizing the square root is \(\sum p_i/\gamma_i+\tfrac12\sqrt{L^2 Q+LB}\), \(L=v/2\). All three inputs are polynomials in the positive cosine coefficients \(p_i\) with nonnegative coefficients. They are bounded above by their original values. For \(100<\gamma\le H\) the termwise positive-cosine estimate is also monotone under damping. Thus the original constants apply. [Verified ordinate inputs and head estimate](WeilCenteredRampPositiveMass.md)

For the remaining zeros the absolute coefficient mass is at most \(W=2.960\cdot10^{-12}\). The reflection \(\rho\mapsto1-\bar\rho\) preserves \(|M(z_\rho)|\) and \(|q_\rho|\), so the averaged tail is at most \(W(0.334)^{27}\cosh(t/2)\). Its integral is bounded by \(W(0.334)^{27}e^{3v/4}\). The archimedean error contributes at most \(2\log(2\pi)e^{-v/2}\), and the charge at most \(2nk e^{3v/4}\). Hence
\[
 \frac{2P_+(v)}{v}\le 2\alpha+
 \frac{2\beta+4\log(2\pi)e^{-v/2}}{v}
 +\frac{2e^{3v/4}}{v}\left(W(0.334)^{27}+9a^2\right).                 \tag{3}
\]
The right side is convex on \(v>0\), because \((e^{cv}/v)''=e^{cv}((cv-1)^2+1)/v^3>0\). At the rational endpoints \(25/2,133/2\) its values are less than \(0.009943396\) and \(0.009539536\), respectively, giving the claimed bound throughout. The verification fixture checks both endpoint enclosures by 192-bit outward-rounded ball arithmetic. This finite corollary uses the head enclosures and the unconditional zero count at \(H\). The prime-number-theorem extraction of squares is needed only for (1). End-to-end Lean verification and independent human review are NOT_RUN. [Finite arithmetic fixture](../../../scripts/verify_weil_ramp_positive_mass.py) · [Original coefficient and tail bounds](WeilCenteredRampPositiveMass.md) · [Bellotti and Wong, Theorem 1.1](https://arxiv.org/abs/2412.15470v2)

## A unit-mass forward average of the large-prime deficiency

Keep \(B,N,v\) as above. For each real \(b\ge v\), set \(n=\lceil b/2\rceil\) and let \(Z\) be the sum of \(n\) independent uniform variables on \([0,2a]\). For all sufficiently large selected \(N\), uniformly in \(b\),
\[
 \int_v^b \big|\mathbb E[D_N(t+Z)]\big|\,dt
 \ll_B (\log N)^{-B}+e^{-\kappa_f v}                                  \tag{4}
\]
for a fixed \(\kappa_f>0\).

The one-step transform \(F(z)=e^{az}\sinh(az)/(az)\) has \(F(0)=1\). On the verified zeros the maximum \(q_0=\max_{0<|\gamma|\le H}|\sin(a\gamma)/(a\gamma)|\) over their ordinates satisfies \(0<q_0<1\) by finiteness and the absence of a real nontrivial zero. On the remaining strip zeros \(|F(z_\rho)|\le e^{a/2}\cosh(a/2)/3<0.334\). For \(v\le t\le b\), the two groups of terms in \(\mathbb E[C(t+Z)]\) are thus bounded in absolute value by \(\sum_\rho |q_\rho|\) times \(q_0^{b/2}\) and \(e^{b/2}(0.334)^{b/2}\), respectively. With \(\kappa_f=\min(0.04,-\tfrac12\log q_0)\) their integral is \(O((b-v)e^{-\kappa_f b})=O(e^{-\kappa_f v})\), using \(u e^{-\kappa_f u}\le1/(e\kappa_f)\). The archimedean remainder integrates to \(O(e^{-v/2})\) because \(Z\ge0\). Finally, for every realization of \(Z\), the interval \([v+Z,b+Z]\) lies in \([v,\infty)\). Tonelli's theorem and the half-line bound for \(|D_N-R|\) prove (4). [Half-line comparison for the large-prime sum](WeilCenteredRampLargePrimeBand.md)

Equation (4) controls the positive part after averaging the signed values. Convexity gives \((\mathbb E D_N(t+Z))_+\le\mathbb E[(D_N(t+Z))_+]\). To see the loss at exactly the relevant frequencies, take the real test function \(f(t)=e^{dt}\cos(\gamma t)\), with \(0<d<1/2\), \(\gamma>H\), and \(b=3v/2\). The preceding multiplier bound gives \(\int_v^b|\mathbb E f(t+Z)|\,dt\ll e^{-0.04v}\). The last full period inside the window gives \(\int_v^b f_+(t)\,dt\ge (2/\gamma)e^{d(b-2\pi/\gamma)}\). This example uses a test frequency, with no assertion that it is a zeta ordinate. Controlling the uncanceled positive mass for the actual primes still requires an independent estimate.
