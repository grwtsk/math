# The endpoint prime-sum criterion for a physical Weil deficit

grwtsk contributors

Let \(Q\) be the centered Riemann Weil form on complex smooth compact tests. Let \(d(A)\) be the least nonnegative constant such that \(Q(f)\ge-d(A)\|f\|_2^2\) for every test supported on an interval of length \(2A\). The bound \(d(A)=O(e^A)\) follows from Chebyshev's prime bound and the exact pole norm. This note characterizes the improvement \(d(A)=o(e^A)\) by a family of oscillatory prime sums, and proves one frequency range of that criterion unconditionally. An \(o(e^A)\) bound still permits an exponential growth rate in \(A\). [Form and normalization](WeilCenteredArithmetic.md) · [Physical deficit](WeilCenteredSchurSemibounded.md)

For \(X>1\), put \(W=\log X\), so \(e^{W/2}=\sqrt X\). Define a signed locally finite measure on the real lag coordinate \(v\) and a cross-correlation by
\[
 \nu_X=\frac1X\sum_{n\ge2}\frac{\Lambda(n)}{\sqrt{n/X}}\,
                 \delta_{\log(n/X)}-e^{v/2}\,dv,\qquad
 C_{g,h}(v)=\int_{\mathbb R}\overline{g(x)}h(x+v)\,dx .
\]
For each fixed compact interval \(I\), \(\sup_{X\ge2}|\nu_X|(I)<\infty\) by \(\sum_{n\le y}\Lambda(n)\ll y\). Write \(\ell(t)=\log(2+|t|)\).

**Criterion.** The estimate \(d(A)=o(e^A)\) as \(A\to\infty\) is equivalent to the following statement for every fixed \(g,h\in C_c^\infty(\mathbb R;\mathbb C)\):
\[
 \lim_{X\to\infty}\sup_{t\in\mathbb R}
 \left(\left|\int e^{itv}C_{g,h}(v)\,d\nu_X(v)\right|
      -\frac{\ell(t)}{\sqrt X}\|g\|_2\|h\|_2\right)_+=0 .                 \tag{1}
\]
In particular the integral must tend to zero along sequences with \(\ell(t)=o(\sqrt X)\). At a finite positive limit of \(\ell(t)/\sqrt X\), (1) permits a nonzero integral and specifies its sharp allowance in this equivalence. For each fixed pair the integral is bounded uniformly, so sequences with \(\ell(t)/\sqrt X\to\infty\) impose no further condition.

## Necessity from two separated packets

Use the polarized form \(B\), conjugate-linear on the left. Place \(g_t(x)=e^{itx}g(x)\) at the origin and translate \(h_t(x)=e^{itx}h(x)\) by \(W\) to the right. The modulation in the second packet is relative to its own origin. For sufficiently large \(W\) their supports are disjoint. The growing pole orientation contributes \(\sqrt X\int e^{itv}C_{g,h}(v)e^{v/2}dv\). The single positive-lag prime orientation contributes \(-\sum_n \Lambda(n)n^{-1/2} e^{it\log(n/X)} C_{g,h}(\log(n/X))\). The other pole orientation is \(O_{g,h}(X^{-1/2})\). The cross part of the archimedean difference integral is also \(O_{g,h}(X^{-1/2})\), because its nonzero lags lie in \(W+O_{g,h}(1)\) and its kernel is \(e^{-u/2}/(1-e^{-2u})\). The contact cross term vanishes. Hence, uniformly in \(t\),
\[
 \frac{B(g_t,T_W h_t)}{\sqrt X}
       =-\int e^{itv}C_{g,h}(v)\,d\nu_X(v)+O_{g,h}(X^{-1}).             \tag{2}
\]
The diagonal archimedean part \(H\), including contact, has Fourier multiplier \(a(s)=\Re\psi(1/4+is/2)-\log\pi=\ell(s)+O(1)\). The last bound follows by Stirling's formula and continuity on bounded sets. Since \(|\ell(t+s)-\ell(t)|\le\ell(s)\), integration against the fixed rapidly decaying spectrum of \(g\) gives \(H(g_t)=\ell(t)\|g\|_2^2+O_g(1)\). The signed prime and pole terms on a fixed packet are bounded uniformly in \(t\). Thus \(Q(g_t)=\ell(t)\|g\|_2^2+O_g(1)\), and likewise for \(h\). [Archimedean multiplier](WeilCenteredComplement.md) · [Polarization and diagonal](WeilCenteredHermitian.lean)

Normalize both profiles to have norm one. A relative phase makes the cross contribution to the two-packet diagonal equal to \(-2|B(g_t,T_W h_t)|\), while its physical energy is exactly two. Arbitrary fixed supports are allowed: both packets fit in an interval of length \(W+C_{g,h}\) for a constant independent of \(W,t\). Consequently \(d((W+C_{g,h})/2)=o(\sqrt X)\) under the proposed improvement. It follows that \(|B(g_t,T_W h_t)|\le\ell(t)+o(\sqrt X)\) uniformly in \(t\). Equation (2) and homogeneity give (1), including zero profiles.

