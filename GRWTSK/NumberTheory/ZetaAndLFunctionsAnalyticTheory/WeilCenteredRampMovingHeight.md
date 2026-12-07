# The high-zero tail of the principal prime ramp

grwtsk contributors

Let \(R(t)=e^{-t/2}G(e^t)\) be the normalized principal prime ramp and \(P(v)=\int_v^{3v/2} R(t)_+\,dt\). For each nontrivial zero \(\rho=\beta+i\gamma\), write \(z_\rho=\rho-1/2\) and \(a_\rho=1/[\rho(1-\rho)]\). Sums below count zeros with multiplicity. The explicit formula gives \(R(t)=\sum_\rho a_\rho e^{z_\rho t}+O(e^{-t/2})\) for \(t\ge1\), with \(\sum_\rho|a_\rho|<\infty\). Write \(S_{\le T}(t)\) and \(S_{>T}(t)\) for the two parts at \(|\gamma|=T\), including equality in the first. The sums are real by conjugation. [Definitions and explicit formula](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

## The tail above a growing height tends to zero

Set \(b=3v/2,\ V=(v/\log v)^{1/3}\), and \(Y(v)=\exp(3v/8-V/1000)\) for \(v>1\). For all sufficiently large \(v\),
\[
 \int_v^b\sum_{|\gamma|>Y(v)}|a_\rho|\,e^{(\beta-1/2)t}\,dt
                  \ll e^{-V/200}.                                             \tag{1}
\]
In particular the integral of \((S_{\le Y(v)})_+\) approximates \(P(v)\) with additive error \(O(e^{-V/200})\) on **every** such window. The constant and the starting radius in (1) are asymptotic. The estimate bounds the absolute tail before any cancellation. It uses classical density and zero-free region estimates and allows zeros off the critical line.

Use the corrected Ramaré estimate recorded in Kadiri–Lumley–Ng, equation (1.5) and footnote 1. Uniformly on \(0.70\le\sigma<1\), the number \(N(\sigma,2U)\) of zeros with \(\beta>\sigma\), \(0<\gamma\le2U\), satisfies
\[
             N(\sigma,2U)\ll U^{8(1-\sigma)/3}(\log U)^4
\]
for large \(U\). This follows from their displayed numerical constants \(965,51.5\) and \(5-2\sigma\le4\). A strict lower edge in each real-part layer suffices. To include an ordinate at a shell endpoint take a right limit in the source height bound, whose right side is continuous. For low \(\beta\) use the ordinary count \(N(2U)\ll U\log U\). The zero-free region of Mossinghoff–Trudgian–Yang gives \(1-\beta\ge 1/[55.241\,v^{2/3}(\log v)^{1/3}]\) for \(Y(v)<|\gamma|\le e^v\) once \(v\) is large. Its lower height condition is then satisfied and its denominator is increasing. [Corrected density estimate, p. 2](https://arxiv.org/pdf/2101.12263v1#page=2) · [Vinogradov–Korobov region, Theorem 1.1](https://arxiv.org/abs/2212.06867)

Above \(e^v\), partial summation with the ordinary count and \(|a_\rho|\le|\gamma|^{-2}\) gives a pointwise bound \(O(v e^{-v/4})\), since \(e^{(\beta-1/2)t}\le e^{3v/4}\). Between \(Y(v)\) and \(e^v\), use \(O(v)\) shells \(U<|\gamma|\le2U\), clipping the last at \(e^v\). Write \(x=\log U\) and \(s=V/1000\), so \(x\ge b/4-s\). For \(\beta\le0.70\) the ordinary count bounds the contribution of the entire shell by
\[
             O\bigl((\log U)e^{b/5-x}\bigr)\ll v e^{-b/20+s}.
\]
This also covers negative real exponents because \(t\ge0\). For \(\beta>0.70\), partition \((0.70,1)\) into \(O(v)\) layers \(\sigma<\beta\le\sigma+\Delta\) of width \(\Delta\le1/v\). Conjugation handles both signs of \(\gamma\). Up to a factor \(O((\log U)^4)\) the layer bound is the exponential of
\[
\begin{aligned}
 b(\sigma+\Delta-\tfrac12)+[\tfrac83(1-\sigma)-2]x
 &\le -\tfrac b3(1-\sigma)+2s+b\Delta .
\end{aligned}
\]
Indeed the coefficient of \(x\) is negative, so one may insert \(b/4-s\) and expand. On an occupied layer \(\sigma<\beta\), hence the right side is at most \(-[1/(2\cdot55.241)-2/1000]V+3/2\). The coefficient in square brackets exceeds \(1/200\). The powers of \(v\) from the shells, layers, logarithms and window length are absorbed since \(\log v=o(V)\). This proves (1). The inequality \(|u_+-w_+|\le|u-w|\) and the integrated elementary remainder give the stated approximation. [Lean layer and exponent inequalities](WeilCenteredRampMovingHeight.lean)

## Which zeros can still contribute exponential mass

Fix \(H=3\cdot10^{12}\), the height through which Platt and Trudgian verified the critical line. Let \(T(v)\to\infty\) be **any** cutoff, however slowly growing. Define
\[
 B_v(t)=\sum_{\substack{H<|\gamma|\le T(v)\\ \beta>1/2+1/v}}
              a_\rho e^{z_\rho t},\qquad
 \Theta=\sup_\rho|\beta-1/2|.
\]
For \(T(v)=Y(v)\), the integrated positive part of \(B_v\) differs from \(P(v)\) by \(O(v)\). Indeed all zeros below \(H\) lie on the line, every other discarded term below \(Y(v)\) has \(e^{(\beta-1/2)t}\le e^{3/2}\) on the window, and their absolute coefficients sum to a fixed constant. Equation (1) bounds the rest. [Finite verification, Theorem 1](https://arxiv.org/pdf/2004.09765#page=2)

At the fixed height \(H\) itself, the difference between \(P(v)\) and the positive mass of \(S_{>H}\) is also \(O(v)\), because the finitely many verified terms are uniformly bounded. Thus proving a zero upper rate for that entire tail would already settle the cofinal question.

For **every** \(T(v)\to\infty\) the following rate identity holds, even when (1) gives no small additive error at that cutoff:
\[
    \lim_{v\to\infty}\frac1v\log\!\left(1+\int_v^{3v/2}(B_v(t))_+\,dt\right)
                       =\tfrac32\Theta .                                      \tag{2}
\]
Absolute coefficient summability gives the upper bound. For the lower bound, fix any right-hand zero \(z_*=d+i\gamma_*\), \(d,\gamma_*>0\). It is above \(H\). The bounded compact probability density \(k\) of the positive-mass proof retains this conjugate pair and annihilates the other quartets with real displacement greater than \(d/2\) in absolute value. For every sufficiently large \(v\) the retained pair belongs to \(B_v\), since \(1/v<d\) and \(T(v)\ge\gamma_*\). For this window keep the cutoff fixed during translation. Integration against \(k(u)\) gives
\[
       \int k(u) B_v(t+u)\,du
         =2e^{dt}\Re(c_*e^{i\gamma_*t})+O_*(e^{dt/2}),\qquad c_*\ne0 .
\]
The error is uniform in the truncated set because its absolute coefficient mass is bounded by that of the full divisor. If \(k\) is supported on \([-h,h]\), choose \(t\) in the last complete period ending at \(b-h\) to realize the positive amplitude. Its translated support lies in \([v,b]\), so \(\|k\|_\infty\int_v^b(B_v)_+\gg_*e^{3dv/2}\). Take the supremum over fixed \(d\). If \(\Theta=0\) the sum defining \(B_v\) is empty. This proves (2). The same argument applies with the negative part. [Positive-mass proof and filter](WeilCenteredRampPositiveMass.md#the-rate-on-every-sufficiently-late-window)

Thus selecting a slowly increasing cutoff greatly reduces the number of ordinates in this rate test. It still eventually admits **each fixed** off-line pair if there is one. A positive-mass bound on a cofinal sequence for this finite sum would supply the desired bound for the full ramp and complete the Schur argument. At the specific height \(Y(v)\), ranking the zeros in each dyadic shell gives a stronger approximation. At most \(e^{0.126v}\) retained terms suffice for an integrated absolute error \(O(v e^{-\sqrt v})\) within the intermediate band, for all sufficiently large \(v\). Their positive mass on a cofinal sequence remains open. [Intermediate-band proof](WeilCenteredRampIntermediateBand.md) · [Return to the full Weil form](WeilCenteredOrdinaryPrimeRampTransfer.md)

## Smaller cutoff using an independent fixed strip

If one additionally uses the cited \(7/8\) zero-free bound, the signed tail above \(Z(v)=e^{3v/10}\) satisfies
\[
                    \int_v^b|S_{>Z(v)}(t)|\,dt\ll e^{-v/1000}.                \tag{3}
\]
Here oscillation between different ordinates is used before taking the absolute value. The \(7/8\) input and its local verification history are recorded separately in the repository. It predates Alpöge's RH argument. [Upstream fixed-strip theorem](https://github.com/openai/math/blob/7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a/lean/OAI/NumberTheory/DirichletL/Nonvanishing.lean) · [Statement and provenance](NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/SevenEighthsZeroFreeGap.provenance/zeta_zero_re_le.md)

Again truncate above \(e^v\) using the ordinary count. For a shell \(U<|\gamma|\le2U\) in the remaining range, the Gaussian integral on a unit time cell used below bounds the \(L^2\) norm of its sum from a layer \(\sigma<\beta\le\sigma+\Delta\) by
\[
       \ll (\log U)^{1/2} U^{-2} N(\sigma,2U)^{1/2}
                              e^{(\sigma+\Delta-1/2)b+O(1)}
\]
when \(\sigma\ge3/4\). Multiplicities are counted before squaring, using the Gaussian row bound. Cauchy–Schwarz passes to \(L^1\) on each cell. For all zeros with \(\beta\le3/4\), use the ordinary count instead, obtaining \(O((\log U)U^{-3/2}e^{b/4})\). This gives an exponential saving since \(\log U\ge 3v/10\).

Use Huxley's density exponent \(A(\sigma)=3(1-\sigma)/(3\sigma-1)\) on \([3/4,7/8]\), so \(N(\sigma,2U)\ll_{\sigma,\epsilon} U^{A(\sigma)+\epsilon}\). A fixed finite mesh suffices. Before the mesh and density errors, the exponent divided by \(v\) is at most
\[
 f(\sigma)=\tfrac32(\sigma-\tfrac12)-\tfrac3{10}(2-A(\sigma)/2).
\]
On this interval \(f'(\sigma)=3/2-(9/10)/(3\sigma-1)^2>0\) and \(f(7/8)=9/16-(3/10)(49/26)=-3/1040\). Taking \(\Delta,\epsilon\le1/2000\) and \(\log U\le v\) leaves enough slack to absorb the polynomial shell and cell losses and obtain (3). This improves the height in the approximation, while the unchecked finite band in (2) persists. [Huxley, *On the difference between consecutive primes*](https://gdz.sub.uni-goettingen.de/download/pdf/PPN356556735_0015/PPN356556735_0015.pdf#page=173) · [Density exponent, equation (1.3)](https://arxiv.org/html/2405.20552v2#S1.E3)

## An effective mean-square bound at the verified height

Put \(H=3\cdot10^{12}\), \(b=3v/2\), and \(I=[v,b]\). Expand every nontrivial zero according to its multiplicity, with \(d_\rho=\Re\rho-1/2\), \(\gamma_\rho=\Im\rho\), and \(a_\rho=1/[\rho(1-\rho)]\) per occurrence. The high part \(F(t)=\sum_{|\gamma_\rho|>H}a_\rho e^{(d_\rho+i\gamma_\rho)t}\) converges absolutely on bounded intervals and is real. Write \(M(s)=\sum_{|\gamma_\rho|>H,\,|d_\rho|>s}|a_\rho|\), and \(M_{\rm all}=\sum_{|\gamma_\rho|>H}|a_\rho|\). The supplied 4 December 2026 edition of R.A. Jacob Martone’s *Certified Riemann Zero Counts Through Height 100*, §4, gives the first 29 dyadic ordinate intervals. The verification by Platt and Trudgian puts every zero through \(H\) on the critical line. The earlier estimate, including these 29 ordinates, bounds the positive mass of that entire low part by \(0.004057136v+0.004336149\). For an upper bound the integrated explicit-formula remainder contributes at most \(2\log(2\pi)e^{-v/2}\). [Platt and Trudgian, Theorem 1](https://arxiv.org/pdf/2004.09765#page=2) · [Low part and its verification](WeilCenteredRampPositiveMass.md#a-finite-upper-estimate-for-the-positive-part-itself)

### Cumulative coefficient bounds

Use the 16 abscissas \(0.80,0.85,0.86,\ldots,0.99\) from the \(k=1\) rows of Kadiri–Lumley–Ng, with \(D_1,\ldots,D_{16}\) obtained by subtracting \(1/2\) and \(D_{17}=1/2\). Let \(W_0\) bound \(M_{\rm all}\) by the Bellotti–Wong partial summation in the low-part estimate, let \(W_i\) bound \(M(D_i)\), and put \(W_{17}=0\). For each tabulated \(\sigma=1/2+D_i\), set \(p=8(1-\sigma)/3,\ q=5-2\sigma\). With the published \(A,B\) rounded up as in the fixture one may take
\[
 W_i=\frac8{H^2}\left[
 \frac{A H^p(\log H)^q}{2-p-q/\log H}
 +\frac{B(\log H)^2}{2-2/\log H}\right].
\]
Indeed the source bounds the count of positive ordinates with \(\Re\rho>\sigma\) by \(A u^p(\log u)^q+B(\log u)^2\). Its count at \(H\) is zero. Reflection and conjugation supply a factor four, \(|a_\rho|\le|\gamma_\rho|^{-2}\), and integration by parts gives a further factor two in the integral against \(u^{-3}du\). Substitute \(u=He^x\) and use \((1+x/\log H)^q\le e^{qx/\log H}\). The same argument applies to the term with exponent two. [Kadiri, Lumley and Ng, Lemma 4.14 (4.71) and Table 1, \(k=1\)](https://arxiv.org/pdf/2101.12263v1#page=23) · [Bellotti and Wong, Theorem 1.1](https://arxiv.org/pdf/2412.15470v2#page=2)

The critical-line bound used by Kadiri–Lumley–Ng in Lemma 3.2 is supplied at \(t\ge3\) by the corrected constant \(0.618<0.63\) of Hiary–Patel–Yang. On \(0\le t\le3\) the fixture encloses \(|\zeta(1/2+it)|<1.4604\) on a finite cover. Conjugation covers negative ordinates. Since \(\min_{y>0}y^{1/6}\log y=-6/e\) and \(1.4604<2.851-0.63(6/e)\), these bounds supply the constants used in that lemma, including the small-height rounding margin. [Hiary, Patel and Yang, Theorem 1.1](https://arxiv.org/pdf/2207.02366v1#page=2)

Write \(w_i=W_{i-1}-W_i\) for \(1\le i\le17\). The fixture checks that these numbers are nonnegative. For every nonnegative increasing \(f\) on \([0,1/2]\), rounding \(|d_\rho|\) up to the first \(D_i\ge|d_\rho|\) gives
\[
 \sum_{|\gamma_\rho|>H}|a_\rho|f(|d_\rho|)
 \le W_0 f(D_1)+\sum_{i=1}^{16}W_i\{f(D_{i+1})-f(D_i)\}
 =\sum_{i=1}^{17}w_i f(D_i).
\]
This uses only upper bounds on cumulative masses. A difference of two upper bounds need not bound the actual mass in the intervening strip.

### A uniform Gaussian estimate

On the cell \([a-1/2,a+1/2]\) majorize its indicator by \(\exp(1/4-(t-a)^2)\). With \(x=t-a\), the absolute value of the Gram integral for a pair of terms is at most
\[
 \left|\int_{\mathbb R} e^{1/4-x^2+(d_\rho+d_{\rho'}+i(\gamma_\rho-\gamma_{\rho'}))x}\,dx\right|
 \le \sqrt\pi e^{1/2}e^{-(\gamma_\rho-\gamma_{\rho'})^2/4}.
\]
Here \(|d_\rho+d_{\rho'}|\le1\). The sum of the last Gaussian factor in each row, over all high ordinates of both signs, is at most \(12\log(|\gamma_\rho|+6)\). To see this, consider a unit bin meeting the high ordinates. Its relevant absolute ordinates lie in \([z,z+1]\) with \(z\ge H-1\), on one sign. The count, including endpoints and multiplicities, is at most \(N(z+1)-N(z-1)\le2\log(z+2)\). Indeed the smooth counting term contributes at most \(\log(z+2)/\pi\), and the two errors together at most \(0.20152\log(z+2)+0.48920\log\log(z+2)+16.16688\). Their sum is below \(2\log(z+2)\) for \(\log(z+2)\ge20\). On each side of \(\gamma_\rho\) use the bins at distances from \(k\) to \(k+1\), \(k\ge0\). The row sum is at most
\[
 4\sum_{k\ge0}e^{-k^2/4}\log(|\gamma_\rho|+k+3)
 \le4\left[(1+\sqrt\pi)\log(|\gamma_\rho|+6)
       +\frac{2+\sqrt\pi}{|\gamma_\rho|+6}\right].
\]
Here the two elementary Gaussian sums are bounded by \(1+\sqrt\pi\) and \(2+\sqrt\pi\), using integral comparison with \(e^{-x^2/4}\) and \((x+1)e^{-x^2/4}\), respectively. This proves the stated row bound without a zero-spacing assumption.

Apply \(2xy\le x^2+y^2\) to the pairwise products with \(x=|a_\rho|e^{d_\rho a}\). Since \(\log(t+6)/t^2\) decreases for \(t\ge H\), the cell integral of \(|F|^2\) is bounded by \(C\sum |a_\rho|e^{2d_\rho a}\), where
\[
             C=12\sqrt\pi\,e^{1/2}\frac{\log(H+6)}{H^2}.
\]
These bounds first apply to finite symmetric height truncations and pass to the full cell integral by absolute convergence there. Reflection \(\rho\mapsto1-\bar\rho\) preserves \(|a_\rho|\), so the sum equals \(\sum |a_\rho|\cosh(2|d_\rho|a)\). Apply the cumulative bound before estimating the hyperbolic cosine. For \(a\ge12\), the result is at most \(r\sum w_i e^{2D_i a}\), where \(r=(1+e^{-48D_1})/2\). This order also includes zeros on the critical line.

### Integrating the high part

Cover \(I\) backwards by \(\lceil v/2\rceil\) unit cells centered at \(a_j=b-j-\tfrac12\), starting at \(j=0\). Every center is at least 12 for \(v\ge12.5\). Cauchy–Schwarz bounds the cell's absolute integral by the square root of its second moment. For any fixed \(0<\lambda<2D_1\), apply Cauchy–Schwarz again to the sum of these bounds, using weights \(e^{-\lambda(j+1/2)}\). Extend the resulting positive geometric sums to infinity. This gives
\[
 \int_I |F|\,dt\le L(v)=
 \left\{\frac{rC}{2\sinh(\lambda/2)}
 \sum_i\frac{w_i e^{3D_iv}}{2\sinh((2D_i-\lambda)/2)}\right\}^{1/2}.
\]
The cell estimate was used only at actual centers. The infinite sums on the right sum positive numerical majorants. Direct integration of the complex exponential on \(I\) gives \(|\int_I F|\le S(v)=2\sum_i w_i e^{3D_iv/2}/H\), because \(|d_\rho+i\gamma_\rho|>H\). The identity \(2F_+=|F|+F\) consequently bounds the normalized high positive mass by \((L(v)+S(v))/v\).

Adding the low and elementary terms, the majorant for \(2P(v)/v\) is
\[
 2(0.004057136)+\frac{2(0.004336149)}v+
 \frac{4\log(2\pi)e^{-v/2}}v+\frac{L(v)+S(v)}v.
\]
It is convex on \(v>0\). Each scalar \(e^{cv}/v\) is positive and convex, and \(L(v)/v\) is the Euclidean norm of a vector of positive multiples of such functions. Coordinatewise monotonicity on the nonnegative orthant and the triangle inequality preserve convexity. With \(\lambda=0.47\) the verified majorant is below \(0.009944\) at \(v=12.5\) and below \(0.009982862\) at \(v=58.125\). Thus \(2P(v)/v<0.009982862\) throughout the entire real interval \([12.5,58.125]\). The estimates apply at fixed verification height. They give no cofinal upper bound on \(P\). [Outward-rounded arithmetic and ordinate evidence](../../../scripts/verify_weil_ramp_positive_mass.py)

## Source and verification scope

R.A. Jacob Martone's *Zero-Height Resolution and Computational Complexity in Weil Geometry*, 28 November 2026, Lemma 3.1, gives a unit-interval zero count consistent with the local counting argument above. Its Theorem 3.2 uses RH to control the operator tail for a specified family of tents. Equation (1) instead uses the full complex zero divisor of the prime ramp and the factor \(e^{(\beta-1/2)t}\). The supplied PDF has SHA-256 `11db96e70402c1f086a77bc91b3d99cef6f60344e1b66bcc9b871c597983c8a2`.

The written arguments establish the disappearing high tail and the remaining finite-sum criterion. The arithmetic fixture checks the explicit finite-window majorant at 192-bit precision. The companion Lean module checks finite weighted layer counting and the two exponent inequalities used in (1). End-to-end Lean verification of the tail and independent human review are `NOT_RUN`. [Finite certificate](../../../scripts/verify_weil_ramp_positive_mass.py) · [Lean declarations](WeilCenteredRampMovingHeight.lean)
