# Which actual prime-pair separations carry the exponential rate?

grwtsk contributors

Put \(I=[v,b]\), where \(b=3v/2\) or \(b=v+\log v\). Write \(\tau=\lim b/v\), \(h=e^{-\sqrt v}\), \(L=1/h\), \(x=e^t\), \(Y=e^h x\), \(U=Y-x\), and \(\Delta=h\sqrt{x}/v^2\). For integers \(n\ge2\), let \(g_n=1/\log n\), \(a_n=\mathbf1_{\mathbb P}(n)-g_n\), and
\[
 B(n,d)=a_na_{n+d}-(\mathfrak S(d)-1)g_ng_{n+d},
\]
where \(\mathfrak S\) is the ordinary prime-pair singular series. Given a range \(D(t)\) of positive integer shifts, write
\[
 E_v(D)=2\int_I\frac{t^2}{h^2x}\sum_{d\in D(t)}\sum_{x<n\le Y-d}B(n,d)\,dt .
\]
Let \(\Theta=\sup_\rho|\Re\rho-1/2|\) over nontrivial zeta zeros. For **every fixed \(0<\alpha<1\)**, the untwisted, sharply restricted sum has rate
\[
 \lim_{v\to\infty}\frac1v\log\!\left(1+
       [E_v(\{x^\alpha<d\le U-\Delta\})]_+\right)=2\tau\Theta.             \tag{1}
\]
For example, shifts above \(x^{99/100}\) suffice for the cofinal subexponential upper-bound criterion. This holds on both original window families for all real starts tending to infinity. The earlier full-range rate and upper-edge estimate are inputs. The step proved here controls the aggregate signed contribution at the lower end of the shift range by a strict exponential margin whenever \(\Theta>0\). [Full-range rate and arithmetic centering](WeilCenteredPrimePairSingularSeries.md#the-remaining-covariance-of-actual-primes) · [Top-edge bound](WeilCenteredPrimePairPhases.md#an-upper-band-of-actual-separations)

## Additive short intervals on a dyadic block

For large \(X\) and real \(0<s\le X/2\), define
\[
 V_X(s)=\frac1X\int_{X/2}^{4X}\left|\sum_{y<n\le y+s}a_n\right|^2dy .
\]
If \(0<\delta<\Theta\), put \(\kappa=4\delta/(3-2\delta)>0\). There is an absolute \(C\) such that
\[
 V_X(s)\ll_\delta s(\log X)^C
       \left[X^{2\delta}+X^{2\Theta}(s/X)^\kappa\right].                   \tag{2}
\]
When \(\Theta=0\), the same estimate holds with bracket \(1\).

For \(s\ge1\), let \(G=X/s\), \(r_0=\log y\), \(r_1=\log(y+s)\), and \(\ell_y=r_1-r_0\le 2s/X\). Write \(z_\rho=\rho-1/2\), and consider a group of zeros with \(\Re z_\rho\le D\) and counting function at height \(T\ge2\) bounded by \(C_1T^a\log^5(2T)\), \(0<a\le1\), counting both signs and multiplicities. On a bounded number of unit log cells covering \([\log(X/2),\log(4X)+1]\) the Gaussian row estimate gives
\[
 \left\|\sum_{|\gamma|\le G}e^{z_\rho r}\right\|_2
   \ll X^D G^{a/2}(\log(2G))^{C_2},\qquad
 \left\|\sum_{|\gamma|>G}e^{z_\rho r}/\rho\right\|_2
   \ll X^D G^{a/2-1}(\log(2G))^{C_2}.                                    \tag{3}
\]
Indeed, the squared norm on a cell of center \(c\) is at most a constant times the sum of the squared coefficients weighted by \(e^{2c\Re z_\rho}\log(|\gamma|+6)\). On the high part sum the resulting bound over dyadic ordinate shells, using \(|\rho|^{-2}\le|\gamma|^{-2}\). This proves local \(L^2\) convergence also for each subseries. [Unit-cell Gaussian integral and zero-count bound](WeilCenteredRampMovingHeight.md#a-uniform-gaussian-estimate)

The sharp explicit formula supplies the measure
\[
 M_\psi=e^{r/2}\,dr-\sum_m\Lambda(m)m^{-1/2}\delta_{\log m}
       =(\partial_r+1/2)F+\sum_{j\ge1}e^{-(2j+1/2)r}\,dr,\qquad
 F=\sum_\rho e^{z_\rho r}/\rho ,
\]
where the derivative is distributional. The integral of \(e^{r/2}/r\) against \(M_\psi\) on \((r_0,r_1]\) is exactly the logarithmic integral minus the count with weights \(\Lambda(m)/\log m\). For the low part of (3) its zero contribution integrates \((e^{r/2}/r)\sum e^{z_\rho r}\) over \((r_0,r_1]\). To take the \(L^2(dy/X)\) norm, take absolute values inside, enlarge \(0\le u=r-r_0\le\ell_y\) to \(0\le u\le2s/X\), and apply Minkowski. For each \(u\), \(dy/X\ll dr_0\) on the block. This costs
\[
 \ll \frac{\sqrt X}{\log X}\,\frac{s}{X}\, X^D G^{a/2}(\log(2G))^{C_2}.
\]
For the full high primitive \(F_>\), integration by parts gives
\[
 \left[e^{r/2}F_>(r)/r\right]_{r_0}^{r_1}
          +\int_{r_0}^{r_1}e^{r/2}F_>(r)/r^2\,dr .
\]
Indeed \(e^{r/2}F_>(r)\) has locally bounded variation after removing the finite low sum. The identity holds for almost every \(y\). Split this expression linearly into high subseries in \(L^2\). Both endpoint maps \(y\mapsto\log y,\log(y+s)\) have \(dy/X\ll dr\) on their images, so both endpoint bounds follow from (3). The interior uses the same enlarged \(u\)-range. The cost per group is \(\ll(\sqrt X/\log X)X^D G^{a/2-1}(\log(2G))^{C_2}\), equal in order to the low bound. This handles the variable logarithmic width induced by **fixed additive** \(s\). The smooth remainder is \(O((s/X)X^{-2})\) here. [Sharp measure identity and its bounded-variation representative](WeilCenteredPrimeCountZeroBand.md#the-sharp-interval-and-its-square-correction)

Squaring the group bound and dividing by \(s\) gives \(O(X^{2D}(s/X)^{1-a}(\log X)^C)\). For \(\Re\rho\le1/2+\delta\) use \(D=\delta,a=1\) by the ordinary zero count. Above that line use \(D=\Theta\) and Ingham's density exponent \(a=3(1/2-\delta)/(3/2-\delta)\), so \(1-a=\kappa\). If \(\Theta=0\) use just \(D=0,a=1\). [Ingham, *On the estimation of \(N(\sigma,T)\)*](https://doi.org/10.1093/qmath/os-11.1.201) · [Chourasiya and Simonič, v2, Ingham’s bound with the logarithmic factor](https://arxiv.org/abs/2507.15184v2)

Two elementary comparisons complete (2). The logarithmic integral differs from the sum of \(g_n\) by \(O(1/\log X)\) by monotonicity. Let \(P(y,s)\) count the proper powers \(p^j\), \(j\ge2\), in the interval with weights \(1/j\). For each allowed exponent the number of integer bases is \(\ll 1+s/\sqrt X\), by the derivative of \(u^{1/j}\) on the block. There are \(O(\log X)\) exponents. Also \(X^{-1}\int P(y,s)dy\ll sX^{-1/2}\log X\), since there are \(O(\sqrt X\log X)\) possible powers and each occupies at most length \(s\) in \(y\). Multiplying these mean and supremum bounds gives \(X^{-1}\int P(y,s)^2dy\ll s(\log X)^2(X^{-1/2}+s/X)\), including overlaps among their intervals. Both corrections fit in (2). Finally, when \(s<1\), at most one lattice point occurs almost everywhere and direct integration gives \(V_X(s)\ll s\).

## From additive intervals to a sharp separation cutoff

Work on \(X\le x\le2X\), taking intersections with \(I\) in log coordinates. Let \(L\le K(t)\le K_*\), where \(K_*\ge L\) and \(2K_*\le hX\). Set \(S_t(\xi)=\sum_{x<n\le Y}a_ne^{2\pi i n\xi}\) and \(D_k(\xi)=\sum_{|d|\le k}e^{2\pi i d\xi}\). The doubled correlation over \(L<d\le K(t)\) is exactly \(\int_0^1|S_t|^2(D_{\lfloor K(t)\rfloor}-D_{\lfloor L\rfloor})\,d\xi\). For \(k\le K_*\) there is an absolute pointwise bound
\[
 |D_k(\xi)|\ll \sum_{H=2^j\le 2K_*,\,j\ge0} F_H(\xi),\qquad
 F_H(\xi)=H^{-1}\left|\sum_{m=1}^He^{2\pi i m\xi}\right|^2 .
\]
Indeed \(|D_k|\ll\min(1+K_*,1/\|\xi\|)\). When \(\|\xi\|\le1/4\), choose a dyadic \(H\) comparable to \(\min(1+K_*,1/(4\|\xi\|))\), rounding down. Then \(F_H\gg H\) by the sine formula, with \(F_H(0)=H\). For larger distances \(F_1=1\) suffices. Thus the absolute value is allowed *after* the signed sum over the observed pairs.

For each \(H\) in this bound there is an exact identity
\[
 \int_0^1|S_t(\xi)|^2F_H(\xi)d\xi
  =\frac1H\int_{\mathbb R}
       \left|\sum_{\substack{y<n\le y+H\\x<n\le Y}}a_n\right|^2dy .
\]
Both sides have coefficient \((1-|n-m|/H)_+\) at the ordered pair \((n,m)\). Here \(H\le hX\le Y-x\). Average the right side in \(dx/X\) on the block. For windows \((y,y+H]\) wholly inside \((x,Y]\), each fixed \(y\) occurs for at most \(O(hX)\) of the \(x\)'s, giving \(O((hX/H)V_X(H))\). For \(x-H<y<x\) the intersection is \((x,x+s]\) with \(s=y+H-x\). For \(Y-H<y<Y\) it is \((Y-s,Y]\) with \(s=Y-y\). Changing variables at each edge gives a combined bound \(O(H^{-1}\int_0^H V_X(s)ds)\), since \(x\mapsto e^h x-s\) has derivative \(e^h\) and its image lies in \([X/2,4X]\) for late starts. The shifted left endpoint and the last truncated dyadic block therefore have the same bound. By (2) both contributions together are
\[
 \ll_\delta hX(\log X)^C
       [X^{2\delta}+X^{2\Theta}(H/X)^\kappa] .
\]
For the singular-series term put \(f_d=\sum_{x<n\le Y-d}g_ng_{n+d}\). It decreases in \(d\) and \(f_0\ll hX/(\log X)^2\). The partial sums of \(\mathfrak S(d)-1\) over positive integers up to \(k\) are \(O(\log(2+k))\). Abel summation bounds \(\left|\sum_{L<d\le K(t)}(\mathfrak S(d)-1)f_d\right|\ll f_0\log X\), also at integer cutoff endpoints. [Friedlander and Goldston, ordinary singular-series average](https://doi.org/10.1215/ijm/1255986635) · [Application with the same strict cutoff](WeilCenteredPrimePairSingularSeries.md#keeping-the-strict-lower-cutoff)

Sum over \(O(\log X)\) dyadic \(H\), use \(dt=dx/x\), and insert \(t^2/(h^2x)\). The small-shift part on this block satisfies
\[
 2\int_{I\cap[\log X,\log(2X)]}\frac{t^2}{h^2x}
      \left|\sum_{L<d\le K(t)}\sum_{x<n\le Y-d}B(n,d)\right|dt
 \ll_\delta \frac{(\log X)^{C'}}h
        [X^{2\delta}+X^{2\Theta}(K_*/X)^\kappa].                           \tag{4}
\]
When \(\Theta=0\) the bracket in (4) is \(1\).

## Rate and the case of an attained rightmost zero

Take blocks \(X=2^j e^v\), \(j\ge0\), up to \(e^b\). For fixed \(\alpha\), \(K(t)=x^\alpha\) and \(K_*=(2X)^\alpha\) satisfy all cutoff constraints eventually. If \(\Theta>0\), fix \(0<\delta<\Theta\) and \(\eta=\min(2\Theta-2\delta,(1-\alpha)\kappa)>0\). Summing (4) costs at most
\(\exp((2\Theta-\eta)b+O_{\alpha,\delta}(\sqrt v+\log b))\).
The top edge costs \(O(1/v)\). Since the full positive-part rate is \(2\tau\Theta\), these errors leave its limit unchanged. If \(\Theta=0\), (4) totals \(\exp(O(\sqrt v+\log b))\), and the full positive-part upper bound gives the zero limit directly. This proves (1).

Suppose further that a zero attains \(\Re\rho-1/2=\Theta>0\). With the same \(\delta,\kappa\), fix **any \(c>1/\kappa\)**. Then on every sufficiently late window
\[
 E_v(\{x e^{-c\sqrt v}<d\le U-\Delta\})\gg_\rho e^{2\Theta b}/v.           \tag{5}
\]
Use \(K_*=2Xe^{-c\sqrt v}\) in (4). Since \(0<\kappa<1\), \(2K_*\le hX\) eventually. The total small-shift bound is at most a polynomial in \(b\) times \(e^{2\delta b+\sqrt v}+e^{2\Theta b+(1-c\kappa)\sqrt v}\), hence \(o(e^{2\Theta b}/v)\). For this fixed zero the ordinary-count lower bound is \(\int_I(Q_h)_+\,dt\gg_\rho e^{\Theta b}\). Cauchy–Schwarz gives \(\int_I Q_h^2\,dt\gg_\rho e^{2\Theta b}/v\); the full signed pair remainder differs from this square integral by \(O(v^2 e^{2\sqrt v})\). Subtracting the two edges proves (5). The attainment hypothesis is used only for this fixed-zero lower bound at the supremum. A cofinal upper bound on the surviving interior in (1) is still required to deduce RH. [Ordinary-count lower bound for each fixed displaced zero](WeilCenteredRampPrimeDeficit.md#removing-the-logarithmic-weights-without-losing-the-sign) · [Second moment and cost of near pairs](WeilCenteredPrimeCountPairs.md#which-prime-pairs-can-carry-an-exponential-second-moment)

This is an analytic argument for the observed prime counts. Lean elaboration, kernel checking and transitive axiom auditing of these estimates are NOT_RUN.