## Reduction of an arbitrary test to the two ends

Assume (1). Translate a test \(f\) into \([0,W]\) and put \(E=\|f\|_2^2\). Fix \(R\ge1\) and take \(W>5R\). Use three smooth real cutoffs with squares summing to one on \(\mathbb R\). The left cutoff equals one on \([0,R]\) and zero on \([2R,\infty)\). The right is its reflection about \(W/2\). The third equals one between the endpoint transitions. These may be obtained by cosine and sine transitions with bounded first derivatives. Let \(u\) be the left piece and \(T_W v\) the right piece, so \(u,v\) have supports in \([0,2R]\) and \([-2R,0]\). Write \(f_0\) for the middle piece.

The sum of the three archimedean energies differs from \(H(f)\) by at most \(C_R E\). Indeed for each lag \(z\) the squared-difference localization error is bounded by \(E\sup_x\sum_i|\chi_i(x+z)-\chi_i(x)|^2\), by expansion of the squares and Cauchy–Schwarz. This supremum is \(O_R(\min(z^2,1))\), integrable against the positive difference kernel. Contact splits exactly, and \(H(f_0)\ge -C\|f_0\|_2^2\) by the multiplier floor.

Every lag larger than \(W-R\) connecting two support points joins the left and right regions where the corresponding cutoffs are one. All shorter prime lags together have operator norm at most \(2\sum_{n\le Xe^{-R}}\Lambda(n)/\sqrt n\ll\sqrt X e^{-R/2}\), by partial summation and Chebyshev's bound. The pole kernel restricted to \(|z|\le W-R\) has convolution norm at most its \(L^1\) norm, also \(O(\sqrt X e^{-R/2})\). These bounds apply both to the original diagonal and to the cross term of its endpoint pieces. Reinsert the short lags in that cross term and keep both conjugate orientations. The result is
\[
 Q(f)\ge H(u)+H(v)-2\sqrt X\,|b_X(u,v)|
                     -C\sqrt X e^{-R/2}E-O_R(E),\qquad
 b_X(u,v)=\int C_{u,v}(z)\,d\nu_X(z).                                  \tag{3}
\]
Here the smaller pole orientation divided by \(\sqrt X\) has norm \(O_R(X^{-1})\) on the fixed endpoint pieces. The constant \(C\) in the short-lag term is absolute.

## Uniform control over arbitrary endpoint profiles

The pointwise hypothesis (1) concerns fixed profiles. The following frequency decomposition allows the endpoint pieces in (3) to vary with \(X\).

Choose any \(p\in C_c^\infty(-1,1)\) with \(\|p\|_2=1\). Define
\[
 P_tu(x)=\int e^{it(x-y)}p(x-y)u(y)\,dy=e^{itx}U_t(x),
 \qquad dm(t)=dt/(2\pi).
\]
Define \(V_t\) in the same way from \(v\). The demodulated profiles stay in a fixed compact interval depending only on \(R\). In \(b_X\), truncate \(\nu_X\) to a larger fixed compact interval containing every difference of points of those supports and of the smooth approximation space below. This preserves every relevant pairing. Its convolution operator has norm at most some \(K_R\), uniformly in \(X\). By the Fourier multiplier identity for convolution and \(\int |\widehat p(s-t)|^2dm(t)=1\),
\[
 b_X(u,v)=\int b_X(P_tu,P_tv)\,dm(t),\qquad
 \int\|U_t\|_2^2dm(t)=\|u\|_2^2 .
\]
For these multiplier identities the auxiliary Fourier convention is \(\widehat p(s)=\int e^{-isx}p(x)dx\). The other sign gives the same archimedean multiplier. Differentiation of \(U_t(x)=\int p(x-y)e^{-ity}u(y)dy\) with respect to \(x\) and Plancherel in \(t\) also give \(\int\|U_t'\|_2^2dm(t)=\|p'\|_2^2\|u\|_2^2\).

Fix \(\eta>0\). By compactness of the bounded-interval embedding \(H^1\hookrightarrow L^2\), and density of smooth compact functions in \(L^2\) on a slightly larger interval, choose an \(L^2\)-orthogonal projection \(S\) onto a finite span of such functions so that
\[
 \|(I-S)w\|_2\le\eta\|w\|_{H^1}
\]
for every \(w\) supported in the demodulated profiles' fixed compact interval. To construct it take a finite net of the compact closure of the unit \(H^1\) ball and approximate its centers by smooth functions. The larger interval is fixed before choosing \(\eta\). The integrated squared projection errors for \(U_t,V_t\) are therefore bounded by \(\eta^2(1+\|p'\|_2^2)\) times the input squared norms.

