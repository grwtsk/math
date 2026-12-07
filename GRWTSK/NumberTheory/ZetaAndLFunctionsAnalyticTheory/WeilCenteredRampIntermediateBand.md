# Positive mass of the intermediate zero band

grwtsk contributors

Let \(b=3v/2\), \(I_v=[v,b]\), \(H=3\cdot10^{12}\), and \(Y(v)=\exp(3v/8-(v/\log v)^{1/3}/1000)\). Write \(\rho=\beta+i\gamma\), \(z_\rho=\rho-1/2\), and \(a_\rho=1/[\rho(1-\rho)]\) per occurrence of a nontrivial zeta zero. For a multiset \(F\) closed under conjugation put \(S_F(t)=\sum_{\rho\in F}a_\rho e^{z_\rho t}\). This sum is real. We approximate the entire intermediate sum for \(F_v=\{H<|\gamma|\le Y(v)\}\), including zeros on either side of the critical line. The principal prime ramp satisfies \(R(t)=\sum_\rho a_\rho e^{z_\rho t}+O(e^{-t/2})\) for \(t\ge1\), and \(P(v)=\int_{I_v}R(t)_+\,dt\). [Explicit formula](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window) · [Moving-height cutoff](WeilCenteredRampMovingHeight.md#the-tail-above-a-growing-height-tends-to-zero)

## Removing zeros with a small integrated error

For every sufficiently large real \(v\) there is a conjugation-invariant submultiset \(E_v\subset F_v\) such that
\[
 \int_{I_v}|S_{F_v}(t)-S_{E_v}(t)|\,dt\ll v e^{-\sqrt v},
 \qquad \limsup_{v\to\infty}v^{-1}\log(1+\#E_v)\le K<0.126,                 \tag{1}
\]
where
\[
 K=\max_{1/2\le\sigma\le1}
         \frac{45(\sigma-1/2)(1-\sigma)}{35\sigma-3}=0.1255842199\ldots .
\]
In particular \(\#E_v\le e^{0.126v}\) eventually. The zero count in the full band is \(\exp((3/8+o(1))v)\) by Riemann–von Mangoldt. Equation (1) controls the error also after taking the positive part. More precisely, let \(S_0\) be the full sum through \(H\) and \(V=(v/\log v)^{1/3}\). The moving-height tail estimate and the explicit formula give
\[
 \left|P(v)-\int_{I_v}(S_0(t)+S_{E_v}(t))_+\,dt\right|
       \ll v e^{-\sqrt v}+e^{-V/200}.                                       \tag{2}
\]
All implied constants here are asymptotic. The rule below identifies the terms from the actual zero divisor. An enumeration of these zeros beyond the verified height is a separate input for numerical use.

Use the dyadic shells \(U<|\gamma|\le\min(2U,Y(v))\) with \(U=2^jH\), \(j\ge0\) and \(U<Y(v)\). In each shell put \(x=\log U\), \(d_\rho=\max(\beta-1/2,0)\) and let \(r_\rho\) be the number of occurrences in that shell with \(d_{\rho'}\ge d_\rho\), counting both signs of the ordinate. Keep a zero in \(E_v\) exactly when
\[
       b d_\rho>2x-\tfrac12\log r_\rho-2\log(1+x)-\sqrt v .                 \tag{3}
\]
Counting all ties in the rank keeps conjugate pairs together.

For a unit cell of center \(a\in[0,b]\), the Gaussian row estimate for any subset \(D\) of the discarded terms gives
\[
 \int_{a-1/2}^{a+1/2}|S_D(t)|^2dt
    \ll \sum_{\rho\in D}|a_\rho|^2 e^{2a(\beta-1/2)}\log(|\gamma|+6).
\]
Indeed the Gaussian majorant bounds the absolute Gram entry, after extracting the amplitudes at \(a\), by a constant times \(e^{-(\gamma-\gamma')^2/4}\). The unit-interval zero count bounds its row sum by \(12\log(|\gamma|+6)\), including repeated ordinates. Apply \(2xy\le x^2+y^2\) to the whole matrix, including entries between different shells. This uses no lower bound for zero spacings. [Gaussian estimate and zero count](WeilCenteredRampMovingHeight.md#a-uniform-gaussian-estimate)

We have \(|a_\rho|\le U^{-2}\) and \(a(\beta-1/2)\le b d_\rho\). For a discarded term, (3) therefore bounds its squared amplitude by \(e^{-2\sqrt v}(1+x)^{-4}/r_\rho\). If a shell contains \(n\) zeros, order them by decreasing \(d\). The rank of an occurrence at position \(j\) is at least \(j\), even at a tie. Thus \(\sum 1/r_\rho\le1+\log n\ll1+x\) on a nonempty shell, by ordinary zero counting. After the row logarithm, its contribution to the right side is \(O(e^{-2\sqrt v}(1+x)^{-2})\). The sum over \(x=\log H+j\log 2\) converges. Cover \(I_v\) backwards from \(b\) by \(\lceil v/2\rceil\) unit cells with centers in \([0,b]\). Cauchy–Schwarz proves the first assertion of (1). The same bound holds for **any conjugation-invariant subset** of the discarded zeros, including the part with \(\beta>1/2+1/v\).

### Counting the retained terms

Guth and Maynard's Theorem 1.2 bounds the number of zeros with \(\beta\ge\sigma\), \(|\gamma|\le T\) by \(O_{\sigma,\epsilon}(T^{A(\sigma)+\epsilon})\), where \(A(\sigma)=15(1-\sigma)/(3+5\sigma)\). We use it at finitely many abscissas at a time. [Primary density theorem](https://arxiv.org/html/2405.20552v2#S1.Thmthrm2)

For \(d_\rho=0\), the rank equals the entire shell count, so \(\log r_\rho\le x+O(\log(1+x))\). Any such retained zero satisfies \(x=O(\sqrt v+\log v)\) by (3), and the number of these terms is \(e^{o(v)}\). For the other zeros, fix a mesh of width at most \(\eta\) on \([1/2,1]\). If \(\sigma\le\beta\le\sigma+\eta\) and \(d_\rho>0\), both its rank and the number of occurrences in the layer are bounded by \(O_{\eta,\epsilon}(e^{(A(\sigma)+\epsilon)x})\). The assertion about the rank uses \(d_\rho>0\), so any occurrence ranked above it has real part at least \(\beta\). Since \(x\le3v/8\), a shell and layer containing a retained term must satisfy
\[
 (2-A(\sigma)/2)x\le \tfrac32(\sigma-1/2)v
       +O((\eta+\epsilon)v)+O_{\eta,\epsilon}(\sqrt v+\log v).
\]
The denominator is bounded below by \(29/22\). Multiplying by \(A/(2-A/2)\), which is at most \(30/29\), bounds the log count in any such layer by \(Kv+O((\eta+\epsilon)v)+o_{\eta,\epsilon}(v)\), including the density loss \(\epsilon x\). There are \(O(v)\) shells. Take the upper limit at fixed mesh and then send \(\eta,\epsilon\) to zero. In the expression for \(K\), the numerator of the derivative, up to a positive factor, is \(-35\sigma^2+6\sigma+13\), so the maximum is attained at \((3+4\sqrt{29})/35\). This proves (1). At \(\sigma=7/10\) the ratio is \(27/215>1/8\), so this count argument does not give the smaller exponent \(1/8\). [Lean inequalities for the count exponent](WeilCenteredRampSparseCount.lean)

## A direct upper bound on the mass of the whole band

For all sufficiently large \(v\), put \(W=v^{3/5}(\log v)^{-1/5}\). Using only the classical zero-free region and density bounds, one obtains
\[
 \int_{I_v}\sum_{\rho\in F_v}|a_\rho|e^{(\beta-1/2)t}\,dt
             \ll \exp(3v/4-0.35W),\qquad
 P(v)\ll \exp(3v/4-0.35W).
\]
This controls the positive mass before any use of oscillation. Since \(W=o(v)\), the exponent in this upper bound still has linear coefficient \(3/4\).

For \(\beta\le0.99\), absolute coefficient summability gives a pointwise bound \(O(e^{0.735v})\). For \(\beta>0.99\) the corrected Ramaré count in a dyadic shell is \(O(U^{8/300}(1+\log U)^4)\). Write \(x=\log U\), \(y=\log(2U)\), and \(p=2-8/300\). Use the asymptotic Vinogradov–Korobov strip of Mossinghoff, Trudgian and Yang. The finitely many shells below its fixed threshold contribute \(O(e^{(3/4-c_0)v})\) pointwise for some \(c_0>0\), since their finitely many zeros all have \(\beta<1\). On the other shells the strip gives \(1-\beta\ge[48.1588\,y^{2/3}(\log y)^{1/3}]^{-1}\). The shell contributes at most \(O((1+x)^4 e^{3v/4-J})\), where
\[
          J=p x+\frac{3v/2}{48.1588\,y^{2/3}(\log y)^{1/3}}.
\]
If \(x\ge W\), the first term alone is enough. Otherwise \(y\le W+\log2\le v^{3/5}\) eventually. Set \(s=y/W\) and \(c=(3/2)(5/3)^{1/3}/48.1588\). The displayed saving is at least \(W(ps+c s^{-2/3})-p\log2\). Minimizing over \(s>0\) gives the coefficient \((5p/2)(2c/(3p))^{3/5}>0.355\), as is also checked by raising both sides to the fifth power. The margin over 0.35 absorbs the logarithmic factors, the \(O(v)\) shells and the window length. The verified head is bounded and the previously estimated absolute tail above \(Y(v)\) tends to zero after integration. This proves the second inequality for the full ramp. [Corrected Ramaré estimate, (1.5) and footnote 1](https://arxiv.org/pdf/2101.12263v1#page=2) · [Asymptotic zero-free region, Theorem 1.2](https://arxiv.org/pdf/2212.06867#page=2)

Fiori and Jaskari also estimate \(\sum x^{\beta-1}/\gamma^m\) over prescribed ordinate and real-part bands. The choice \(m=2\), \(x=e^t\), followed by multiplication by \(e^{t/2}\), gives the same weights that majorize the individual ramp terms here. The Gaussian argument for (1) additionally takes account of oscillation when bounding the signed sum. [Fiori and Jaskari, Proposition 3.10](https://arxiv.org/pdf/2609.23222v2#page=13)

## What a fixed zero contributes

The estimate for the number of terms leaves their amplitudes unrestricted. Indeed write \(\Theta=\sup_\rho|\beta-1/2|\). The known head is uniformly bounded, so removing it from (2) costs \(O(v)\). The ordinary logarithmic rate of the positive mass of \(S_{E_v}\) is therefore precisely \(3\Theta/2\), by the prime-ramp rate identity. If a fixed zero lies at \(1/2+d+i\gamma\) with \(d>0\), the positive filter in that proof gives \(P(v)\gg_{\rho} e^{3dv/2}\) on every sufficiently late window. The same lower bound, with a changed constant, follows for \(\int(S_{E_v})_+\). The rank rule eventually keeps every such fixed zero. [Positive filter and rate identity](WeilCenteredRampPositiveMass.md#the-rate-on-every-sufficiently-late-window)

One can determine the leading behavior at a positive extremal displacement. Suppose \(\Theta>0\) and put \(F(t)=\sum_{\beta-1/2=\Theta}a_\rho e^{i\gamma t}\), including multiplicities. Uniformly for \(t\ge v\),
\[
 e^{-\Theta t}R(t)=F(t)+o(1)\qquad (v\to\infty).
\]
For each remaining zero the normalized exponential tends uniformly to zero there, and the majorant \(\sum|a_\rho|\) is summable. Positive-part contraction and the change of variables \(u=b-t\) consequently give
\[
 e^{-\Theta b}P(v)=\int_0^\infty e^{-\Theta u}F(b-u)_+\,du+o(1).            \tag{4}
\]
The extension beyond \(u=v/2\) costs at most \(\|F\|_\infty e^{-\Theta v/2}/\Theta\). The same formula holds for the positive mass of the retained sum by (2).

If the supremum is unattained, (4) gives \(P(v)=o(e^{3\Theta v/2})\) even though its logarithmic rate is \(3\Theta/2\). If it is attained, choose one of its ordinates \(\gamma_*\) with combined nonzero coefficient \(q_*\). On every interval of length \(L\), the mean of \(F(t)e^{-i\gamma_*t}\) tends to \(q_*\) and the mean of \(F\) tends to zero as \(L\to\infty\), uniformly in the start. This follows by integrating the individual exponentials and then using absolute coefficient summability. There is no real nontrivial zero. Thus the mean of \(F_+\) is at least \(|q_*|/4\) for some fixed sufficiently large \(L\) on every such interval, by \(2F_+=|F|+F\). Restricting (4) to \([0,L]\) gives \(P(v)\asymp e^{3\Theta v/2}\). Both cases allow a positive exponential rate. No estimate above forces \(\Theta=0\).

## Windows beginning beyond the rounded verification height

Platt and Trudgian's Theorem 1 verifies the line through the exact height \(H_*=3\,000\,175\,332\,800\). On \(76.61930\le v\le76.61945\) one has \(H<Y(v)<H_*\). Hence the sum over \(H<|\gamma|\le Y(v)\) with \(\beta>1/2+1/v\) vanishes there. The full intermediate sum here can still contain critical-line terms. Nevertheless its integrated absolute value is less than \(6.151\cdot10^{-15}\). In fact, put \(u=Y(76.61945)\) and let \(E(T)\) be the Bellotti–Wong counting error used in the moving-height note. The number of positive ordinates in the band is at most \((u-H)\log(u/(2\pi))/(2\pi)+E(H)+E(u)\). Multiply by two for both signs, by \(H^{-2}\) for the largest coefficient, and by \(76.61945/2\) for the window length. All exponential amplitudes have modulus one here. The endpoint inequalities use outward rounding. The derivative of \((v/\log v)^{1/3}\) is less than \(1/3\) for \(v>e\), so \(Y\) is increasing on this interval. [Exact verified height](https://arxiv.org/pdf/2004.09765#page=2) · [Arithmetic fixture](../../../scripts/verify_weil_ramp_positive_mass.py)

On \(77\le v\le80\) the interval in height extends beyond \(H_*\). With the full strip \(0<\beta<1\), the existing Gaussian cell estimate gives an upper bound of 607,056 for each of \(\int_{I_v}(S_{F_v})_+\) and \(P(v)\). Use all 16 density rows, terminal displacement \(1/2\) and \(\lambda=0.50\). Reflection preserves the height truncation, so the same cumulative mass majorants bound the restricted sum.

If one additionally imports the repository's fixed-strip input \(\beta\le7/8\), both the whole intermediate positive mass and the right-hand intermediate positive mass are below \(42.864\), and \(P(v)<43.193\). In particular \(\log(1+P(v))/v<1/20\) across this finite interval. To obtain the numbers, take the published density rows at \(\sigma=0.80,0.85,0.86,0.87\), cap \(|\beta-1/2|\) by \(3/8\), and use \(\lambda=0.37\) in the preceding Gaussian estimate. For the right-hand sum, reflection bounds each cumulative coefficient mass by half the corresponding two-sided upper bound, including at the first edge which bounds the whole mass. Thus the unreflected squared integral majorant is halved, and the signed integral bound is also halved, before using \(2S_+=|S|+S\). For the full high sum use the original reflected bound. The growing terms take their largest value at 80, and the elementary error is bounded at 77. The prior verified-head estimate uses the 29 ordinate intervals of R.A. Jacob Martone's *Certified Riemann Zero Counts Through Height 100*, §4. Neither (1) nor (2) uses the fixed strip or those 29 cells. [Cumulative mass and Gaussian formulas](WeilCenteredRampMovingHeight.md#an-effective-mean-square-bound-at-the-verified-height) · [Fixed-strip source and evidence](NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/SevenEighthsZeroFreeGap.provenance/zeta_zero_re_le.md)

## Return to the Schur route

An independent subexponential bound on the retained positive mass along arbitrarily large radii would suffice by (2). Martone's *Exhausting support windows by certified Schur bounds* (5 December 2026), p. 2 and §6.3, uses external RH for all-window termination. Its executed finite-window certificate supplies no bound on these retained terms. Its supplied PDF has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The separate prime-side proof constructs unbounded starts \(v=\log[N^{3/2}(\log N)^{B+1/2}]\) for each fixed \(B>0\). On the whole half-line \(t\ge v\), it approximates the ramp with integrated absolute error \(O_B((\log N)^{-B})\) by a difference of sums over integers and ordinary primes above \(N\), with a square-prime correction. The missing bound is on the positive part of that arithmetic difference. [Schur dependencies](WeilCenteredSchurExhaustion.md) · [Large-prime estimate](WeilCenteredRampLargePrimeBand.md)

The arguments for (1)–(4) are analytic. The Lean companion treats the finite rank sum and the scalar count inequalities, and the 192-bit fixture checks the explicit finite-window bounds using the stated inputs. End-to-end Lean verification and independent human review of (1)–(4) are `NOT_RUN`. The cofinal positive-mass bound and the independent Schur route remain open.
