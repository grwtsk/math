# A finite zero sum for the positive short-interval prime-count deficit

grwtsk contributors

Let \(v\) tend to infinity, \(b=3v/2\) or \(b=v+\log v\), \(I=[v,b]\), and \(h=e^{-\sqrt v}\). Write \(x=e^t\). The ordinary-prime count deficit and the response of one nontrivial zero \(\rho=\beta+i\gamma\) are
\[
 Q_h(t)=\frac{t}{h\sqrt x}\left(\int_x^{xe^h}\frac{dy}{\log y}
                      -\#\{p:x<p\le xe^h\}\right),\qquad
 J_{\rho,h}(t)=\frac{e^{(\rho-1/2)t}}h
                   \int_0^h e^{\rho u}\frac{t}{t+u}\,du .
\]
All sums count multiplicity. Set \(V=(b/\log b)^{1/3}\) and \(T=\exp(b/2+\sqrt v-V/1000)\). For all sufficiently large \(v\), with \(p=1,2\),
\[
 \left\|Q_h-\tfrac12-\sum_{|\gamma|\le T}J_{\rho,h}\right\|_{L^p(I)}
                      \ll e^{-V/1000}.                                      \tag{1}
\]
Consequently the positive masses of the actual count and the indicated real finite expression differ by \(O(e^{-V/1000})\). The cutoff applies on every such window and hence on the cofinal arithmetic windows. The retained set can be reduced further as shown below. The implied constants and starting radius are asymptotic. [Ordinary-prime criterion and cofinal starts](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts)

The supplied manuscript *Zero-Height Resolution and Computational Complexity in Weil Geometry* (28 November 2026, abstract and §3, SHA-256 `11db96e70402c1f086a77bc91b3d99cef6f60344e1b66bcc9b871c597983c8a2`) treats a finite family of rational tents and uses external RH for its spectral cutoff. Here the sharp interval has discontinuous endpoints and the cutoff estimate uses unconditional zero counts.

## The sharp interval and its square correction

Put \(z_\rho=\rho-1/2\), \(D=\partial_t\), and \(C=\sum_\rho e^{z_\rho t}/[\rho(1-\rho)]\). The integrated explicit formula gives \(R=C+E\) for the normalized prime ramp on \(t>0\), where
\[
 E(t)=e^{-t/2}\left(\log(2\pi)-\sum_{j\ge1}
                            \frac{e^{-2jt}}{2j(2j+1)}\right).
\]
The prime-power measure satisfies \(M_\psi=e^{t/2}dt-\sum_m\Lambda(m)m^{-1/2}\delta_{\log m}=(1/4-D^2)R\). Let \(F=(1/2-D)C\). Then \(F=\sum_\rho e^{z_\rho t}/\rho\) in distributions by differentiating the locally uniformly convergent expansion. The series for \(F\) converges in \(L^2\) on compact intervals, by the unit-cell bound below and \(\sum_\rho \log(|\gamma|+6)/|\rho|^2<\infty\). Thus \((D+1/2)F=M_\psi-(1/4-D^2)E\) and \(e^{r/2}F(r)\) has a locally bounded-variation representative; its distributional derivative is a locally finite measure. Here \((1/4-D^2)E=\sum_{j\ge1}e^{-(2j+1/2)t}\). [Integrated formula, equation (2)](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window) · [Prime-ramp measure, equation (5)](WeilCenteredOrdinaryPrimeRampTransfer.md#testing-the-signed-ordinary-prime-discrepancy)

Integration against \(\mathbf1_{(t,t+h]}(r)e^{(r-t)/2}t/(hr)\) gives the correct log weight at each atom. For the \((D+1/2)F\) part Stieltjes integration by parts gives, almost everywhere,
\[
 \mathcal V_h F(t)=\frac1h\left[
  \frac{t e^{h/2}}{t+h}F(t+h)-F(t)
       +\int_0^h\frac{t e^{u/2}}{(t+u)^2}F(t+u)\,du\right].              \tag{2}
\]
As an arithmetic check, the defining ramp gives \((1/2-D)R(t)=e^{-t/2}(e^t-\psi(e^t))\) away from its breakpoints. Substituting this expression into (2) gives the prime-power count deficit directly, since \(d(e^t-\psi(e^t))=e^t dt-\sum_m\Lambda(m)\delta_{\log m}\). This operator maps each \(e^{z_\rho t}/\rho\) to \(J_{\rho,h}\). For either \(p=1,2\), translations and the triangle inequality bound its \(L^p(I)\) norm by \(C h^{-1}\|F\|_{L^p([v,b+h])}\) for \(v\ge1,\ 0<h\le1\). The smooth remainder contributes \(O(e^{-5t/2})\) pointwise. This construction allows the unsmoothed interval endpoints without requiring pointwise convergence of the differentiated zero series.

The prime-power measure counts each \(p^j\) with weight \(1/j\) in the unweighted prime-count normalization. Passing from its deficit to \(Q_h\) adds the proper powers. The square term is \(t[\pi(e^{(t+h)/2})-\pi(e^{t/2})]/(2he^{t/2})\). Replace this difference by the corresponding logarithmic integral. The Vinogradov–Korobov bound on \(\vartheta(y)-y\) and partial summation against \(1/\log y\) bound the normalized error by \(O(v^C h^{-1}\exp[-c v^{3/5}(\log v)^{-1/5}])=O(e^{-\sqrt v})\) for absolute \(c,C>0\). The square main term becomes \((2h)^{-1}\int_0^h e^{u/2}t/(t+u)\,du=1/2+O(h)\). For \(j\ge3\) there are \(O(t)\) exponents and \(O(e^{(t+h)/3})\) possible bases per exponent, giving \(O(t^2 h^{-1}e^{-t/6})\) after normalization. Thus \(Q_h=1/2+\mathcal V_hF+O(e^{-\sqrt v})\) almost everywhere on \(I\). The positive sign and the factor \(1/2\) both come from counting ordinary primes. [Johnston and Yang, Theorem 1.4, equation (1.8)](https://arxiv.org/pdf/2204.01980#page=2)

## Tail bound in logarithmic mean square

On a unit time cell of center \(c_0\) the squared \(L^2\) norm of any finite sum \(\sum b_\rho e^{z_\rho t}\) is at most
\[
 C\sum_\rho |b_\rho|^2 e^{2c_0(\beta-1/2)}\log(|\gamma|+6).
\]
Indeed the Gaussian majorant for the cell gives entries bounded by \(C e^{-(\gamma-\gamma')^2/4}\) after extracting the amplitudes at the center. The unit-interval zero count bounds the row sum by \(O(\log(|\gamma|+6))\). Apply \(2xy\le x^2+y^2\), including repeated ordinates. This bound does not require a spacing estimate. [Gaussian integral and row estimate](WeilCenteredRampMovingHeight.md#a-uniform-gaussian-estimate)

Cover \([v,b+h]\) by \(O(b)\) unit cells with centers in \([v-1,b+2]\). For the primitive \(F\) use dyadic shells \(U<|\gamma|\le2U\) starting at \(T\), split if necessary at \(e^{2b}\). Put \(y=\log U\). On each unit cell, after paying the \(h^{-1}=e^{\sqrt v}\) in (2), a shell at \(U\ge e^{2b}\) costs \(O((1+y)e^{\sqrt v+b/2-y/2})\) in \(L^2\) by the ordinary \(O(U\log U)\) count and \(|1/\rho|\le U^{-1}\). The sum over these shells is exponentially small in \(b\). In the remaining shells, the zeros with \(\beta\le0.70\) cost \(O((1+y)e^{\sqrt v+b/5-y/2})\) per shell. This also decays exponentially, since \(y\ge b/2+\sqrt v-V/1000\).

Partition \(0.70<\beta<1\) into layers \(\sigma<\beta\le\sigma+\Delta\) with \(\Delta\le1/b\). The corrected Ramaré bound gives \(O(U^{(8/3)(1-\sigma)}(1+y)^4)\) zeros per layer, uniformly in \(\sigma\). By conjugation it suffices to count positive ordinates in the source estimate. For each nonempty layer, up to a polynomial in \(b\), the cell norm times \(h^{-1}\) is at most the exponential of
\[
 \begin{split}
 \sqrt v+b(\sigma-\tfrac12)+\left(\tfrac43(1-\sigma)-1\right)y+O(1)
 &\le -(1-\sigma)(b/3-4\sqrt v/3)+V/1000+O(1).
 \end{split}
\]
The coefficient of \(y\) is negative, so the lower endpoint \(y=\log T\) gives this inequality. For every zero here \(T<|\gamma|\le e^{2b}\). The verified zero-free region gives \(1-\sigma>1-\beta\ge[90b^{2/3}(\log b)^{1/3}]^{-1}\) eventually, since \(55.241\cdot 2^{2/3}<90\). Also \(b/3-4\sqrt v/3\ge0.32b\) eventually. The saving \((0.32/90-1/1000)V\) exceeds \(0.0025V\). The polynomial factors from the cells, shells, layers and window length are absorbed into the margin over \(V/1000\). The triangle inequality and Cauchy–Schwarz on each cell give (1) for both norms, including the correction errors above. The positive-part map is 1-Lipschitz. [Corrected Ramaré count, equation (1.5) and footnote 1](https://arxiv.org/pdf/2101.12263v1#page=2) · [Mossinghoff, Trudgian and Yang, Theorem 1.1](https://arxiv.org/pdf/2212.06867#page=2)

## How many zero responses suffice

There is a conjugation-invariant submultiset \(S_v\) of the zeros through \(T\) for which (1) still holds with \(\sum_{\rho\in S_v}\), and
\[
               \limsup_{v\to\infty}\frac{\log(1+\#S_v)}b\le\frac{18}{85}.
                                                                         \tag{3}
\]
For comparison, the full zero count through \(T\) has logarithm \(b/2+o(b)\). Retain the finitely many ordinates \(|\gamma|\le1\). In each dyadic shell \(U<|\gamma|\le\min(2U,T)\), \(U=2^j,\ j\ge0\), put \(d=(\beta-1/2)_+\) for a given occurrence and let \(r\) count all occurrences with displacement at least \(d\) in that shell. With \(y=\log U\), discard the occurrence when
\[
                    bd\le y-\tfrac12\log r-2\log(1+y)-2\sqrt v .
\]
For each discarded term, \(h^{-2}|\rho|^{-2}e^{2c_0(\beta-1/2)}\ll e^{-2\sqrt v}(1+y)^{-4}/r\). The ranks include ties, so \(\sum 1/r\le1+\log(\#\text{shell})\ll1+y\) in an occupied shell. Applying the Gaussian estimate to all discarded terms at once, including cross-shell pairs, gives a squared cell bound after the \(h^{-2}\) factor of \(O(e^{-2\sqrt v}\sum_{j\ge0}(1+j)^{-2})\). Equation (2) therefore costs \(O(b e^{-\sqrt v})\) in either norm for the discarded responses.

For \(d=0\), the ordinary zero count shows that a retained term must have \(y=O(\sqrt v+\log b)\); these terms have subexponential count. For \(d>0\) use the density exponent \(A(\sigma)=3(1-\sigma)/(2-\sigma)\) on \([1/2,7/10]\) and \(A(\sigma)=15(1-\sigma)/(3+5\sigma)\) on \([7/10,1]\). If a layer \([\sigma,\sigma+\eta]\) of a fixed finite mesh contains a retained term with \(d>0\), its rank and that layer's count are each \(O_{\eta,\epsilon}(\exp[(A(\sigma)+\epsilon)y])\). At \(\sigma=1/2\) use ordinary counting. Consequently \((1-A(\sigma)/2)y\le b(\sigma-1/2)+O((\eta+\epsilon)b)+O_{\eta,\epsilon}(\sqrt v+\log b)\). Here \(y=O(b)\) and \(1-A/2\ge1/2\). The logarithm of the count divided by \(b\) is bounded in the upper limit, on sending the mesh width and \(\epsilon\) to zero after summing \(O(b)\) shells, by the maximum of \((\sigma-1/2)A/(1-A/2)\). The two formulas for this ratio are
\[
 \frac{6(\sigma-1/2)(1-\sigma)}{1+\sigma},
 \qquad \frac{30(\sigma-1/2)(1-\sigma)}{25\sigma-9}.
\]
Their derivative signs are the signs of \(2-2\sigma-\sigma^2\) and \(-25\sigma^2+18\sigma-1\), respectively. The first is positive on its interval and the second negative on its interval. The common value \(18/85\) at \(7/10\) proves (3). [Ingham, *On the estimation of \(N(\sigma,T)\)*, 1940](https://doi.org/10.1093/qmath/os-11.1.201) · [Guth and Maynard, v2, Theorem 1.2 and its combination with Ingham](https://arxiv.org/html/2405.20552v2#S1.Thmthrm2)

## Which zero responses already have subexponential positive mass?

For \(0\le\delta\le1/2\), let \(A\) be any conjugation-invariant submultiset of the zeros with \(\beta\le1/2+\delta\), including multiplicities. Uniformly in \(A,\delta\),
\[
 \left\|\sum_{\rho\in A}J_{\rho,h}\right\|_{L^1(I)}
 \ll (1+b-v)(1+\sqrt v)\exp\!\left(\delta(b+2)+\sqrt v/2\right).       \tag{4}
\]
To prove this, split at \(G=1/h\). Below and including \(G\), use the integral defining \(J_{\rho,h}\) directly. Its sum is the average over \(0\le u\le h\) of \(e^{u/2}t/(t+u)\) times \(\sum e^{z_\rho(t+u)}\). The weight is bounded by \(e^{1/2}\). On each translated unit cell covering \(I+u\), the Gaussian bound and \(O(G\log(2G))\) zeros give an \(L^2\) norm at most \(C e^{\delta(b+2)}\sqrt G\log(2G)\) for the exponential sum. The centers can be chosen positive and at most \(b+2\), uniformly in \(u\). Minkowski's inequality yields the same bound for the averaged responses on each original cell.

Above \(G\), use the primitive with coefficients \(1/\rho\) in (2). Dyadic summation of the ordinary zero count gives \(\sum_{|\gamma|>G}\log(|\gamma|+6)/|\rho|^2\ll G^{-1}\log^2(2G)\). Thus on every required unit cell the primitive has \(L^2\) norm \(O(e^{\delta(b+2)}G^{-1/2}\log(2G))\), also for any submultiset. Formula (2) costs \(O(h^{-1})=O(G)\), giving the same bound as for the low part. The weighted square sum also proves convergence for infinite submultisets on the cells. Passing from \(L^2\) to \(L^1\) on each unit cell and summing \(O(1+b-v)\) cells proves (4).

In particular, let \(S_v^*=\{\rho\in S_v:\beta>1/2+1/\sqrt v\}\), with multiplicities inherited from (3). The omitted part of \(S_v\) satisfies (4) with integrated absolute cost \(e^{O(\sqrt v)}\). Together with (1), positive-part contraction and the \(O(b-v)\) square main term, this gives
\[
 \left|\int_I(Q_h)_+\,dt-
       \int_I\left(\sum_{\rho\in S_v^*}J_{\rho,h}\right)_+\,dt\right|
       \le e^{O(\sqrt v)}.
\]
For nonnegative masses \(P,P'\), the corresponding difference of \(\log(1+P)\) and \(\log(1+P')\) is at most \(\log(1+|P-P'|)\) in absolute value. The two masses therefore have the same logarithmic rate after division by \(v\), including along the selected cofinal starts. This removes all left-hand and critical-line zeros, all ordinates through the verified height \(3\cdot10^{12}\), and the stated narrowing strip to the right. The subexponential removal cost is larger than the vanishing additive error of (1). [Platt and Trudgian, Theorem 1](https://arxiv.org/pdf/2004.09765#page=2) · [Rate of the ordinary-prime positive mass](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts)

Every fixed right-hand zero eventually passes both retention rules and has a nonzero limiting short-interval multiplier. The positive mass of the remaining sparse sum on a cofinal sequence is open. The ramp itself has two powers of ordinate decay, whereas the sharp ordinary-prime interval supplies one reciprocal ordinate and costs \(h^{-1}\). These are analytic estimates. An enumeration at the growing cutoff, end-to-end Lean verification, and independent human review are NOT_RUN. [Two-power ramp comparison](WeilCenteredRampIntermediateBand.md#removing-zeros-with-a-small-integrated-error)
