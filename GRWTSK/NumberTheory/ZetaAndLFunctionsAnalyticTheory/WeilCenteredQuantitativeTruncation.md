# Computing a signed Schur deficit to fixed additive accuracy across windows

grwtsk contributors

Write \(d(A)=\max(0,-\inf Q(f)/\|f\|_2^2)\) on nonzero smooth complex tests supported in \([-A,A]\). For each positive rational \(A\), an explicit finite choice of transfer order and hat mesh produces a rational, residual-corrected certificate with deficit \(D_A\) satisfying
\[
             d(A)\le D_A\le d(A+r_A)+5,\qquad 0<r_A<1 .                 \tag{1}
\]
The construction uses the arithmetic side alone and terminates irrespective of the sign of the window's lower edge, in the unbounded-resource arithmetic model. Thus cofinal subexponential growth can be tested on one specified sequence of finite matrices at integer radii. The terminal ordinary-prime estimate gives a zero growth rate using the geometric prime-ramp bound before its final RH step. R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §§3, 5 and 6, proves qualitative fixed-window convergence and gives the scalar residual gate. This comparison supplies explicit parameters and a cost in support radius for approximating the signed deficit. Supplied PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Ordinary-prime estimate](WeilCenteredOrdinaryPrimeRampTransfer.md) · [Arithmetic Schur construction](WeilCenteredSchurExhaustion.md) · [Supporting Lean bounds](WeilCenteredQuantitativeTruncation.lean)

## The box comparison

Let \(C=A+1\), \(B=64\lceil e^C\rceil\). With \(a_j=2j+1/2\) put
\[
 b_M(t)=\sum_{j<M}\frac{2t^2}{a_j(a_j^2+t^2)},\qquad
 b_\infty(t)=\sum_{j\ge0}\frac{2t^2}{a_j(a_j^2+t^2)}.
\]
Use angular frequency and Plancherel measure \(dt/(2\pi)\). For tests supported in \([-C,C]\), both the full form and its bounded truncation have the same signed multiplier
\[
 s_C(t)=c_\Gamma+\int_{-2C}^{2C}2\cosh(u/2)\cos(tu)\,du
          -2\sum_{2\le n\le e^{2C}}\frac{\Lambda(n)}{\sqrt n}\cos(t\log n).
\]
The two complete symbols are \(s_C+b_\infty\) and \(s_C+b_M\). The pole identity follows by integrating the autocorrelation over its support. Each prime cosine contributes its two shifts. Including or excluding a touching prime makes no difference to the form integral. The pole kernel has \(L^1\) mass \(8\sinh C\), \(|c_\Gamma|<6\), and the dyadic Chebyshev bound gives \(2\sum_{n\le e^{2C}}\Lambda(n)/\sqrt n\le 16(\log 2)e^C\). Hence \(|s_C(t)|\le B\) uniformly. Using the same cutoff after smoothing is essential for cancellation in (2). [Transfer multipliers and Chebyshev bound](WeilCenteredSchurExhaustion.md)

For \(M\ge1\), \(0\le b_\infty-b_M\le t^2/M^2\) since each omitted term is at most \(2t^2/a_j^3\) and \(\sum_{j\ge M}j^{-3}\le M^{-3}+1/(2M^2)\). At \(|t|\ge2L\), \(M\ge L\), each of the first \(L\) terms is at least \(1/a_j\). Their sum is at least \(\tfrac12\log(1+L)\). Define
\[
 L=2^{4B},\quad T=2L,\quad r_A=\frac{1}{T(1+B)},\quad
 M=\max\{\lceil2/r_A\rceil,\ 2^{4(B+3)^2}\}.
\]
Thus \(b_M+s_C\ge0\) on \(|t|\ge T\).

Convolve \(f\) with the uniform probability on \([-r_A,r_A]\) and call the result \(g\). Its support is enlarged by at most \(r_A\), its squared \(L^2\) norm is at most that of \(f\), and \(|\widehat g(t)|^2=z(t)|\widehat f(t)|^2\) with \(z=\operatorname{sinc}^2(r_A t)\). In particular \(0\le z\le1\), \(1-z\le(r_A t)^2/3\), and \(z(t)\,(r_A t)^2\le1\). The second inequality follows from \(\sin x\ge x-x^3/6\) for \(x\ge0\), evenness of sinc, and \(1-v^2\le2(1-v)\). At all frequencies,
\[
 \begin{aligned}
 (s_C+b_M)-z(s_C+b_\infty)
   &=(1-z)(s_C+b_M)-z(b_\infty-b_M)\\
   &\ge -B(r_A T)^2/3-(M r_A)^{-2}\ \ge -1.                        \tag{2}
 \end{aligned}
\]
Indeed the first term of the difference is nonnegative on the high band and the stated loss bounds it on the low band. The box damps the second term on both bands. Integrating (2) gives \(Q_M(f)\ge Q(g)-\|f\|_2^2\ge-(d(A+r_A)+1)\|f\|_2^2\). The bound extends to all of \(L^2([-A,A])\) by density, since \(Q_M\) is bounded on that window. A Taylor remainder estimate on \(f\) alone would involve its derivative norm, which can be arbitrarily large at unit physical energy. [Pointwise signed comparison](WeilCenteredQuantitativeTruncation.lean)

