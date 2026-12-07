# Distribution of the phase-zero prime-pair remainder among residue classes

grwtsk contributors

Let \(v\) be sufficiently large, \(b=3v/2\) or \(b=v+\log v\), \(h=e^{-\sqrt v}\), \(L=1/h\), \(x=e^t\), \(Y=e^h x\), \(U=Y-x\), and \(J=(x,Y]\) for \(v\le t\le b\). Write \(K(t)=t^2/(h^2x)\), \(g_n=1/\log n\), \(a_n=\mathbf1_{\mathbb P}(n)-g_n\), and
\[
 B(n,d)=a_na_{n+d}-(\mathfrak S(d)-1)g_ng_{n+d},
\]
with the ordinary prime-pair singular series. For any measurably chosen interval of integer shifts \(D_t\subset(L,U]\), including the empty interval, let
\[
 E_v(D)=2\int_v^b K(t)\sum_{d\in D_t}\sum_{x<n\le Y-d}B(n,d)\,dt .
\]
Define \(E_{v,p,r}(D)\) by retaining only \(d\equiv r\pmod p\) in this sum, with the same factor two and the same ordering \(d>0\). The two prime indicators and both observed single-prime marginals are present in these definitions. [Original phase-zero remainder and strict cutoff](WeilCenteredPrimePairSingularSeries.md#the-remaining-covariance-of-actual-primes)

Set \(R=e^{b/2}\) and let \(\mathcal P_R\) be the primes in \([R,2R]\). The phase-zero remainder satisfies
\[
 \frac1{\#\mathcal P_R}\sum_{p\in\mathcal P_R}
   \sup_{r\bmod p,\,D}
     \left|E_{v,p,r}(D)-\frac{E_v(D)}p\right|
       \ll \frac{(b-v)v^3}{h}.                                           \tag{1}
\]
Consequently, except for a proportion \(O(1/v)\) of these moduli, the absolute difference is \(O((b-v)v^4/h)=e^{o(v)}\) simultaneously for every oriented residue class and every such choice of shift bands. The good moduli may depend on \(v,b\). In particular the signed sum weighted by \(\mathbf1_{p\mid d}-1/p\) has this bound on the entire interior range. Near \(t=b\), the class \(0\pmod p\) contains order \(he^{b/2}\) shifts in any fixed positive fraction of \((L,U]\).

## The empirical correlations

Put \(e(u)=e^{2\pi i u}\), \(S_t(\alpha)=\sum_{n\in J}a_ne(n\alpha)\). The Fourier coefficient at positive \(d\) of \(|S_t|^2\) is \(\sum_{x<n\le Y-d}a_na_{n+d}\). For any consecutive integer set \(D\subset(0,U]\), projection onto these coefficients convolves \(|S_t|^2\) with \(\sum_{d\in D}e(d\alpha)\). The finite geometric sum has absolute value bounded by
\[
 H_U(\beta)=\min(1+U,\|\beta\|^{-1}),\qquad
 \int_{\mathbb R/\mathbb Z}H_U\ll\log(2+U),
\]
where the value at zero is \(1+U\). Insert \(\mathbf1_{d\equiv r\ (p)}-1/p=p^{-1}\sum_{j=1}^{p-1} e(j(d-r)/p)\). For each \(t,p\) the absolute value of the balanced empirical sum, including its factor two, is bounded uniformly in \(r,D\) by
\[
 \frac2p\int_{\mathbb R/\mathbb Z} H_U(\beta)
              \sum_{j=1}^{p-1}|S_t(j/p-\beta)|^2\,d\beta.                \tag{2}
\]
This projection retains the oriented positive shifts, so it also handles a single nonsymmetric residue.

Across all \(p\in\mathcal P_R\), \(1\le j<p\), the points \(j/p-\beta\) are separated on the circle by at least \((4R^2)^{-1}\). The additive large sieve bounds their total square sum by \((U+2+4R^2)\sum_{n\in J}|a_n|^2\). Here \(U\ll he^b\ll R^2\) and \(\#\mathcal P_R\gg R/\log R\) by the prime number theorem. The interval contains \(O(U/t)\) primes since the Brun–Titchmarsh bound gives \(O(U/\log U)\) and \(\log U=t-\sqrt v+O(h)\asymp t\). Thus \(\sum |a_n|^2\ll U/t\). Averaging (2), multiplying by \(K(t)\) and integrating costs
\[
 \ll\log R\int_v^b K(t)\log(2+U)\frac{U}{t}\,dt
       \ll (b-v)v^3/h .
\]
The positive majorant in (2) is independent of the shift interval and residue. It controls even bands chosen separately for each modulus and residue. [Montgomery and Vaughan, *The large sieve*, Theorems 1–2, (1.4) and (1.12)](https://personal.science.psu.edu/rcv4/personal/Publications/large_sieve.pdf#page=1)

## The singular series in the same classes

Let \(f(s)=\prod_{\ell\mid s}(\ell-2)^{-1}\) on odd squarefree positive integers, with \(f(1)=1\), and zero otherwise. Put \(C_2=\prod_{\ell>2\ {\rm prime}}(1-(\ell-1)^{-2})\). The divisor expansion and its elementary average bounds are
\[
 \mathfrak S(d)=2C_2\sum_{2s\mid d}f(s),\qquad
 \sum_{s\le T} f(s)\ll\log^2(2T),\qquad
 \sum_{s>T}\frac{f(s)}s\ll\frac{\log^2(2T)}T \quad(T\ge1).
\]
The middle inequality follows from \(f(s)\le(3/2)\tau(s)/s\), and the last by partial summation. The Euler product gives \(C_2\sum_s f(s)/s=1\). For an odd prime \(p\) the fraction of this sum supported on \(p\mid s\) is \((p-1)^{-2}\), by the local Euler factor. [Divisor expansion and proof of the average bound](WeilCenteredPrimePairPhases.md#averaging-over-phase-uniformly-in-the-window-start)

For real \(T\ge1\), counting \(d\le T\) with \(2s\mid d\), \(d\equiv r\pmod p\) gives \(T/(2sp)+O(1)\) if \(p\nmid s\). When \(p\mid s\) it gives \(T/(2s)+O(1)\) for \(r=0\) and zero otherwise. Sum the rounding errors for \(s\le T\), then extend the main terms using the tail bound above. Uniformly in \(p,r,T\),
\[
 \sum_{\substack{1\le d\le T\\d\equiv r\ (p)}}\mathfrak S(d)
  =\frac{T}{p}\kappa_{p,r}+O(\log^2(2T)),\qquad
 \kappa_{p,0}=\frac p{p-1},\quad
 \kappa_{p,r}=1-\frac1{(p-1)^2}\quad(r\ne0).
\]
The same argument without a residue condition gives \(\sum_{d\le T}\mathfrak S(d)=T+O(\log^2(2T))\). Subtracting the integer counts bounds the cumulative sum of
\((\mathbf1_{d\equiv r\ (p)}-1/p)(\mathfrak S(d)-1)\) in absolute value by \(O(T/p^2+\log^2(2T))\).

For each \(n\in J\), intersect the chosen shift interval with \(d\le Y-n\) and apply partial summation against the decreasing \(g_{n+d}\le1/t\). Summing the outer weights \(g_n\) bounds the balanced model contribution before normalization by \(O((U/t^2)(U/p^2+\log^2(2+U)))\). After multiplication by \(K(t)\) and integration the cost is \(O(e^b/p^2+(b-v)v^2/h)\), uniformly for each \(p\in\mathcal P_R\). This proves (1) with the original singular series. Markov's inequality gives the stated exceptional proportion.

## Interior shifts and the common phase-zero contribution

One may use \(D_t=(L,U-h\sqrt x/v^2]\cap\mathbb Z\) in (1). Restoring the very top band costs \(O(1/v)\) in absolute value, for the full sum and for every restricted sum, by the bound for its absolute mass. For the full or this interior band, let \(\tau=\lim b/v\) and \(\Theta=\sup_\rho|\Re\rho-1/2|\) over the nontrivial zeta zeros. The phase-zero rate for the full sum and (1) imply, on every sequence of good \(p\) and arbitrary residues \(r\),
\[
 \lim_{v\to\infty}\frac1v\log\big(1+(E_{v,p,r}(D))_+\big)
        =\max\{0,\,2\tau\Theta-\tau/2\}.
\]
Indeed \(\log p=b/2+O(1)\). If the rate of the full positive part exceeds \(\tau/2\), its share divided by \(p\) dominates the additive error and is eventually positive. Otherwise both its positive share and the error are subexponential. The balanced estimate consequently leaves exactly the common term \(E_v(D)/p\) at this precision. The cofinal upper bound for the full phase-zero sum remains unresolved. End-to-end Lean checking and independent human review of this argument are NOT_RUN. [Absolute upper-edge estimate](WeilCenteredPrimePairPhases.md#an-upper-band-of-actual-separations) · [Zero-dependent rate of the full phase-zero remainder](WeilCenteredPrimePairSingularSeries.md#the-remaining-covariance-of-actual-primes)
