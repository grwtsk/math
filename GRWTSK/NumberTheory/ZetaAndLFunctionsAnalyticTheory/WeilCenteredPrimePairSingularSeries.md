# The singular-series contribution to the centered sum over distant prime pairs

grwtsk contributors

Put \(h=e^{-\sqrt v}\), \(L=e^{\sqrt v}\), and \(I=[v,b]\), where \(b=3v/2\) or \(b=v+\log v\). For \(t\in I\) write \(x=e^t\), \(Y=e^hx\), \(U=Y-x\), \(g(y)=1/\log y\), and \(J_t=(x,Y]\). The actual centered pair sum is
\[
 C_v(L)=\int_I\frac{t^2}{h^2x}
       \iint_{J_t^2}\mathbf 1_{|y-z|>L}\,d(P-m)(y)d(P-m)(z)\,dt,
 \qquad P=\sum_p\delta_p,\quad dm(y)=g(y)dy .
\]
Both orderings of a pair are counted. All the estimates below hold on every sufficiently late window and therefore on the selected cofinal windows. [Pair weight \(W_v\), exact expansion and rate of \(C_v(L)\)](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

For positive even \(d\), set
\(\mathfrak S(d)=2C_2\prod_{p\mid d,\,p>2}(p-1)/(p-2)\), where \(C_2=\prod_{p>2}(1-(p-1)^{-2})\). Put \(\mathfrak S(d)=0\) for odd \(d\). To evaluate the Hardy–Littlewood model, replace the prime-pair count at each positive integer shift \(d\) by \(\mathfrak S(d)\int_x^{Y-d}g(y)g(y+d)dy\). Subtract the continuous pair count over the same separations. The resulting signed quantity is
\[
 M_v(L)=2\int_I\frac{1}{h^2x}
 \left[\sum_{L<d\le U}\mathfrak S(d)K_t(d)-\int_L^U K_t(s)ds\right]dt,
 \quad K_t(s)=t^2\int_x^{Y-s} g(y)g(y+s)dy,\quad 0\le s\le U.
\]
Here \(L<U\) eventually. The evaluation of this explicit model requires no conjecture about pairs of primes. In particular,
\[
 M_v(L)=\frac1h\left[-\frac{b^2-v^2}{2}
              +2\sqrt v\,(b-v)+O\!\left((b-v)v^{1/3}\right)\right].       \tag{1}
\]
The leading term is negative. Its magnitude and the error are subexponential in \(v\), while the continuous pair count itself is of order \(e^b\).

## Keeping the strict lower cutoff

Write \(A(s)=\sum_{1\le d\le s}\mathfrak S(d)-s\) for real \(s\ge0\) and \(c_0=1-\gamma_E-\log(2\pi)\). The ordinary and triangular singular-series estimates give
\[
 A(s)=-\tfrac12\log s+O((\log s)^{2/3}),\qquad
 2\int_0^s A(u)du=-s\log s+c_0s+O_\epsilon(s^{1/2+\epsilon}).
\]
The second follows by writing the integral as the triangular sum minus \(s^2/2\) before multiplying by two. Both estimates concern the singular series alone. [Friedlander and Goldston, *Some singular series averages and the distribution of Goldbach numbers in short intervals*](https://doi.org/10.1215/ijm/1255986635) · [Goldston and Suriajaya, v1, formulas (1.2), (1.7) and (1.8)](https://arxiv.org/pdf/2007.14616v1#page=2)

The sharper version of (1), retaining the value of \(A\) at the actual real cutoff, is
\[
 M_v(L)=\frac{e^h-1}{h^2}
 \int_v^b[-t-\log(e^h-1)+c_0-2A(L)]dt+O(b-v).                         \tag{2}
\]
To prove it, write \(K_t(s)=U-s+R_t(s)\). On \(x\le y\le Y\) we have \(t g(y)=1+O(h/t)\) and \(|g'(y)|\le1/(xt^2)\). Differentiating the integral gives \(R_t(U)=0\), \(|R'_t(s)|\ll h/t\), uniformly in \(0\le s\le U\). Indeed the moving endpoint contributes \(1-t^2g(Y-s)g(Y)=O(h/t)\), and the integrated derivative contributes \(O(U/(xt))=O(h/t)\). Since \(|A(s)|\ll\log(2+s)\), integration by parts yields
\[
 \left|\int_{(L,U]}R_t(s)\,dA(s)\right|\ll (h/t)U\log(2U),
\]
including the lower-boundary term \(-R_t(L)A(L)\). For the linear weight the exact identity is
\[
 2\int_{(L,U]}(U-s)\,dA(s)
    =2\int_0^U A(s)ds-2\int_0^L A(s)ds-2(U-L)A(L).
\]
Thus the doubled bracket defining \(M_v(L)\) is
\[
 U[-\log U+c_0-2A(L)]
 +O_\epsilon\!\left(U^{1/2+\epsilon}+L\log(2L)+(h/t)U\log(2U)\right).
\]
Choosing \(\epsilon=1/4\) and dividing by \(h^2x\) makes the first two errors \(o(1)\) and the last \(O(1)\), uniformly on \(I\). This proves (2). No rounding of \(L\) is required, even when \(L\) is itself a singular-series atom. Finally, \(-\log(e^h-1)=\sqrt v+O(h)\) and \(-2A(L)=\sqrt v+O(v^{1/3})\). Inserting these into (2) and using \(e^h-1=h+O(h^2)\) gives (1).

## The remaining covariance of actual primes

For measures \(A_1,A_2\) let \([A_1,A_2]\) denote the weighted, separation-restricted double integral defining \(C_v(L)\) with those two measures. Denote the uncentered Hardy–Littlewood model by \(\mathcal H=M_v(L)+[m,m]\). Then the exact decomposition is
\[
 C_v(L)=M_v(L)+([P,P]-\mathcal H)-2([P,m]-[m,m]).
\]
The linear term retains the observed one-prime marginal. Replacing only the prime-pair count by its model would leave that term to control.

Both marginals can instead be carried inside a finite arithmetic correlation. Put \(a_n=\mathbf1_{\{n\ {\rm prime}\}}-g(n)\) for integers \(n\ge2\). Define
\[
 \mathcal E_v=2\int_I\frac{t^2}{h^2x}
 \sum_{L<d\le U}\ \sum_{x<n\le Y-d}
 \left[a_n a_{n+d}-(\mathfrak S(d)-1)g(n)g(n+d)\right]dt.
\]
With these actual prime indicators,
\[
                         C_v(L)=M_v(L)+\mathcal E_v+O((b-v)/h).            \tag{3}
\]
To verify this, first replace \(m\) in each factor by \(\mu=\sum_{n\ge2}g(n)\delta_n\). For any subinterval \(B\subset J_t\), \(|\mu(B)-m(B)|\ll1/t\) by monotonicity and the elementary integer quadrature bound, independent of which endpoints are included. At fixed \(y\) the allowed \(z\)'s form at most two intervals. The total variations of \(P-m\) and \(P-\mu\) on \(J_t\) are \(O(U/t)\). For \(P(J_t)\) this follows, for example, by partial summation of the unconditional Vinogradov–Korobov prime number theorem at \(x,Y\), since \(U\asymp xe^{-\sqrt v}\); the normalized endpoint error tends to zero relative to \(U/t\). The other two positive measures have this bound directly. Bilinearity now bounds the replacement error by \(O(U/t^2)\) before multiplication by \(t^2/(h^2x)\), or \(O(1/h)\) afterwards. The resulting ordered sum is the one with coefficients \(a_n a_{n+d}\). [Johnston and Yang, Theorem 1.4, equation (1.8)](https://arxiv.org/pdf/2204.01980#page=2)

Next, for each \(d\le U\), monotone quadrature of \(g(y)g(y+d)\) on \((x,Y-d]\) costs \(O(1/t^2)\). Summing against \(|\mathfrak S(d)-1|\) costs \(O(U/t^2)\), by the ordinary singular-series estimate. Finally, \(K_t\) is nonnegative and decreasing, with \(K_t(0)\le U\), so replacing \(\sum_{L<d\le U} K_t(d)\) by \(\int_L^U K_t(s)ds\) costs \(O(U)\). These two comparisons give (3), with no assumptions about correlations of primes.

Thus \(\log(1+(\mathcal E_v)_+)/v\) has the same limit \(2\tau\Theta\) as for \(C_v(L)\), where \(\tau=\lim b/v\), \(\Theta=\sup_\rho|\Re\rho-1/2|\). Indeed their additive difference is subexponential by (1) and (3). The required input is an upper bound \(\mathcal E_v\le e^{o(v)}\) on a cofinal sequence. Montgomery and Soundararajan's conditional moment theorem takes uniform prime-tuple error estimates, including a one-point estimate equivalent to RH, and treats additive widths up to \(N^{1/K}\) for the \(K\)-th moment. The present width is \(x^{1-o(1)}\); that theorem supplies no independent upper estimate for this centered remainder. [Montgomery and Soundararajan, *Primes in short intervals*, Theorem 3 and the discussion after (21)](https://arxiv.org/pdf/math/0409258#page=5) · [Rate of the actual distant-pair sum](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

For the actual signed sum, a bound on all sufficiently late windows follows by squaring the pointwise Vinogradov–Korobov estimate for \(Q\) used in the ordinary-count criterion. With \(D(t)=t^{3/5}(\log t)^{-1/5}\) and \(d=(5^6/(2^2 3^4\,48.0718^3))^{1/5}\),
\[
 (C_v(L))_+\ll v^2e^{2\sqrt v}
             +\exp\!\big(b+2\sqrt v-2dD(b)\big).
\]
Indeed the absolute near-separation contribution costs \(O(v^2 e^{2\sqrt v})\), and the full square integrates the majorant \(h^{-2}\exp(t-2dD(t))\). Since \(D'(t)=o(1)\), that integral is bounded by a constant times its value at the right endpoint. This direct allowance still has positive exponential rate. The Desktop manuscript *Phase-Modulated Dyadic Mellin Filters for the Dirichlet Beta Function*, Theorem 5.1, assumes a weighted-energy estimate for \(\chi_4\); the supplied *Weil positivity from signed transfer slices*, §12, leaves the residual Schur inequality on exhausting windows as the independent input. Neither supplies the required upper estimate for \(\mathcal E_v\). [Direct prime-number-theorem bound and manuscript provenance](WeilCenteredPrimeCountPairs.md) · [Schur manuscript scope and source identities](WeilCenteredRampPrimeDeficit.md#integer-cells)

As a finite check of the observed statistic, on the full window \(v=\log64,\ b=\log512\) one has \(-3.59<C_v(e^{\sqrt v})<-2.09\). The fixture encloses the ordered prime-pair, mixed, and continuous terms separately. It verifies the ordered prime-pair contribution a second way by intersecting the exact support intervals of each pair. This window is unselected. A separate crossing calculation locates a genuine selected window near \(v=1102\) for \(B=1\). [Signed interval fixture](../../../scripts/verify_weil_far_prime_pairs.py) · [Selected-window proof and finite bounds](WeilCenteredSelectedPrimeWindow.md)

## Removing integers with a small prime factor

The same marginal argument gives a comparison of the actual covariance on a smaller support. Put \(q=\prod_{p\le v}p\), \(\lambda_q(n)=q\mathbf1_{(n,q)=1}/\varphi(q)\), and \(a_n^{(q)}=\mathbf1_{\{n\ {\rm prime}\}}-\lambda_q(n)g(n)\). Then
\[
 C_v(L)=2\int_I\frac{t^2}{h^2x}\sum_{L<d\le U}\ \sum_{x<n\le Y-d}
                   a_n^{(q)}a_{n+d}^{(q)}\,dt
              +O\!\left(\frac{(b-v)D_q}{h}\right),\qquad
 D_q=\frac q{\varphi(q)}\,2^{\pi(v)}.                                   \tag{4}
\]
On \(J_t\), \(a_n^{(q)}=0\) whenever some prime through \(v\) divides \(n\). For any interval of real length \(w\) the count of integers coprime to \(q\) is \(w\varphi(q)/q+O(2^{\pi(v)})\): expand \(\mathbf1_{(n,q)=1}=\sum_{d\mid(n,q)}\mu(d)\) and bound the rounding error for each divisor. Partial summation against \(g\) bounds the discrepancy of \(\sum_n\lambda_q(n)g(n)\delta_n\) from \(m\) on every subinterval of \(J_t\) by \(O(D_q/t)\). Also \(D_q\le4^{\pi(v)}=\exp(O(v/\log v))=o(U)\), so this positive measure still has total mass \(O(U/t)\) there. The same two-interval argument proves (4). Its error is \(e^{o(v)}\). This reduction removes all such small-prime divisibility effects from the support of the actual sum and leaves the correlation between pairs of surviving integers unresolved. End-to-end Lean verification and independent human review of (1)–(4) are NOT_RUN.
