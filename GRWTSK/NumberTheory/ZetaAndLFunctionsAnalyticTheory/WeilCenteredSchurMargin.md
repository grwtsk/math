# An upper bound on the margin of a whole-window Schur certificate

grwtsk contributors

Let \(W\) be the full support width in the additive coordinate. For every sufficiently large real \(W\), there is a real even \(f\in C_c^\infty(-W/2,W/2)\), with \(\|f\|_2=1\), such that the full centered Riemann Weil form satisfies
\[
             |\mathcal Q(f)|\le \exp\!\left(-\frac{W}{10} e^{W/128}\right).                 \tag{1}
\]
Consequently every positive margin \(b\) certified for **all** complex tests on this window satisfies the same upper bound. The sign of the infimum, and hence the cofinal existence of positive certificates, remains undecided by this estimate. The proof uses the complex zero divisor and its unconditional upper count. Zhu's polynomial and sinc construction is the antecedent for this argument. Mori proved quantitatively stronger unconditional upper bounds by a different construction. Their statements and coordinate conventions are compared below.

## Centered explicit formula and a finite polynomial

Write \(z=\rho-1/2\) for a nontrivial Riemann zero, and let \(Z\) be the multiset of these centered zeros, with each occurrence counted according to its multiplicity. All lie in \(|\Re z|<1/2\), and \(Z\) is invariant under conjugation and negation. It excludes zero since \(\zeta(1/2)\ne0\), for example by the alternating eta series. For a smooth compact test, put \(F(z)=\int f(x)e^{zx}\,dx\). The repository's conductor-one explicit formula gives the absolutely convergent identity
\[
             \mathcal Q(f)=\sum_{z\in Z}F(z)\overline{F(-\bar z)} .
\]
The proof will bound the absolute value of each reflected product, including at zeros off the critical line. [Arithmetic definition](WeilCenteredArithmetic.lean) · [Reflected explicit formula, `form_hasSum`](WeilCenteredCriterion.lean)

