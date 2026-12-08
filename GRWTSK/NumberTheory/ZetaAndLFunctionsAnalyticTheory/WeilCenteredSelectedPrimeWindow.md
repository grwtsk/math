# A finite selected prime cutoff and bounded gaps between cutoffs

grwtsk contributors

There is an integer \(N\) satisfying
\[
 e^{727.951332642}-1<N<e^{728.053},\qquad
 0\le\vartheta(N)-N<1,\qquad \vartheta(x)=\sum_{p\le x}\log p.                 \tag{1}
\]
For the cutoff parameter \(B=1\), this gives \(1101.812<v<1101.966\), where \(v=\frac32(\log N+\log\log N)\). On its two windows the signed contribution \(C_v(e^{\sqrt v})\) of distant pairs has absolute value below \(1.14e^b\) by an interval sieve. The separate \(7/8\) zero-free input sharpens this to \(e^{0.84b}\) for \(b=v+\log v\) and \(e^{0.811b}\) for \(b=3v/2\). The integer is localized by existence. These finite exponents still allow exponentially large pair errors. [Selection rule and its cofinal use](WeilCenteredRampLargePrimeBand.md) · [Definition of the centered pair sum](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

For the actual phase-zero lattice sum restricted to interior separations, the signed first moment gives classical upper bounds of \(1.0592e^b\) and \(1.03995e^b\) on the same two windows, respectively. The moving upper separation is retained. [Finite interior estimate](#the-unmodulated-interior-on-the-same-selected-windows)

Every sufficiently late interval \([x,Cx]\) contains a selected integer for some absolute \(C>1\). This spacing follows independently of a pair-sum estimate. [Proof of bounded gaps](#bounded-multiplicative-gaps-between-selected-integers)

A second selected cutoff with \(33199<v<33208\) has ordinary prime pairs surviving the simultaneous lower, upper and rotation cuts on both windows. [Finite retained pair mass and centered upper bound](WeilCenteredSelectedRetainedPrimeWindow.md)

## A downward crossing in a bounded interval

Platt and Trudgian prove \(\vartheta(x_+)>x_+\) at a point with \(727.951332642\le\log x_+\le727.951332668\). An upward jump at a prime can skip the entire selection band in (1). We produce a later point of the opposite sign. [Platt and Trudgian, *On the first sign change of* \(\theta(x)-x\), Theorem 2](https://arxiv.org/pdf/1407.1914#page=2)

Let \(k\) be the probability density of \(a+\sum_{j=0}^{25}U_j\), where \(a=727.952\) and the independent \(U_j\) are uniform on \([0,\ell_j]\), with \(\ell_0=1/10\) and \(\ell_j=1/25000\) for \(j\ge1\). Its support ends at \(u_*=728.053\). Write \(z=\rho-1/2=d+i\gamma\) for a nontrivial zeta zero, with multiplicity, and \(S=\sum_\rho \gamma^{-2}<0.047\). The last inequality doubles Brent, Platt and Trudgian's rigorously enclosed sum over positive ordinates. On a box of length \(\ell\), the normalized integral of \(e^{zu}\) is bounded by \(e^{\ell\max(d,0)}\min(1,2/(\ell|\gamma|))\), by integration and the endpoint formula. [Brent, Platt and Trudgian, *Accurate estimation of sums over zeros of the Riemann zeta-function*, Corollary 1](https://arxiv.org/pdf/2009.13791#page=9)

Integrate the explicit formula for \(e^{-u/2}(\psi(e^u)-e^u)\) against \(k\). The zero term for \(\rho\) is \(-\int e^{zu}k(u)\,du/\rho\). The longest box alone gives an absolutely summable bound \(20e^{u_*/2}/\gamma^2\). The integrated identity also follows from the distributional explicit formula by smooth approximation of the box convolution. The midpoint convention at prime powers changes an integral against this density by zero. For \(|\gamma|\le H=3\cdot10^{12}\) finite verification gives \(d=0\), so the sum of magnitudes on that range is at most \(20S<0.94\). At \(|\gamma|>H\) all 25 short boxes contribute, and the sum of magnitudes is at most
\[
 20S\,e^{u_*/2}\left(\frac{50000}{H}\right)^{25}<5\cdot10^{-37}.
\]
The remaining term \(e^{-u/2}[-\log(2\pi)-\tfrac12\log(1-e^{-2u})]\) is negative throughout this interval. [Explicit formula, equation (5)](https://arxiv.org/pdf/1407.1914#page=2) · [Platt and Trudgian, verification through \(3\cdot10^{12}\), Theorem 1](https://arxiv.org/pdf/2004.09765#page=2)

For \(y=e^{u/2}\) in this range, \(\vartheta(y)>0.99y\) follows from \(\psi(y)\ge(1-7.5\cdot10^{-7})y\) for \(y\ge e^{35}\) and \(\psi(y)-\vartheta(y)\le1.427\sqrt y\). Since \(\psi(e^u)-\vartheta(e^u)\ge\vartheta(e^{u/2})\), the \(k\)-mean of \(e^{-u/2}(\vartheta(e^u)-e^u)\) is strictly negative. This gives a negative point \(x_-\) between \(e^a\) and \(e^{u_*}\). Between \(x_+\) and \(x_-\), the graph of \(\vartheta(x)-x\) has finitely many upward jumps and slope \(-1\) between them. Hence there is \(x_+<y<x_-\) with \(\vartheta(y)=y\). Taking \(N=\lfloor y\rfloor\) gives \(\vartheta(N)=y\) and proves (1). Monotonicity of the formula for \(v\), and \(727.95133264<\log N<728.053\), give the claimed range. [Platt and Trudgian, equation (3) and the estimate preceding Corollary 2](https://arxiv.org/pdf/1407.1914#page=2)

## Bounded multiplicative gaps between selected integers

There is an absolute \(C>1\) such that every sufficiently late interval \([x,Cx]\) contains an integer \(N\) with \(0\le\vartheta(N)-N<1\). More generally, for each fixed \(M>0\), there is \(D_M<\infty\) such that every sufficiently late interval \([a,a+D_M]\) contains, in order, times \(t_+<t_-\) with
\[
 G(t_+)>M,\qquad G(t_-)<-M,\qquad
 G(t)=e^{-t/2}(\vartheta(e^t)-e^t).
\]
The constants are existential. Kaczorowski's unconditional lower bound for the number of sign changes of \(\vartheta(x)-x\) up to \(T\) concerns a cumulative count. A cumulative lower bound alone permits long gaps. Platt and Trudgian give the two-sided Littlewood oscillation and the prime-power comparison. We use both below. [Kaczorowski, *On sign-changes in the remainder-term of the prime-number formula, II*, (1.5) and Theorem 1](https://matwbn.icm.edu.pl/ksiazki/aa/aa45/aa4517.pdf#page=2) · [Platt and Trudgian, (2)–(3)](https://arxiv.org/pdf/1407.1914#page=1)

For a smooth compactly supported probability density \(k\), take the average at \(s+u\) and write \(K(z)=\int e^{zu}k(u)\,du\). As \(s\to\infty\), the normalized explicit formula gives
\[
 \int G(s+u)k(u)\,du
 =-1-\sum_\rho \frac{K(z_\rho)}{\rho}e^{s z_\rho}+o(1),
 \qquad z_\rho=\rho-\tfrac12 .
\]
Indeed the normalized constant and trivial-zero terms tend to zero, and \(e^{-t/2}(\psi(e^t)-\vartheta(e^t))=1+o(1)\) by the prime number theorem for \(\vartheta(e^{t/2})\). All higher powers together cost \(O(t e^{-t/6})\) after normalization by Chebyshev's bound. These two elementary remainders tend to their limits uniformly on every tail \(t\ge T\), hence the smoothed remainder is uniform in all probability kernels of support radius at most one, for \(s\ge T+1\). For each fixed smooth \(k\), integration by parts gives rapid decay of \(K\) on the strip and absolute convergence of the transformed zero series for each \(s\). The sharp explicit formula is needed only under this smooth integral. [Prime-power explicit formula, (5)](https://arxiv.org/pdf/1407.1914#page=2)

If there is an off-line zero, take one right-hand representative \(z_*=d+i\gamma_*\), \(d,\gamma_*>0\). The compact even probability that annihilates all other quartets with \(|\Re z|>d/2\), convolved with the fixed smooth even probability whose transform is nonzero off the imaginary axis, gives such a \(k\) with \(K(z_*)\ne0\). Its support radius \(r\) is fixed: Ingham's density estimate to the right of \(1/2+d/2\) gives summability of the reciprocals of the unwanted ordinates. Absolute summability of \(|K(z_\rho)/\rho|\) bounds the remaining modes, including the reflected pair on the left. The average is therefore
\[
 2e^{ds}\Re(c e^{i\gamma_*s})+O_k(e^{ds/2}),\qquad
 c=-m_*K(z_*)/\rho_*\ne0 ,
\]
where \(m_*\) is multiplicity. On a full period one can take either extreme of the cosine. In any sufficiently late interval of length \(4r+4\pi/\gamma_*+1\), choose a positive extreme center and then a negative extreme center with their radius-\(r\) intervals disjoint and contained in the original interval. Their averages exceed \(M\) and fall below \(-M\), respectively. Positivity of \(k\) gives the asserted raw values in the same order. This construction needs no rightmost zero. [Construction and exact zero set of the positive quartet filter](WeilCenteredSparseFrequencyProbes.md#isolating-a-quartet-without-a-separation-assumption-on-all-zeros) · [Ingham's zero-density theorem](https://doi.org/10.1093/qmath/os-11.1.201)

If all zeros lie on the line, the main term in the averaged formula is a uniformly almost periodic function \(P_k(s)\), being a uniform limit of trigonometric polynomials plus the constant \(-1\). Littlewood's two signed oscillations, together with the bounded normalized prime-power correction, give arbitrarily late values above \(M+4\) and below \(-M-4\) for \(G\). By right continuity choose disjoint short open intervals in this order on which \(G>M+3\) and \(G<-M-3\), beyond the point where the uniform elementary remainder is less than \(1/2\). Choose centers \(s_+,s_-\) and one smooth probability of radius \(r\le1\) whose support shifts into both respective intervals. Then \(P_k(s_+)>M+2\) and \(P_k(s_-)<-M-2\). Its \(1\)-almost periods are relatively dense: truncate the absolutely convergent series with uniform tail below \(1/4\) and use a finite covering of the compact closure of the joint phase orbit for the remaining frequencies. Thus every interval of some fixed length \(D\) contains a \(\tau\) with \(\sup_s|P_k(s+\tau)-P_k(s)|<1\). Choose \(\tau\in[a+r-s_+,a+r-s_++D]\). At the two translated centers the raw averages then have the required margins for large \(a\). Their supports remain ordered inside \([a,a+D+(s_--s_+)+2r]\). Kaczorowski's Corollary 1 supplies a separate check in this case: under RH it gives both signs of \(\psi(n)-n\) beyond any prescribed multiple of \(\sqrt n\) in every sufficiently long multiplicative interval. Choosing that multiple above \(M+1.427\) and applying the corollary on two consecutive intervals gives the same ordered \(\vartheta\) conclusion. [Kaczorowski, *The \(k\)-functions in multiplicative number theory, IV*, Corollary 1](https://personal.math.ubc.ca/~gerg/teaching/592-Fall2018/papers/1991.Kaczorowski_4.pdf#page=3)

The cases exhaust the zeta divisor. Apply the result with \(M=1\) and \(a=\log(x+1)\). The downward crossing gives \(N=\lfloor y\rfloor\in[x,2e^{D_1}x]\) as in the finite example. For fixed \(B>0\), \(v=F_B(\log N)\) with \(F_B(u)=3u/2+(B+1/2)\log u\); its derivative lies in \([3/2,2]\) eventually. Consequently every sufficiently late interval of length \(2\log C\) contains a selected start \(v\), by taking \(x=\exp(F_B^{-1}(v_0))\) at its left endpoint \(v_0\). This controls where selected windows occur. The size of \(C_v(e^{\sqrt v})\) on an unbounded sequence of them remains the distinct arithmetic input to the Schur criterion. [Pair criterion, equation (1)](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

For a check on what bounded gaps can imply, the real function \(F(t)=e^{dt}\cos(\gamma t)\) with \(d,\gamma>0\) has zeros at equal spacings. Even starting at these zeros, the last period of length \(2\pi/\gamma\) in \([v,3v/2]\) gives
\[
 \int_v^{3v/2} F(t)^2\,dt\ \ge\ (\pi/\gamma)e^{2d(3v/2-2\pi/\gamma)} .
\]
This test function involves no assertion about the zeta divisor. It shows why a zero crossing of a signed error cannot by itself certify a bound on its energy over a long window.

## The centered distant-pair contribution on the selected windows

Put \(h=e^{-\sqrt v}\), \(L=1/h\), \(x=e^t\), \(Y=e^hx\) and
\[
 Q_h(t)=\frac{t}{h\sqrt x}\left(\int_x^Y\frac{dz}{\log z}-[\pi(Y)-\pi(x)]\right).
\]
For the nonnegative pair kernel of the ordinary count, dropping all separations through \(L\) costs at most
\[
 \left| C_v(L)-\int_v^b Q_h(t)^2\,dt\right|
 \le E=(4L+1)b^2e^h h^{-1}\,[2+2(b+h-v)]<e^{92}.                       \tag{2}
\]
Indeed, the kernel is bounded by \(b^2e^h/(hy)\) at an outer coordinate \(y\) in \([e^v,e^{b+h}]\). The sum of prime counting measure and \(dz/\log z\) has mass at most \(4L+1\) in \([y-L,y+L]\). Its integral against \(1/y\) on the outer interval is bounded by \(2+2(b+h-v)\), using the harmonic sum over integers for the primes. These estimates also include the diagonal. [Kernel and expansion of the centered square](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

An interval sieve gives \(\pi(Y)-\pi(x)\le2(Y-x)/\log(Y-x)\). Here \(\log(Y-x)\ge t-\sqrt v\), and \(t(hx)^{-1}\int_x^Y dz/\log z\) lies between \(1\) and \(e^h\) by the substitution \(z=xe^s\). Consequently \(|Q_h(t)|/\sqrt x\le\max(e^h,2e^h/(1-1/\sqrt v)-1)<1.063\). Integrating the square and adding (2) gives \(|C_v(L)|<1.14e^b\). This uses ordinary interval counts and requires only the selection proof above to place the window. [Yamada, *Explicit improvements of the Brun–Titchmarsh theorem for arbitrary intervals*, Theorem 2, \(k=1\)](https://arxiv.org/pdf/2312.16090#page=3)

For the sharper estimate use the additional input \(\beta\le7/8\) at every nontrivial zeta zero. This is the conductor-one instance of *The Quasi-Riemann Hypothesis*, Theorem 1.1. The local adaptation preserves the upstream source pin and its candidate verification status. [Pinned upstream source](https://github.com/openai/math/blob/7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a/lean/OAI/NumberTheory/DirichletL/Nonvanishing.lean) · [Local theorem and evidence scope](NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/SevenEighthsZeroFreeGap.provenance/zeta_zero_re_le.md)

For \(s\ge1100\), put \(\delta=e^{-s/8}\), \(T=1/\delta\). Average the unnormalized explicit formula on each of \([s-\delta,s]\), \([s,s+\delta]\). Each zero contributes at most \(e^{7(s+\delta)/8}|\gamma|^{-1}\min(1,2T/|\gamma|)\) in absolute value. The positive-ordinate count satisfies \(N_0(u)\le u\log u\) for \(u\ge14\) by the explicit Riemann–von Mangoldt bound. Partial summation gives
\[
 \sum_{|\gamma|\le T}|\gamma|^{-1}\le1+2\log T+\log^2T,\qquad
 \sum_{|\gamma|>T}\gamma^{-2}\le 4(1+\log T)/T .
\]
Here the part \(|\gamma|\le14\) of the first sum costs at most \(14S<1\). The remaining constant and trivial-zero terms in either average have magnitude below \(2\). Monotonicity places \(\psi(e^s)\) between its two averages, including at jumps, and the mean pole contribution differs from \(e^s\) by at most \(2e^s\delta\). Using \(\psi(e^s)-\vartheta(e^s)\le1.427e^{s/2}\) gives
\[
 |e^s-\vartheta(e^s)|\le s^2e^{7s/8},
\]
since \(e^{7\delta/8}[(s/8)^2+10s/8+9]+2+2e^{-7s/8}+1.427e^{-3s/8}<s^2\). A box average in the sharp explicit formula follows by integrating first in the distributional formula, or approximating the endpoint box by smooth convolutions; the reciprocal-square majorant above justifies the limit. [Hasanalizade, Shen and Wong, *Counting zeros of the Riemann zeta function*, Corollary 1.2](https://arxiv.org/pdf/2107.06506#page=2)

Integrate \(d(z-\vartheta(z))/\log z\) on \((x,Y]\) by parts. After multiplying by \(t/(h\sqrt x)\), the two endpoints and the interior integral give
\[
 |Q_h(t)|\le5(t+1)^2 e^{3t/8}/h,\qquad
 |C_v(L)|\le E+\frac{100}{3}(b+1)^4e^{2\sqrt v+3b/4}.                   \tag{3}
\]
For the interior term one uses \(\int_t^{t+h}e^{7s/8}ds\le h e^{7(t+h)/8}\). For \(b=v+\log v\) we have \(1108.817<b<1108.970\); for \(b=3v/2\) we have \(1652.718<b<1652.948\). The second term in (3) exceeds \(E\). Bounding their sum by twice the second term gives the exponents \(0.84b\) and \(0.811b\) in the introduction. At either width the normalized continuous background has size comparable to \(e^b\). The cofinal criterion requires estimates with exponent tending to zero. [Sharp pair criterion, equation (1)](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

## The unmodulated interior on the same selected windows

Use \(a_n=\mathbf1_{\mathbb P}(n)-g_n\), \(g_n=1/\log n\), \(U=Y-x\), and \(\Delta=h\sqrt{x}\,v^{-2}\). Define \(R_{\rm int}\) by integrating the following signed sum with its actual moving upper endpoint:
\[
 R_{\rm int}=2\int_v^b\frac{t^2}{h^2x}
  \sum_{L<d\le U-\Delta}\sum_{x<n\le Y-d}
  \left[a_na_{n+d}-(\mathfrak S(d)-1)g_ng_{n+d}\right]dt .
\]
For the selected \(N\) of (1) and \(B=1\), we obtain
\[
 -e^{90}<R_{\rm int}<
 \begin{cases}
    1.0592e^b,& b=v+\log v,\\
    1.03995e^b,& b=3v/2 .
 \end{cases}                                                               \tag{4}
\]
This computation uses the classical explicit prime number theorem and an interval sieve. The coefficients of \(e^b\) in (4) concern these finite windows. [Unmodulated lattice statistic](WeilCenteredPrimePairSingularSeries.md#the-remaining-covariance-of-actual-primes) · [Moving edge](WeilCenteredPrimePairPhases.md#an-upper-band-of-actual-separations)

Write \(q(t)=Q_h(t)e^{-t/2}\), \(q_\ell(t)=-t(hx)^{-1}\sum_{x<n\le Y}a_n\). Monotone quadrature for \(1/\log y\) gives \(|q_\ell-q|\le2/(hx)\). Put \(v_0=1101.812,\ v_1=1101.966,\ h_0=e^{-\sqrt{v_0}},\ K=\sqrt{v_1}-0.8601,\ \eta=e^{-1000}\). In particular \(2/(hx)<\eta\). Yamada's modulus-one bound with denominator \(\log U+0.8601\), together with \(U\ge hx\), gives
\[
 -D(t)\le q_\ell(t)\le A,\qquad
 D(t)=\frac{2e^{h_0}}{1-K/t}-1+\eta,\qquad A=1+10^{-12}.
\]
Here the continuous part of \(q\) lies in \([1,e^h]\), as in (2). Throughout the windows \(A<D(t)\le D(v_0)<1.06048\), and \(D\) decreases. [Yamada, Theorem 2](https://arxiv.org/pdf/2312.16090#page=3)

The sign of the first moment improves the upper bound for the square. Let \(F(s)=\operatorname{li}(e^s)-\pi(e^s)\). Johnston and Yang's Corollary 1.3 gives \(s|F(s)|/e^s\le9.59s^{1.515}e^{-0.8274\sqrt{s}}<4.603\cdot10^{-7}\) for \(s\ge v_0\), since the right-hand side is decreasing there. For \(v+h\le w\le b\) we have the exact identity
\[
 \int_{e^v}^{e^w}q(\log x)\,dx
 =\frac1h\left[\int_w^{w+h}(s-h)F(s)ds-\int_v^{v+h}sF(s)ds\right]
      -\int_{v+h}^{w}F(s)ds .
\]
It follows by shifting \(s\) in \(h^{-1}\int_v^w s[F(s+h)-F(s)]ds\). Thus the modulus of this signed integral is at most \(4.603\cdot10^{-7}e^w(2e^{h_0}+1/v_0)\). Replacing \(q\) by \(q_\ell\) costs at most \(2(w-v)/h\). For \(v\le w<v+h\), the interval sieve alone bounds the lattice first moment by \(1.061h e^w\). We obtain, for every \(v\le w\le b\),
\[
 \left|\int_{e^v}^{e^w}q_\ell(\log x)\,dx\right|\le\epsilon e^w,
 \qquad \epsilon=1.1\cdot10^{-6}.
\]
The factor \(1/h\) in the two boundary averages cancels against their lengths. [Johnston and Yang, Corollary 1.3, (1.6)](https://arxiv.org/pdf/2204.01980#page=2)

For \(y\in[-D,A]\), \(y^2\le AD-(D-A)y\). Apply this with \(y=q_\ell(\log x)\). Partial summation against the nonnegative decreasing function \(D(\log x)-A\) bounds the magnitude of its signed integral against \(q_\ell(\log x)dx\) by \(\epsilon e^b(D(v_0)-A)\). Also \(D(t)-D(b)=2e^{h_0}K(b-t)/[(b-K)(t-K)]\), and \(\int_v^b(b-t)e^t dt\le e^b\). Consequently
\[
 e^{-b}\int_{e^v}^{e^b}q_\ell(\log x)^2dx
 \le A\left[D(b)(1-e^{v-b})+
         \frac{2e^{h_0}K}{(b-K)(v_0-K)}\right]+\epsilon(D(v_0)-A).
                                                                            \tag{5}
\]
On the short window use \(1-e^{v-b}=1-1/v\le1-1/v_1\) and \(b>1108.817\). On the full window use \(1-e^{v-b}\le1\) and \(b>1652.718\). Substitution bounds (5) by \(1.059172\) and \(1.039949\), respectively.

For the conversion to the literal interior, expanding the square in (5) before normalization gives every lattice pair of \(a_n\)'s. The absolute cost of removing \(|n-m|\le L\) is bounded by \((4L+2)b^2e^h h^{-1}[2+2(b+h-v)]\). This is the proof of (2) with at most two units of total variation per integer.

For the model correction, put \(f(r)=\prod_{p\mid r}(p-2)^{-1}\) on odd squarefree \(r\), including \(f(1)=1\), and zero elsewhere. The divisor expansion gives \(\mathfrak S(2j)=2C_2\sum_{r\mid j}f(r)\), \(C_2\sum_r f(r)/r=1\), and \(f(r)\le3\tau(r)/(2r)\). For \(s\ge2,\ Q=s/2\), rounding the floors in the divisor expansion gives
\[
 0\le s-\sum_{d\le s}\mathfrak S(d)
 \le 3(1+\log Q)^2+6(2+\log Q).
\]
Indeed \(\sum_{r\le Q}\tau(r)/r\le(1+\log Q)^2\) by summing over factorizations, while \(\sum_{r>Q}\tau(r)/r^2\le2(2+\log Q)/Q\) by partial summation of \(\sum_{r\le y}\tau(r)\le y(1+\log y)\). Including the integer rounding at both endpoints, every partial sum of \(\mathfrak S(d)-1\) on \(L<d\le s\le U\) has modulus at most \(33(1+\log(2+U))^2\). The lattice weight \(\sum_{x<n\le Y-d}g_ng_{n+d}\) is decreasing in \(d\) and at most \((U+1)/t^2\). Partial summation up to the full endpoint \(U\) therefore costs at most \(198(b-v)(b+1)^2/h\) for the integrated model term, using \(U+1\le3hx,\ 2+U\le x\). [Singular series and the strict lower boundary](WeilCenteredPrimePairSingularSeries.md#keeping-the-strict-lower-cutoff)

Finally, remove the upper edge \(U-\Delta<d\le U\) from the centered, model-corrected sum. Its cost is at most \(45/v\). In fact \(\Delta>1\) here and there are at most \((1+\Delta)^2\le4\Delta^2\) ordered choices with \(d>0\). Each coefficient has magnitude at most \(5\), since \(\mathfrak S(d)\le3(1+\log d)^2\) by the same divisor bound. Doubling for the two orientations gives \(40\int_v^b t^2 v^{-4}\,dt\le45/v\). With \(b<1652.948\), \(1/h\le e^{\sqrt{v_1}}\), the three absolute costs sum to less than \(e^{90}\). Thus \(R_{\rm int}\) differs from the nonnegative lattice square in (5) before normalization by less than \(e^{90}\). This proves both sides of (4).

The numerical inequalities in this argument use outward-rounded bounds. The prime and zero certificates invoked here are published inputs. The selected integer and its centered sum have no enumerated numerical value in this argument. Fresh Lean verification and independent human review of these deductions are NOT_RUN.