## Finite matrix and certified rounding

Choose \(N=\lceil4(1+A)(M+B)\rceil\) cells and the endpoint-inclusive hat synthesis \(T_N\) with positive definite mass Gram \(G\). Write \(K=T_N^*H_{A,M}T_N\), with the exact prime, compact and scalar blocks. Use the original path bound \(p\) or the smaller of that and the weighted Schur bound. Then \(0\le p\le B\). For \(h=2A/N\), the two-sided mesh error is
\[
 \eta=2h^2\big[M(2M-1)+(2A+2\sinh A)/4\big]/\pi^2\le1 .
\]
Indeed \(h\le1/(2(M+B))\) and the extra pole term inside the bracket is at most \(B\). Also
\(\alpha_M=\sum_{j<M}2/a_j+c_\Gamma\ge\log(1+M)-6\ge B^2+B+2\)
by the choice of \(M\). The generalized lowest eigenvalue \(k\) of \((K,G)\) satisfies \(k\ge-d(A+r_A)-1\) by (2).

Compute a rational lower endpoint \(l\) with \(l\le k\le l+1\). For example, round to a symmetric rational midpoint matrix. The hats have rational positive definite mass Gram, and an exact positive rational lower bound on its smallest eigenvalue follows by scalar bisection and rational positive-definiteness tests. Bound each entry error of the midpoint matrix outward, hence the whole matrix error by the dimension times the largest entry error. Increasing precision makes the latter smaller than a quarter of that mass bound. The generalized eigenvalues of the rational midpoint matrix are real roots of its characteristic pencil, so rational real-root isolation bounds its least eigenvalue to any fixed accuracy, including at multiplicity. Expanding that bracket by the two mass-normalized rounding errors gives the required interval. This is a finite prescription even when a pivot at one particular trial lower endpoint vanishes.

Return \(D_A=3+\max(0,-l)\). At target \(\mu=-D_A\) the complementary denominator \(d_0=\alpha_M-p-\eta+D_A\) exceeds \(p^2\) and is positive. The exact residual-corrected scalar gate satisfies
\[
 K-(\eta-D_A+p^2/d_0)G\succeq (l+D_A-2)G\succeq G.
\]
Thus sufficiently precise outward LDL succeeds. Its whole-space conclusion is \(Q(f)\ge-D_A\|f\|_2^2\) on radius \(A\). Since \(l\ge k-1\ge-d(A+r_A)-2\), this proves (1). For quarter-integer radii the existing verifier accepts the mesh, transfer order and rational signed target as a candidate tuple. The enormous prescribed matrices and their rational eigenvalue isolations were not run. [Gate and arithmetic assembly](../../../scripts/search_centered_weil_schur.py) · [Whole-space Schur implication](WeilCenteredGalerkinSchur.lean)

## Return to the cofinal question

If the desired subexponential deficits exist at radii \(A_j\to\infty\), take integers \(n_j=\lfloor A_j-1\rfloor\), discarding initial nonpositive values. Then \(n_j+r_{n_j}\le A_j\), and (1) and monotonicity give \(D_{n_j}\le d(A_j)+5\). Conversely the output at each integer radius is already a whole-window certificate. In particular
\[
 \liminf_{n\to\infty}\frac{\log(1+D_n)}{n}
   =\liminf_{A\to\infty}\frac{\log(1+d(A))}{A}.
\]
The reverse inequality follows from \(d(n)\le D_n\); adding a fixed constant to a nonnegative deficit changes its logarithm by a bounded amount. The liminf is zero exactly when the sparse-window RH criterion applies. The proof computes a certificate close to the unknown physical deficit at a slightly larger radius. It supplies no sign or subexponential growth estimate for the retained eigenvalues. [Sparse-window implication](WeilCenteredSchurSemibounded.md) · [Necessary filter growth from the essential spectrum](WeilCenteredFilterEssentialEdge.md)

An equivalent zero-rate test uses a finite set of signed prime-discrepancy readings with a slowly growing frequency cutoff at each integer radius. Its two-packet lower-growth argument detects an off-line zero even if the tested radii are arbitrarily sparse. [Displacement samples and their exact rate](WeilCenteredSparseFrequencyProbes.md)

The multiplier inequalities in the companion Lean module are distinct from the analytical support, Plancherel and matrix arguments in this note. End-to-end Lean verification of (1) and independent external mathematical review are `NOT_RUN`.