Let \(n(t)=\#\{z\in Z:|z|\le t\}\). The Riemann–von Mangoldt count for positive ordinates, together with conjugation and \(|\Im z|\le |z|\), gives \(n(t)\le t\log t\) for all sufficiently large \(t\). Indeed the leading coefficient for both ordinate signs is \(1/\pi<1\). The multiset is locally finite and separated from the origin. Thus, for all sufficiently large \(T\),
\[
     D:=n(T)\le T\log T,\qquad
     \int_0^T n(t)\,\frac{dt}{t}\le T\log T .
\]
For the second inequality the contribution from a fixed initial interval is finite and the integral of \(\log t\) above it is \(T\log T-T+O(1)\). Neither assertion requires the ordinates to be simple. [Hasanalizade, Shen and Wong, *Counting zeros of the Riemann zeta function*, general count](https://doi.org/10.1016/j.jnt.2021.06.032)

Set \(P_T(w)=\prod_{z\in Z,\ |z|\le T}(1-w/z)\). This even, real-coefficient polynomial has degree \(D\) and constant term one. For arbitrary complex \(w\) with \(r=|w|\ge T\), use \(1+r/|z|\le (r/T)(1+T/|z|)\) and \(1+T/|z|\le 2T/|z|\) to obtain
\[
 |P_T(w)|\le (r/T)^D
      \exp\!\left(D\log2+\int_0^T n(t)\frac{dt}{t}\right)
      \le (r/T)^D e^{2T\log T}.                                               \tag{2}
\]
The integral represents the sum of \(\log(T/|z|)\) over the truncated multiset, including multiplicities. A zero exactly at the cutoff contributes zero to this logarithmic sum and is included in the product.

## A smooth compact test and its strip bound

Fix a nonnegative even real smooth function \(g\) of integral one, supported in a compact subset of \((-1/2,1/2)\). Write \(G(w)=\int g(x)e^{wx}\,dx\), so that \(|G(w)|\le e^{1/4}\) throughout the critical strip in centered coordinates. Choose
\[
       T=e^{W/128},\qquad h=2/T,\qquad m=\left\lfloor (W-1)T/4\right\rfloor .
\]
Convolve \(g\) with \(m\) copies of the uniform probability density on \([-h,h]\), then apply the finite differential operator \(P_T(-d/dx)\) to the result. Convolution preserves smoothness here because every derivative can fall on \(g\). The resulting test \(f_0\) is real, even and compactly supported in \((-W/2,W/2)\), since \(2mh\le W-1\) and differentiation preserves support. Its transform, by integration by parts, is
\[
       F_0(w)=G(w)P_T(w)\left(\frac{\sinh(hw)}{hw}\right)^m .
\]
In particular \(F_0(0)=1\). Cauchy–Schwarz on the window yields \(\|f_0\|_2^2\ge 1/W\).

When \(|\Re w|\le1/2\), the identity \(|\sinh(v+iy)|^2=\sinh^2v+\sin^2y\) gives \(|\sinh(hw)|\le\cosh(1/T)\). For \(T\ge2\), \(\cosh(1/2)<4/3\), so at \(r\ge T\),
\[
              \left|\frac{\sinh(hw)}{hw}\right|\le\frac{2T}{3r}.
\]
For sufficiently large \(W\), \(m\ge WT/5\), whereas \(D\le WT/128\); hence \(m-D\ge1\). Also \(\log(3/2)>2/5\) and \(2/25-1/64>1/16\). Therefore
\[
       2T\log T-m\log(3/2)
            \le WT/64-(2/25)WT\le -WT/16.
\]
Combining this with (2) bounds every high centered evaluation:
\[
       |F_0(w)|\le e^{1/4-WT/16}(T/r)^{m-D}
                  \le e^{1/4-WT/16}T/r .                                     \tag{3}
\]

## Summation over the divisor and the certificate consequence

All zeros up to \(T\) are killed by \(P_T\). For each remaining zero \(z\), its reflected argument \(-\bar z\) has the same modulus and also lies in the strip. By writing \((T/r)^2=2T^2\int_r^\infty t^{-3}dt\) and counting with multiplicity,
\[
 \sum_{z\in Z,\ |z|>T}(T/|z|)^2
   \le 2T^2\int_T^\infty n(t)t^{-3}\,dt
   \le 2T(\log T+1).
\]
Use (3) twice in the explicit formula and normalize \(f=f_0/\|f_0\|_2\). This gives
\[
       |\mathcal Q(f)|\le 2 e^{1/2}WT(\log T+1)e^{-WT/8}.
\]
The logarithm of the prefactor is \(o(WT)\), so it is at most \(WT/40\) for sufficiently large \(W\). This proves (1). The threshold in this argument is existential. Constructing these test functions with numerical coefficients would require enclosures for the finite zero divisor in \(P_T\); the upper-bound existence proof uses its counting estimate alone.

For a whole-window certificate recording an explicit positive rational \(b=p/q\), with integers \(p,q\ge1\), (1) forces
\[
                 \log_2 q\ge \frac{W e^{W/128}}{10\log 2}
\]
for sufficiently large \(W\). This gives a lower bound on the number of bits in a fully expanded denominator. An exponent or symbolic recipe may describe that denominator more concisely. The estimate imposes no bound on which algorithms can prove the sign of the form.

## Comparison with the literature

- **Closest method.** Xuefeng Zhu, *Weil positivity in compact windows*, arXiv:2608.24827v2, Theorem 1.3 and §§13.2–13.4, constructs a polynomial cancelling low critical ordinates and multiplies it by a power of sinc. Under RH, Zhu proves \(\lambda_*(L)\le \exp(-L e^L)\) for sufficiently large half-width \(L\). Here \(L=W/2\). The argument above retains the complete complex divisor in the polynomial, bounds the reflected product throughout the strip, and uses a smooth convolution to remain in the repository's test class. The coarser cutoff and product estimate yield the exponent \(W e^{W/128}/10\). Source PDF SHA-256 `70332e428dd7ab82a352131787ac3db4b321459f0e12a6765a8ab1e6fbc22026`. [Zhu, version 2](https://arxiv.org/abs/2608.24827v2)
- **Stronger unconditional bounds.** Ryota Mori, *Unconditional doubly exponential upper bounds for the bottom of windowed Weil quadratic forms*, version 4, 10 October 2026, §§1.2–1.4 and 2–5, obtains explicit bounds for \(\mu=\lambda^2=e^W\ge5\). Theorem A gives \(1.563\times10^9\mu^8 e^{-2\pi\mu}\) and Theorem B gives \(1.362\times10^9\mu^{23}e^{-4\pi\mu}\) for the bottom on the multiplicative window \([\lambda^{-1},\lambda]\). Section 2 uses Lebesgue norm on \([-\log\lambda,\log\lambda]\); its Fourier argument \((\rho-1/2)/i\) gives the same centered transform as above. The proof cuts off functions built by Poisson summation whose transforms vanish on the entire divisor, with Gaussian and Kaiser–Bessel tail bounds. Thus the doubly exponential phenomenon and stronger explicit bounds predate this local derivation. Source PDF SHA-256 `ae21f945bd31bf0d17d72b56948a9108e7a1087d7d210a8f636292411aac588f`. [Mori, version 4](https://doi.org/10.5281/zenodo.23282883)
- **Supplied Schur manuscript.** R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §9, equation (9.1), dilates a fixed smooth test and uses RH to obtain upper bounds faster than every inverse power. Its lower-bound certificates concern individual windows. The argument above supplies a separate upper bound on what a successful certificate could record as its margin. Source PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. [Repository's Schur analysis](WeilCenteredSchurExhaustion.md)

A second agent checked the full reflected product, multiplicity count, support and derivative conventions, the numerical choices in (3), the normalization and the denominator consequence. Lean formalization and external human review of this local argument are `NOT_RUN`.
