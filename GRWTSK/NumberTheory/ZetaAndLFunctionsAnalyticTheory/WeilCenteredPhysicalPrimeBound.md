# Cancellation of the negative pole on a physical Weil window

grwtsk contributors

Let \(I_A=[-A,A]\), \(E(f)=\|f\|_2^2\), and \(Q\) be the complete conductor-one Weil form on complex smooth tests supported in \(I_A\). Write \(d(A)=\max(0,-\inf_{f\ne0}Q(f)/E(f))\). The prime number theorem and cancellation on the odd pole profile give an unconditional bound for this physical negative edge. For some absolute constants \(c,C>0\) and all sufficiently large \(A\),
\[
              d(A)\le e^A\bigl(1+C e^{-c\sqrt A}\bigr).                   \tag{1}
\]
The coefficient one applies to the full form, including the negative pole eigenvalue. The prime and pole operators separately both have norm asymptotic to \(e^A\). This source refines the signed-window comparison in R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §§3–6, supplied PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Native arithmetic formula](WeilCenteredArithmetic.lean) · [Compressed prime norm](WeilCenteredFilterEssentialEdge.md) · [Negative edge and its RH criterion](WeilCenteredSchurSemibounded.md)

## The odd pole profile

Extend a window function by zero. Let \(P_A\) be the sum of the two compressed shifts by \(\pm\log n\), each with weight \(\Lambda(n)/\sqrt n\), and let \(R_A\) have kernel \(2\cosh((x-y)/2)\). The arithmetic form is the archimedean multiplier plus \(R_A-P_A\). Its multiplier is \(a(t)=\Re\psi_0(1/4+it/2)-\log\pi\), with \(\psi_0\) the digamma function. The transfer identity gives \(a(t)\ge a(0)\) for all real \(t\). The even and odd pole profiles are \(h=e^{x/2}+e^{-x/2}\) and \(s=e^{x/2}-e^{-x/2}\) on \(I_A\). The negative eigenvalue of \(R_A\) is \(r_-=2(A-\sinh A)\) on \(s\), and \(R_A\) is nonnegative on \(s^\perp\). [Pole spectrum and archimedean lower bound](WeilCenteredComplement.md)

