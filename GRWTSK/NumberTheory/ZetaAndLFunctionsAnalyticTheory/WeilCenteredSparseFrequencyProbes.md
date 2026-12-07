# Detecting the sparse Schur deficit with slowly growing frequency cutoffs

grwtsk contributors

Let \(D_n\) be the rational whole-window Schur deficits in the [quantitative truncation theorem](WeilCenteredQuantitativeTruncation.md). Let \(\Theta=\sup_\rho|\Re\rho-1/2|\) for the actual nontrivial zeta divisor. Fix any explicit sequence \(T_n\to\infty\) with \(1\le T_n\le n+1\). The construction below uses \(O(n(1+T_n))\) evaluations of a single prime-sum integral on \(|t|\le T_n\) at each integer radius. The maximum absolute value \(M_n\) satisfies
\[
 \lim_{n\to\infty}\frac{\log(1+M_n)}{n}=2\Theta,\qquad
 \liminf_n\frac{\log(1+D_n)}n=0
 \quad\Longleftrightarrow\quad \liminf_n\frac{\log(1+M_n)}n=0.       \tag{1}
\]
For example \(T_n=\log\log(n+e^e)\) may be used for all sufficiently large \(n\). The arbitrary cutoff is possible because the physical probes vary with the radius. This is a detection result for the full form. The finite family need not approximate its least eigenvalue. Even one off-line quartet makes its maximum grow exponentially at every sufficiently large radius.

## Physical probes and their frequency tail

Use the fixed even smooth probability density \(\phi\) of [WFDG-1](WeilFixedBumpNegativeDepth.md), of support radius \(b_0=1/2\). Its bilateral Laplace transform \(\Phi\) is a normally convergent product of hyperbolic sinc factors with purely imaginary zeros. It detects each off-line zero. It decays faster than any inverse power on vertical lines, uniformly for \(|\Re z|\le1/2\). Let \(a_n=2/T_n\), let \(\eta_n\) be the convolution of \(n\) uniform probabilities on \([-a_n,a_n]\), and put \(\phi_n=\phi*\eta_n\). Its support radius is bounded by \(b_n=b_0+n a_n=o(n)\). The transform of \(\eta_n\) is
\[
 L_n(z)=\left(\frac{\sinh(a_n z)}{a_n z}\right)^n .
\]
For \(|\sigma|\le1/2\), positivity and Taylor's formula give
\(|L_n(\sigma+it)|\le L_n(\sigma)\le \exp(Cn/T_n^2)\). For each fixed \(z\), Taylor expansion at zero also gives \(|L_n(z)|\ge\exp(-C_z n/T_n^2)\) for large \(n\). In contrast, at every \(|t|\ge T_n\), \(|L_n(it)|\le2^{-n}\) since \(|\sin(a_nt)|\le1\).

For displacements \(s\) in \(J_n=[2b_n+1,2(n-b_n)]\), place two copies of \(\phi_n\) at \(-s/2,s/2\). Both belong to the radius-\(n\) window. Write \(K_n(s)=B(\phi_n,T_s\phi_n)\) for their full Weil cross term. With \(X=e^{2n}\) and \(dm(t)=dt/(2\pi)\), define
\[
 \begin{split}
 m_n(t)&=\Re\psi_0(1/4+it/2)-\log\pi+(1/4+t^2)^{-1}\\
       &\quad -2\Re\left(\sum_{k\le X}\Lambda(k)k^{-1/2+it}
                            -\int_1^X y^{-1/2+it}\,dy\right),\\
 I_n(s)&=\int_{-T_n}^{T_n} m_n(t)|\Phi(it)L_n(it)|^2\cos(st)\,dm(t).
 \end{split}                                                         \tag{2}
\]
Here \(\psi_0\) is the digamma function. The centered physical identity, polarized on these two supported translates, gives \(K_n(s)\) by exactly this integral on the full line. The even symbol and even real probe give the cosine. Both pole orientations and all prime powers enter (2). No bandlimited function is inserted as a compact physical test. [Physical multiplier, equation (5)](WeilCenteredPhysicalPrimeBound.md)

By Chebyshev's estimate and partial summation, the sum of the unsigned prime weights is \(O(e^n)\). The continuous integral is also \(O(e^n)\), and the archimedean multiplier is \(O(1+\log(2+|t|))\). Since \(|\Phi(it)|^2(1+\log(2+|t|))\) is integrable, this proves uniformly on \(J_n\)
\[
 |K_n(s)-I_n(s)|\le C(1+e^n)4^{-n}.                                \tag{3}
\]
Thus the intermediate-frequency contribution, with all signs allowed, is already exponentially small on every one of these probes.

## Isolating a quartet without a separation assumption on all zeros

