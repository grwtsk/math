# Large values of the endpoint prime discrepancy

grwtsk contributors

Fix \(g,h\in C_c^\infty(\mathbb R;\mathbb C)\), let \(C(v)=\int\overline{g(x)}h(x+v)\,dx\), and put \(v_n=\log(n/X)\). For \(X\to\infty\) define
\[
 d\mu_X(v)=\sum_{n\ge2}\frac{\Lambda(n)}{X\sqrt{n/X}}\delta_{v_n},
 \qquad E_X(t)=\int e^{itv}C(v)\,[d\mu_X(v)-e^{v/2}dv].
\]
For a fixed \(\delta>0\), write \(\mathcal E_X=\{t\in\mathbb R:|E_X(t)|\ge\delta\}\). Any failure by a margin of at least \(\delta\) in the endpoint criterion belongs to this set, since the criterion allows the additional nonnegative term \(\log(2+|t|)\|g\|_2\|h\|_2/\sqrt X\). The following two bounds hold at arbitrary positive or negative heights. Constants may depend on the fixed profiles and threshold. [Endpoint criterion, equations (1) and (4)](WeilCenteredEndpointPrimeCriterion.md)

## Boundedly many clusters on translated intervals

Fix \(0<\epsilon<3/2\) and put \(H_X=\exp((\log X)^{3/2-\epsilon})-2\). There are constants \(D,R<\infty\), independent of the interval and of \(X\), such that for all sufficiently large \(X\) every interval of length at most \(H_X\) meets \(\mathcal E_X\) in a set covered by at most \(R\) intervals of radius \(D\). Consequently any interval of length \(H_X>2DR\) contains an open interval of length at least \((H_X-2DR)/(R+1)\) where \(|E_X(t)|<\delta\).

Choose a real nonnegative smooth compact \(b\) such that \(w=C_{b,b}\ge1\) on the support of \(C\). A smooth bump positive on an interval longer than the greatest absolute lag in that support has strictly positive autocorrelation there, and scaling \(b\) gives the claimed bound. The positive measure \(d\rho_X=w\,d\mu_X\) has mass at most \(M\) uniformly for large \(X\), by Chebyshev's estimate. In \(L^2(\rho_X)\) define \(e_t(v)=e^{itv}\) and \(f=\overline{C/w}\), extended by zero off the support of \(C\). Choose \(B\ge\max(1,\sup_X\|f\|^2)\), which is finite. With the inner product conjugate-linear on the left, \(\langle f,e_t\rangle=\int e^{itv}C\,d\mu_X\). The smooth continuous term \(\int e^{itv}C(v)e^{v/2}dv\) tends to zero at large \(|t|\). On each fixed bounded frequency interval \(E_X\to0\) uniformly by equation (4) of the endpoint criterion. Thus for all sufficiently large \(X\), every \(t\in\mathcal E_X\) satisfies \(|\langle f,e_t\rangle|\ge\delta/2\).

