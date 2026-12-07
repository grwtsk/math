# A large-prime sum for the positive mass of the principal ramp

grwtsk contributors

Let \(G(x)=\sum_{m\le x}\Lambda(m)(x/m-1)-x\log x+(1+\gamma_E)x\), \(R(t)=e^{-t/2}G(e^t)\), and \(\vartheta(x)=\sum_{p\le x}\log p\). Write \(w(u)=1-\{u\}\), with \(w(k)=1\) at integers. Fix \(B>0\), take integers \(N\ge3\) with \(0\le\vartheta(N)-N<1\), and put
\[
 X=N^{3/2}(\log N)^{B+1/2},\qquad v=\log X,\qquad h=\log v,\qquad
 c_2=\tfrac12\int_1^\infty w(y)y^{-3/2}\,dy.
\]
Such integers exist arbitrarily far out. Littlewood's two-sided oscillation for \(\psi(x)-x\) has size at least a constant times \(\sqrt x\log\log\log x\), and \(\psi(x)-\vartheta(x)=O(\sqrt x)\). Hence \(\vartheta(x)-x\) takes both signs arbitrarily late. Its jumps are upwards, so each passage from a positive to a negative value crosses zero continuously between jumps. For a crossing \(y\), \(\vartheta(\lfloor y\rfloor)=\vartheta(y)=y\), proving the assertion. A smoothed explicit-formula argument further gives an absolute \(C>1\) for which every sufficiently late \([x,Cx]\) contains such an integer. [Platt and Trudgian, *On the first sign change of \(\theta(x)-x\)*, equations (2)–(3) and their consequence](https://arxiv.org/pdf/1407.1914#page=1) · [Bounded multiplicative gaps between selected integers](WeilCenteredSelectedPrimeWindow.md#bounded-multiplicative-gaps-between-selected-integers)

For \(x=e^t\), define the real arithmetic reading
\[
 D_N(t)=\frac{1}{\sqrt{x}}\left(
     \sum_{N<m\le x} w(x/m)
     -\sum_{N<p\le x}(\log p)\,w(x/p)\right)-c_2 .
\]
The first sum is over all integers and the second over ordinary primes. For every sufficiently large selected \(N\) they use only \(x^{2/3-o(1)}<m\le x\) uniformly on \(v\le t\le v+h\), and only \(x^{4/9-o(1)}<m\le x\) throughout the full window \(v\le t\le3v/2\). The value of \(\vartheta(N)\) selects the cutoff. Once \(N\) is chosen, only primes exceeding it enter \(D_N(t)\).

The absolute error is integrable on the entire logarithmic half-line and satisfies
\[
           \int_v^\infty |R(t)-D_N(t)|\,dt\ll_B(\log N)^{-B}.            \tag{1}
\]
In particular, with \(\Theta=\sup_\rho|\Re\rho-1/2|\) for the actual nontrivial zeros, the limits along the selected integers are
\[
 \lim\frac{\log\!\left(1+\int_v^{v+h}(\pm D_N(t))_+\,dt\right)}{v}
       =\Theta,\qquad
 \lim\frac{\log\!\left(1+\int_v^{3v/2}(\pm D_N(t))_+\,dt\right)}{v}
       =\tfrac32\Theta.                                                   \tag{2}
\]
Thus an independently established subexponential upper bound for the positive deficiency of these weighted large primes on a subsequence would suffice for RH. Equation (1) is an arithmetic approximation independent of the geometric ramp bound. The sign oscillation above selects cutoffs, whereas the lower bound on the remaining prime sum is open. [Positive ramp mass](WeilCenteredRampPositiveMass.md) · [Intermediate ordinates of the ramp](WeilCenteredRampIntermediateBand.md)

The same exponential rates admit a test using the **number** of ordinary primes in \((x,xe^h]\), even for \(h=e^{-\sqrt v}\). A compact positive kernel also gives an additive approximation to \(D_N\) in terms of a weighted sum of nearby ordinary primes. Both comparisons retain the need for a lower estimate on the prime counts or weights. [Ordinary prime-count criterion](WeilCenteredRampPrimeDeficit.md) · [Local weighted prime sum](WeilCenteredRampLocalPrimeKernel.md)

## The integer and prime contributions