For any fixed off-line zero choose its representative \(z_*=\delta+i\gamma_*\), where \(z=\rho-1/2\), \(\delta>0\) and \(\gamma_*>0\). There are no real nontrivial zeta zeros. We construct a single compactly supported even probability \(\mu\), depending on this quartet. Its Laplace transform \(U\) is nonzero at \(z_*\) and vanishes on every *other* quartet with \(|\Re z|>\delta/2\).

Take one representative \(d_j+i\gamma_j\) with \(d_j>\delta/2,\ \gamma_j>0\) per unwanted quartet. As in the [sparse-window proof](WeilCenteredSchurSemibounded.md), Ingham's zero-density theorem at \(1/2+\delta/2\) gives \(\sum_j 1/\gamma_j<\infty\). Its power of the height is strictly less than one and partial summation applies. For each such quartet choose
\[
 \frac{\pi}{2\gamma_j}<h_j<\frac{\pi}{\gamma_j},\qquad c_j=-\cos(h_j\gamma_j)\in(0,1).
\]
When \(d_j=\delta\), choose \(h_j\) outside the discrete set solving \(\cos(h_j\gamma_*)=\cos(h_j\gamma_j)\). This is possible since \(\gamma_*\ne\gamma_j\) in that case. Use the factor
\[
 \frac{[c_j+\cosh(h_j(z-d_j))][c_j+\cosh(h_j(z+d_j))]}
      {[c_j+\cosh(h_jd_j)]^2}.
\]
Each bracket is a transform of a positive three-atom measure on \(\{-h_j,0,h_j\}\). The two normalized measures are reflections, so the product is an even probability transform with support radius at most \(2h_j\). For \(0<c_j<1\), the solutions of \(\cosh w=-c_j\) are purely imaginary. Indeed if \(\Re w\ne0\), reality forces \(\sin(\Im w)=0\) and then \(|\cosh w|\ge1\). The displayed factor therefore kills the unwanted quartet and preserves the target. The atom at zero permits this choice even for two ordinates that are integer multiples on the same vertical line. The companion Lean source proves the atom expansion, normalization, reflection, exact zero condition and existence of a separating step. [Three-atom filter](WeilCenteredThreeAtomFilter.lean)

