# The ordinary prime-count deficit at shrinking width

grwtsk contributors

Fix \(h=e^{-\sqrt v}\), \(I=[v,b]\), with \(b=3v/2\) or \(b=v+\log v\). Write \(\tau=\lim b/v\) and \(x=e^t\). The signed count is
\[
 Q(t)=\frac{t}{h\sqrt x}
 \left(\int_x^{e^hx}\frac{dy}{\log y}-\#\{p:x<p\le e^hx\}\right).
\]
The results below hold for every sufficiently large real \(v\). In particular they apply when \(v=\log[N^{3/2}(\log N)^{B+1/2}]\) for fixed \(B>0\) and \(0\le\vartheta(N)-N<1\). Write \(\Theta=\sup_\rho|\Re\rho-1/2|\) for the actual nontrivial zeta zeros. We use the established positive-mass rate \(\lim v^{-1}\log(1+\int_I Q_+)=\tau\Theta\) and the unconditional bound in terms of \(\Theta\), \(|Q(t)|\ll h^{-1}(1+t)^2e^{\Theta t}\). [One-sided count criterion and proof](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts)

## Which prime pairs can carry an exponential second moment?

On \([2,\infty)\) write \(P=\sum_p\delta_p\), \(dm(y)=dy/\log y\), and \(\eta=P-m\). Define the explicit nonnegative weight
\[
 W_v(y,z)=h^{-2}\int_{I\cap[\log y-h,\log y]\cap[\log z-h,\log z]}t^2e^{-t}\,dt .
\]
It vanishes unless \(e^v\le y,z\le e^{b+h}\) and \(|\log(y/z)|\le h\). For any \(L=L(v)\ge1\) define the real number
\[
 C_v(L)=\iint_{|y-z|>L} W_v(y,z)\,d\eta(y)d\eta(z).
\]
In ordinary counts this is the ordered prime-pair sum, minus twice the prime/continuous integral, plus the continuous/continuous integral, all with the same weight and separation restriction. Keeping both continuous terms fixes the centering to the accuracy required.

For every \(\log L=o(v)\), including \(L=e^{\sqrt v}\), we have
\[
 \left|\int_I Q(t)^2dt-C_v(L)\right|\ll (1+L)v^2 e^{\sqrt v},\qquad
 \lim_{v\to\infty}\frac{\log(1+(C_v(L))_+)}v=2\tau\Theta.              \tag{1}
\]
In the full window the second rate is \(3\Theta\). Thus an upper estimate \(C_v(e^{\sqrt v})\le e^{o(v)}\) on cofinal selected windows would suffice. The diagonal and every separation through \(e^{\sqrt v}\) already satisfy a subexponential bound in absolute mass on **every** window.

Indeed, expanding the square and using Fubini for finite measures on the compact support gives \(\int_I Q^2=\iint W_v\,d\eta\,d\eta\); endpoints affect a null set of \(t\). For each \(y\), \(W_v(y,z)\le W_v(y,y)\le b^2e^h/(hy)\) on its support. The positive measure \(P+m\) assigns \(O(1+L)\) to any interval of length \(2L\), by comparison with integers. Also \(\int_{e^v}^{e^{b+h}}y^{-1}(dP+dm)\ll1\). This follows by partial summation of \(\pi(Y)\ll Y/\log Y\) and by \(\log((b+h)/v)=O(1)\). Bounding the total variation on \(|y-z|\le L\) proves the first assertion of (1). For the rate, Cauchy–Schwarz gives \((\int_I Q_+)^2\le(b-v)\int_I Q^2\); the pointwise upper estimate for \(Q\) gives the matching upper rate. A subexponential additive error preserves a positive exponential rate, and at rate zero it preserves the subexponential upper bound. This proves (1) without a hypothesis on zero locations. Conversely a cofinal upper bound on the requested positive mass forces \(\Theta=0\) by the one-sided rate, hence yields a cofinal upper bound on \(C_v(L)\) as well.

At \(L=e^{\sqrt v}\), the signed Hardy–Littlewood singular-series contribution has negative leading term \(-(b^2-v^2)/(2h)\). The remaining observed correlation retains both one-prime marginals. An orthogonal projection also bounds the error from averaging the actual kernel within cells of physical width \(\asymp\sqrt x\,e^{-2\sqrt v}\). The selected cutoffs themselves have bounded multiplicative gaps. [Singular series and observed remainder](WeilCenteredPrimePairSingularSeries.md) · [Projection with the sharp cutoff](WeilCenteredPrimePairProjection.md) · [Location of selected cutoffs](WeilCenteredSelectedPrimeWindow.md#bounded-multiplicative-gaps-between-selected-integers)

The size of the uncentered continuous contribution illustrates the precision here. Before restricting the separation it equals
\[
 \int_I \left[\frac{t}{h\sqrt x}\int_x^{e^hx}\frac{dy}{\log y}\right]^2 dt
 =(1+O(h))\,(e^b-e^v).
\]
This follows uniformly by substituting \(y=xe^u\), \(0\le u\le h\). Discarding \(|y-z|\le L\) costs at most the first bound in (1). An \(o(1)\) relative error on the uncentered background therefore still allows exponential error in \(C_v(L)\).

For comparison, Zaccagnini's Theorem 3.1 gives a mean-square estimate for backward multiplicative intervals. At upper endpoint \(s=e^h x\) its width parameter is \(1-e^{-h}\). On \(X\le x\le2X\) its hypothesis with \(\varepsilon(X)=0\) holds on the present windows. After multiplying by the normalization of \(Q\), its square-root mean bound in \(dx/X\) has size \(O(\sqrt X\,\log\log X/\log X)\). The change from the paper's main term \((1-e^{-h})s/\log s\) to the integral main term costs \(O(h\sqrt X/\log X)\) in the same normalization, by the mean value theorem for \(1/\log y\). The available allowance exceeds \(e^{o(v)}\). The supplied Markdown manuscript *Phase-Modulated Dyadic Mellin Filters for the Dirichlet Beta Function*, §5, assumes a weighted-energy bound for a different character in its zero-exclusion theorem. Equation (1) identifies the missing centered energy for ordinary zeta primes. [Zaccagnini, Theorem 3.1](https://people.dmi.unipr.it/alessandro.zaccagnini/psfiles/papers/Q429.pdf#page=4) · [Manuscript identity and provenance](WeilCenteredRampPrimeDeficit.md#removing-the-logarithmic-weights-without-losing-the-sign)

A direct unconditional upper bound for the requested positive mass follows from Bellotti's Corollary 1.6. Put \(W(t)=t^{3/5}(\log t)^{-1/5}\) and \(d=(5^6/(2^2 3^4\,48.0718^3))^{1/5}\). At the two count endpoints the corollary gives \(|\pi(y)-\operatorname{li}(y)|\ll y e^{-d W(\log y)}/\log y\). Since \(W\) is eventually increasing and \(W'(t)=o(1)\), differencing at \(x,xe^h\) and integrating the resulting \(h^{-1}e^{t/2-dW(t)}\) gives
\[
              \int_I Q_+(t)\,dt\ll \exp(b/2+\sqrt v-dW(b)).
\]
The exponent divided by \(v\) tends to \(\tau/2\), leaving the zero rate unresolved. [Bellotti, *A new zero-density estimate for* \(\zeta(s)\) *and the error term in the Prime Number Theorem*, Corollary 1.6](https://arxiv.org/pdf/2508.02041#page=3)

## Removing the Type I terms from the actual interval count

Partition \(e^v\le x\le e^b\) into the blocks \([X,2X)\) starting at \(X=2^j e^v\), truncating the last block. Let the integer \(U\) be constant on a block and put \(Y=e^h x\). Use Dirichlet convolution \(*\), the constant-one function \(\mathbf1\), the Möbius function \(\mu\), and the von Mangoldt function \(\Lambda\). Subscripts \({\le U}\) and \({>U}\) truncate the argument of an arithmetic function. Define
\[
 c_d=(\mu_{\le U}*\Lambda_{\le U})(d),\quad
 r_U(k)=(\mu_{>U}*\mathbf1)(k),\quad
 A_U=\sum_{d\le U}\frac{\mu(d)}d,\quad
 B_U=\sum_{d\le U}\frac{\mu(d)\log d}{d}+\sum_{d\le U^2}\frac{c_d}{d}.
\]
The remaining expression with both factors large is
\[
 H_U(t)=\tfrac12+\frac{t}{h\sqrt x}
 \left[(1+B_U)\int_x^Y\frac{dy}{\log y}-A_U(Y-x)
       -\sum_{\substack{x<k\ell\le Y\\k,\ell>U}}
                \frac{r_U(k)\Lambda(\ell)}{\log(k\ell)}\right].
\]
For every fixed \(A>0\), the two blockwise choices give
\[
\begin{array}{ll}
 U=\lfloor X^{1/3}\rfloor:
    &\displaystyle\int_I |Q-H_U|\ll v^2 e^{\sqrt v},\\[3pt]
 U=\lfloor X^{1/3}e^{-\sqrt v/3}v^{-K/2}\rfloor,\quad K>2(A+2)/3:
    &\displaystyle\int_I |Q-H_U|\ll_{A,K}v^{-A}.                       \tag{2}
\end{array}
\]
The same two bounds hold for the \(L^2(I)\) norm of the error. The first estimate removes all terms with a small factor through \(X^{1/3}\) after their explicit continuous contributions have been included. In the second estimate both factors lie between \(X^{1/3-o(1)}\) and \(X^{2/3+o(1)}\), and the error tends to zero even after taking the positive part. Controlling this signed sum relative to its two continuous terms is sufficient to bound \(Q_+\) on the selected windows.

For the algebra, split the convolution identities \(\log=\mathbf1*\Lambda\) and \(\mu*\mathbf1=\delta_1\) at \(U\). This gives Vaughan's identity
\[
 \Lambda=\Lambda_{\le U}+\mu_{\le U}*\log-c*\mathbf1
                          +r_U*\Lambda_{>U}.
\]
Indeed \(\mu_{\le U}*\log-c*\mathbf1=\mu_{\le U}*\mathbf1*\Lambda_{>U}\). Adding the last convolution restores \(\Lambda_{>U}\). The first term vanishes on the interval being counted. The signed coefficient \(r_U(k)\) vanishes through \(U\) and equals \(-\sum_{d\mid k,\,d\le U}\mu(d)\) above \(U\). Also \(|c_d|\le\sum_{\ell\mid d}\Lambda(\ell)=\log d\) and \(c\) vanishes beyond \(U^2\). The repository's finite Vaughan identity accepts the weight \(\mathbf1_{(x,Y]}(n)/\log n\). Its separate Mertens residual uses a correlation weight at \(\log n\) and a conditional tail estimate. [Finite Vaughan identity](../ElementaryNumberTheory/ArithmeticFunctionsRelatedNumbersInversionFormulas/EstimateVaughanIdentity.lean) · [Weighted Mertens residual](../ElementaryNumberTheory/ArithmeticFunctionsRelatedNumbersInversionFormulas/EstimateVaughanSource.lean) · [Heath-Brown, *Prime numbers in short intervals and a generalized Vaughan identity*, §2](https://doi.org/10.4153/CJM-1982-095-9)

Weighting \(\Lambda(n)\) by \(1/\log n\) counts \(p^j\) with weight \(1/j\). The ordinary-prime deficit therefore adds the **positive** square correction
\[
 \frac{t}{2h\sqrt x}\bigl(\pi(e^{h/2}\sqrt x)-\pi(\sqrt x)\bigr)
 =\frac{1}{2h}\int_0^h e^{u/2}\frac{t}{t+u}\,du+O_M(v^{-M})
 =\tfrac12+O(h)+O_M(v^{-M})
\]
for every fixed \(M>0\). The cited prime-number-theorem bound at \(y\asymp\sqrt x\) gives a normalized error \(\ll h^{-1}\operatorname{poly}(t)e^{-cW(t)}\) for some \(c>0\). Since \(t\ge v\), this beats every inverse power of \(v\). Counting at most \(O(te^{(t+h)/3})\) prime powers of order at least three bounds their normalized contribution by \(O(t^2h^{-1}e^{-t/6})\).

For the Type I error let \(S_D(y)=\sum_{d\le D}a_d(\{y/d\}-1/2)\) for arbitrary \(|a_d|\le M\). Uniformly in \(Z\ge1\) and \(D\ge2\),
\[
 \int_Z^{2Z}|S_D(y)|^2\,dy\ll M^2(Z+D^2)D .
\]
Use finite Fejér means of the centered fractional part. At a reduced frequency \(\ell/q\ne0\), only \(d=qj\) occur and the integer harmonic is \(\ell j\). Hence the grouped coefficient is \(O(M(1+\log(D/q))/|\ell|)\). Its square summed over reduced frequencies costs \(O(M^2D)\) by summing over all \(\ell\ne0\) then grouping \(q\le D\) dyadically. Distinct frequencies are \(D^{-2}\)-separated. The squared sinc majorant for \([Z,2Z]\) bounds the integrated square by \(O(Z+D^2)\) times this coefficient sum. Bounded convergence removes the Fejér truncation. [Majorant and frequency-spacing proof](WeilCenteredRampLargePrimeBand.md#mean-cancellation-for-the-omitted-primes)

In Stieltjes measures \(\sum_{d\le D}a_d\,d\lfloor y/d\rfloor-(\sum_{d\le D}a_d/d)dy=-dS_D(y)\). For the test \(1/\log y\) on \((x,Y]\), partial summation uses the two boundary values divided by their logarithms and an interior integral bounded by \(\int_x^Y|S_D(y)|\,dy/(y\log^2 y)\). The test \(1\) uses only the two unweighted boundary values. For \(0\le u\le h\) apply the mean-square bound at \(Z=e^uX\) and Minkowski in \(u\) for the interior term. Cauchy–Schwarz converts the resulting \(L^2(dx/x)\) bound into the same \(L^1(dx/x)\) bound on a block of logarithmic length at most \(\log 2\). After multiplication by \(t/(h\sqrt x)\), either norm of the error on one block is
\[
 \ll \frac{M}{h}\left(\sqrt{\frac DX}+\frac{D^{3/2}}X\right)
 \quad\text{for the test }1/\log y .
\]
For the test \(1\) there is an extra factor \(O(v)\).

In \(\mu_{\le U}*\log\) use the identity \(\log m/\log(dm)=1-\log d/\log(dm)\). The test \(1\) has \(M=1,D=U\), and the test \(1/\log y\) has \(M=\log U,D=U\). In \(c*\mathbf1\) the latter test has \(M=2\log U,D=U^2\). The resulting continuous Type I terms total \(A_U(Y-x)-B_U\int_x^Ydy/\log y\). With \(D=U^2\) the combined absolute error per block is \(O(vh^{-1}(\sqrt{D/X}+D^{3/2}/X))\). Summing over \(O(v)\) blocks proves (2). In particular one may take \(K=2(A+3)/3\) in its second line. The triangle inequality also gives the stated global \(L^2\) bounds. Both offsets in \(H_U\) are retained exactly. Estimating the raw bilinear sum and these larger offsets separately loses the cancellation needed at square-root precision.

Equation (1) bounds the contribution from all close separations, and equation (2) controls both Type I terms on the original sharp interval. The repository’s separate block estimate takes a square-root bound as a hypothesis for a smoothed Mertens weight. Its edge bounds do not establish cancellation for this sharp interval. [Type II source and precise block hypothesis](../../MeasureAndIntegration/RhEstimateTypeiiSourceEdgeAudit.lean)

A cofinal upper bound for the centered contribution of distant pairs or the positive mass of the centered Type II expression remains open here. End-to-end Lean verification and independent human review of these analytic estimates are NOT_RUN.
