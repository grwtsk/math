# Positive mass of the prime ramp on power windows

grwtsk contributors

For \(x>0\) put \(G(x)=\sum_{m\le x}\Lambda(m)(x/m-1)-x\log x+(1+\gamma_E)x\). Write \(R(t)=e^{-t/2}G(e^t)\) and
\[
             P_\pm(v)=\int_v^{3v/2}\max(\pm R(t),0)\,dt,\qquad
             \Theta=\sup_{\zeta(\rho)=0,\ 0<\Re\rho<1}|\Re\rho-1/2|.
\]
The [Schur transfer](WeilCenteredOrdinaryPrimeRampTransfer.md) uses a cofinal subexponential upper bound on \(P_+\). With both RH and Alpöge's geometric input excluded, the following results determine the exact rate in terms of \(\Theta\), evaluate a signed average by elementary prime arithmetic, and bound \(P_+\) on a finite interval of starts. They leave the value of \(\Theta\) undetermined.

## The rate on every sufficiently late window

For each sign one has the ordinary limit
\[
                 \lim_{v\to\infty}\frac{\log(1+P_\pm(v))}{v}
                            =\frac32\Theta .                                  \tag{1}
\]
Write \(z_\rho=\rho-1/2\), \(q_\rho=m_\rho/[\rho(1-\rho)]\) for distinct zeros with multiplicity \(m_\rho\). The integrated explicit formula gives \(R(t)=\sum_\rho q_\rho e^{z_\rho t}+O(e^{-t/2})\) for \(t\ge1\), and \(\sum_\rho |q_\rho|<\infty\). It gives the upper bound \(P_\pm(v)\ll v e^{3\Theta v/2}\) at once. [Explicit formula and unconditional convergence](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

For the lower bound fix any actual quartet with \(z_*=d+i\gamma\), \(d,\gamma>0\). Use the compact positive probability filter of the sparse Schur theorem which preserves this quartet and kills every other quartet with \(|\Re z|>d/2\). Its construction uses the summability of reciprocal ordinates in that region from Ingham's density estimate. Convolve the filter with a nonnegative smooth probability bump supported sufficiently close to zero that its transform at \(z_*\) differs from one by less than \(1/2\). The resulting density \(k\) is bounded, is supported on some \([-h,h]\), and its transform \(U(z)=\int e^{zu}k(u)\,du\) retains the same cancellations. Absolute convergence yields, with \(c=q_*U(z_*)\ne0\),
\[
        \int k(u)R(s+u)\,du
          =2e^{ds}\Re(ce^{i\gamma s})+O_*(e^{ds/2}).
\]
The left-hand pair in the selected quartet decays, and every remaining term has real exponent at most \(d/2\). In the period of length \(2\pi/\gamma\) ending at \(3v/2-h\), choose \(s\) to give the desired sign and full amplitude. The support of the integral lies in \([v,3v/2]\) for every sufficiently large \(v\). Positivity and boundedness of \(k\) then give \(P_\pm(v)\gg_* e^{3dv/2}\). Taking the supremum over fixed quartets proves (1), even when no zero attains the supremum. If \(\Theta=0\), the upper bound and nonnegativity of the logarithm suffice. [Quartet-separating probability and its support](WeilCenteredSparseFrequencyProbes.md#isolating-a-quartet-without-a-separation-assumption-on-all-zeros) · [Ingham's density theorem](https://doi.org/10.1093/qmath/os-11.1.201)

There is also a linear lower bound in the zero-rate case. If \(\Theta=0\), the series \(C(t)=\sum_\rho q_\rho e^{i\Im\rho\,t}\) is real, uniformly absolutely convergent, and has no zero frequency. Hence its long-interval mean is zero, uniformly in the starting point. The same uniform mean exists for \(|C|\) by uniform approximation with trigonometric polynomials, using polynomial approximation to the absolute value on the bounded range. Denote it by \(\mathcal M|C|\). It is positive since averaging \(C(t)e^{-i\gamma_1t}\) recovers \(q_{\rho_1}>0\) at the first positive ordinate, so \(\mathcal M|C|\ge q_{\rho_1}\). Applying \(x_\pm=(|x|\pm x)/2\) and integrating the decaying difference \(R-C\) gives
\[
                    P_\pm(v)=\tfrac14\,v\,\mathcal M|C|+o(v).
\]
Together the two cases show that a bounded subsequence of \(P_+(v)/v\) would already suffice, and that \(P_+(v)=o(v)\) on a subsequence is impossible. In particular, a cofinal subexponential upper bound for the positive mass is equivalent to RH. A single fixed off-line zero forces exponential positive mass in every sufficiently late window, regardless of how the starts are selected.

## An elementary signed average at every scale

Set \(x=e^u\), \(J(u)=\sqrt{x}/(e^x-1)\), and \(K=J''-J/4\). Direct differentiation gives
\[
 K(u)=\frac{x^{3/2}e^x}{(e^x-1)^3}\,[x(e^x+1)-2(e^x-1)]>0 ,
\]
since \(x>2\tanh(x/2)\) for \(x>0\). This kernel is integrable, decaying as \(O(e^{3u/2})\) at the negative end and faster than any exponential at the positive end. For every \(Y=e^t\ge1\),
\[
 0<\int_\mathbb R K(u)R(t+u)\,du
  =\frac1{\sqrt Y}\left\{\sum_{m\ge1}(\log m)e^{-m/Y}
             -\int_0^\infty(\log x)e^{-x/Y}\,dx\right\}
  \ll Y^{-1/2}.                                                              \tag{2}
\]
Here \(R\) at negative arguments uses the empty prime sum in the definition of \(G\).

For the identity, two integrations by parts give
\(\int_b^\infty K(u)(e^{(u-b)/2}-e^{-(u-b)/2})\,du=J(b)\). Each prime-power ramp at \(b=\log(m/Y)\) consequently contributes \(\Lambda(m)J(b)/\sqrt m\). Expand \(1/(e^{m/Y}-1)\) as a geometric series. Tonelli and \(\sum_{d\mid n}\Lambda(d)=\log n\) give the discrete sum in (2). For the centering terms, \(\int K(u)e^{u/2}du=\int uK(u)e^{u/2}du=1\). Indeed for \(s>1\), two integrations by parts and the elementary Mellin integral give \(\int K(u)e^{(s-1/2)u}du=s(s-1)\Gamma(s)\zeta(s)\). The value and first derivative at \(s=1\) are both one by the Laurent expansions at one, and differentiation is justified by the two tails of \(K\). Finally \(\int_0^\infty(\log x)e^{-x/Y}\,dx=Y(\log Y-\gamma_E)\).

For the upper bound, apply the composite trapezoid rule to \(f(x)=(\log x)e^{-x/Y}\) on \([1,\infty)\). On each unit interval its error is bounded by a fixed constant times the integral of \(|f''|\). The endpoint \(f(1)\) is zero, \(\int_1^\infty |f''(x)|dx=O(1)\) uniformly for \(Y\ge1\), and \(\int_0^1|f|\le1\). For instance the three terms of \(f''\) in absolute value are bounded by \(e^{-x/Y}(x^{-2}+2/(Yx)+|\log x|/Y^2)\).

For strict positivity put \(a=1/Y\) and \(g(a)=1/a-1/(e^a-1)\). Frullani's formula for \(\log x\) turns the expression in braces in (2) into
\[
              \int_0^\infty [g(a+w)-e^{-w}g(a)]\,\frac{dw}{w}.
\]
The exchanges are justified separately for the sum and the integral since the logarithm representation has constant sign for each \(x\), and \(|\log x|e^{-ax}\) is integrable and summable on the respective domains. The integrand is positive since \(g'(a)+g(a)=(a-1)/a^2+1/(e^a-1)^2>0\). For \(0<a<1\), compare the power series of \((e^a-1)/a\) and \((1-a)^{-1/2}\). The latter's successive coefficient ratios \((2j+1)/(2j+2)\) dominate \(1/(j+2)\), strictly for \(j\ge1\), giving the claimed strict inequality. For \(a\ge1\) it follows directly.

Thus the \(K\)-weighted positive and negative parts of the actual ramp differ by a positive \(O(e^{-t/2})\) on every scale. This controls their difference. A bound for their common size requires additional prime information. The Mellin multiplier above explains the loss. By analytic continuation it vanishes at every nontrivial zeta zero, so translates of this signed average erase even a hypothetical exponentially growing zero mode.

## A finite upper estimate for the positive part itself

For every real \(16\le v\le30\), the mean on the specified window satisfies
\[
                       \frac{2P_+(v)}{v}<0.01.                                \tag{3}
\]
The inputs are the certified first 29 ordinate intervals in R.A. Jacob Martone, *Certified Riemann Zero Counts Through Height 100*, 4 December 2026, §4, the independent verification through \(H=3\cdot10^{12}\) of Platt and Trudgian, and the unconditional zero count of Bellotti and Wong. The printed interval numerators have denominator \(2^{112}\) and radius \(1024/2^{112}\). The supplied PDF has SHA-256 `3a11f30b63851f94411c04e0c8812ef0e4c0845175a72ec88dd0881a01a5bd18`. [Finite arithmetic fixture](../../../scripts/verify_weil_ramp_positive_mass.py) · [Platt and Trudgian, Theorem 1](https://arxiv.org/pdf/2004.09765#page=2) · [Bellotti and Wong, v2, Theorem 1.1](https://arxiv.org/abs/2412.15470v2)

Write \(L=v/2\) for the window length. In the integrated explicit formula the archimedean remainder is at most \(\log(2\pi)e^{-t/2}\) for \(t>0\). The real parts of \(q_\rho\) are positive since \(\Re(\rho(1-\rho))=\Re\rho(1-\Re\rho)+(\Im\rho)^2>0\). Their total is \(A=2+\gamma_E-\log(4\pi)\), by the absolutely convergent explicit formula at zero. Thus the on-line cosine coefficients through \(H\), including both ordinate signs, total at most \(A\). [Explicit formula at zero](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

For the 29 positive ordinates below 100 put \(p_i=2/(1/4+\gamma_i^2)\), \(S(t)=\sum_i p_i\cos(\gamma_i t)\), \(Q=\sum_i p_i^2/2\), and
\[
 B=\sum_i\frac{p_i^2}{2\gamma_i}
        +2\sum_{i<j}p_ip_j
         \left(\frac1{\gamma_j-\gamma_i}+\frac1{\gamma_i+\gamma_j}\right).
\]
Integration of the cosine products gives \(\int S^2\le LQ+B\) on any interval of length \(L\). Also \(\int S\le2\sum_i p_i/\gamma_i\). Cauchy–Schwarz and \(\sqrt{L^2Q+LB}\le L\sqrt Q+B/(2\sqrt Q)\) give
\[
          \int S_+\le\sum_i p_i/\gamma_i + L\sqrt Q/2+B/(4\sqrt Q).
\]
For \(100<\gamma\le H\), integrate each cosine's positive part. Its mean is \(1/\pi\), and a periodic primitive of \((\cos u)_+-1/\pi\) has sup norm \(D=\sqrt{1-\pi^{-2}}-\arccos(1/\pi)/\pi\), by direct integration from zero. The contribution above 100 is therefore at most \((A-\sum_i p_i)(L/\pi+2D/100)\). Together the 29 intervals and this bound enclose the positive mass of the verified zeros by \(0.004057136\,v+0.004336149\).

To bound the remaining coefficient mass \(W_H=\sum_{|\Im\rho|>H}|q_\rho|\), let \(N(T)\) count positive ordinates with multiplicity and \(E(T)=0.10076\log T+0.24460\log\log T+8.08344\). Bellotti and Wong bound the error of \(N(T)\) about \(T\log(T/(2\pi e))/(2\pi)\) by \(E(T)\) for \(T\ge e\). Partial summation of \(2\int_{(H,\infty)}u^{-2}\,dN(u)\) bounds \(W_H\) above by
\[
 \frac{\log(H/(2\pi))+1}{\pi H}
   +\frac{4E(H)+0.10076+0.24460/\log H}{H^2}
   < 2.960\cdot10^{-12}.
\]
Indeed the counting error costs \(2E(H)/H^2+4\int_H^\infty E(u)u^{-3}du\). Substitute \(u=He^w\) and use \(E(He^w)\le E(H)+(0.10076+0.24460/\log H)w\). Reflection \(\rho\mapsto1-\bar\rho\) preserves coefficient modulus and reverses the real exponent. Thus the absolute high-zero contribution is at most \(W_H\cosh(t/2)\), whose integral on the window is at most \(W_H e^{3v/4}\).

In all, for \(v>0\),
\[
 P_+(v)\le 0.004057136\,v+0.004336149
        +2\log(2\pi)(e^{-v/2}-e^{-3v/4})
        +2.960\cdot10^{-12}e^{3v/4}.                                      \tag{4}
\]
After division by \(L\), the constant and decaying errors are bounded using \(v=16\), and the growing error using \(v=30\), since \(e^{3v/4}/v\) is increasing there. This gives (3). The fixture checks the constants with outward-rounded ball arithmetic and takes the published zero enclosures as inputs. The independent [Lean envelope lemma](WeilCenteredRampHeightTail.lean) checks integration of an almost-everywhere upper bound \(A_1+B_1e^{t/2}+C_1e^{-t/2}\) with nonnegative coefficients. The finite ordinate data and the sharper cosine estimate in (4) are separate from that formal lemma.

## Remaining arithmetic requirement

Equation (4) leaves a positive exponential allowance at unbounded \(v\). A Gaussian mean-square estimate combined with explicit zero counts gives \(2P_+(v)/v<0.01\) for \(12.5\le v\le58.125\). Using a compact positive prime kernel gives \(2P_+(v)/v<0.009943396\) throughout \(12.5\le v\le66.5\). A separate moving-height estimate makes the absolute contribution of all zeros above \(\exp(3v/8-(v/\log v)^{1/3}/1000)\) tend to zero. The intervening zeros above the fixed verified height can still carry the full exponential rate. [Moving height and finite-window proof](WeilCenteredRampMovingHeight.md) · [Local kernel and extended finite bound](WeilCenteredRampLocalPrimeKernel.md#a-finite-upper-bound-from-positivity)

Even importing the independent fixed half-plane \(\Re\rho\le B_*=0.8733458561\ldots\) of Liu's Theorem 1.2 would only give an upper rate \(\tfrac32(B_*-1/2)=0.56001878\ldots\) in (1). The Schur manuscript's all-window termination theorem uses external RH, and the cofinal window estimate in the principal-ramp guide uses the excluded geometric inequality. The independent upper estimate \(\liminf_{v\to\infty}\log(1+P_+(v))/v=0\) remains unproved here. The written proofs of (1)–(4) have no end-to-end Lean verification or independent human review. [Liu, 13 November 2026, v2, Theorem 1.2](https://hexagonmath.org/pdf/2611.00421v2#page=3) · [Schur manuscript dependencies](WeilCenteredSchurExhaustion.md) · [Principal-ramp arithmetic input](WeilCenteredOrdinaryPrimeRampTransfer.md#which-upstream-arithmetic-estimate-enters)
