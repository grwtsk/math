# The polynomial complement of the centered Riemann Weil form

Local attribution is grwtsk contributors. This argument follows R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, Theorem 8.1 and Theorems 9.1–9.2, pp. 13–16. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The test is complex, the Fourier variable is angular, and the Hilbert norm is the physical Lebesgue norm on the window. [Centered arithmetic source](WeilCenteredArithmetic.lean) and [complement calculation](WeilCenteredComplement.lean).

## The signed window bound

Fix \(A>0\) and extend functions on \(I=[-A,A]\) by zero. Write \(F(t)=\int f(u)e^{itu}\,du\), so Plancherel uses \(dt/(2\pi)\). The joint contact and translation-energy term has symbol
\[
a(t)=\operatorname{Re}\psi(1/4+it/2)-\log\pi.
\]
Indeed the norm of a translated difference squared has multiplier \(2(1-\cos(tu))\). Expanding the positive kernel into rates \(2j+1/2\) and integrating each rate gives the nonnegative digamma difference
\[
a(t)-a(0)=\sum_{j\ge 0}\frac{b^2}{x_j(x_j^2+b^2)},\qquad
b=|t|/2,\quad x_j=j+1/4 .
\]
The contact value is \(a(0)=-C\), where \(C=\gamma+\log(8\pi)+\pi/2<8\). This derivation uses Plancherel on the nonnegative difference terms, then monotone convergence. It holds on smooth tests and extends to the logarithmic form domain by closure.

Each translated prime correlation has magnitude at most \(\|f\|_2^2\) by Cauchy–Schwarz. Both orientations cost \(2\sum_{q\le e^{2A}}\Lambda(q)/\sqrt q\), including all prime powers. At the touching endpoint the overlap has measure zero. For the poles put \(c(u)=\cosh(u/2)\), \(s(u)=\sinh(u/2)\) on \(I\). Their functional is \(2|\langle c,f\rangle|^2-2|\langle s,f\rangle|^2\). The profiles are orthogonal, with squared norms \(A+\sinh A\) and \(\sinh A-A\), respectively. Hence the pole operator has eigenvalues \(2(A+\sinh A)\) and \(2(A-\sinh A)\), and the exact negative pole allowance is \(2(\sinh A-A)\). This sign matters even on small windows. Setting
\[
d_A=2\sum_{q\le e^{2A}}\frac{\Lambda(q)}{\sqrt q}+2(\sinh A-A)
\]
gives \(\mathcal Q(f)\ge \int a(t)|F(t)|^2\,dt/(2\pi)-d_A\|f\|_2^2\).

## How many exceptional directions suffice

The series above shows that \(a\) is even and increasing for \(t\ge0\). If \(b\ge1/4\), every term with \(x_j\le b\) is at least \(1/(2x_j)\). Integrating \(1/(2(x+1/4))\) on the union of the corresponding unit intervals bounds their sum from below by \(\tfrac12\log(4b)\). Thus \(a(t)\ge-8+\tfrac12\log(2|t|)\) for \(|t|\ge1/2\). Pick an integer \(J\ge d_A+2\) and then \(R\) with \(a(R)\ge J\). The paper's coarse \(R=2^{4(J+8)}\) suffices since \(2\log 2>1\).

