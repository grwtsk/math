# Large separations and additive phases of the centered prime-pair remainder

grwtsk contributors

Let \(I=[v,b]\), with \(b=3v/2\) or \(b=v+\log v\). Put \(h=e^{-\sqrt v}\), \(L=1/h\), \(x=e^t\), \(Y=e^h x\), \(U=Y-x\), \(J=(x,Y]\), \(g_n=1/\log n\) and \(a_n=\mathbf1_{\mathbb P}(n)-g_n\). For the ordinary prime-pair singular series \(\mathfrak S\), write
\[
 B(n,d)=a_na_{n+d}-(\mathfrak S(d)-1)g_ng_{n+d}.
\]
The Schur route needs an upper bound on the signed sum of these observed coefficients at **phase zero**. For \(\alpha\in\mathbb R/\mathbb Z\), set
\[
 E_v(\alpha)=2\int_v^b \frac{t^2}{h^2x}
  \sum_{L<d\le U}\cos(2\pi\alpha d)\sum_{x<n\le Y-d}B(n,d)\,dt .
\]
Thus \(E_v(0)=\mathcal E_v\), with both observed one-prime marginals and the original strict cutoff. [Definition and comparison with the continuous Weil-route statistic](WeilCenteredPrimePairSingularSeries.md#the-remaining-covariance-of-actual-primes)

## An upper band of actual separations

Fix \(A\ge0\) and put \(\Delta(t)=h\sqrt{x}\,v^{-A}\). The total absolute contribution from \(U-\Delta(t)<d\le U\) to \(E_v(0)\) is
\[
 2\int_v^b\frac{t^2}{h^2x}
     \sum_{\max(L,U-\Delta(t))<d\le U}\sum_{x<n\le Y-d}|B(n,d)|
       \ll_A v^{3-2A}.                                                   \tag{1}
\]
Indeed, both the number of shifts and the number of possible first integers at any of those shifts are at most \(1+\Delta(t)\). Uniformly on the window, \(1\ll\Delta(t)\ll U-L\) eventually. The elementary divisor bound below gives \(\mathfrak S(d)\ll(1+\log(2d))^2\). Since \(n,n+d>x\) and \(d\le U<x\), this gives \(|B(n,d)|\ll1\). Substitution gives an integrand \(O(t^2v^{-2A})\), proving (1). For example, \(A=2\) removes \(x^{1/2-o(1)}\) of the largest integer separations at each \(t\), at total cost \(O(1/v)\) on every sufficiently late window. The interior range still contains order \(hx\) shifts.

## Averaging over phase uniformly in the window start

With normalized Lebesgue measure on the circle, for integer \(k\) sufficiently large,
\[
 \int_0^1 \sup_{k\le v\le k+1}\max_{b\in\{3v/2,\,v+\log v\}}
       |E_v(\alpha)|\,d\alpha \ll k^6 e^{\sqrt k}.                       \tag{2}
\]
In particular, for almost every fixed \(\alpha\), on every sufficiently late window of either length,
\[
                         |E_v(\alpha)|\ll v^8 e^{\sqrt v}.               \tag{3}
\]
This includes every cofinal selection of the starts for those phases.

To handle the model with its exact arithmetic weights, put \(f(r)=\prod_{p\mid r}(p-2)^{-1}\) for odd squarefree \(r\), including \(f(1)=1\), and zero otherwise. Expanding the finite product at the prime divisors of a positive shift gives
\[
 \mathfrak S(d)=2C_2\sum_{2r\mid d} f(r),\qquad
 \sum_{r\le D}f(r)\ll(1+\log(2D))^2 .
\]
For the second assertion use \(f(r)\le(3/2)\tau(r)/r\) and sum over factorizations \(ij=r\). Each prime \(p\ge5\) has \(p/(p-2)\le2\), and \(p=3\) costs the extra factor \(3/2\). Fix \(B=3(k+1)/2\), \(D=\lceil e^{B+1}\rceil\), \(h_0=e^{-\sqrt k}\), and write \(e(z)=\exp(2\pi iz)\). The following real trigonometric polynomial in \(\alpha\) has coefficient \(\sum_{x<n\le Y-d} B(n,d)\) at each positive frequency \(d\), with an empty sum interpreted as zero.
\[
 F_{t,h}(\alpha)=\left|\sum_{n\in J}a_ne(n\alpha)\right|^2
 +\left|\sum_{n\in J}g_ne(n\alpha)\right|^2
 -2C_2\sum_{r\le D} f(r)\sum_{j\bmod 2r}
          \left|\sum_{\substack{n\in J\\n\equiv j\ (2r)}}g_ne(n\alpha)\right|^2 .
\]
Here and below sums over \(n\) in a real interval are over integers. In the last term two indices can occur together precisely when \(2r\) divides their difference. The choice of \(D\) includes every divisor necessary at every nonzero shift in the window. Its artificial diagonal will be removed along with the close shifts.

For any consecutive integers in an interval \(J_0\) of cardinality \(m\ge1\), and any complex coefficients \(c_n\), orthogonality gives
\[
 \int_0^1 \max_{J'\text{ prefix of }J_0}
       \left|\sum_{n\in J'}c_ne(n\alpha)\right|^2 d\alpha
 \le (1+\lceil\log_2 m\rceil)^2\sum_{n\in J_0}|c_n|^2 .
\]
Pad with zeros to a power of two and split each prefix into at most one dyadic block per scale. Cauchy–Schwarz bounds its square by the number of scales times the sum of squared block sums over all blocks. Integrating gives one copy of \(\sum |c_n|^2\) per scale. For \(k\le t\le B\), use \(J_0=(x,e^{h_0}x]\cap\mathbb Z\). Its size is \(O(h_0 x)\), and every interval for \(k\le v\le k+1\) is a prefix. The empty case has zero energy. Taking absolute values of the three terms of \(F\), applying this inequality first to each coefficient sequence, and then summing over the disjoint residues for each \(r\), gives
\[
 \int_0^1\sup_{e^{-\sqrt{k+1}}\le h\le h_0}|F_{t,h}(\alpha)|\,d\alpha
  \ll k^2 h_0 x\left(1+\frac{1+\sum_{r\le D}f(r)}{t^2}\right)
  \ll k^2 h_0 x .
\]
This controls the empirical square and the subtracted model in the same norm.

Let \(P_N\) keep Fourier coefficients at \(|d|\le N\). The desired integrand before the factor \(t^2/(h^2x)\) is exactly \(F_{t,h}-P_{\lfloor L\rfloor}F_{t,h}\). The Dirichlet kernel for \(P_N\) has modulus at \(u\) bounded by \(C\min(2N+1,\|u\|^{-1})\), where \(\|u\|\) is circle distance to zero. For all cutoffs in the unit range of starts, one common convolution majorant has integral \(O(1+\log(2+e^{\sqrt{k+1}}))\ll k\). Consequently the preceding phase integral bounds the supremum of the absolute high-frequency part too, at cost \(O(k)\). This convolution estimate uses the absolute value of \(F\) under the integral and works for a cutoff depending on \(v\). Integrating over \([k,B]\) with \(t^2 e^{2\sqrt{k+1}}/x\) now proves (2). At fixed \(t\) the integer endpoints and shift cutoffs take finitely many values, so their suprema are measurable. For the integrated statistic the dependence on \(v\) is continuous between the finitely many cutoff jumps, by dominated convergence, with one-sided values at jumps. Markov's inequality and summability of \(k^{-2}\) give (3).

The single phase required by the Schur criterion can be exceptional in this argument. For an explicit comparison, take the Fejér kernel \(K_H(\alpha)=H^{-1}|\sum_{j=1}^H e(j\alpha)|^2\) and remove all frequencies \(|d|\le N\). Its remaining part has mean absolute value \(O(1+\log(2+N))\) by the same convolution estimate, whereas its value at zero is at least \(H-(2N+1)\). Choosing \(N=\lfloor e^{\sqrt v}\rfloor\) and \(H=\lfloor h e^v\rfloor\) gives the same gap around frequency zero and an exponentially large value at phase zero. This example tests the inference from a phase mean to a single value. It makes no assertion about alignment of actual primes. A bound for \(E_v(0)\) on the interior shifts is still needed. End-to-end Lean verification and independent human review of (1)–(3) are NOT_RUN.

## Discrepancy of subsets of the actual interior separations

Let \(c_v(d)\) be the integral of the doubled coefficient at shift \(d\) in \(E_v(0)\), restricted also to \(d\le U-h\sqrt{x}/v^2\) inside the integral. Write \(I_v=\sum_d c_v(d)\) for the phase-zero interior remainder. Both signs of \(B\) and both one-prime marginals are retained. By (1), \(|I_v-E_v(0)|\ll1/v\).

Fix a real \(\xi\) and keep a shift when its circle distance \(\|d\xi\|\) from zero is at most \(r\). For almost every fixed \(\xi\), uniformly over \(0\le r\le1/2\), both window lengths, and all sufficiently large real \(v\),
\[
 \left|\sum_{\|d\xi\|\le r} c_v(d)-2rI_v\right|
                       \ll v^9e^{\sqrt v}.                               \tag{4}
\]
The statistic on the left uses a set of integer separations. Each included pair has its original phase-zero weight. The parameter \(\xi\) selects this set. Each sum in (4) is unmodulated. For instance, the two complementary sets at \(r=1/4\) each carry half the total up to the displayed error, even if the common contribution is exponentially large.

For the proof fix \(k\le v\le k+1\), take \(D=\lceil e^{3(k+1)/2+1}\rceil\) as above, and put \(M=D^5\). All shifts satisfy \(1\le d\le D\). The pointwise bound \(|B(n,d)|\ll1\) and the length \(U\ll hx\) give the uniform bound
\[
                   \max_d |c_v(d)|\ll k^3 e^{\sqrt k}.                  \tag{5}
\]
Define \(T_v(\alpha)=\sum_d c_v(d)\cos(2\pi d\alpha)\). Absolute control of the removed band in (1) implies \(|T_v(\alpha)-E_v(\alpha)|\ll1/v\) for all \(\alpha\). Thus (2) applies also to \(T_v\). Multiplication by each integer \(m\ge1\) preserves Lebesgue measure on the circle. Applying (2) at \(m\xi\) and summing gives
\[
 \int_0^1\sum_{m=1}^{M}\frac1m\sup_{k\le v\le k+1,\ b}
        |T_v(m\xi)|\,d\xi\ll (1+\log M)k^6 e^{\sqrt k}
                          \ll k^7e^{\sqrt k}.
\]
By Markov's inequality the set where the sum exceeds \(k^9e^{\sqrt k}\) has measure \(O(k^{-2})\). Independently of this estimate, the set where \(\|j\xi\|\le D^{-2}\) for some \(1\le j\le 2D\) has measure \(O(D^{-1})\) by the union bound. Both exceptional measures are summable over \(k\). Outside a single null set, for every sufficiently large \(k\) the harmonic sum has the desired bound and all points \(\{\pm d\xi:1\le d\le D\}\) are mutually separated by more than \(D^{-2}\) on the circle.

Convolve the indicator of the arc \([-r,r]\) with the normalized Fejér kernel \(K_M\). For \(0<r<1/2\) the resulting even polynomial has degree less than \(M\), constant term \(2r\), and nonconstant cosine coefficients bounded by \(2/(\pi m)\) at frequency \(m\). At any point of distance at least \(D^{-2}/4\) from both boundary points of the arc, convolution changes the indicator by \(O(D^2/M)\). Indeed \(K_M(u)\ll1/(M\|u\|^2)\) away from zero, and integration outside that radius gives the stated error. Each boundary neighborhood contains at most one of the points \(d\xi\), uniformly even when the neighborhoods overlap. Their total cost is at most twice (5). The other points cost \(O(D^3/M)\) times (5) in total. Summing the polynomial itself against the signed weights \(c_v(d)\) leaves \(2r I_v\) and the bounded harmonic sum. This proves (4) simultaneously for every arc radius. At \(r=0\) and \(r=1/2\) the assertion follows directly for irrational \(\xi\).

In particular take \(r_v=e^{-\sqrt v}/2\). For each fixed \(\xi\) in the full-measure set,
\[
 I_v=e^{\sqrt v}\sum_{\|d\xi\|\le r_v}c_v(d)
                         +O(v^9 e^{2\sqrt v}).                            \tag{6}
\]
To count the retained shifts, apply the geometric progression bound \(|\sum_{d\le H}e(md\xi)|\le\min(H,1/\|m\xi\|)\). Its integral in \(\xi\) is \(O(1+\log D)\) even after taking the supremum over integers \(H\le D\), by measure preservation. The same harmonic sum through \(M\) now has integral \(O(k^2)\), and is \(O(k^4)\) almost surely for all large \(k\). The preceding Fejér argument with unit weights gives
\[
       \#\{1\le d\le H:\|d\xi\|\le r\}=2rH+O(k^4)
       \qquad (0\le H\le D)
\]
uniformly in the integer endpoint and arc. Taking differences at the two integer endpoints of the interior range shows a fraction \(e^{-\sqrt v}(1+o(1))\) is retained, uniformly in \(t\in[v,b]\).

More generally, (4) may be divided by any density \(2r_v>0\) with \(\log(1/(2r_v))=o(v)\). The resulting additive error is still \(e^{o(v)}\). One may for instance retain a fraction \(\exp(-v/\log v)(1+o(1))\) of the admissible shifts. On any given cofinal selected sequence, the subexponential upper bound for the total is equivalent to that bound for the retained phase-zero sum.

This conclusion also allows a further interval restriction on \(d\) at each \(t\). For a measurable integer interval \(K(t)\subset[1,D]\), the restricted cosine sum before integration is a difference of symmetric Fourier partial sums of \(F_{t,h}\), taking the difference with \(P_0\) when the interval starts at 1. Intersect \(K(t)\) with the original interior before taking the partial sums. For an empty intersection take zero. All the Dirichlet kernels involved are bounded by \(C\min(D+1,\|u\|^{-1})\), whose integral is \(O(\log(2D))=O(k)\). The proof of (2) therefore supplies the same integrable majorant, independent of these additional endpoints, even with arbitrary variation in \(t\). Inequality (5) continues to hold, so the proof of (4) and the division by \(2r_v\) apply simultaneously to these restricted sums. For the relative count, the cardinality of its intersection with the original interior, multiplied by \(2r_v\), must dominate \(k^4\). The discrepancy estimate controls the difference from the stated fraction of the total. An upper bound for the retained sum itself is still missing. For a check on this distinction, unit coefficients on \(1\le d\le H\) obey the count discrepancy just proved even when their sum \(H\) is exponential in \(v\).

For example, keep just the phase-zero pairs satisfying
\[
 x^{99/100}<d\le U-h\sqrt{x}/v^2,\qquad
 \|d\xi\|\le\tfrac12\exp(-v/\log v).
\]
For almost every fixed \(\xi\), the positive part of their sum has logarithmic rate \(2\tau\Theta\), with growth measured by \(v^{-1}\log(1+(\cdot)_+)\), \(\tau=\lim b/v\), and \(\Theta=\sup_\rho |\Re\rho-1/2|\). Indeed the unrestricted sum on this narrower band has that rate by the additive short-interval estimate. If the rate is positive, its share \(\exp(-v/\log v)\) times the sum eventually dominates the error in (4). At rate zero the upper estimate in (4) suffices. This locates the remaining estimate on a sparse subset of long interior shifts on the original selected windows. [Sharp separation theorem](WeilCenteredPrimePairShiftScales.md) · [Balanced sums in individual residue classes](WeilCenteredPrimePairProgressions.md) · [Finite selected-window bound](WeilCenteredSelectedPrimeWindow.md#the-unmodulated-interior-on-the-same-selected-windows)

A direct estimate for this retained sum improves the Vinogradov–Korobov saving on a common cofinal sequence of selected starts for both endpoint choices. A pointwise bound for the selection error gives the same cofinal upper estimate for any fixed badly approximable \(\xi\). Both upper estimates retain a linear leading exponent. [Cofinal upper bound](WeilCenteredPrimePairCofinalSaving.md) · [Pointwise comparison for a fixed selector](WeilCenteredPrimePairDiophantineSelector.md)

Lean verification and independent human review of (4)–(6) are NOT_RUN.