Set \(h_\pm(x)=e^{\pm x/2}\), \(Y_\pm=e^{A\pm x}\), \(\psi(y)=\sum_{n\le y}\Lambda(n)\), and \(B(y)=\sum_{n\le y}\Lambda(n)/n\). The shift sum on the two profiles is exactly, up to null endpoints,
\[
   (P_A h_+)(x)=h_+(x)\{\psi(Y_-)+B(Y_+)\},\qquad
   (P_A h_-)(x)=h_-(x)\{\psi(Y_+)+B(Y_-)\}.                              \tag{2}
\]
Thus the large shift sends the rising profile towards the falling one. The PNT remainder \(\psi(y)-y=O(y e^{-c_0\sqrt{\log y}})\) for \(y\ge2\) is unconditional, and partial summation gives \(B(y)=O(1+\log y)\). For \(Y_-\ge e^{A/2}\), the first PNT error in (2) is at most \(C e^{A-c\sqrt A}h_-\), since \(h_+Y_-=e^Ah_-\). For \(1\le Y_-<e^{A/2}\) it is at most \(Ce^{A/2}h_+\) by Chebyshev. The \(B\) term costs \(O((1+A)h_+)\). Interchanging the signs yields the same estimates for the second profile. Hence, with \(\varepsilon_A=O(e^{A-c\sqrt A})\), the pointwise bounds are
\[
 |P_A h_+-e^A h_-|\le\varepsilon_A h,\qquad
 |P_A h_--e^A h_+|\le\varepsilon_A h .                                   \tag{3}
\]
One can take positive \(c\) smaller than the PNT exponent after the displayed cutoff. [A. Fiori, H. Kadiri and J. Swidinsky, *Sharper bounds for the Chebyshev function* \(\psi(x)\), v3, Theorem 1.2 and Corollary 1.4](https://arxiv.org/pdf/2204.02588v3#page=2)

The positive weight \(h\) and (3) give \(\|P_A\|\le e^A+2\varepsilon_A\) by the weighted Schur test for this sum of positive shifts. Its Rayleigh quotient on \(h\) gives the reverse bound \(e^A-2\varepsilon_A\). For the odd unit vector \(v=s/\|s\|_2\) subtract the two identities (3). Since \(\|h\|_2/\|s\|_2=\sqrt{(\sinh A+A)/(\sinh A-A)}\to1\), one obtains
\[
    \|(P_A+e^A)v\|_2=O(\varepsilon_A),\qquad
    \|(R_A-P_A)v\|_2=O(\varepsilon_A).
\]
The second estimate uses \(r_-=-e^A+2A+e^{-A}\). For \(f=uv+g\) with \(g\perp v\), the quadratic on \(g\) is at least \(-\|P_A\|\|g\|_2^2\). The diagonal on \(uv\) and both mixed terms cost at most \(C\varepsilon_A(|u|^2+\|g\|_2^2)\) by Cauchy–Schwarz. Adding the lower bound \(a(0)E(f)\) proves (1). All steps hold for complex coefficients. The test decomposition takes place in the bounded perturbation, so its components require only \(L^2(I_A)\) regularity. [Weighted Schur calculation and finite-filter spectrum](WeilCenteredFilterEssentialEdge.md)

In fact
\[
            \inf_{f\ne0}\frac{\langle (R_A-P_A)f,f\rangle}{E(f)}
                  =-e^A+O(e^{A-c\sqrt A})  \qquad(A\to\infty).            \tag{4}
\]
For the remaining direction, fix \(A\). There are arbitrarily large \(t_j\) with \(e^{it_j\log n}\to1\) for its finite prime-power inventory, by recurrence of a finite-dimensional torus rotation. Modulating \(h\) by \(e^{it_jx}\) preserves its norm and makes the prime Rayleigh quotient tend to that of \(h\). Both pole moments of the modulations tend to zero by the Riemann–Lebesgue lemma. The same infimum holds on smooth compact tests by density for this bounded operator. This proves (4). Thus any proof that drops the positive transfer or bounds its multiplier only by a constant necessarily loses the order \(e^A\). These modulations have increasing archimedean cost for the complete form. This argument gives no negative test for the complete form.

## A finite arithmetic certificate at a specified radius

For a positive rational radius \(A\), the verifier computes upper bounds \(p\ge\|P_A\|\) and \(r\ge\|(R_A-P_A)v\|\) on the normalized odd mode \(v=s/\|s\|_2\). For \(f=uv+g\) with \(g\perp v\), the loss in the bounded perturbation is at most \(r|u|^2+2r|u|\|g\|_2+p\|g\|_2^2\). Its two-dimensional comparison matrix has diagonal \((r,p)\), off-diagonal \(r\), and largest eigenvalue
\[
  D(p,r)=\tfrac12\left(p+r+\sqrt{(p-r)^2+4r^2}\right).
\]
Indeed \(D\ge p,r\) and \((D-r)(D-p)=r^2\). Adding the archimedean lower bound \(a(0)=-c_0\), with \(c_0=\gamma+\log(8\pi)+\pi/2\), gives \(Q(f)\ge-(c_0+D(p,r))E(f)\). This argument holds for every complex test on the window. The eigenvalue is exact for the comparison matrix. [Lean determinant comparison](WeilCenteredPhysicalPoleResidual.provenance/floor_of_unit_residual_det.md) · [Closed-form bound](WeilCenteredPhysicalPoleResidual.provenance/floor_of_unit_residual_root.md)

To compute the two inputs, translate the window to \([0,W]\), \(W=2A\), and set \(a(x)=e^{-x/2}\), \(b(x)=e^{(x-W)/2}\), \(z=b/a=e^{x-W/2}\). The translated even and odd profiles are proportional to \(a+b\) and \(b-a\) by the same constant. Enumerate every prime power \(q=p_0^k<e^W\), with displacement \(u_q=\log q\) and \(\lambda_q=\log p_0\). On the open panels cut out by \(u_q\) and \(W-u_q\), write \(P_Aa=L a\), \(P_A b=J b\). On the first panel, \((L,J)=\sum_q(\lambda_q/q,\lambda_q)\). At \(u_q\) add \((\lambda_q,\lambda_q/q)\), and at \(W-u_q\) subtract \((\lambda_q/q,\lambda_q)\). These updates follow by multiplying each exponential by the active shift weight \(\lambda_q/\sqrt q\).

With \(r_-=2(A-\sinh A)\), the two ratios on each panel are
\[
 \frac{P_A(a+b)}{a+b}=\frac{L+Jz}{1+z},\qquad
 \frac{(R_A-P_A)(b-a)}{a+b}
       =\frac{(L-r_-)+(r_--J)z}{1+z}.
\]
Each ratio is monotone or constant as \(z\) increases. Thus their essential maxima, with absolute value on the second ratio, are obtained by checking both one-sided limits at every internal breakpoint and the interior limit at each exterior endpoint. Call the resulting maxima \(p_w,e_w\). The weighted Schur inequality gives \(\|P_A\|\le p_w\). Integration of the squared odd residual gives \(r_w=e_w\sqrt{(\sinh A+A)/(\sinh A-A)}\) as an upper bound on its unit-vector norm. The verifier can reduce \(p_w\) using the sum of the individual translation-pair bounds \(2(\lambda_q/\sqrt q)\cos(\pi/(\lceil W/u_q\rceil+1))\). For one displacement the compressed translations and their adjoints act along finite paths with at most \(\lceil W/u_q\rceil\) vertices almost everywhere. The displayed factor is the norm of the path adjacency at that maximum length. [Shared prime enumeration and one-sided sweep](../../../scripts/search_centered_weil_schur.py) · [Physical verifier](../../../scripts/verify_centered_pole_residual.py)

Arb encloses each value outward and the sweep verifies strict ordering of all breakpoints. The upper endpoints yield a dyadic upper deficit \(d_{\rm out}\). Lower endpoints give a lower enclosure \(d_{\rm lo}\) for the exact weighted prescription \(c_0+D(p_w,r_w)\), which is increasing in its two nonnegative arguments. The program returns only after certifying \(d_{\rm out}\le d_{\rm lo}+1\). Hence its rounded certificate can exceed that prescription by at most one unit of squared-norm cost. This controls precision loss relative to the explicit prescription. The distance from the true negative edge can be larger. The CLI doubles precision if it cannot separate the cutoffs, breakpoints, positive odd norm or final one-unit test. For a positive rational \(W\), the equality of two opposite breakpoints would make \(e^W\) a product of integers, whereas \(e^W\) is transcendental. The same fact separates the cutoff from the prime powers. With finitely many events, shrinking enclosures eventually separate all comparisons and resolve the one-unit test.

From the repository root, with `python-flint==0.9.0`, run

```sh
python scripts/verify_centered_pole_residual.py 6 --bits 128
```

The radius-six replay accepted at 128 bits with 15,040 active prime powers. It returned \(p\approx414.398152\), \(r\approx12.135068\), and the exact whole-window lower margin
\[
 -\frac{69807080152349771235820806292214349127}
        {166153499473114484112975882535043072}
   \approx -420.1360812364 .
\]
Thus \(d(6)\le420.137\) after rounding up to three decimals. This finite certificate supplies a negative margin and leaves positivity on this radius undecided.

## A frequency band still requiring arithmetic cancellation

Here is the comparison with the prime number theorem for arbitrary coefficients. Write \(X=e^{2A}\), \(F(t)=\int f(u)e^{itu}du\) and
\[
 D_X(t)=2\Re\left(\sum_{n\le X}\Lambda(n)n^{-1/2+it}
                         -\int_1^X y^{-1/2+it}\,dy\right).
\]
The exact source identity is
\[
 Q(f)=\int_{\mathbb R}
       \left(a(t)+\frac{1}{1/4+t^2}-D_X(t)\right)|F(t)|^2\,\frac{dt}{2\pi}.
                                                                            \tag{5}
\]
Indeed the kernel of \(R_A\) is \(e^{|u|/2}+e^{-|u|/2}\) in displacement \(u\). The first term, on \(|u|\le2A\), is precisely the continuous integral in \(D_X\) after \(y=e^u\) and pairing both orientations. The second has Fourier transform \(1/(1/4+t^2)\) on the whole line. The autocorrelation vanishes outside \([-2A,2A]\), including at either touching endpoint. The sign of the exponent in the complex power has no effect on the real symbol. Equation (5) retains both orientations of every prime power and the complete pole term. The symbol depends on \(A\); the identity concerns Fourier transforms of tests supported on its window.

With \(R(y)=\psi(y)-(y-1)\), partial summation gives
\[
 \left|\sum_{n\le X}\Lambda(n)n^{-1/2+it}-\int_1^X y^{-1/2+it}dy\right|
 \le X^{-1/2}|R(X)|+(1+|t|)\int_1^X |R(y)|y^{-3/2}dy .
\]
Splitting the integral at \(\sqrt X\), the PNT estimate above yields
\[
                   |D_X(t)|\le C(1+|t|)e^{A-c_1\sqrt A}
\]
for some fixed \(c_1>0\) and all sufficiently large \(A\). On \(|t|\le\exp(c_1\sqrt A/2)\) the contribution of the symbol is bounded below by \(-o(e^A)\) times the energy in this band, uniformly over the tests. The integrated estimate also gives \(Q(f)\ge-o(e^A)E(f)\) for families satisfying \(\|f'\|_2/\|f\|_2\le\exp(c_1\sqrt A/2)\), by Plancherel and Cauchy–Schwarz. Smoothness of one test at each radius places no common bound on this ratio.

At large \(|t|\), partial summation of the unsigned weights gives \(\sum_{n\le X}\Lambda(n)/\sqrt n=(2+o(1))e^A\), and the continuous integral costs at most \((e^A+1)/|t|\). In particular \(D_X(t)\le(4+o(1))e^A\) uniformly beyond the low band. The digamma asymptotic gives \(a(t)=\log(|t|/(2\pi))+o(1)\). For any fixed \(\eta>0\) the symbol in (5) is therefore nonnegative when \(|t|\ge\exp((4+\eta)e^A)\) and \(A\) is sufficiently large. A sequence with \(Q(f)\le-\delta e^A E(f)\) for fixed \(\delta>0\) would have to put at least \((\delta/4-o(1))E(f)\) of its Fourier energy in
\[
           e^{c_1\sqrt A/2}<|t|<\exp((4+\eta)e^A).
\]
The full-form estimate \(d(A)=o(e^A)\) would follow, for example, from a uniform upper bound \(D_X(t)\le a(t)+o(e^A)\) on this remaining band for the actual prime sums. An integrated estimate on the allowed \(|F|^2\) suffices as well. Recurrence of the individual prime phases yields no bound on the height of the first relevant alignment. A scalar untwisted ramp bound on special intervals from the pre-Landau arithmetic input does not control these twists. Thus (1) proves the leading-constant improvement for the full space, with a smaller-order loss proved on the derivative-controlled families. A smaller-order estimate for the entire middle band remains open in this argument. [Zhu, *Weil positivity in compact windows*, v2, Lemma 3.2 and Theorem 1.4](https://arxiv.org/html/2608.24827v2) · [Arithmetic source of the untwisted bound](AlpogeWindowSourceTransport.md)

The whole-vector step from the measured odd residual and complementary pole positivity to the lower bound has a native Lean proof. Its module build, kernel replay against existing imports and declaration-level axiom audits passed. The arithmetic PNT and weighted-shift identifications in (1)–(5) have written proofs here. Lean verification of the full arithmetic estimates and independent human review are `NOT_RUN`. [Native pole residual](WeilCenteredPhysicalPoleResidual.lean) · [Exact formal scope and checks](WeilCenteredPhysicalPoleResidual.provenance/centered_pole_prime_floor.md)

## An integrated cutoff for every supported test

Let \(m_A(t)=a(t)+(1/4+t^2)^{-1}-D_{e^{2A}}(t)\) be the symbol in (5), and put \(dm(t)=dt/(2\pi)\). For all sufficiently large \(A\) there are \(r=r_A>0\) and \(T=T_A\) with \(\log T=(1+o(1))e^A\) such that every smooth complex test supported in \(I_A\) satisfies
\[
 Q(f)\ \ge\ \int_{|t|\le T}m_A(t)\,\operatorname{sinc}^2(rt)
                       |F(t)|^2\,dm(t)-C(1+A)e^{-A} E(f).                 \tag{6}
\]
Here \(\operatorname{sinc}(x)=\sin(x)/x\), with value one at zero. The coefficient one in \(\log T\) uses the lower bound for the *compressed* signed perturbation in (4). The pointwise symbol estimate above uses coefficient four.

Write \(Y(f)=\langle(R-P)f,f\rangle\) for the signed pole and prime terms of the physical form. Their value on a compact test is independent of the choice of a containing window, since each term depends on its autocorrelation. Take \(A'=A+(1+A)^{-1}\). By (4) we can take \(B=e^{A'}(1+C_0 e^{-c_0\sqrt{A'}})\) with fixed positive constants so that \(Y(w)\ge-B E(w)\) for every \(w\) supported in \(I_{A'}\) for all large \(A\). Choose a fixed \(C_1\) large enough that \(a(t)\ge B\) whenever \(|t|\ge U=\exp(B+C_1)\), by the displayed digamma asymptotic. Set
\[
               r=\frac1{(1+B)U},\qquad T=\frac{e^A}{r}.
\]
Then \(r<(1+A)^{-1}\), and \(\log T=B+C_1+A+\log(1+B)=(1+o(1))e^A\).

Let \(T_u f(x)=f(x-u)\), let \(u,v\) be independent and uniform on \([-r,r]\), and set \(g=\mathbb E_u T_u f\). This is smooth and supported in \(I_{A+r}\), with \(\widehat g(t)=\operatorname{sinc}(rt)F(t)\). All translates and differences used below are supported in \(I_{A'}\). Expand the bounded Hermitian form there and use translation invariance of each individual diagonal to obtain
\[
 Y(f)-Y(g)=\tfrac12\mathbb E_{u,v}Y(T_u f-T_v f)
       \ge -B\int (1-\operatorname{sinc}^2(rt))|F(t)|^2\,dm(t).
\]
Adding the exact difference of the archimedean multipliers gives the same inequality for \(Q(f)-Q(g)\) with integrand \((a(t)-B)(1-\operatorname{sinc}^2(rt))|F(t)|^2\). This integrand is nonnegative for \(|t|\ge U\). For \(|t|\le U\), the bound \(1-\operatorname{sinc}^2(rt)=\mathbb E[1-\cos(t(u-v))]\le r^2 t^2/3\) follows from \(\mathbb E(u-v)^2=2r^2/3\). Since \(a(t)\ge a(0)\), the total loss is at most \((B+|a(0)|)E(f)/(3(1+B)^2)=O(e^{-A})E(f)\).

Apply (5) to \(g\) on its actual support \(I_{A+r}\). The interval \((e^{2A},e^{2(A+r)}]\) has length \(O(r e^{2A})<1\) for all sufficiently large \(A\), so it contains at most one integer. A new prime weight costs at most \(O((1+A)e^{-A})\), and the added continuous integral costs at most \(O(r e^A)\). Hence \(\sup_t|m_{A+r}(t)-m_A(t)|=O((1+A)e^{-A})\), uniformly even when a prime power crosses the boundary. Replacing the symbol in the full integral costs this bound times \(E(f)\). Finally \(m_A(t)\ge -C e^A\) for every \(t\), by the digamma floor, Chebyshev's bound for the unsigned prime weights, and the absolute integral in \(D_{e^{2A}}\). On \(|t|>T\) the factor \(\operatorname{sinc}^2(rt)\le (rT)^{-2}=e^{-2A}\) makes the omitted negative contribution at most \(Ce^{-A}E(f)\). These estimates prove (6).

Consequently an integrated lower bound \(-D_j E(f)\) for the right-hand integral in (6) on any cofinal sequence \(A_j\) gives \(d(A_j)\le D_j+C(1+A_j)e^{-A_j}\). A subexponential sequence of such nonnegative deficits suffices for RH by the sparse-radius criterion. The remaining arithmetic input concerns the displayed integral for every supported test. Equation (6) permits negative values of the symbol at individual frequencies and makes no pointwise sign claim beyond \(T\). The cutoff and the prime-window comparison in this section have a written analytical proof. Lean verification and independent external review of (6) are `NOT_RUN`. [Sparse-radius criterion, (8)–(9)](WeilCenteredSchurSemibounded.md)
