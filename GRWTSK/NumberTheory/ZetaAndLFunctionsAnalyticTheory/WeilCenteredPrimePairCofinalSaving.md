# A cofinal Vinogradov–Korobov saving for the retained prime pairs

grwtsk contributors

Set \(b=3v/2\) or \(b=v+\log v\), \(I=[v,b]\), \(h=e^{-\sqrt v}\), \(p_v=e^{-v/\log v}\), \(x=e^t\), \(Y=e^h x\), \(U=Y-x\), and \(\Delta=h\sqrt{x}/v^2\). Fix \(0<\alpha<1\), including the choice \(99/100\). With \(g_n=1/\log n\), \(a_n=\mathbf1_{\mathbb P}(n)-g_n\), and the ordinary prime-pair singular series \(\mathfrak S\), the retained phase-zero sum is
\[
 S_{v,b}(\xi)=2\int_I\frac{t^2}{h^2 x}
 \sum_{\substack{x^\alpha<k\le U-\Delta\\ \|k\xi\|\le p_v/2}}
 \sum_{x<n\le Y-k}\big[a_na_{n+k}-(\mathfrak S(k)-1)g_ng_{n+k}\big]\,dt .
\]
Define \(A=1/48.0718\), \(W(b)=b^{3/5}(\log b)^{-1/5}\), and \(d=(5^6 A^3/(2^2 3^4))^{1/5}\). There is an absolute \(c>0\) and arbitrarily late intervals of starts, of length comparable to their left endpoints, on which **both** choices of \(b\) satisfy, for almost every fixed \(\xi\) and all sufficiently large such starts,
\[
 \log(1+|S_{v,b}(\xi)|)
       \le b-\frac v{\log v}-2(d+c)W(b).                                  \tag{1}
\]
The intervals are independent of \(\xi\) and contain selected arithmetic starts for each fixed selection parameter \(B>0\). The all-window bound from the same classical zero-free region has leading saving \(2dW(b)\), before the density factor \(p_v\). The strict increase here uses Bellotti's uniform count of zeros near the edge of that region and a choice of starts avoiding their ordinates. The coefficient of \(b\) in (1) remains one. [All-window bound and the minimum defining its exponent](WeilCenteredPrimePairRemainderRate.md) · [Sharp separation criterion](WeilCenteredPrimePairShiftScales.md)

