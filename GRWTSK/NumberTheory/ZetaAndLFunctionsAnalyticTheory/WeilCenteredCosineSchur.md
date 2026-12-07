# A whole-window certificate on support width one

grwtsk contributors

For every complex smooth compactly supported test contained in an interval of length one, the centered Riemann Weil form satisfies

\[
  \mathcal Q(f)\ \ge\ \frac1{2\,000\,000}\int_{\mathbb R}|f(x)|^2\,dx .
\]

The estimate also holds on the compactly supported \(H^1\) representatives of the [Sobolev transfer theorem](WeilCenteredSobolevTransfer.lean). The finite calculation checks a lower bound for a bounded operator on *every* complex \(L^2[0,1]\) vector. Translation preserves autocorrelation, the signed pole product and the squared norm, so the position of the containing interval is immaterial.

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, supplied edition dated 5 December 2026, §§3 and 6, gives the bounded lower operators and the whole-window Schur principle. Section 8 executes its piecewise-linear certificate on width \(1/2\). The PDF SHA-256 is `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The width-one calculation below uses a cosine projection, a separate explicit estimate for its infinite residual and the prime translation by \(\log 2\). The physical form and ordered transfer underlying the comparison are [defined in Lean](WeilCenteredArithmetic.lean) and [proved for smooth tests](WeilCenteredTransfer.lean).

## The bounded lower operator

Work on \([0,1]\), use zero extension for translations and set \(M=4096\). Write \(a=2j+1/2\) for \(0\le j<M\), \(c=\gamma+\log(8\pi)+\pi/2\), \(u=\log 2\), and \(w=u/\sqrt2\). The positive omitted transfer energies give
\[
 \mathcal Q(f)\ge\langle f,Hf\rangle,\qquad
 H=-cI+\sum_a(2I/a-C_a)+R-P .
\]
Here \(C_a(x,y)=e^{-a|x-y|}\), \(R(x,y)=e^{(x-y)/2}+e^{(y-x)/2}\), and \(P f(x)=w(f(x+u)+f(x-u))\). The inequalities \(1/2<u<1<\log 3\) leave precisely this one prime power. The operator \(P\) exchanges two disjoint end intervals by translation with weight \(w\) and vanishes on the middle interval. Hence \(\|P\|=w\). The two nonzero eigenvalues of \(R\) are \(1\pm2\sinh(1/2)\), from the norms and inner product of \(e^{x/2},e^{-x/2}\). In particular \(R\succeq-I/20\).

## Cosine coefficients and the complementary block

Use the orthonormal basis \(e_k(x)=v_k\cos(t_kx)\), where \(t_k=k\pi\), \(z_k=t_k^2\), \(v_0=1\), \(v_k=\sqrt2\) for \(k>0\), and \(s_k=(-1)^k\). Reflection about the midpoint has eigenvalue \(s_k\). All three kernels commute with reflection, so opposite parities decouple. Define
\[
 \beta(z)=\sum_a\frac{2z}{a(a^2+z)}-c,\qquad
 U_s(z)=\sum_a(1-se^{-a})\frac{z}{a^2+z}.
\]
Integration on the two sides of \(x=y\) gives
\[
 C_a e_j(x)=\frac{2ae_j(x)-v_j a\big(e^{-ax}+s_je^{-a(1-x)}\big)}
                   {a^2+z_j}.
\]
For equal parity \(s\) the matrix of \(-cI+\sum_a(2I/a-C_a)\) is thus the diagonal \(\beta(z_j)\) plus
\[
 D_{kj}=2v_kv_j\sum_a\frac{(1-se^{-a})a^2}{(a^2+z_k)(a^2+z_j)} .
\]
Each summand is a positive multiple of a rank-one Gram matrix in its parity sector. Off the diagonal, \(D_{kj}=2v_kv_j[U_s(z_k)-U_s(z_j)]/(z_k-z_j)\). The diagonal uses \(2v_j^2 U'_s(z_j)\).

Let \(N=24\) and project onto \(0\le k\le N\). On the orthogonal complement, monotonicity of \(\beta\), the positive Gram terms and the full signed prime and pole bounds give
\[
  H-\mu I\succeq dI\quad\text{as a compression},\qquad
  d=\beta(z_{N+1})-w-1/20-\mu ,\quad \mu=1/2\,000\,000.
\]
The computation takes a rounded lower endpoint of \(d\), which exceeds \(1.9855463\).

For equal parity, the prime entries are twice \(w v_kv_j\int_u^1\cos(t_kx)\cos(t_j(x-u))\,dx\). Integration of the Wronskian gives, for \(k\ne j\),
\[
 P_{kj}=2wv_kv_j\frac{t_j\sin(t_j u)-t_k\sin(t_k u)}{z_k-z_j}.
\]
The diagonal is \(w v_j^2[(1-u)\cos(t_j u)-\sin(t_j u)/t_j]\) for \(j>0\), and \(2w(1-u)\) at zero. The pole entry is \(p_k^+p_j^-+p_k^-p_j^+\), with
\[
 p_k^+=\frac{v_k(s_ke^{1/2}-1)}{2(1/4+z_k)},\qquad
 p_k^-=\frac{v_k(1-s_ke^{-1/2})}{2(1/4+z_k)} .
\]
These formulas determine the finite block \(K\) of \(H\) and every coupling entry \(H_{kj}\) from \(j\le N\) to \(k>N\).

## Bounding every uncomputed coupling row

Take \(T=4096\) and fix one reflection sector \(s\). For its low coordinates \(x_j\), set \(S=\sum_j v_j x_j\), and \(r=N/T\). The following bound holds for every \(k>T\) of that parity:
\[
 |(Hx)_k|\le v_k\left[\left(\frac{A}{z_k}+\frac{B}{t_k}\right)|S|
                         +\frac{C}{z_k}\|x\|_2\right],\quad
 A=2(M+1),\quad B=2w .
\]

Indeed, \(\sum_a e^{-a}<1\), so \(0\le U_s(z_k)\le M+1\). For the boundary term subtract \(2v_kv_j U_s(z_k)/z_k\). The absolute divided-difference remainder after removal of \(2v_k v_j\) is
\[
 \frac{U_s(z_j)-z_jU_s(z_k)/z_k}{z_k-z_j}
 \le \frac{U_s(z_j)}{z_k(1-r^2)} .
\]
The numerator is nonnegative because \(U_s(z)/z\) decreases for \(z>0\), and it vanishes at \(z_j=0\). For the prime term subtract \(-2wv_kv_j\sin(t_ku)/t_k\). The remaining magnitude, after removal of \(2w v_kv_j\), is at most
\[
 \frac{t_j+z_j/t_k}{z_k-z_j}
 =\frac{t_j}{t_k(t_k-t_j)}\le\frac{t_j}{z_k(1-r)} .
\]
For the pole term the two scalar products of \(x\) with \(e^{\pm x/2}\) have magnitudes at most \(2\|x\|_2\). Both coefficients \(p_k^\pm\) have magnitude at most \(2v_k/z_k\). Cauchy–Schwarz therefore permits the common constant
\[
 C=\frac{2\big(\sum_{j=0}^N v_j^2 U_{s_j}(z_j)^2\big)^{1/2}}{1-r^2}
   +\frac{2w\big(\sum_{j=0}^N v_j^2 t_j^2\big)^{1/2}}{1-r}+8 .
\]

Use \((a+b)^2\le2a^2+2b^2\), \(v_k^2=2\), and \(\sum_{k>T}k^{-p}\le T^{1-p}/(p-1)\) for \(p>1\). Summing even over both parities gives, for each single sector,
\[
 \sum_{k>T}|(Hx)_k|^2\le \tau_S |S|^2+\tau_I\|x\|_2^2,
\quad
 \tau_S=4\left[\frac{A^2}{3\pi^4T^3}+\frac{AB}{\pi^3T^2}
                              +\frac{B^2}{\pi^2T}\right],\quad
 \tau_I=\frac{4C^2}{3\pi^4T^3}.
\]

## Certified finite decision

Let \(J\) be the rectangular matrix of all coupling rows with \(N<k\le T\) in one parity sector, and \(v\) its vector of low normalization factors. Parseval bounds the squared norm of the full coupling by \(J^*J+\tau_Svv^*+\tau_I I\). Completing the square against the entire complementary floor \(d\), it suffices to verify
\[
 K-\mu I-d^{-1}(J^*J+\tau_Svv^*+\tau_I I)\succ0
\]
in both sectors. This uses all low directions and every remaining Fourier mode.

The [verification fixture](../../../scripts/verify_centered_cosine_schur.py) uses 192-bit Arb ball arithmetic. The finite digamma recurrence \(\psi(z+M)-\psi(z)=\sum_{j<M}(z+j)^{-1}\) evaluates the unweighted part of \(U_s(t^2)\) as \(t\,\operatorname{Im}[\psi(1/4+it/2)-\psi(M+1/4+it/2)]/2\). The weighted sum uses the first 32 exponentials and charges the geometric tail \(e^{-a_{32}}/(1-e^{-2})\). For its derivative the tail charge is divided by \(a_{32}^2\). Direct finite sums evaluate \(\beta\) and the remaining diagonal terms. Additional checks compare six entries to all 4096 rates and the prime overlap integrated by the product-to-sum identity. The constant-mode check also uses its elementary full-window autocorrelation.

The [static rational witness](WeilCenteredCosineSchur.json) contains the parameters, rounded complementary lower bound, and both corrected lower matrix triangles in increasing cosine order within each parity. Every matrix pair is an inclusive lower and upper integer numerator with common denominator \(2^{160}\). The complement uses the same denominator. The generator uses that exact rounded floor when assembling both corrected matrices. The following commands respectively reconstruct and compare the entire stored witness, then replay its rational matrix inequalities using the Python standard library.

```sh
uv run --no-project --with python-flint==0.9.0 python scripts/verify_centered_cosine_schur.py
python3 scripts/replay_centered_cosine_schur.py
```

Pass `--export PATH` to the analytic generator to write a fresh witness. All 13 even-sector and 12 odd-sector pivots were strictly positive in the [integer outward-rounded LDL calculation](../../../scripts/replay_centered_cosine_schur.py) at 160 dyadic fractional bits. The numerical trust boundary includes Arb's elementary and digamma enclosures and ball matrix arithmetic. The printed pivots establish the finite calculation together with the analytical comparison above. A second agent rederived the coefficients and tail constants, replayed the rational LDL inequalities and integrated 13 physical coefficient pairs independently using floating-point arithmetic. The largest observed discrepancy was \(7.28\times10^{-14}\). That comparison is a numerical cross-check. External human review and a Lean formalization of this specific cosine calculation are `NOT_RUN`. Neither zero locations nor RH enter the estimate. The remaining exhaustion obligation concerns windows of arbitrary size.
