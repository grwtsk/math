# The positive part of the large-prime discrepancy

grwtsk contributors

Use the ordinary-prime discrepancy \(D_N\) with \(w(y)=1-\{y\}\), \(c_2=2+\zeta(1/2)\), and the normalization
\[
 D_N(t)=x^{-1/2}\left(\sum_{N<m\le x}w(x/m)
            -\sum_{N<p\le x}\log p\,w(x/p)\right)-c_2,\qquad x=e^t .
\]
For fixed \(B>0\) take the unbounded set of integers \(N\) with \(0\le\vartheta(N)-N<1\), and set \(v=\log[N^{3/2}(\log N)^{B+1/2}]\). The large-prime comparison gives \(\int_v^\infty|D_N-R|\ll_B(\log N)^{-B}\) for the principal ramp \(R\). In particular the unconditional bound \(\int_v^{3v/2}(D_N)_+\ll_B\exp(3v/4-0.35v^{3/5}/(\log v)^{1/5})\) follows from the existing whole-band estimate. A zero exponential rate remains to be shown. [Large-prime comparison](WeilCenteredRampLargePrimeBand.md) · [Whole-band upper bound](WeilCenteredRampIntermediateBand.md#a-direct-upper-bound-on-the-mass-of-the-whole-band)

## A criterion using ordinary prime counts

Take \(I_v=[v,b]\) with either \(b=3v/2\) or \(b=v+\log v\), and write \(\tau=\lim b/v\). Fix one \(0<h=h(v)\le1\) for all \(t\in I_v\), with \(\log(1/h)=o(v)\). The choice \(h=e^{-\sqrt v}\) works. With \(x=e^t\), define
\[
 Q_h(t)=\frac{t}{h\sqrt x}
  \left(\int_x^{e^h x}\frac{dy}{\log y}
             -\#\{p\text{ prime}:x<p\le e^h x\}\right).
\]
This uses unit weight for every prime in a single interval beyond \(N\). Keeping the integral as printed matters at the precision in question. Write \(\Theta=\sup_\rho|\Re\rho-1/2|\) over nontrivial zeta zeros. Then
\[
 \lim_{v\to\infty}\frac{\log(1+\int_{I_v}(Q_h)_+\,dt)}v=\tau\Theta.      \tag{1}
\]
Here \(v\) can be any large real number. In particular the ordinary limit in (1) equals the known rate for \(D_N\) on the selected windows. An independent proof of a zero lower limit for this count deficit on an unbounded sequence would suffice for the original problem. This is a comparison of rates. The separate compact-kernel result gives an additive approximation using **weighted** local primes. [Local prime kernel](WeilCenteredRampLocalPrimeKernel.md)

At \(h=e^{-\sqrt v}\), the centered second moment can be restricted to prime separations larger than \(e^{\sqrt v}\) at subexponential cost. Vaughan's identity and a mean-square estimate also remove the Type I terms from the sharp count after including their continuous contributions. On the zero side only a sparse set with \(\Re\rho>1/2+1/\sqrt v\) can affect its exponential rate. The finite estimates specify which of their windows can satisfy the cutoff selection rule. [Prime pairs and balanced bilinear sum](WeilCenteredPrimeCountPairs.md) · [Unconditional zero-band estimates](WeilCenteredPrimeCountZeroBand.md) · [Finite ordinary-prime bounds](WeilCenteredPrimeCountFiniteWindows.md)

### Upper bound from the convergent ramp formula

Let \(F(x)=G(x)/x=x^{-1/2}R(\log x)\). The explicit formula for \(R(t)\) contains \(a_\rho e^{z_\rho t}\) per zero, where \(z_\rho=\rho-1/2\) and \(a_\rho=1/[\rho(1-\rho)]\). Its elementary remainder and its first derivative are \(O(e^{-t/2})\) for \(t\ge1\), by the convergent series over trivial zeros. For \(0<\delta\le1/2\), splitting at \(|\Im\rho|=1/\delta\) gives
\[
 |R(t+\delta)-R(t)|\ll e^{\Theta t}\delta\log^2(2/\delta).
\]
Indeed \(|e^{\delta z}-1|\ll\min(1,\delta|z|)\) in the zero strip. Ordinary zero counting bounds the sum of reciprocal heights up to \(T\) by \(O(\log^2(2T))\) and the reciprocal-square tail by \(O(\log(2T)/T)\). At \(\delta=\log(1+1/x)\) this gives \(|F(x+1)-F(x)|\ll x^{\Theta-3/2}\log^2 x\), including the change of the prefactor. [Principal-ramp explicit formula](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

The defining prime sum gives \(F'(y)=(\psi(y)-y)/y^2\) almost everywhere, with \(F\) locally absolutely continuous. Across \([x,x+1]\) the numerator differs from \(\psi(x)-x\) by \(O(\log x)\). Integrating the derivative therefore gives \(|\psi(x)-x|\ll x^{1/2+\Theta}\log^2 x\). Chebyshev's bound for proper prime powers and partial summation give \(|\pi(x)-\int_2^xdy/\log y|\ll x^{1/2+\Theta}\log x\). Consequently \(|Q_h(t)|\ll h^{-1}(1+t)^2e^{\Theta t}\) for \(t\ge2\). The window length and \(h^{-1}\) cost \(e^{o(v)}\), proving the upper bound in (1).

### Removing the logarithmic weights without losing the sign

Introduce the locally finite signed measures on log position
\[
 M_\theta(dr)=e^{r/2}dr-\sum_p\frac{\log p}{\sqrt p}\,\delta_{\log p}(dr),
 \qquad
 M_\psi(dr)=e^{r/2}dr-\sum_{m\ge2}\frac{\Lambda(m)}{\sqrt m}\,\delta_{\log m}(dr).
\]
Their difference \(M_\theta-M_\psi\) is positive. In distributions \(M_\psi=(1/4-\partial_r^2)R\), as follows by differentiating each prime ramp and its center. Set \(B_h(u)=h^{-1}e^{u/2}{\bf1}_{[0,h]}(u)\). Almost everywhere on the windows,
\[
 Q_h(t)=t\int B_h(r-t)\,r^{-1}\,dM_\theta(r).
\]
The value at a prime endpoint is immaterial to the mass integral. For a nonnegative smooth compactly supported \(k\), write \(k_s(t)=k(t-s)\). Use the test
\[
 \ell_s(t)=(B_h*k_s)(t)+\frac{((uB_h)*k_s)(t)}{t}
\]
on its support, which lies in \(t>1\) for large \(s\), and put it equal to zero outside. Here \((uB_h)(y)=yB_h(y)\). Both terms are nonnegative. The support lies within a fixed distance of \(s\), and \(\|\ell_s\|_\infty\ll_k1\) uniformly for \(0<h\le1\). For ordinary convolution the identity \(r(f*g)=(uf)*g+f*(ug)\) gives exactly
\[
 B_h*(t\ell_s)(r)=r(B_h*B_h*k_s)(r).
\]
Fubini on compact supports yields the one-sided estimate
\[
 \int\ell_s(t)Q_h(t)\,dt
   =\int (B_h*B_h*k_s)\,dM_\theta
   \ \ge\ \int (B_h*B_h*k_s)\,dM_\psi .                                  \tag{2}
\]
A naive replacement of each \(\log p\) by \(\log x\) need not be accurate on the square-root scale. The second term of \(\ell_s\) accounts exactly for the varying factor \(r=\log p\).

Fix a zero with \(z_*=d+i\gamma_*\), \(d,\gamma_*>0\). Use the compact nonnegative smooth probability density \(k\) whose bilateral Laplace transform is nonzero there and vanishes on every other quartet with \(|\Re z|>d/2\). Its construction uses the unconditional Ingham density bound and convolution with a smooth probability bump. Pair the ramp formula with \((1/4-\partial_r^2)(B_h*B_h*k_s)\). The derivative contributes \(1/4-z_\rho^2=\rho(1-\rho)\), canceling the denominator. The two short intervals contribute the multiplier
\[
 A_h(\rho)^2=\left(\frac{e^{h\rho}-1}{h\rho}\right)^2 .
\]
This factor stays bounded throughout the strip for \(h\le1\). At any fixed nontrivial zero its modulus is bounded below uniformly over \(0<h\le1\), by \(\Re\rho>0\) and its limit one at \(h=0\). Smoothness of \(k\) gives rapid decay of its transform uniformly on the strip, so the differentiated series is absolutely summable including multiplicities. The elementary remainder costs \(O_k(e^{-s/2})\) since the \(L^1\) norms of the test and its second derivative are bounded uniformly in \(h\). [Construction of the quartet filter](WeilCenteredSparseFrequencyProbes.md#isolating-a-quartet-without-a-separation-assumption-on-all-zeros)

The last integral in (2) is consequently \(2e^{ds}\Re(c_h e^{i\gamma_*s})+O_\rho(e^{ds/2})\), with \(\inf_h|c_h|>0\). Choose a full period near \(b\), leaving enough room for the translated tests inside \(I_v\), and choose \(s\) in it to realize the positive amplitude. This gives \(\int_{I_v}(Q_h)_+\gg_\rho e^{db}\) on every sufficiently late window, uniformly even over all \(0<h\le1\). Taking the supremum over fixed right-hand zeros proves the lower bound in (1). When \(\Theta=0\), nonnegativity of the logarithm suffices.

The supplied Markdown manuscript *Phase-Modulated Dyadic Mellin Filters for the Dirichlet Beta Function*, §§2, 4–5, uses the nonvanishing box multiplier for \(L(s,\chi_4)\) at fixed width and makes its arithmetic conclusion conditional on a subpower bound on a squared energy. Its source SHA-256 is `7598fc517ab7745db04819c01f8f0279c4e50e7d59ec3971e3d47fe0f5d9d900`. Equation (2) uses ordinary primes for zeta, subtracts the principal main term, allows shrinking widths, and applies to the positive part.

### How short the test can be

At the much smaller width \(h=b e^{-b}\) the count deficit itself has positive mass \(\asymp e^{b/2}\), unconditionally. For \(t\in[b-3,b-2]\), the log positions whose interval contains a prime have total length at most \(h\pi(e^{b-2+h})=e^{-2}+o(1)\) by the prime number theorem. On the complement, \(Q_h(t)\asymp e^{b/2}\). The upper bound follows on the whole window from \((Q_h)_+\le e^{t/2}(e^h-1)/h\). Thus making the interval so short that it is often empty can itself give an exponential deficit. The slowly shrinking width in (1) avoids this obstruction.

## Replacing the integer sum by a continuous integral

For \(1\le N\le x\) one has uniformly
\[
 \sum_{N<m\le x}w(x/m)=\int_N^x w(x/u)\,du+O(x^{1/3}\log(2x)).
\]
To see this, take Saffari–Vaughan's distribution theorem for \({x/m}\) at \(1\le y\le x\), first with \(y=x\) and then with \(y=N\). For a threshold \(0\le\alpha\le1\), the continuous main term is \(\int_0^y{\bf1}_{\{x/u\}<\alpha}\,du\), where the braces inside the inequality denote fractional part. Substituting \(z=x/u\) and splitting into unit strips gives their \(yF(\alpha,x/y)\), including the possible first partial strip. Integrate in \(\alpha\) to recover \(w\), also at integers. The integrated absolute error of replacing the integer sum in normalized \(D_N\) on \(t\ge v\) is consequently \(O((1+v)e^{-v/6})\). [Saffari and Vaughan, Part I, definition (1.9)](https://www.numdam.org/article/AIF_1976__26_4_115_0.pdf#page=3) · [Part II, Theorem 1 and Corollary 1.1](https://www.numdam.org/article/AIF_1977__27_2_1_0.pdf#page=3)

Their Theorem 10 directly treats the analogous ordinary-prime sum weighted by \(\log p\), with \(x^{6/11+\epsilon}<y\le x\). Already at \(y=x\) its allowance, after the normalization of \(D_N\), has size \(\sqrt x\exp[-c_\epsilon(\log x/\log\log x)^{1/3}]\). The exponent divided by \(\log x\) tends to \(1/2\). Thus the power saving for the integer term does not provide the prime estimate needed on these windows. [Part II, Theorem 10, equations (1.27)–(1.28)](https://www.numdam.org/article/AIF_1977__27_2_1_0.pdf#page=8)

## Integer cells

Put \(a_m=1-{\bf1}_{m\text{ prime}}\log m\). On each cell \(k\le x<k+1\), \(k\ge N\), the numerator before the square correction is exactly \(A_k-B_k x\), where
\[
 A_k=\sum_{N<m\le k}a_m(1+\lfloor k/m\rfloor),\qquad B_k=\sum_{N<m\le k}a_m/m.
\]
Every floor is constant up to the next integer. The jump at integer \(n>N\) is \(\sum_{m\mid n,\,m>N}a_m\), including the newly admitted \(m=n\). Equivalently \(B_n-B_{n-1}=a_n/n\) and \(A_n-A_{n-1}=a_n+\sum_{m\mid n,\,m>N}a_m\). At \(z=\sqrt x\), the sign of \(D_N\) is the sign of \(A_k-c_2 z-B_k z^2\), and a primitive of \(D_N\,dt\) on that cell is \(-2A_k/z-2B_k z-2c_2\log z\). These identities give a finite test of the positive mass even when a sign change lies between adjacent integer readings. [Lean cell formulas](WeilCenteredRampPrimeCells.lean)

For a direct finite check take \(N=16\), \(X=256\), and the full window \([\log256,\log4096]\). The value \(B=\log4/\log\log16-1/2\) in the starting-radius formula is positive. At 192-bit precision, the integrated positive part of raw \(D_{16}\) lies strictly between 0.28933723797716 and 0.28933723797720. The same integral for \(D_{16}+(16-\vartheta(16))/(2\sqrt x)\) lies between 0.48447351292831 and 0.48447351292833. The fixture encloses the signs on all 3,840 cells and compares selected cell values against trial division and the original sums. Here \(\vartheta(16)<16\), so this example checks the arbitrary-cutoff arithmetic and does not witness the required unbounded sequence. [Finite integral fixture](../../../scripts/verify_weil_large_prime_discrepancy.py)

The supplied *Weil positivity from signed transfer slices* (5 December 2026, §12, pp. 18–19, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`) leaves its corrected finite Schur inequality (9.4) on an exhausting sequence as the independent comparison. The companion Schur manuscript (5 December 2026, p. 2 and §6.3) uses external RH to prove that its finite searches eventually succeed on every support window. Neither result gives the cofinal estimate for the positive short-interval deficit above. The cell module and interval fixture check the stated finite formulas. End-to-end Lean verification and independent human review of (1)–(2) are `NOT_RUN`. A subexponential upper bound on the positive mass of the actual \(D_N\) or \(Q_h\) on an unbounded sequence is still open here. [Schur dependencies](WeilCenteredSchurExhaustion.md)