In the supplied *Weil positivity from signed transfer slices*, §12 identifies residual inequality (9.4) on an exhausting sequence as the missing input. The Desktop manuscript *Phase-Modulated Dyadic Mellin Filters for the Dirichlet Beta Function*, Theorem 5.1, requires an upper bound on a weighted energy for \(\chi_4\). Here the coefficients use ordinary primes, both one-prime marginals, and a principal term whose size is part of the estimate. The proof of (1) uses the finite near-edge zero count in place of either unresolved input. [Schur manuscript and exact source identity](WeilCenteredRampPrimeDeficit.md#integer-cells) · [Comparison with the dyadic filter manuscript](WeilCenteredRampPrimeDeficit.md#removing-the-logarithmic-weights-without-losing-the-sign)

## Choosing starts for both window lengths

For \(r>1\) write \(\phi(r)=r^{-2/3}(\log r)^{-1/3}\). Every nontrivial zero \(\rho=\beta+i\gamma\) with sufficiently large \(r=\log|\gamma|\) satisfies \(1-\beta\ge A\phi(r)\). For **each fixed** \(A'>A\), Bellotti's Theorem 1.2 gives
\[
 N(1-A'\phi(\log T),T)\ll_{A'}1
\]
for sufficiently large \(T\), counting positive ordinates up to \(T\) with multiplicity. Conjugation supplies the negative ordinates. The bound is independent of \(T\). [Bellotti, *Explicit bounds for the Riemann zeta function and a new zero-free region*, Theorem 1.3](https://arxiv.org/pdf/2306.10680v1#page=3) · [Bellotti, *A new zero-density estimate for \(\zeta(s)\) and the error term in the Prime Number Theorem*, v1, Theorem 1.2 and Corollary 1.4](https://arxiv.org/pdf/2508.02041v1#page=2)

Put \(q(b)=(2d/5)W(b)\). At \(r=u q(b)\) the two terms controlling the spectral bound satisfy
\[
 \frac{r+bA\phi(r)}{dW(b)}
       = f(u)+o(1),\qquad
 f(u)=\tfrac25u+\tfrac35 u^{-2/3}.                                        \tag{2}
\]
The convergence is uniform on compact subintervals of \(0<u<\infty\), by substitution and \(\log q(b)\sim(3/5)\log b\). The strict minimum of \(f\) is \(1\) at \(u=1\). For the tails in the minimization, when \(u\ge K\) use \(r\), and when \(u\le1/K\) use \(bA\phi(q(b)/K)\), by monotonicity. Both bounds exceed \(2dW(b)\) if \(K\) is fixed sufficiently large. Replacing \(A\) by \(2A\) gives minimum \((2^{3/5}d+o(1))W(b)\).

Fix a large \(R\). Among zeros with \(R/4\le r\le8R\), mark those with \(1-\beta\le 2A\phi(r)\). Their number is at most an absolute integer \(M\), uniformly in \(R\). In fact \(2\phi(R/4)/\phi(8R)\to 2\cdot32^{2/3}<32\). Take \(A'=32A\) and \(T=\exp(8R+1)\) in Bellotti's theorem.

Use \(w=q(v)\) as the start parameter, restricted to \([R,2R]\). Write \(q_i(w)=q(b_i(v))\) for the two endpoints. For late starts \(q_i\in[R/2,4R]\) and \(1/2\le dq_i/dw\le2\). Indeed \(q'(v)=q(v)(3/5-1/(5\log v))/v\). The two derivative ratios tend respectively to \((3/2)^{3/5}\) and \(1\). Set \(\epsilon=1/(32(M+1))\). For each marked ordinate and each \(i\), discard the starts with \(|r-q_i(w)|\le\epsilon R\). Each discarded interval has length at most \(4\epsilon R\) in \(w\). Their union costs at most \(8M\epsilon R\le R/4\). Of at most \(2M+1\) remaining components, one has length at least \(3R/(4(2M+1))\). Keep its middle half. Since \(dw/dv\asymp w/v\) there and \(q^{-1}(2R)/q^{-1}(R)\) stays bounded, the corresponding \(v\)-interval has length comparable to its left endpoint, uniformly in \(R\). The bounded-gap selection theorem places a selected start in it for all large \(R\). [Bounded gaps between the actual selected starts](WeilCenteredSelectedPrimeWindow.md#bounded-multiplicative-gaps-between-selected-integers)

At either endpoint \(b\) of such a start, each zero at a sufficiently large ordinate has at least one of
\[
 1-\beta>2A\phi(r),\qquad |r/q(b)-1|\ge\epsilon/4 .
\]
For a marked zero use its exclusion interval and \(q(b)\le4R\). Outside \([R/4,8R]\) the ratio condition holds directly. In the first case apply the minimum with \(2A\). In the second apply (2), its tail bounds, and the strict minimum with \(u\) bounded away from \(1\). Thus for an absolute \(c>0\), chosen with slack, both endpoints satisfy
\[
                     r+b(1-\beta)\ge(d+4c)W(b)                             \tag{3}
\]
at every sufficiently high zero on these windows. Finitely many lower zeros have \(1-\beta\) bounded away from zero. The number \(c\) is existential, since the uniform zero-count constant used to select \(\epsilon\) was not evaluated.

## Transferring the saving to the observed count

Let \(Q_h(t)=t(h\sqrt x)^{-1}(\int_x^Ydy/\log y-\#\{x<p\le Y\})\). The sharp count expansion and Gaussian cell bound for \(Q_h\) give the following layer estimate. Cover the window by \(O(b)\) unit cells. Above a fixed height group zeros by \(e^s<|\gamma|\le2e^s\) and \(\sigma<\beta\le\sigma+1/b\), clipping the last layers at the endpoints. For \(\beta>0.70\) and \(s\le b/2+o(b)\), the \(L^2\) cost per layer and cell of the sharp interval response is bounded by a polynomial in \(b\) times
\[
 \exp(b/2+\sqrt v-J),\qquad J=s+(b-4s/3)(1-\sigma).
\]
Here the Gaussian estimate applies to the primitive with coefficients \(1/\rho\), so the factor from the shell is \(e^{-s}\). The squared coefficient sum uses the corrected density bound \(\ll(1+s)^4e^{(8/3)(1-\sigma)s}\), and the sharp interval operator costs \(h^{-1}\) on \(L^2\). Finitely many low ordinates cost \(O(\mathrm{poly}(b)e^{(1/2-c_1)b+\sqrt v})\) for some \(c_1>0\), the high ordinates with \(\beta\le0.70\) cost \(O(\mathrm{poly}(b)e^{b/5+\sqrt v})\), and the discarded height tail has vanishing \(L^2\) norm with the existing cutoff. [Spectral estimate, equation (3)](WeilCenteredPrimePairRemainderRate.md#the-spectral-estimate) · [Sharp count expansion, including the ordinary-prime correction](WeilCenteredPrimeCountZeroBand.md) · [Corrected Ramaré count, equation (1.5) and footnote 1](https://arxiv.org/pdf/2101.12263v1#page=2)

For any occupied layer select a zero in it. Set \(u=1-\beta\). The coefficient \(b-4s/3\) is positive throughout this truncation. If \(s\ge C W(b)\), \(J\ge s\). If \(s<CW(b)\) and \(bu\ge2CW(b)\), then \(J\ge(1-o(1))bu\). In the remaining layers,
\[
 J\ge r+bu-O(1+W(b)^2/b)\ge(d+4c)W(b)-o(W(b))
\]
by (3), since \(0\le r-s\le\log2\) and \(1-\sigma\ge u\). Choose \(C>d+4c+1\). Summing the polynomially many layers and cells, using \(\sqrt v=o(W(b))\), gives
\[
                    \|Q_h\|_{L^2(I)}\le \exp(b/2-(d+2c)W(b)) .            \tag{4}
\]

Finally the full phase-zero pair sum with lower cutoff \(L=1/h\) differs from \(\|Q_h\|_2^2\) by \(O(v^2e^{2\sqrt v})\). Removing \(U-\Delta<k\le U\) costs \(O(1/v)\). For the lower cutoff, the crude bound \(|B(n,k)|\ll1\) for the bracket defining \(S_{v,b}\) suffices here. There are \(\ll x^\alpha\) shifts and \(O(hx)\) starting integers per shift. The integrated cost is \(O(v^3 e^{\alpha b+\sqrt v})\). The almost-sure discrepancy for the interval-restricted shift set now gives
\[
 S_{v,b}(\xi)=p_v\|Q_h\|_2^2+
 O_\xi(p_v v^3 e^{\alpha b+\sqrt v}+p_v v^2 e^{2\sqrt v}+v^9e^{\sqrt v})
\]
on both window families, uniformly for sufficiently large starts. For fixed \(\alpha<1\) these errors are exponentially smaller than \(p_v\exp(b-2(d+c)W(b))\). Inserting (4) proves (1). [Full-square comparison](WeilCenteredPrimePairRemainderRate.md#from-the-count-to-the-actual-remainder) · [Upper edge and uniform discrepancy for the sharp retained set](WeilCenteredPrimePairPhases.md#discrepancy-of-subsets-of-the-actual-interior-separations)

There is also a one-sided estimate on all late windows. For almost every fixed \(\xi\) the negative part \((S_{v,b}(\xi))_-\) is \(O_\xi(v^9e^{\sqrt v})\). Indeed if \(\Theta=\sup_\rho|\Re\rho-1/2|>0\), the positive-part rate \(2\tau\Theta>0\) makes the retained sum eventually positive. In the complementary case the ordinary count satisfies \(|Q_h(t)|\ll h^{-1}(1+t)^2\), and the discarded small shifts cost at most \(v^{O(1)}/h\) by the additive short-interval estimate with \(\Theta=0\). Thus the absolute value of the unfiltered band sum is at most \(v^{O(1)}e^{2\sqrt v}\). Multiplying by \(p_v\) makes this tend to zero, and the metric discrepancy costs \(O_\xi(v^9e^{\sqrt v})\). This dichotomy gives no effective starting point. The positive part is the side that still requires cancellation. [Ordinary-count bound](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts) · [Small-shift estimate, equation (4)](WeilCenteredPrimePairShiftScales.md)

The argument bounds the actual signed sum on a cofinal subset, using classical zero-density and zero-free estimates. It leaves open a subexponential upper bound on that subset. The choice of starts increases the coefficient of \(W(b)\), while \(-v/\log v\) comes from the retained shift density. For every fixed badly approximable selector, the deterministic discrepancy \(O_\xi(v^C\exp(2b/3+2\sqrt v))\) can replace the metric discrepancy in this last comparison, and is absorbed in (1). A separate finite calculation bounds the retained sum at a selected start where the retained prime-pair mass is strictly positive. [Deterministic comparison](WeilCenteredPrimePairDiophantineSelector.md) · [Finite selected example](WeilCenteredSelectedRetainedPrimeWindow.md)

Lean elaboration, kernel checking, transitive axiom auditing and independent human review of this argument are NOT_RUN.