Convolve these probabilities. The summable support radii give a limiting compact even probability, for instance as the law of the absolutely bounded sum of independent variables with these laws. On compact \(z\)-sets the normalized factors are \(1+O(h_j^2)\) uniformly since \(d_j<1/2\), \(0<c_j<1\), and the denominators are at least one. The product converges normally and remains nonzero at the preserved target. Write \(r\) for the support radius of \(\mu\). [Ingham's original density theorem](https://doi.org/10.1093/qmath/os-11.1.201)

Write \(K_n^\mu(s)=B(\phi_n*\mu,T_s(\phi_n*\mu))\). In the reflected explicit formula it has the absolutely convergent expansion
\[
 K_n^\mu(s)=\sum_\rho c_\rho L_n(z_\rho)^2 e^{s z_\rho},\qquad
 c_\rho=m_\rho\Phi(z_\rho)^2 U(z_\rho)^2 .                         \tag{4}
\]
Here \(m_\rho\) is multiplicity. The signed complex square is required. Bounded support gives \(|U(z)|\le e^{r/2}\) in the critical strip. Thus rapid decay of the fixed \(\Phi\) and the usual zero count give \(\sum|c_\rho|<\infty\). For \(s\ge0\), all surviving terms except the two at \(\Re z=\delta\) together cost at most \(C\exp(\delta s/2+C'n/T_n^2)\), including the reflected pair on the left. The right pair contributes
\[
 2e^{\delta s}\Re\{c_*L_n(z_*)^2e^{i\gamma_*s}\},\qquad c_*\ne0.
\]
In the interval of length \(2\pi/\gamma_*\) ending at \(2(n-b_n-r)\), choose \(s\) so that this real part equals \(|c_*L_n(z_*)^2|\). The lower estimate on \(|L_n(z_*)|\) and \(b_n=o(n)\) show that the selected contribution is at least \(\exp(2\delta n-o(n))\). The remainder is exponentially smaller. A second choice in the same period makes the real part negative with the same magnitude.

Translation invariance and positivity of the filter now transfer each sign to the original, explicitly specified probes through the inequalities
\[
 K_n^\mu(s)=\iint K_n(s+y-x)\,d\mu(x)d\mu(y),\qquad
 \inf_{|u|\le 2r}K_n(s+u)\le K_n^\mu(s)\le \sup_{|u|\le 2r}K_n(s+u).
\]
The identity follows from translation and sesquilinearity, or from the absolute divisor expansion and \(U(z)U(-z)=U(z)^2\). For both selected displacements all the shifts on the right belong to \(J_n\) for large \(n\). The measure \(\mu\) only enters this proof and is never an input to (2).

For the upper bound use (4) directly with \(U=1\). Absolute summability yields
\(\sup_{J_n}|K_n|\le C\exp(2\Theta n+C'n/T_n^2)\).
Taking the supremum of all attained \(\delta>0\) in the lower bound and applying (3) therefore proves
\[
 \lim_n n^{-1}\log(1+\sup_{J_n}|I_n|)=2\Theta .                     \tag{5}
\]
The same limit holds for either one-sided continuum maximum, replacing the absolute value by \( (I_n)_+\) or \((-I_n)_+\), since both signs were transferred. When \(\Theta=0\) the upper estimate and nonnegativity of the logarithm suffice. In fact under RH, \(|L_n(i\gamma)|\le1\) gives a bound independent of \(n\).

## Sampling the displacements

For large \(n\) let \(u,v\) be the midpoint and half-length of \(J_n\), let \(m=\lceil 8(1+n)(1+T_n)\rceil\), and sample \(s_j=u+v\cos(2\pi j/(2m+1))\) for \(0\le j\le2m\). Set \(M_n=\max_j|I_n(s_j)|\). The finitely many empty initial windows may be omitted. Expand \(e^{i(s-u)t}\) through degree \(m\) under (2), taking the real part after multiplication by \(e^{iut}\). For real arguments the integral Taylor remainder is bounded by \((nT_n)^{m+1}/(m+1)!\le2^{-(m+1)}\). The low-band coefficient has integral of its absolute value \(O(1+e^n)\) by the same bounds as (3) and \(|L_n(it)|\le1\). Thus the resulting degree-\(m\) polynomial \(P(s)\) approximates \(I_n(s)\) on \(J_n\) within one unit for large \(n\).

The trigonometric polynomial \(P(u+v\cos w)\) has degree at most \(m\). Discrete Fourier inversion on the \(2m+1\) nodes bounds each coefficient by \(M_n+1\). Consequently
\[
 M_n\le\sup_{J_n}|I_n|\le1+(2m+1)(M_n+1).
\]
Here \(\log(2m+1)=o(n)\). This proves the first assertion of (1). If its rate is zero, (5) forces every zero onto the line. The native square-sum formula then gives \(d(A)=0\), and the quantitative truncation yields \(D_n\le5\). In the other direction a zero liminf for the Schur deficits implies RH by the sparse-window theorem. These implications prove the equivalence in (1) without presupposing RH. [Sparse physical criterion](WeilCenteredSchurSemibounded.md) · [Finite corrected deficits](WeilCenteredQuantitativeTruncation.md)

## The outstanding arithmetic estimate

Subexponential upper bounds on any unbounded sequence of terminal grids suffice. The ordinary-prime ramp transfer supplies them from the original geometric arithmetic before zero exclusion. A proof independent of that arithmetic still requires cancellation inside \(|t|\le T_n\). For example the available separate zero-free input \(\Re\rho\le7/8\) gives \(\Theta\le3/8\) and therefore the upper rate \(3/4\) in (5). Growth at that rate is exponential. For normalized endpoint prime sums a power saving in the zero-free strip gives a wider range of frequencies, with a different normalization. [Ordinary-prime ramp transfer](WeilCenteredOrdinaryPrimeRampTransfer.md) · [Strip source and evidence](NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/SevenEighthsZeroFreeGap.provenance/zeta_zero_re_le.md) · [Endpoint frequency estimates](WeilCenteredEndpointZeroDensity.md)

The scale difference can be seen on one hypothetical quartet with right real part \(3/4\). In the reflected expansion of the normalized endpoint sum, its entire contribution is \(O_{g,h,\rho}(X^{-1/4})\), uniformly in the modulation of fixed profiles, since their transforms are bounded on each vertical line in the strip. On the probes above, the same quartet would force \(M_n\ge\exp(n/2-o(n))\) for all large \(n\), even in the presence of the other zeros. Uniform convergence to zero in the normalized endpoint test would be consistent with this contribution.

There is also a direct prime-arithmetic reading of the samples. Let \(h_n=\phi_n*\phi_n\) and \(P_n=[\Phi(1/2)L_n(1/2)]^2\). For \(s\in J_n\), the separated-packet formula gives
\[
 K_n(s)=P_n e^{s/2}-\sum_{k\ge2}\frac{\Lambda(k)}{\sqrt k}h_n(\log k-s)
         -\int h_n(v)\frac{e^{-5(s+v)/2}}{1-e^{-2(s+v)}}\,dv .
\]
Indeed the decaying pole orientation cancels the leading archimedean cross term. On the support of \(h_n\), \(s+v\ge1\), and \(h_n\) has integral one. Thus the last integral is between zero and \(e^{-5/2}/(1-e^{-2})\), uniformly in \(n,s\). Also \(s+2b_n\le 2n\), so every prime power used is at most \(e^{2n}\). Replacing each sample by the absolute difference of the first two terms leaves its maximum within a bounded additive error by (3) and hence preserves (1). The same observation applies to the one-sided continuum maxima. [Exact pole and prime cancellation, WFDG-2](WeilFixedBumpNegativeDepth.md)

Only a terminal interval of displacements is needed. Write \(s_{\max}=2(n-b_n)\) and take any \(w_n\to\infty\) with \(w_n=o(n)\). In the lower bound, every shift used for either sign lies between \(s_{\max}-4r-2\pi/\gamma_*\) and \(s_{\max}\). The constant depends on the selected zero, so the same proof works within \([s_{\max}-w_n,s_{\max}]\) at all sufficiently large \(n\) for each zero. The upper and tail bounds hold on this subinterval. Every prime-power sample in it uses only
\[
         e^{2n-4b_n-w_n}\le k\le e^{2n}.
\]
The total contribution of the proper prime powers to the unsigned-weighted term \(\sum \Lambda(k) h_n(\log k-s)/\sqrt k\) tends uniformly to \(1/2\) on this terminal interval. To see the square contribution write \(h_n=h_0*(\eta_n*\eta_n)\), \(h_0=\phi*\phi\). For real \(q\to\infty\) the ordinary prime number theorem and partial summation give
\[
 \sum_p\frac{\log p}{p}h_0(2\log p-q)\longrightarrow
       \int_0^\infty h_0(2\log u-q)\,\frac{du}{u}=\tfrac12 .
\]
Indeed the error from \(\vartheta(u)-u=o(u)\) is bounded by \(o(1)\int (|h_0|+2|h_0'|)(2\log u-q)\,du/u=o(1)\) on the compact translated support. After convolution the shifts satisfy \(q\ge 2n-4b_n-w_n\to\infty\), so the convergence is uniform in all the averages. For higher powers, \(\|h_n\|_\infty\le\|h_0\|_\infty\), and \(\sum_{p\ {\rm prime}}\sum_{k\ge3}(\log p)p^{-k/2}<\infty\) by geometric summation. Each fixed prime power eventually falls below the moving lower cutoff. Its tail therefore contributes \(o(1)\) uniformly. The full sum can thus be recovered from the ordinary-prime term by adding \(1/2+o(1)\) on this interval; this bounded correction preserves its discrepancy exponent.

For instance take \(T_n=w_n=\log\log(n+e^e)\) for large \(n\). Center the cosine nodes on the terminal interval with half-length \(w_n/2\) and use \(m=\lceil3n/\log n\rceil\). The new Taylor error including the coefficient bound is at most
\[
 C(1+e^n)\left(\frac{e w_nT_n}{m+1}\right)^{m+1}
       \le \exp(-2n+o(n)),
\]
since \(\log((m+1)/(e w_nT_n))=(1-o(1))\log n\). The same discrete Fourier argument applies. This gives one explicit choice with \(O(n/\log n)\) signed ordinary-prime readings per radius, from the single range \(X^{1-o(1)}\le p\le X\), \(X=e^{2n}\). The sign-sensitive one-sided conclusions above concern the continuum interval; the finite node test uses absolute readings.

The one-sided smoothed ramp over power windows in the 21 November 2026 working draft *The Alpöge–Claude proof of the Riemann hypothesis explained for the Riemann zeta function*, §I.1, (I.2)–(I.4), weights the prime-power measure by a positive part. The translate of \(h_n\) above is a compactly supported varying kernel. Ordering ramps does not give an ordering of these weighted sums. The existing measure counterexample explains that distinction. The strict gap in §4 of R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, uses the external RH theorem. A positive compact filter supplies a lower bound for a local average of the ramp. Combined with its geometric upper bound on the whole power window, this controls the signed samples through the distributional second derivative. [Proof of the simultaneous sample estimate](WeilCenteredOrdinaryPrimeRampTransfer.md) · [Comparison with the source ramp](WeilCenteredSchurSemibounded.md) · [Manuscript and certificate scope](WeilCenteredSchurExhaustion.md)

The sample count measures the number of displacements. Computing their prime weights in a range ending at \(e^{2n}\) can still require exponentially many operations. A test of arbitrary shape can be modulated to have its Fourier mass beyond any chosen \(T_n\). The tail estimate (3) applies to the stated detecting family. The full-window Schur definition and its residual allowances are preserved. These deductions are analytical. End-to-end Lean verification, execution of the growing sample sequence and independent human review are `NOT_RUN`.