The divisor identity \(\sum_{m\mid n}\Lambda(m)=\log n\) gives \(\sum_{m\le x}\Lambda(m)\lfloor x/m\rfloor=\log(\lfloor x\rfloor!)\). Stirling's estimate, uniformly for real \(x\ge2\), therefore gives
\[
 G(x)=\gamma_E x-\sum_{m\le x}\Lambda(m)w(x/m)+O(\log x).
\]
For squares put \(Y=\sqrt x\), \(u=p/Y\), and \(\eta=(\log x)^{-B-2}\). The unconditional prime number theorem gives \(\vartheta(y)=y+O_M(y/(\log y)^M)\) for each fixed \(M>0\), by the cited bound for \(\psi\) and \(\psi-\vartheta=O(\sqrt y)\). Thus on \([\eta,1]\) both one-sided values of the difference between the normalized prime cumulative mass \(\vartheta(Yu)/Y\) and \(u\) are \(O_{M,B}((\log x)^{-M})\), since \(\log(Y\eta)\ge(\log x)/3\) eventually. The bounded function \(w(1/u^2)\) has total variation \(O(\eta^{-2})\) there by counting jumps and monotone pieces. Partial summation bounds its integration error by \(O_{M,B}((1+\eta^{-2})(\log x)^{-M})\). On \([0,\eta)\) each of the prime and Lebesgue masses is \(O(\eta)\) by Chebyshev. With \(M>3(B+2)\), the square contribution divided by \(\sqrt x\) is therefore \(\int_0^1w(1/u^2)du+O_B((\log x)^{-B-2})=c_2+O_B((\log x)^{-B-2})\). Equivalently \(c_2=2+\zeta(1/2)\), by partial summation of \(\zeta(s)=s/(s-1)-s\int_1^\infty\{y\}y^{-s-1}dy\) and continuation to \(s=1/2\). Powers of order at least three contribute \(O(x^{1/3}\log x)\) before normalization by Chebyshev, also within the displayed normalized error. [Fiori, Kadiri and Swidinsky, *Sharper bounds for the Chebyshev function* \(\psi(x)\), Theorem 1.2 and Corollary 1.4, v3](https://arxiv.org/pdf/2204.02588v3#page=2)

Set \(E(x)=\sum_{m\le x}w(x/m)-\gamma_E x\), and let \(D(x)=\sum_{m\le x}\lfloor x/m\rfloor\). Elementary harmonic summation gives
\[
 E(x)=D(x)-x\log x-(2\gamma_E-1)x+O(1)
     =-2\sum_{m\le\sqrt{x}}(\{x/m\}-1/2)+O(1).                           \tag{3}
\]
For the first equality use \(\sum_{m\le x}w(x/m)=\lfloor x\rfloor-xH_{\lfloor x\rfloor}+D(x)\), where \(H_k=\sum_{j\le k}1/j\). For the second, put \(M=\lfloor\sqrt x\rfloor\) and count lattice pairs \(ab\le x\) on the two sides of the diagonal to get \(D(x)=2\sum_{m\le M}\lfloor x/m\rfloor-M^2\). Insert \(H_M=\log M+\gamma_E+1/(2M)+O(M^{-2})\). Writing \(M=\sqrt x-\{\sqrt x\}\) gives \(2x\log M-M^2=x\log x-x+O(1)\) and \(x/M-M=O(1)\), proving (3) uniformly for real \(x\ge2\).

## Mean cancellation for the omitted primes

Put \(F_N(x)=\sum_{p\le N}(\log p)(\{x/p\}-1/2)\). For \(Y\ge1\),
\[
    \int_Y^{2Y}|F_N(x)|^2\,dx\ll (Y+N^2)N\log N .                      \tag{4}
\]
Here is a proof allowing the overlapping Fourier frequencies. Use finite Fejér means of the bounded periodic function \(\{u\}-1/2\). Its nonzero Fourier coefficients, with \(e(y)=e^{2\pi iy}\), have absolute values \(1/(2\pi|j|)\); its constant coefficient vanishes. In the prime sum the frequencies \(j/p\) have reduced denominators at most \(N\), so distinct frequencies are separated by at least \(1/N^2\). Every noninteger frequency comes from a unique prime denominator. At an integer frequency \(k\ne0\), its aggregated coefficient has modulus at most \((2\pi |k|)^{-1}\sum_{p\le N}(\log p)/p\). Thus the sum of squared moduli of the grouped coefficients is
\[
 \ll\sum_{p\le N}\log^2 p+\left(\sum_{p\le N}\frac{\log p}{p}\right)^2
 \ll N\log N
\]
by Chebyshev and partial summation. All estimates hold uniformly in the Fejér cutoff.

To integrate a finite grouped sum, center the kernel \(\operatorname{sinc}^2((x-3Y/2)/(2L))\) on the interval, where \(L=\max(Y,N^2)\) and \(\operatorname{sinc}(y)=\sin(\pi y)/(\pi y)\). Its value is bounded below by \(8/\pi^2\) on \([Y,2Y]\). Its integral is \(2L\), and its Fourier transform is supported in \([-1/(2L),1/(2L)]\), by the convolution of the two interval transforms. The integrated cross terms between distinct grouped frequencies vanish. The diagonal bound proves (4) for the finite sums. Bounded convergence on the fixed interval gives (4) for \(F_N\), since the Fejér means converge except at the discrete breakpoints.

For \(I_M(x)=\sum_{m\le M}(\{x/m\}-1/2)\), the same argument gives \(\int_Y^{2Y}|I_M|^2dx\ll(Y+M^2)M\). Indeed for a reduced nonzero frequency \(a/q\) with \(q>0\), all contributions have \(m=qj\) and harmonic \(aj\). Their total coefficient has modulus at most \(H_{\lfloor M/q\rfloor}/(2\pi |a|)\). Its squared sum over all frequencies is \(O(M)\) because \(\sum_{q\le M}(1+\log(M/q))^2\ll M\) by grouping \(q\) dyadically.

Applying Cauchy–Schwarz on \([2^jX,2^{j+1}X]\) and summing the geometric bounds gives the stronger absolute integral
\[
 \int_X^\infty |F_N(x)|\,\frac{dx}{x^{3/2}}
 \ll \sqrt{\frac{N\log N}{X}}+
              \frac{N^{3/2}\sqrt{\log N}}{X}\ll_B(\log N)^{-B}.           \tag{5}
\]
The integer bound similarly gives \(\int_X^\infty |I_N(x)|x^{-3/2}dx\ll \sqrt{N/X}+N^{3/2}/X\). To handle the moving cutoff in (3), on \([Y,2Y]\) round \(\lfloor\sqrt x\rfloor\) down to the nearest multiple of \(\lceil Y^{1/3}\rceil\). There are \(O(1+Y^{1/6})\) possible mesh points, and rounding costs \(O(Y^{1/3})\) pointwise. For each mesh point \(m\le\sqrt{2Y}\) the preceding integer bound gives root-mean-square \(O(Y^{1/4})\). The square of the maximum is bounded by the sum of the squares, so the root-mean-square of that maximum is \(O(Y^{1/12}Y^{1/4})=O(Y^{1/3})\). Consequently \(\int_Y^{2Y}|E(x)|x^{-3/2}dx\ll Y^{-1/6}\) by (3), and summing dyadically gives \(\int_X^\infty |E(x)|x^{-3/2}dx\ll X^{-1/6}\).

In the factorial identity, \(\sum_{p\le N}(\log p)w(x/p)=\vartheta(N)/2-F_N(x)\), while \(\sum_{m\le N}w(x/m)=N/2-I_N(x)\). Combine these identities with the square contribution. After normalization, \(R(t)-D_N(t)\) equals
\[
    \frac{F_N(x)-I_N(x)-E(x)+(N-\vartheta(N))/2}{\sqrt x}
       +O_B((\log x)^{-B-2})
\]
uniformly for \(x\ge X\) once \(N\) is sufficiently large. The preceding estimates bound the absolute integral of the normalized numerator by \(O_B((\log N)^{-B})\) on \(t\ge v\), including the \(O(X^{-1/2})\) contribution of the selected scalar. The remaining error has absolute integral \(O_B(v^{-B-1})\). This proves (1) while allowing pointwise excursions of the omitted-prime sum. For arbitrary integers \(N\ge3\), adding the known scalar \((N-\vartheta(N))/(2\sqrt x)\) to \(D_N(t)\) gives the same half-line estimate without the selection condition.

## Return to the full divisor

The ramp explicit formula bounds \(|R(t)|\ll e^{\Theta t}\) for \(t\ge1\), giving exponential upper rate at most \(\Theta\) on the shorter window because \(h=o(v)\). For any actual off-line quartet with centered right real part \(d>0\), the compact positive probability density \(k\) in the positive-mass proof retains this quartet and cancels the other quartets with horizontal displacement larger than \(d/2\). Its convolution with \(R\) at \(s\) equals \(2e^{ds}\Re(c e^{i\gamma s})+O_\rho(e^{ds/2})\) for a fixed \(c\ne0\) and positive ordinate \(\gamma\). Choose \(s\) in a full period near the right endpoint \(v+h\), leaving room for the fixed support of \(k\), so either chosen sign has full amplitude. This fits on every sufficiently late selected interval since \(h\to\infty\). Boundedness and positivity of \(k\) give \(\int_v^{v+h}(\pm R)_+\,dt\gg_\rho e^{d(v+h)}\) for each sign. Taking the supremum over attained \(d\) gives lower rate \(\Theta\); for \(\Theta=0\), nonnegativity of the logarithm suffices. On \([v,3v/2]\) the analogous rate is \(3\Theta/2\) by the positive-mass theorem. By (1) and \(|a_+-b_+|\le|a-b|\), the corresponding mass integrals for \(D_N\) and \(R\) differ by \(O_B((\log N)^{-B})\) on either window. These errors preserve the stated rates, proving (2). The prime approximation, the selection of \(N\), and the detection proof use separate inputs. End-to-end Lean verification and independent human review are `NOT_RUN`. [Divisor filter and proof](WeilCenteredRampPositiveMass.md#the-rate-on-every-sufficiently-late-window)