On the finite-dimensional pair of unit spheres in the range of \(S\), (1) holds uniformly in the profiles as well as \(t\). A finite-net argument applies because \(|b_X(e^{it\cdot}g,e^{it\cdot}h)|\le K_R\|g\|_2\|h\|_2\) and the subtracted term in (1) is constant on unit profiles. Apply this uniform estimate to \(S U_t,S V_t\). Removing \(S\) in the pairing costs at most \(O_R(\eta)\|u\|_2\|v\|_2\) after integration, by the operator bound and Cauchy–Schwarz. Since \(S\) is contractive and \(2ab\le a^2+b^2\), we obtain
\[
 2\sqrt X |b_X(u,v)|
 \le\int \ell(t)(\|P_tu\|_2^2+\|P_tv\|_2^2)\,dm(t)
       +\sqrt X\big(O_R(\eta)+o_{R,\eta}(1)\big) E .
\]
Finally \(\int\ell(t)|\widehat p(s-t)|^2dm(t)\le\ell(s)+C_p\le a(s)+C'_p\), by rapid decay and the logarithm inequality. Thus the integral is at most \(H(u)+H(v)+O_p(E)\). Insert this into (3), take the limsup in \(X\), then send \(\eta\downarrow0\) and \(R\to\infty\). The resulting bound is \(d(W/2)/\sqrt X\to0\), proving sufficiency.

## An unconditional frequency range

For each fixed pair and each \(0<\epsilon<3/2\), the integral in (1) is \(o(1)\), uniformly when
\[
                  \ell(t)\le(\log X)^{3/2-\epsilon}.                    \tag{4}
\]
Write \(z_\rho=\rho-1/2\), \(\rho=\beta+i\gamma\). Polarizing the absolute reflected explicit formula for the two modulated packets gives the terms
\[
 m_\rho X^{z_\rho} F_h(z_\rho+it)\overline{F_g(-\bar z_\rho+it)},
 \qquad F_g(z)=\int e^{zx}g(x)\,dx .
\]
Arbitrary inverse-power decay in \(1+|\gamma+t|\) follows by integration by parts in the two fixed profiles, uniformly across the strip. From (2) the prime discrepancy is bounded for any fixed \(k\) by
\[
 O_{g,h}(X^{-1})+
 O_{g,h,k}\!\left(\sum_\rho m_\rho X^{\beta-1}(1+|\gamma+t|)^{-k}\right).
\]
In the tail \(|\gamma+t|>(\log X)^4\), the unconditional unit-height count \(O(\log(2+|\gamma|))\) makes the sum \(o(1)\) throughout (4), for instance with \(k=4\). On the remaining ordinates let \(Y=10+|t|+(\log X)^4\). The Vinogradov–Korobov region and the finitely many low zeros imply \(1-\beta\gg (\log Y)^{-2/3}(\log\log Y)^{-1/3}\). The sum of the decaying weights there is \(O(\log Y)\). In (4), \(X^{\beta-1}\) is at most \(\exp[-c_\epsilon(\log X)^{2\epsilon/3}/(\log\log X)^{1/3}]\) for sufficiently large \(X\), which absorbs this factor. [Native reflected formula](WeilCenteredCriterion.lean) · [Mossinghoff, Trudgian and Yang, zero-free region](https://arxiv.org/abs/2212.06867) · [Hasanalizade, Shen and Wong, zero count](https://doi.org/10.1016/j.jnt.2021.06.032)

Estimate (4) alone leaves open higher frequencies for which \(\ell(t)/\sqrt X\) stays bounded, including sequences with limit zero. The ordinary prime number theorem gives convergence for fixed \(t\), and the large positive archimedean term covers each fixed pair when the ratio exceeds its total-variation bound. These two facts alone give no estimate throughout the intervening range.

This analytical reduction uses the supplied manuscript's physical form and the joint pole–prime comparison at the endpoints. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §§3 and 6, gives the signed bounded-operator setting, supplied PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The equivalence (1) and restriction (4) are local analytical arguments. End-to-end Lean verification and external human review are `NOT_RUN`.

Subsequent estimates give a larger pointwise range from zero density or a separate fixed zero-free half-plane and bound clusters of exceptional heights in translated intervals. For the sparse Schur question, a varying pair of smooth packets detects every off-line quartet using a frequency cutoff that can grow arbitrarily slowly. Its signed discrepancy on the remaining low band is still required. [Pointwise and exceptional-ordinate bounds](WeilCenteredEndpointZeroDensity.md) · [Large values on translated intervals](WeilCenteredEndpointLargeValues.md) · [Sparse-window detecting packets](WeilCenteredSparseFrequencyProbes.md)
