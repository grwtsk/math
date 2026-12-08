# A power saving for a fixed badly approximable shift selector

grwtsk contributors

Let \(\xi\) satisfy \(\|j\xi\|\ge c_\xi/j\) for every positive integer \(j\), where \(\|\cdot\|\) denotes circle distance to zero. For example \(\xi=(\sqrt5-1)/2\) works with \(c_\xi=1/3\). If \(a\) is a nearest integer to \(j\xi\) and \(\xi'\) is its algebraic conjugate, \(|(a-j\xi)(a-j\xi')|\) is a nonzero integer and \(|a-j\xi'|\le j\sqrt5+1/2<3j\).

Use the log windows \([v,b]\), \(b=3v/2\) or \(b=v+\log v\), with \(h=e^{-\sqrt v}\), \(x=e^t\), \(Y=e^h x\), \(U=Y-x\), \(J=(x,Y]\) and \(g_n=1/\log n\). Take \(a_n=\mathbf1_{\mathbb P}(n)-g_n\) and
\[
 B(n,d)=a_na_{n+d}-(\mathfrak S(d)-1)g_ng_{n+d},
\]
including the usual prime-pair singular series and both observed single-prime marginals. On each \(J\) choose any interval \(D_t\) of positive integer shifts through \(U\), with measurable endpoints in \(t\). Denote the unfiltered sum by
\[
 E(D)=2\int_v^b\frac{t^2}{h^2x}\sum_{d\in D_t}\sum_{x<n\le Y-d} B(n,d)\,dt .
\]
Write \(S_\xi(D,r)\) for the same sum restricted by \(\|d\xi\|\le r\), \(0\le r\le1/2\). On all sufficiently late windows, uniformly in \(D_t\) and \(r\), one has for an absolute \(C\)
\[
          |S_\xi(D,r)-2r E(D)|\ll_\xi v^C\exp(2b/3+2\sqrt v).          \tag{1}
\]
This gives a pointwise estimate for a named choice of \(\xi\). The smaller almost-everywhere discrepancy in the earlier criterion has a separate quantifier. [Metric discrepancy for the original phase-zero statistic](WeilCenteredPrimePairPhases.md#discrepancy-of-subsets-of-the-actual-interior-separations)

## Fourier coefficients of the empirical correlation

Work first at one fixed \(t\), write \(X=x\), \(M=\lfloor X^{1/3}\rfloor\), and \(e(u)=\exp(2\pi i u)\). Put \(P(\theta)=\sum_{n\in J} a_ne(n\theta)\). The positive-frequency part of \(|P|^2\) on the interval \(D_t\) is
\[
 P_D(\theta)=\sum_{d\in D_t} e(d\theta)\sum_{x<n\le Y-d}a_na_{n+d}.
\]
It is the convolution of \(|P|^2\) with \(\sum_{d\in D_t}e(d\theta)\). The modulus of that kernel is at most \(C\min(1+U,1/\|\theta\|)\), uniformly even when the shift interval starts above \(x^{99/100}\).

For each dyadic block \(H\le m<2H\) with \(m\le M\), use neighborhoods \(\|\theta-m\xi\|\le w=X^{-2/3}/H\). Throughout these neighborhoods \(\theta\) has a reduced rational approximation satisfying
\[
 c'_{\xi}X^{1/3}<q\le X^{2/3},\qquad |\theta-a/q|\le q^{-2}
\]
after choosing a representative modulo one. Indeed Dirichlet approximation with \(Q=\lfloor X^{2/3}\rfloor\) supplies \(q\le Q\) with \(\|q\theta\|\le1/Q\). Reduce the fraction if necessary. For \(q\le c'_{\xi}X^{1/3}\) the Diophantine bound gives
\[
 \|q\theta\|\ge\frac{c_\xi}{2qH}-qw
   \ge \big(c_\xi/(2c'_\xi)-c'_\xi\big)X^{-1/3}/H>1/Q
\]
for sufficiently small fixed \(c'_\xi>0\), since \(H\le X^{1/3}\).

For any real \(z\in[X,Y]\), Vaughan's bound for \(\sum_{p\le z}(\log p)e(p\theta)\) is
\(\ll(z/\sqrt q+z^{4/5}+\sqrt{zq})(\log z)^4\). Partial summation on \((X,Y]\) gives an ordinary-prime sum \(\ll_\xi X^{5/6}(\log X)^4\). The subtracted lattice density contributes \(O_\xi(X^{1/3})\), by monotonicity of \(g_n\), geometric summation, and \(\|\theta\|\ge c_\xi/m-w\gg_\xi X^{-1/3}\). Thus the same bound holds for \(P(\theta)\) in every indicated neighborhood. [Vaughan, *The Hardy–Littlewood Method*, 2nd ed., §3.1, (3.1) and Theorem 3.1](https://doi.org/10.1017/CBO9780511470929.006)

For a fixed \(m\) the neighborhood contributes \(O_\xi(X^{5/3}(\log X)^9)\) to the convolution estimate for \(|P_D(m\xi)|\), since the kernel has integral of its absolute value \(O(\log X)\). For the complements, sum over \(m\) before integrating. In this block the points \(m\xi\) are separated by at least \(c_\xi/H\). For any \(\theta\), the sum of \(1/\|\theta-m\xi\|\) over distances exceeding \(w\) is \(O_\xi(w^{-1}+H\log(2H))\). This follows by listing distances in increasing order, bounding the nearest two by \(1/w\) each, and using the spacing for the rest. Dividing by \(H\) makes this \(O_\xi(X^{2/3}+\log X)\). Orthogonality gives \(\int |P|^2=\sum_{n\in J}|a_n|^2\ll X\). Combining the two regions and then summing the dyadic blocks gives
\[
          \sum_{m=1}^M\frac{|P_D(m\xi)|}{m}\ll_\xi X^{5/3}(\log X)^{10}. \tag{2}
\]

## The singular series and the sharp arc

For the model put \(f(s)=\prod_{p\mid s}(p-2)^{-1}\) on odd squarefree \(s\), including \(f(1)=1\), and zero elsewhere. The product formula gives \(\mathfrak S(d)=2C_2\sum_{2s\mid d} f(s)\), \(\sum_{s\le T} f(s)\ll\log^2(2T)\), and \(\sum_{s>T} f(s)/s\ll T^{-1}\log^2(2T)\). For \(m\le M\), split at \(T=\sqrt{X/m}\). For \(s\le T\) the inner progression sum of \(e(2msj\xi)\) is \(O_\xi(ms)\) by the lower bound on \(\|2ms\xi\|\). For \(s>T\) use its length \(O(X/s)\). The pure exponential sum for the subtracted constant is \(O_\xi(m)\). Uniformly for \(D'\le U<X\) this gives
\[
 \left|\sum_{1\le d\le D'}(\mathfrak S(d)-1)e(md\xi)\right|
          \ll_\xi \sqrt{Xm}\log^2(2X).
\]
The weight \(\sum_{x<n\le Y-d}g_ng_{n+d}\) is nonnegative and decreasing in \(d\), and at most \((U+1)/t^2\). Partial summation on \(D_t\) therefore puts the model within the bound (2), even after summing the harmonics with weight \(1/m\). [Divisor expansion and tail](WeilCenteredPrimePairProgressions.md#the-singular-series-in-the-same-classes)

Convolve the indicator of \([-r,r]\) on the circle with the Fejér kernel of order \(M\). Its constant coefficient is \(2r\) and its cosine coefficients are \(O(1/m)\) for \(1\le m<M\). At distance \(s>0\) from the nearer boundary point the approximation error is \(O(\min(1,1/(Ms)))\), by integrating the kernel tail. At the boundary use the bound one. Since the points \(d\xi\), \(1\le d\le U\), are separated by at least \(c_\xi/X\), the sum of these errors is \(O_\xi(1+(X/M)\log(2X))\) uniformly in \(r\). To see this, use spacing to bound the number within \(1/M\) of either edge, then sum the reciprocal-distance bound in doubling bands. Each doubled coefficient at shift \(d\) has absolute value \(O(X)\), since \(\mathfrak S(d)\ll\log^2(2d)\) and \(g_ng_{n+d}\le t^{-2}\). Hence the replacement costs \(O_\xi(X^{5/3}\log(2X))\) for the actual signed correlations. At \(r=0,1/2\) the centered discrepancy vanishes directly. Using (2) for the polynomial, then multiplying by \(t^2/(h^2x)\) and integrating, proves (1).

For the requested \(2r=p_v=e^{-v/\log v}\) and \(D_t=(x^{99/100},U-h\sqrt{x}/v^2]\cap\mathbb Z\), this error is smaller than \(p_v\exp(b-2(d+c)W(b))\) by an exponential factor for any fixed positive \(d,c\) and \(W(b)=b^{3/5}(\log b)^{-1/5}\). Consequently the cofinal improved upper estimate for the unfiltered band, multiplied by \(p_v\), also holds for every fixed badly approximable selector, including the example above. A possible phase discrepancy of rate \(2b/3\) still exceeds the desired precision. The almost-everywhere result and (1) both leave the positive common contribution to be bounded. Lean verification and independent human review of (1) are NOT_RUN. [Cofinal estimate for the actual prime count and selected starts](WeilCenteredPrimePairCofinalSaving.md)
