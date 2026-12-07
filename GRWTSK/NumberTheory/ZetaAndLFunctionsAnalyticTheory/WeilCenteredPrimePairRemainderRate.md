# An unconditional upper estimate for the centered prime-pair remainder

grwtsk contributors

Take \(I=[v,b]\), with \(b=3v/2\) or \(b=v+\log v\), \(h=e^{-\sqrt v}\), \(L=e^{\sqrt v}\). Write \(x=e^t\), \(Y=e^hx\), \(U=Y-x\), \(g(n)=1/\log n\), and \(a_n=\mathbf1_{\{n\text{ prime}\}}-g(n)\). The signed arithmetic remainder after subtracting the Hardy–Littlewood pair singular series is
\[
 \mathcal E_v=2\int_I\frac{t^2}{h^2x}
    \sum_{L<k\le U}\sum_{x<n\le Y-k}
    [a_n a_{n+k}-(\mathfrak S(k)-1)g(n)g(n+k)]\,dt .
\]
Put \(A=1/48.0718\), \(W=b^{3/5}(\log b)^{-1/5}\) and \(d=(5^6 A^3/(2^2 3^4))^{1/5}\). On every sufficiently late window,
\[
 \log(1+(\mathcal E_v)_+)
 \le b-2dW-\frac{2d}{15}W\frac{\log\log b}{\log b}
                       +O\!\left(\frac{W}{\log b}\right).                 \tag{1}
\]
In particular (1) applies to the cofinal arithmetic starts. The secondary correction of order \(W\log\log b/\log b\) eventually exceeds any fixed multiple of \(\sqrt v\) in magnitude, improving the earlier majorant with exponent \(b+2\sqrt v-2dW\). The coefficient of \(b\) remains one. The estimate uses the classical asymptotic zero-free region and zero counts. Its constants and starting radius are asymptotic. [Definition of the actual remainder and previous bound](WeilCenteredPrimePairSingularSeries.md#the-remaining-covariance-of-actual-primes)

## From the count to the actual remainder

Let \(Q(t)=t(h\sqrt x)^{-1}(\int_x^Y g(y)\,dy-\#\{p:x<p\le Y\})\). The close-pair estimate bounds the absolute difference of \(\|Q\|_2^2\) and \(C_v(L)\) by \(O(v^2(1+L)/h)\). The singular-series comparison gives \(C_v(L)=\mathcal E_v+M_v(L)+O((b-v)/h)\), with \(|M_v(L)|\ll v^2/h\). Hence
\[
                  |\mathcal E_v-\|Q\|_{L^2(I)}^2|\ll v^2e^{2\sqrt v}.    \tag{2}
\]
These are additive estimates for ordered prime pairs with the sharp separation. The two one-prime marginals are retained in \(a_na_{n+k}\). [Close pairs, equation (1)](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment) · [Singular-series and marginal estimates, equations (1)–(3)](WeilCenteredPrimePairSingularSeries.md)

The count truncation theorem bounds \(\|Q-\tfrac12-\sum_{|\gamma|\le T}J_{\rho,h}\|_{L^2(I)}\) by \(O(e^{-(b/\log b)^{1/3}/1000})\), with \(\log T=b/2+\sqrt v-(b/\log b)^{1/3}/1000\). Each zero response \(J_{\rho,h}\), with multiplicity, is the sharp interval operator applied to \(e^{(\rho-1/2)t}/\rho\). For any finite sum of these primitives the operator costs at most \(O(h^{-1})\) from \(L^2([v,b+h])\) to \(L^2(I)\). This step includes the changing logarithmic weight and the positive square-prime correction. [Count truncation and sharp interval operator, equations (1)–(2)](WeilCenteredPrimeCountZeroBand.md)

## The spectral estimate

Write \(\rho=\beta+i\gamma\). Cover \([v,b+h]\) by \(O(b)\) unit cells with positive centers \(c\le b+2\). On a cell the squared norm of \(\sum u_\rho e^{(\rho-1/2)t}\) is at most a constant times \(\sum |u_\rho|^2 e^{2c(\beta-1/2)}\log(|\gamma|+6)\). This Gaussian estimate uses the ordinary local zero count and includes multiplicities. For \(\beta\le0.70\) it bounds the cell norm with \(u_\rho=1/\rho\) by \(O(e^{b/5})\), since \(\sum_\rho\log(|\gamma|+6)/|\rho|^2<\infty\). [Gaussian row bound](WeilCenteredRampMovingHeight.md#a-uniform-gaussian-estimate)

For \(\beta>0.70\) use dyadic shells \(e^s<|\gamma|\le 2e^s\), clipped at \(T\), and layers \(\sigma<\beta\le\sigma+\Delta\) of width at most \(1/b\) starting at \(0.70\). Begin the shells above a fixed height at which Bellotti's asymptotic zero-free region holds. The finitely many lower zeros have \(\beta\le1-c_1\) for some \(c_1>0\). Above that fixed height, the corrected Ramaré count gives \(O((1+s)^4 e^{(8/3)(1-\sigma)s})\) zeros in a layer, uniformly in \(\sigma\). Use conjugation for the two ordinate signs and a right limit in the height parameter of the strict source count at the upper endpoint. The Gaussian bound, \(|\rho|^{-1}\le e^{-s}\), and the factor \(h^{-1}\) now give a layer norm on a cell bounded by a fixed polynomial in \(b\) times
\[
 \exp\{b/2+\sqrt v-J(s,\sigma)\},\qquad
 J(s,\sigma)=s+(b-4s/3)(1-\sigma).                                    \tag{3}
\]
Here \(b\Delta\le1\) absorbs the upper edge of the layer. The square root of the number of zeros accounts for the coefficient \(4/3\). [Ramaré bound corrected by Kadiri, Lumley and Ng, equation (1.5) and footnote 1](https://arxiv.org/pdf/2101.12263v1#page=2)

Set
\[
 \Omega(b)=\inf_{r\ge2}\{r+A b\,r^{-2/3}(\log r)^{-1/3}\}.
\]
Taking \(r=W\) shows \(\Omega(b)< 2W\) eventually, since the ratio to \(W\) at this point tends to \(1+A(5/3)^{1/3}<2\). Also \(s\le\log T=b/2+o(b)\). Thus, for \(s\ge10W\) we have \(J\ge s\ge10W\). For \(s\le10W\) in an occupied layer put \(r=s+\log2\). Bellotti's Theorem 1.3 gives \(1-\sigma\ge A r^{-2/3}(\log r)^{-1/3}\). As \(b-4s/3>0\), (3) gives
\[
 J(s,\sigma)\ge r+A b\,r^{-2/3}(\log r)^{-1/3}-O(1+W^{1/3})
              \ge\Omega(b)-O(1+W^{1/3}).
\]
Indeed \(s=r-\log2\) and \(s r^{-2/3}(\log r)^{-1/3}=O(W^{1/3})\) on these shells. There are \(O(b^2)\) shell-layer pairs and \(O(b)\) cells. Summing their norm bounds costs only \(O(\log b)\) in the exponent. The low zeros already separated, the square main term and the vanishing truncation error are smaller than this majorant. Squaring and applying (2) yields, for the full remainder,
\[
 \log(1+(\mathcal E_v)_+)
 \le b+2\sqrt v-2\Omega(b)+O(W^{1/3}+\log b).                           \tag{4}
\]
The additive term in (2) is absorbed because \(\Omega(b)=O(W)=o(b)\). [Bellotti, *Explicit bounds for the Riemann zeta function and a new zero-free region*, Theorem 1.3](https://arxiv.org/pdf/2306.10680v1#page=3)

## Evaluation of the saving

For \(2\le r\le10W\), let \(Z=\log(10W)=(3/5)\log b-(1/5)\log\log b+\log10\). Replacing \(\log r\) by \(Z\) gives a lower bound for the objective in \(\Omega\). For \(r>10W\) the term \(r\) alone exceeds this lower bound's minimum. Thus
\[
 \Omega(b)\ge\min_{r>0}(r+A b Z^{-1/3}r^{-2/3})
              =\frac52(2A b/3)^{3/5} Z^{-1/5}.
\]
For the equality, the minimum of \(r+C r^{-2/3}\) occurs at \(r=(2C/3)^{3/5}\). After extracting \(((3/5)\log b)^{-1/5}\), the remaining factor in \(Z^{-1/5}\) is
\[
 1+\frac1{15}\frac{\log\log b}{\log b}+O(1/\log b).
\]
The constant multiplying \(W\) is \(d\), as is seen by taking fifth powers. Now \(\sqrt v+W^{1/3}+\log b=o(W/\log b)\), proving (1). The displayed prime-counting bound in Bellotti's Corollary 1.6 keeps the leading term \(dW\). Its proof source also provides the minimization directly. [Bellotti, *A new zero-density estimate for* \(\zeta(s)\) *and the error term in the Prime Number Theorem*, Theorem 1.5 and Corollary 1.6](https://arxiv.org/pdf/2508.02041#page=3)

## A pointwise proof using the prime-number-theorem minimum

Bellotti's proof of Theorem 1.5, §5, equation (5.2), bounds \(|\psi(y)-y|\) by a constant times \(y e^{-\omega(y)}\), retaining \(\omega(y)=\min_u(\nu(u)\log y+\log u)\) and \(\nu(u)=A(\log u)^{-2/3}(\log\log u)^{-1/3}\). With \(r=\log u\), this is \(\Omega(\log y)\) for large \(y\). Any fixed sufficiently large lower height gives the same eventual minimum, since the coefficient of \(\log y\) has a positive lower bound on bounded \(r\), and \(\Omega(\log y)=o(\log y)\). The estimate \(\psi(y)-\vartheta(y)=O(\sqrt y\log^2 y)\) from proper prime powers is absorbed in the same bound. [Bellotti, §5, definition of the minimum and equation (5.2)](https://arxiv.org/pdf/2508.02041#page=14)

Now use partial summation on the actual interval \((x,Y]\). With \(B(y)=\vartheta(y)-y\), its ordinary-prime count minus its logarithmic integral equals
\[
 g(Y)B(Y)-g(x)B(x)-\int_x^Y g'(y)B(y)\,dy .
\]
The minimum \(\Omega(t)\) is nondecreasing, \(Y\le ex\) and \(g\) is decreasing. The boundary and integral terms are together \(O((x/t)e^{-\Omega(t)})\), so \(|Q(t)|\ll h^{-1}e^{t/2-\Omega(t)}\). Moreover \(0\le\Omega(b)-\Omega(t)\le (b-t)/4\) for \(b\ge t\), since every affine function in its defining infimum has slope at most \(A2^{-2/3}(\log 2)^{-1/3}<1/4\). Hence \(\int_I e^{t-2\Omega(t)}dt\le 2e^{b-2\Omega(b)}\). Together with (2) this gives the sharper implicit form
\[
            \log(1+|\mathcal E_v|)\le b+2\sqrt v-2\Omega(b)+O(1).        \tag{5}
\]
Applying the same elementary lower bound on \(\Omega\) proves (1) directly. This route transfers the published pointwise result to ordinary primes with the exact centering. The spectral route estimates the window norm from its zero expansion. They share the Vinogradov–Korobov zero-free region.

For the converse comparison, fix a hypothetical zero \(\rho\) with \(\delta=\Re\rho-1/2>0\). The compact nonnegative test isolating its quartet gives \(\int_I Q_+\gg_\rho e^{\delta b}\) on every sufficiently late window of either length. Cauchy–Schwarz then gives \(\|Q\|_2^2\gg_\rho e^{2\delta b}/(b-v)\). For this fixed \(\delta\) the additive allowance in (2) is eventually smaller than half this lower bound, so
\[
                       \mathcal E_v\gg_\rho \frac{e^{2\delta b}}{b-v}.
\]
This lower bound would hold on the selected windows as well. Consequently the requested cofinal upper bound would exclude every such zero. The interior pair contribution at phase zero remains unresolved after (5). End-to-end Lean verification and independent human review of these estimates are NOT_RUN. [Quartet test for the actual count](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts) · [Phase and edge estimates](WeilCenteredPrimePairPhases.md)
