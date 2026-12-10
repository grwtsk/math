# Shift-two cofactor reduction and the remaining signed estimate

By grwtsk contributors.

This note supplies an analytical bridge from the conversation's exact source to the cofactor-port and matrix modules. The finite identities specified in Section 7 are formalized; the estimates proved here are mathematical arguments, not additional Lean declarations. No cancellation bound for the surviving signed remainder is asserted.

## 1. Preserve the source and prune only zero weights

Put \(L=\log X\), \(h=L^{-32}\), \(r=\log R\), and
\[
R=\left\lceil\sqrt X\exp((\log L)^2)\right\rceil,\qquad
D_{\mathbb R}=R e^{2h},\qquad D_0=\lfloor D_{\mathbb R}\rfloor.
\]
Work for sufficiently large \(X\), with positive odd \(m\sim M,n\sim N\), \(MN\asymp X\), and \(X^{1/10}\ll M,N\ll X^{9/10}\). Dyadic comparison constants are fixed. The finite mask \(I\) retains every original arithmetic progression, parity condition and cutoff. Keep exactly
\[
\beta_V(n)=\sum_{\substack{c\mid n\\c>V}}\Lambda(c),\qquad
b_{m,n}=\beta_V(n)w_X(mn),\qquad
w_X(t)=e^{-t/X}\frac{\binom{t}{k_X}}{\binom{X}{k_X}}
 \mathbf1_{X-H_X<t\le X},
\quad k_X=\lfloor L\rfloor+1,\quad H_X=\frac{8X\log L}{L}.
\]
The source's binomial convention is unchanged. For sufficiently large \(X\), \(0\le w_X\le1\) and \(0\le\beta_V(n)\le\sum_{c\mid n}\Lambda(c)=\log n\ll L\). Define
\[
I^+=\{(m,n)\in I:b_{m,n}\ne0\}.
\]
Deleting \(I\setminus I^+\) changes none of the weighted sums or matrices below. On \(I^+\), \(X-H_X<mn\le X\), and \(\#I^+\ll MN\ll X\). Every unweighted product count below uses this active mask. Membership in \(I\) alone would not justify \(mn\le X\). Parameters \(X,V,\beta_V,w_X,I^+\) remain fixed when the radius is differentiated.

The original real samples are
\[
F_5(t;v)=\mu(v)\left[\frac1{120}\sum_{d\mid v}\mu(d)(t-\log d)_+^5-W_5(t)\right],
\qquad W_5(t)=\frac1{120}\sum_{\substack{d\ge1\\d\ {\rm odd}}}
 \frac{\mu(d)}{\varphi(d)}(t-\log d)_+^5,
\quad Y_m(t)=\sum_{n:(m,n)\in I^+}b_{m,n}F_5(t;mn+2).
\]
Set \(t_j=r+(j-2)h\), \(c=(1,-4,6,-4,1)^T\), and
\[
K_{ij}=M\sum_mY_m(t_i)Y_m(t_j),\quad
Z_{m,k}=h^{-k}\sum_{j=0}^k(-1)^{k-j}\binom kjY_m(t_j),\quad
H_{kl}=M\sum_mZ_{m,k}Z_{m,l}.
\]
All five states and all twenty-five coefficient terms are retained. Thus \(H\succeq0\) and \(H_{44}=h^{-8}c^TKc\). Equation (38) asks for \(H_{44}\ll X^2/L^{10}\).

## 2. Quintic coefficients, exact ports and fibers

Four applications of the fundamental theorem of calculus give
\[
Q_h(x)=\frac{(x-2h)_+^5-4(x-h)_+^5+6x_+^5-4(x+h)_+^5+(x+2h)_+^5}{120h^4}
=\int_{[0,1]^4}(x+h(t_1+t_2+t_3+t_4-2))_+\,dt.
\]
The averaging displacement \(U=h(t_1+t_2+t_3+t_4-2)\) is symmetric and has mean zero. Consequently \(Q_h(x)\ge x_+\); the difference is even, vanishes outside \([-2h,2h]\), and is nonincreasing for \(x\ge0\). Indeed there it equals \(\mathbb E[(-x-U)_+]\). Its maximum is \(Q_h(0)=7h/30\). Write
\[
q_h(d)=Q_h(r-\log d),\quad
W_h=\sum_{\substack{d\le D_0\\d\ {\rm odd}}}\frac{\mu(d)}{\varphi(d)}q_h(d),
\quad a_h(d)=q_h(d)-W_h\mathbf1_{d=1},
\quad g_h(v)=\mu(v)\left[\sum_{d\mid v}\mu(d)q_h(d)-W_h\right].
\]
Here \(q_h(d)=0\) for \(d>D_{\mathbb R}\), so the Lean natural cutoff is exactly \(D_0\), not a rounded-up replacement. Linearity gives \(Z_{m,4}=\sum_n b_{m,n}g_h(mn+2)\).

For later bounds, the elementary identity \(d/\varphi(d)=\sum_{e\mid d}\mu(e)^2/\varphi(e)\) implies
\[
\sum_{d\le y}\frac1{\varphi(d)}
\le(1+\log y)\sum_{e\ge1}\frac{\mu(e)^2}{e\varphi(e)}
\ll1+\log y,
\]
since the latter series is \(\prod_p(1+1/(p(p-1)))<\infty\). Therefore \(|W_h|\ll L^2\), \(|a_h(1)|\ll L^2\), and \(|a_h(d)|\ll L\) for \(d>1\). These bounds are uniform in the dyadic block and the retained mask.

Use the actual finite ports
\[
\mathcal P=\{(m,n,d,u):(m,n)\in I^+,\ du=mn+2,\ 1\le d\le D_0,\quad
 d\ {\rm squarefree},\ (d,u)=1\}.
\]
Both \(d,u\) are automatically odd. The exact identity
\(\mu(du)\mu(d)=\mu(d)^2\mu(u)\mathbf1_{(d,u)=1}\)
gives, without changing any coefficient,
\[
Z_{m,4}=\sum_{(n,d,u)\in\mathcal P_m}b_{m,n}a_h(d)\mu(u)
       =\sum_u B_{m,u}\mu(u),\qquad
B_{m,u}=\sum_{(n,d)\in\mathcal F_{m,u}}b_{m,n}a_h(d).
\]
The \(d=1\) port has \(u=mn+2\), so it retains the entire centering term. Each sample uses the same ports with coefficient
\(\kappa_j(d)=(t_j-\log d)_+^5/120-W_5(t_j)\mathbf1_{d=1}\);
linearity then supplies every normalized state.

For fixed \(m,u\), \((m,u)=1\), since their common divisor divides 2 and is odd. Two odd solutions satisfy \(u(d'-d)=m(n'-n)\), hence
\[
d'=d+2mt,\qquad n'=n+2ut\quad(t\in\mathbb Z).
\]
The integral matrix \(\left(\begin{smallmatrix}m&(m-d)/2\\u&(u-n)/2\end{smallmatrix}\right)\) has determinant one; increasing \((d,n)\) as displayed is right multiplication by \(\left(\begin{smallmatrix}1&-t\\0&1\end{smallmatrix}\right)\). The actual fiber is only the admissible subset of this orbit. Its divisor spacing gives
\[
\#\mathcal F_{m,u}\le1+\frac{D_0}{2m}\ll1+\frac{D_{\mathbb R}}M.
\]
In particular, a row \(m>D_0\) has at most one port for each cofactor. The general counting bound here is analytical.

## 3. Collision estimates and the unconditional one-sided remainder bound

Let \(\tau\) be the divisor function. The elementary inequalities \(\tau^2\le d_4,\tau^3\le d_8\), together with
\(\sum_{t\le y}d_j(t)\le y(1+\log y)^{j-1}\)
(sum over the first \(j-1\) factors and bound the last count by a quotient), yield
\(\sum_{t\le X+2}\tau(t)^2\ll XL^3\) and
\(\sum_{t\le X+2}\tau(t)^3\ll XL^7\).
Each positive product \(t=mn\) has at most \(\tau(t)\) representations, even before the original mask is imposed. Cauchy–Schwarz and Hölder therefore give
\[
S_1:=\sum_{I^+}\tau(mn+2)
\le\sum_{t\le X}\tau(t)\tau(t+2)\ll XL^3,\qquad
S_2:=\sum_{I^+}\tau(mn+2)^2
\le\sum_{t\le X}\tau(t)\tau(t+2)^2\ll XL^7.
\]
For the second estimate use exponents \(3\) and \(3/2\), so both moments on the right are third moments.

The equal-cofactor part of the expanded energy is nonnegative:
\[
D_{\rm cof}=M\sum_{m,u}\mu(u)^2|B_{m,u}|^2.
\]
Cauchy–Schwarz inside each actual fiber and its spacing bound imply
\[
D_{\rm cof}\ll(M+D_{\mathbb R})\sum_{\mathcal P}|b_{m,n}|^2|a_h(d)|^2
\ll(M+D_{\mathbb R})(L^4S_1+L^6\#I^+)
\ll X(M+D_{\mathbb R})L^7.
\]
Here \(\sum_{d\mid v,d\le D_0}|a_h(d)|^2\ll L^2\tau(v)+L^4\); retaining only admissible divisors can only reduce this absolute bound.

After equal-cofactor pairs have been removed, the absolute contribution of same-\(n\) pairs is at most
\[
D_{n,\rm abs}:=M\sum_{(m,n)\in I^+}|b_{m,n}|^2
 \left(\sum_{d\mid mn+2,d\le D_0}|a_h(d)|\right)^2
\ll M(L^4S_2+L^6\#I^+)\ll MXL^{11},
\]
using \(\sum|a_h(d)|\ll L\tau(v)+L^2\).

Define the remaining sum over **ordered** pairs of ports in the same row:
\[
\mathcal R=M\sum_m
\sum_{\substack{(n_i,d_i,u_i)\in\mathcal P_m\ (i=1,2)\\n_1\ne n_2,\ u_1\ne u_2}}
b_{m,n_1}b_{m,n_2}a_h(d_1)a_h(d_2)\mu(u_1)\mu(u_2).
\]
Expanding the square partitions all ordered pairs into equal-cofactor pairs, unequal-cofactor same-\(n\) pairs, and this remainder. Hence, with a uniform constant \(C_{\rm coll}\),
\[
|H_{44}-\mathcal R|\le\varepsilon_{\rm coll},\qquad
\varepsilon_{\rm coll}=C_{\rm coll}\{X(M+D_{\mathbb R})L^7+MXL^{11}\},
\qquad \boxed{\mathcal R\ge-\varepsilon_{\rm coll}}.
\]
The lower bound follows from \(H_{44}\ge0\); it is not a cancellation estimate. Since \(M\ll X^{9/10}\) and \(D_{\mathbb R}=X^{1/2+o(1)}\), \(\varepsilon_{\rm coll}=o(X^2/L^A)\) for each fixed \(A\), uniformly over these blocks. Thus the substantial missing direction is the upper bound for \(\mathcal R\).

## 4. The full matrix: coarse bounds, necessity and equivalence

The coefficient bounds give \(|g_h(v)|\ll L\tau(v)+L^2\). Each row has \(O(N)\) admissible \(n\)'s, so row Cauchy–Schwarz and Section 3 give
\[
H_{44}\ll MN(L^4S_2+L^6\#I^+)\ll X^2L^{11}.
\]
For \(0\le k\le3\), uniformly on \(r-2h\le t\le r+2h\), differentiation gives
\(|\partial_t^kF_5(t;v)|\ll L^{6-k}\tau(v)\);
the extra logarithm bounds the differentiated \(W_5\) by the inverse-totient sum. Therefore
\[
M\sum_m|Y_m^{(k)}(t)|^2
\ll MN\,L^{14-2k}S_2\ll X^2L^{21-2k}.
\]
A normalized forward difference of order \(k>0\) is the unit-cube average of \(Y_m^{(k)}(t_0+h\sum s_i)\); for \(k=0\) it is \(Y_m(t_0)\). Jensen's inequality proves the same bounds for \(H_{kk}\). Writing \(A=(H_{ij})_{0\le i,j<4}\), there are uniform \(C_1,C_2\ge0\) with
\[
d:=H_{44}\le C_1X^2L^{11},\qquad T:=\operatorname{tr}A\le C_2X^2L^{21}.
\]
Set \(P_4=\operatorname{diag}(1,1,1,1,0)\), \(\lambda=X^2L^{60}\), and \(\Delta_\lambda=\det(H+\lambda P_4)/\lambda^4\). The proved matrix theorem gives, including singular \(H\),
\[
d\le\Delta_\lambda\le(1+T/\lambda)^4d.
\]
For \(d=0\), PSD forces the last row and column to vanish. For \(d>0\), the scalar Schur complement \(A-zz^T/d\) is PSD with trace at most \(T\), and \(\det(H+\lambda P_4)=d\det(A-zz^T/d+\lambda I_4)\). This explains why no invertibility of \(A\) or \(H\) is needed.

When \(L\ge1\) and \(C_2\le L^{39}\), \(T\le\lambda\). Since \((1+t)^4-1\le15t\) on \(0\le t\le1\), the exact formal budget is
\[
0\le\Delta_\lambda-d\le15dT/\lambda
\le\boxed{15C_1C_2X^2/L^{28}}.
\]
For any independent collision bound \(|d-\mathcal R|\le\varepsilon\), necessity requires no trace hypothesis:
\[
|\mathcal R|\le d+\varepsilon\le\Delta_\lambda+\varepsilon.
\]
With the trace budget, the stronger transfer is
\[
|\Delta_\lambda-\mathcal R|
\le15C_1C_2X^2/L^{28}+\varepsilon_{\rm coll}.
\]
Using the collision decay with logarithmic exponent 28, the normalized determinant equals \(\mathcal R+O(X^2/L^{28})\). Consequently, with uniform constants and sufficiently large \(X\),
\[
|\mathcal R|\ll X^2/L^{10}
\quad\Longleftrightarrow\quad H_{44}\ll X^2/L^{10}
\quad\Longleftrightarrow\quad c^TKc\ll h^8X^2/L^{10}
\quad\Longleftrightarrow\quad\det(H+\lambda P_4)\ll\lambda^4X^2/L^{10}.
\]
The error estimates and these implications do not supply any of the equivalent target estimates.

## 5. Restore the original radius, including its centering

Keep the original truncated source
\[
G_R(v)=\mu(v)(\Lambda_R(v)-W_R),\quad
\Lambda_R(v)=\sum_{\substack{d\mid v\\d\le R}}\mu(d)\log(R/d),\quad
W_R=\sum_{\substack{d\le R\\d\ {\rm odd}}}\frac{\mu(d)}{\varphi(d)}\log(R/d),
\quad S_m(R)=\sum_n b_{m,n}G_R(mn+2),\quad E(R)=M\sum_m|S_m(R)|^2.
\]
Let \(J=[Re^{-2h},Re^{2h}]\). The nonnegative kernel difference
\(\delta_h(d)=q_h(d)-(r-\log d)_+\)
is supported on \(J\) and bounded by \(7h/30\). To control its center, put \(\eta(e)=\mu(e)^2/\varphi(e)\). Since \(d\asymp R\) on \(J\), counting multiples of \(e\) yields
\[
\sum_{d\in J}\frac1{\varphi(d)}
\ll\frac1R\sum_{e\ll R}\eta(e)\left(\frac{|J|}{e}+1\right)
\ll h+\frac{L}{R}.
\]
Here \(|J|\ll hR\), \(\sum\eta(e)/e\ll1\), and \(\sum_{e\ll R}\eta(e)\ll L\), all by Section 2. Thus
\[
|W_h-W_R|\ll h^2+hL/R,\qquad
|g_h(v)-G_R(v)|\ll h\,\tau_J(v)+h^2+hL/R\ll h\,\tau(v),
\]
where \(\tau_J(v)=\#\{d\mid v:d\in J\}\). Only the divisor part is confined to divisors in \(J\); the scalar centering difference can persist when \(v\) has no divisor in \(J\). The final inequality uses \(h\le1,L/R\ll1,\tau(v)\ge1\).

Row Cauchy–Schwarz now gives
\[
E_{\rm err}:=M\sum_m|Z_{m,4}-S_m(R)|^2
\ll MN\,h^2L^2S_2\ll X^2h^2L^9=X^2/L^{55}.
\]
The same coarse argument as before gives \(E(R),H_{44}\ll X^2L^{11}\). The norm identity for the difference of squared norms proves
\[
|E(R)-H_{44}|
\le(\sqrt{E(R)}+\sqrt{H_{44}})\sqrt{E_{\rm err}}
\ll X^2hL^{10}=X^2/L^{22}.
\]
Therefore \(E(R)=\mathcal R+O(X^2/L^{22})\), uniformly, and its \(X^2/L^{10}\) target is equivalent to those in Section 4. If that target were established, Cauchy–Schwarz and \(\#\{m\}\ll M\) would give \(|\sum_m\mu(m)S_m(R)|\ll\sqrt{E(R)}\ll X/L^5\).

## 6. The unresolved arithmetic and contemporary quantifiers

For surviving labels fix \(f=(n_1,n_2,d_1,d_2)\), \(g=(d_1,d_2)\), \(\ell=[d_1,d_2]\). Cross-coprimality gives \((n_i,d_i)=1\). CRT compatibility is \(g\mid n_1-n_2\): reduce \(m\equiv-2n_i^{-1}\pmod{d_i}\) modulo the odd \(g\). Choose the compatible representative \(0\le m_0<\ell\), and retain every original restriction on \(m=m_0+\ell k\). Then
\[
u_i=\alpha_i k+\gamma_i,\qquad
\alpha_i=n_i\ell/d_i,\quad\gamma_i=(n_im_0+2)/d_i,\quad
\alpha_1\gamma_2-\alpha_2\gamma_1=2(n_1-n_2)/g\ne0.
\]
The actual sum remains \(\mathcal R=M\sum_f\beta_V(n_1)\beta_V(n_2)a_h(d_1)a_h(d_2)C_f\), where \(C_f\) sums \(\mu(u_1)\mu(u_2)w_X(mn_1)w_X(mn_2)\) with both coprimality indicators \(\mathbf1_{(d_i,u_i)=1}\), \(\mathbf1_{u_1\ne u_2}\), and the original active mask. Positivity of the arguments is retained. On active pairs \(m|n_1-n_2|\le H_X\); the possible \(k\)'s lie in an interval containing \(O(1+M\log L/(L\ell))\) integers. The endpoint 1 permits singleton fibers. Nonzero affine determinant does not create cancellation inside such a singleton.

The pinned [FinalMain.lean](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/lean/OAI/NumberTheory/TwoPointCorrelations/FinalMain.lean) declares the following, writing \(\lambda_{\rm L}\) for the Liouville function:
\[
\exists c>0\ \forall(a_1,a_2\ge1,\ b_1,b_2\ge0)\ {\rm integral,\ fixed,\ nonproportional}\quad
\exists C_{\mathbf a,\mathbf b}>0\ \forall T\ge3:\quad
\left|\sum_{1\le k\le T}\lambda_{\rm L}(a_1k+b_1)\lambda_{\rm L}(a_2k+b_2)\right|
\le C_{\mathbf a,\mathbf b}\,T/(\log T)^c.
\]
Its [manuscript introduction](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/preprints/Ordinary-two-point-correlations-of-multiplicative-functions-September-24-2026/build/introduction.tex) expressly restricts this quantitative statement to fixed forms; its general multiplicative-function conclusion is qualitative. This quantifier order gives no uniform bound for the growing \(\alpha_i,\gamma_i,d_i\), no quantitative Möbius rate, and no arbitrary logarithmic exponent ten. These are source statements; this note does not certify their imported proof dependency tree.

Matomäki–Radziwiłł–Tao, [Theorem 1.6, corrected version](https://arxiv.org/html/1503.05121v3), instead proves an average over independent shifts. For \(10\le H_s\le T\), \(a_i\le A\), \(b_i\le AT\), its \(k\)-factor upper bound is
\[
A^2k\left(e^{-\mathcal M/80}+\frac{\log\log H_s}{\log H_s}
+(\log T)^{-1/3000}\right)H_s^kT,
\quad \mathcal M=\mathcal M(g_{j_0};10AT,Q),\quad
Q=\min((\log T)^{1/125},(\log H_s)^{20}).
\]
The functions are one-bounded and at least one is multiplicative; \(\mathcal M\) is the theorem's pretentious-distance quantity. A variant fixes the first shift. This shift average, its \(A^2\) loss, and its minimum lengths do not match the coupled, weighted CRT family here: already \(\alpha_i\ge n_i\asymp N\), while some fibers have bounded length. Neither cited theorem supplies the uniform signed aggregate needed in Sections 4–5.

## 7. Formal scope

| Module | What its actual declarations establish |
| --- | --- |
| [ShiftTwoCofactorPorts](ShiftTwoCofactorPorts.md) | Exact active-mask pruning and Möbius reassembly with arbitrary supplied weights; divisor-one centering port; oddness, cross-coprimality, determinant-one matrix, same-cofactor orbit and large-row uniqueness; actual gcd/lcm affine determinant and nondegeneracy. |
| [FourthDifferenceGram](../../LinearAndMultilinearAlgebraMatrixTheory/FourthDifferenceGram.md) | The actual real Gram entries and PSD; all five normalized differences; all twenty-five signed coefficient terms; \(H_{44}=h^{-8}c^TKc\) and its exact bound equivalence. |
| [RegularizedGramEnergy](../../LinearAndMultilinearAlgebraMatrixTheory/RegularizedGramEnergy.md) | Actual PSD determinant comparison including the zero corner; necessity and transfer given an independent collision bound; explicit \(15C_1C_2X^2/L^{28}\) substitution given coarse energy and trace bounds. |

These modules accept the exact substitutions above; they do not yet contain a single Lean theorem defining this entire analytic source and proving the resulting collision or radial bounds. The quintic integral identity, general fiber count, divisor moments, CRT compatibility, collision estimates, coarse derivative bounds and radius restoration in this note are analytical. The remaining obligation is precisely the uniform upper estimate for the signed \(\mathcal R\), or equivalently Equation (38). The construction, determinant comparison and radial error do not prove it.