Apply the same equation (4) to the fixed pair \(b,b\). Uniformly in the **difference** \(|t-s|\le H_X\),
\[
 \langle e_s,e_t\rangle=\int w(v)e^{v/2}e^{i(t-s)v}\,dv+o(1).
\]
The integral decays rapidly with \(|t-s|\). Take \(D>0\), then \(X\) sufficiently large, so this inner product has modulus at most \(\delta^2/(8B)\) whenever \(D\le |t-s|\le H_X\). If \(t_1,\ldots,t_r\) are \(D\)-separated exceptional heights in the interval, multiply each \(e_{t_j}\) by a unit scalar to align its pairing with \(f\). Cauchy–Schwarz and the Gram matrix bound give
\[
 r^2\delta^2/4\le B\{rM+r(r-1)\delta^2/(8B)\}.
\]
Hence \(r\le 8BM/\delta^2\). A maximal separated subset gives the asserted cover. Its complement in a full interval of length \(H_X\) has at most \(r+1\) gaps after removing at most \(2Dr\) length. This proof uses the Halász–Montgomery argument on the positive prime-power measure. The center of the interval never enters the Gram matrix. [Bourgain, *Remarks on Halasz-Montgomery type inequalities*, §I, (1.2)](https://repo-archives.ihes.fr/FONDS_IHES/I_Prepublications/BOURGAIN/1990-1995/M_93_51/M_93_51_web.pdf)

**Larger intervals from a fixed strip.** Suppose additionally that every nontrivial zero satisfies \(\Re\rho\le\theta<1\). For the pair \(b,b\), the explicit-formula estimate following (4) in the endpoint criterion bounds the Gram error by
\[
 O_w(X^{-1})+O_w(X^{\theta-1})\sum_\rho m_\rho(1+|\Im\rho+t-s|)^{-4}
 \ll_w X^{\theta-1}\log(2+|t-s|).
\]
The last step sums the unconditional unit-height zero count with multiplicity against the decaying weight. Take \(D\) large enough that the smooth continuous term is at most \(\delta^2/(16B)\) for differences of size at least \(D\). The same cluster count and gap bound then hold on every translated interval of length \(\exp(c_{g,h,\delta} X^{1-\theta})\) for a sufficiently small positive \(c_{g,h,\delta}\). Applying the repository's separately pinned seven-eighths strip supplies exponent \(1/8\) in this implication. The preceding Vinogradov–Korobov version uses only the classical varying-width region. [Endpoint zero-density estimates](WeilCenteredEndpointZeroDensity.md) · [Seven-eighths declaration and its evidence record](../QuasiRiemannHypothesis.provenance/riemannZeta_ne_zero_of_seven_eighths_lt_re.md)

## High moments on longer intervals

Choose \(C_1\ge1\) so \(n\le Y=\lceil C_1X\rceil\) whenever \(v_n\in\operatorname{supp}C\). For any interval \(I\) of length \(H\ge1\), let \(N_\delta(I)\) be the maximum size of a \(1\)-separated subset of \(\mathcal E_X\cap I\). There is \(K=K_{g,h,\delta}\) such that, for every integer \(k\ge1\) and all sufficiently large \(X\),
\[
 N_\delta(I)\ll_{g,h,\delta} (H+1+Y^k)\, k!
                   \left(\frac{K\log X}{X}\right)^k.                 \tag{1}
\]
The implied constant is independent of \(k,H\) and the center. Intervals of radius one about a maximal separated subset cover the exceptional set, giving the same bound up to a constant for its measure.

Retain the terms indexed by ordinary primes in
\[
 P_X(t)=\sum_p a_p e^{itv_p},\qquad
 a_p=\frac{(\log p)C(v_p)}{X\sqrt{p/X}}.
\]
The omitted higher powers have total absolute contribution \(O_C(X^{-1/2})\), uniformly in \(t\). Indeed \(n/X\) stays bounded away from zero on the support, and Chebyshev gives \(\sum_{r\ge2,\,p^r\le Y}\log p\ll \sqrt Y+Y^{1/3}\log Y\). Removing those powers and bounding the continuous term as above shows that \(|P_X(t)|\ge\delta/2\) throughout \(\mathcal E_X\) for all sufficiently large \(X\). Here one first takes the continuous term below \(\delta/4\) outside a fixed bounded interval, then uses uniform convergence on that interval. Also
\[
 \sum_p|a_p|^2\ll_C\frac{\log X}{X},\qquad
 |P'_X(t)|\le\sum_p|v_pa_p|\ll_C1 .
\]
Both follow from \(\sum_{p\le Y}\log p\ll Y\) and the compact range of the lags. The derivative bound gives disjoint intervals of some fixed radius \(0<r_0\le1/3\) about any \(1\)-separated exceptional heights, on each of which \(|P_X|\ge\delta/4\).

In absolute value the centering phase \(X^{-it}\) disappears. Write \((\sum_p a_p p^{it})^k=\sum_{m\le Y^k} b_m m^{it}\). If \(m=\prod p^{j_p}\) with \(\sum j_p=k\), then \(b_m=(k!/\prod j_p!)\prod a_p^{j_p}\). Squaring the multinomial factor costs at most \(k!\) times that factor, hence
\[
 \sum_m |b_m|^2\le k!\left(\sum_p|a_p|^2\right)^k .
\]
On any interval \(J\), the Montgomery–Vaughan mean value inequality bounds the integral of \(|P_X|^{2k}\) by \((|J|+cY^k)\sum_m|b_m|^2\) for an absolute \(c\). Translating \(J\) only changes coefficient phases. Enlarge \(I\) by \(r_0\) at both ends and divide the resulting integral bound by \(2r_0(\delta/4)^{2k}\) to obtain (1). The prime-factor multiplicity argument uses unique factorization alone. [Montgomery and Vaughan, *Hilbert's inequality*, Corollary 3, (1.11)](https://personal.science.psu.edu/rcv4/personal/Publications/s2-8-1-73.pdf) · [Soundararajan, *Moments of the Riemann zeta function*, proof of Lemma 3](https://arxiv.org/pdf/math/0612106)

If \(H=\exp(X^{\beta+o(1)})\) for fixed \(0<\beta<1\), take \(k=\lfloor\log H/\log Y\rfloor\). Then \(Y^k\le H\), \(k\log X\sim\log H\), and \(\log(k!)\le k\log k=(\beta+o(1))\log H\). Equation (1) gives \(N_\delta(I)\le H^{\beta+o(1)}\). At \(H=\exp(c\sqrt X)\), \(c>0\) fixed, the exceptional set therefore has relative measure at most \(H^{-1/2+o(1)}\), uniformly in the location of \(I\).

The remaining supremum in the endpoint criterion can still be attained along one exceptional height per scale. In fact take \(g=h\) real, nonnegative and nonzero. Its autocorrelation is nonnegative, and \(\int C\,d\mu_X\to\int Ce^{v/2}dv>0\). For each fixed large \(X\) the finitely many phases \(e^{itv_n}\) on its support return arbitrarily close to one at unbounded positive times by simultaneous recurrence on a finite torus. The continuous term tends to zero there. The resulting large values have no height control of the size needed to violate the logarithmic allowance. Both sparsity estimates leave open the physical deficit \(d(A)=o(e^A)\) and positivity of the centered Weil form. These are local analytical consequences of the cited estimates. Lean formalization and external human review are unperformed.