Let \(P_m\) be the physical \(L^2(I)\) orthogonal projection onto zero-extended polynomials of degree below \(m\). For \(f\perp\operatorname{ran} P_m\), the first \(m\) power moments vanish, including for complex \(f\). Taylor's integral remainder along the real phase gives
\( |e^{itu}-\sum_{k<m}(itu)^k/k!|\le |tu|^m/m!\).
Integrating against \(f\), using Cauchy–Schwarz and \(\int_I |u|^{2m}\,du=2A^{2m+1}/(2m+1)\), then integrating over \([-R,R]\) yields
\[
L_R=\int_{-R}^R |F(t)|^2\frac{dt}{2\pi}\le
\frac{2(AR)^{2m+1}}{\pi(2m+1)^2(m!)^2}\|f\|_2^2.
\]
Replacing \(\pi\) in the denominator by 3 gives a rational bound \(e_m\) for rational \(A,R\). The factor \((AR)^m/m!\) tends to zero at fixed \(A,R\). Choose \(m\) with \(e_m\le 1/(J+8)\). The low frequencies have symbol at least \(-8\) and the remaining frequencies have symbol at least \(J\). Plancherel therefore gives
\[
\mathcal Q(f)\ge (J-d_A)\|f\|_2^2-(J+8)L_R\ge\|f\|_2^2 .
\]
The choice of \(m\) follows the choice of window and frequency cutoff. At \(A=1/4,R=256,m=168,J=3\), the exact rational relaxation is \(2\cdot64^{337}/[3\cdot337^2(168!)^2]<1/11\). The 513 positive digamma summands at \(b=128\) exceed 9, the prime sum vanishes and the negative pole allowance is below \(1/12\). The independent [finite fixture](../../../scripts/verify_centered_weil_certificates.py) checks those inequalities.

## Operator domain and the finite Schur test

Complete \(C_c^\infty((-A,A))\) in the norm squared \(\int(a+C+1)|F|^2\,dt/(2\pi)\). This gives the form domain for the compressed multiplier. The finite prime translations and pole profiles act boundedly on physical \(L^2(I)\), so the signed perturbation is a closed semibounded form on this domain with associated self-adjoint operator \(H_A\).

A zero-extended polynomial \(p\) can jump at the window endpoints. Integration by parts on \(I\), including the two boundary terms, gives \(\widehat p(t)=O((1+|t|)^{-1})\). The displayed digamma series gives \(a(t)=O(1+\log(1+|t|))\) by splitting at \(x_j=b\), bounding the head by the harmonic sum and the tail by \(\sum_{x_j>b} b^2/x_j^3\). Both the weighted form integral and \(\|a\widehat p\|_2\) are finite. To see membership in the specified completion, first shrink the support by a dilation \(u\mapsto u/r\), \(r\uparrow1\), then mollify inside \((-A,A)\). The transforms after shrinking share a uniform \(O((1+|t|)^{-1})\) envelope, and the mollifiers have Fourier modulus at most one. Dominated convergence gives both approximations in the form norm. Pairing against the inverse Fourier transform of \(a\widehat p\) restricted to \(I\) represents the form functional of \(p\) in physical \(L^2\). Thus \(p\in\operatorname{Dom}H_A\).

Consequently \(B=(1-P_m)H_AP_m\) maps the finite polynomial space boundedly into its orthogonal complement. Put \(K=P_m H_A P_m\) and let \(A_1\) be associated to the closed complementary form. The unit bound gives \(A_1\ge I\) and bounded inverse. Completing the square in the complementary form norm gives, for \(x\) polynomial and \(y\) in the complementary form domain,
\[
\mathcal Q(x+y)=
\|A_1^{1/2}(y+A_1^{-1}Bx)\|^2+
\langle x,(K-B^*A_1^{-1}B)x\rangle .
\]
Taking \(y=-A_1^{-1}Bx\) gives necessity of the finite Schur sign. The same identity gives sufficiency. A trial elimination with residual \(R_X=A_1X-B\) overestimates the exact Schur matrix by \(R_X^*A_1^{-1}R_X\). The [residual-corrected test](WeilCenteredWindowCriteria.lean) subtracts an upper bound for this loss and the finite observation error. For \(K=A_1=1\) and \(B=2\), the complementary floor is one while the exact Schur value is \(-3\). The 168-dimensional low block in the benchmark and an exhausting sequence of accepted Schur tests remain open.

## Scope of the evidence

The Lean source proves that a moment order meeting the relaxed tolerance exists for every fixed \(A,R\ge0\). Its floor theorem derives the unit bound from the explicitly typed Fourier identity, signed lower comparison, symbol floors and moment leakage estimate. The analytical argument above supplies their derivations and the operator-domain justification. Their complete formalization in Lean remains open. The finite benchmark uses only the declared window. No independent mathematical review or novelty determination is claimed.
