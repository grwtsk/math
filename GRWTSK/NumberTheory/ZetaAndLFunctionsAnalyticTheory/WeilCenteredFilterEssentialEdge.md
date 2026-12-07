# The essential lower edge of the bounded Weil filters

grwtsk contributors

On a window of width \(W=2A>0\), let \(P_W\) be the actual self-adjoint prime translation operator, including every prime power. For the bounded lower operator \(H_{W,M}\) formed from the first \(M\ge1\) exponential transfer rates,
\[
 \inf\sigma_{\rm ess}(H_{W,M})=\alpha_M-\|P_W\|,\qquad
 \|P_W\|=(1+o(1))e^{W/2}\quad(W\to\infty).                       \tag{1}
\]
Any whole-window certificate using \(H_{W,M}\ge-D_W I\) with \(D_W=o(e^{W/2})\) therefore requires
\[
                 \liminf_{W\to\infty} e^{-W/2}\log M\ \ge\ 1          \tag{2}
\]
along its widths, including arbitrarily sparse widths. This lower bound on the transfer count holds for every finite-dimensional projection and every self-adjoint compact correction to the bounded filter. The full unbounded arithmetic form retains all transfer energies and may have a higher lower edge.

The source for the operator and conventions is R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, (3.2), (3.5)–(3.8) and Theorem 6.1. The supplied PDF has SHA-256 81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0. The manuscript observes that the integral part of a fixed filter is compact. The simultaneous-modulation argument below identifies the entire essential spectrum. [Arithmetic normalization](WeilCenteredArithmetic.lean) and [signed truncation](WeilCenteredTransfer.lean).

## The fixed-window spectrum

Identify the window with \([0,W]\), use zero extension, and let \(T_s f(x)=f(x+s)\) on this interval. Set \(s_n=\log n,\ w_n=\Lambda(n)/\sqrt n\), so
\[
 P_W=\sum_{2\le n\le e^W}w_n(T_{s_n}+T_{s_n}^*),\qquad
 H_{W,M}=\alpha_M I-P_W+K_{W,M}.
\]
The term at \(s_n=W\), when present, is zero in \(L^2\). The operator \(K_{W,M}\) is the pole operator minus a finite sum of kernels \(e^{-a_j|x-y|}\). All these kernels are Hilbert–Schmidt on the compact square. The pole operator has rank at most two. The spectral argument applies to any self-adjoint compact \(K_{W,M}\).

**Every spectral value of \(P_W\) is essential.** Let \(U_t f(x)=e^{itx}f(x)\). Then
\[
  \|P_W U_t-U_t P_W\|
     \le 2\sum_n w_n\,|e^{it s_n}-1|.                               \tag{3}
\]
There are arbitrarily large positive integers \(t\) for which all the finitely many phases are arbitrarily close to one. Indeed, powers of \((e^{is_n})_n\) have the identity as a cluster point in their compact torus. This includes exactly periodic orbits and imposes no rational independence condition on the prime-power shifts. [Compact-group recurrence at the repository's Mathlib pin](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Algebra/Group/SubmonoidClosure.lean#L53).

Fix \(\lambda\in\sigma(P_W)\). Self-adjointness gives unit vectors \(f_k\) with \(\|(P_W-\lambda)f_k\|<1/k\). Choose a countable dense sequence \(g_1,g_2,\ldots\) in \(L^2\). For each fixed \(k\), the Riemann–Lebesgue lemma for the integrable products \(f_k\overline{g_j}\) makes \(|\langle U_t f_k,g_j\rangle|<1/k\) for \(j\le k\) at all sufficiently large \(t\). Among those \(t\) choose \(t_k\) with the right side of (3) below \(1/k\). The unit vectors \(u_k=U_{t_k}f_k\) converge weakly to zero and satisfy \(\|(P_W-\lambda)u_k\|\le 2/k\). This is a singular Weyl sequence. Thus \(\sigma_{\rm ess}(P_W)=\sigma(P_W)\). Compact-perturbation invariance of the self-adjoint essential spectrum gives
\[
 \sigma_{\rm ess}(H_{W,M})=\{\alpha_M-\lambda:\lambda\in\sigma(P_W)\}.
\]
Because the weights are nonnegative, \(|\langle f,P_Wf\rangle|\le\langle |f|,P_W|f|\rangle\) gives \(\sup\sigma(P_W)=\|P_W\|\). This proves the first identity of (1). Compressing to a finite-codimensional complement preserves the essential spectrum since the omitted diagonal and off-diagonal blocks have finite rank. Even an exact calculation on every retained direction leaves the complementary edge unchanged. Isolated eigenvalues of the full filter may lie below it.

## Size of the prime edge

Use the strictly positive envelope
\[
 h_W(x)=e^{-x/2}+e^{-(W-x)/2},\quad
 \psi(X)=\sum_{n\le X}\Lambda(n),\quad
 S(X)=\sum_{n\le X}\Lambda(n)/n .
\]
Applying each translation in its allowed direction gives, almost everywhere,
\[
 (P_Wh_W)(x)=e^{-x/2}\{\psi(e^x)+S(e^{W-x})\}
           +e^{-(W-x)/2}\{\psi(e^{W-x})+S(e^x)\}.                 \tag{4}
\]
The ordinary prime number theorem gives \(\psi(X)\sim X\); partial summation gives \(S(X)=O(1+\log X)\). The two main terms from \(\psi\) add to \(e^{x/2}+e^{(W-x)/2}=e^{W/2}h_W(x)\). For uniformity in \(x\), bound \(|\psi(e^v)-e^v|\le\varepsilon e^v+C_\varepsilon\) for every \(v\ge0\). After division by \(e^{W/2}h_W(x)\), the total \(\psi\) error is at most \(\varepsilon+C_\varepsilon e^{-W/2}\). The \(S\) terms contribute \(O((1+W)e^{-W/2})\) in the same ratio. Thus \(P_Wh_W/h_W=(1+o(1))e^{W/2}\) uniformly up to null sets. [Hadamard, *Sur la distribution des zéros de la fonction ζ(s) et ses conséquences arithmétiques*, 1896](https://www.numdam.org/item/BSMF_1896__24__199_1/).

For the upper bound put \(L=\operatorname*{ess\,sup}_x P_Wh_W(x)/h_W(x)\). On each edge with endpoints \(x,y\), apply
\[
 2|f(x)f(y)|\le |f(x)|^2 h_W(y)/h_W(x)+|f(y)|^2 h_W(x)/h_W(y).
\]
Summation with the edge weights gives \(|\langle f,P_W f\rangle|\le L\|f\|^2\). The Rayleigh quotient of \(h_W\) gives the matching lower bound and proves the second assertion of (1).

There is a finite rejection test at every width. For \(0\le s\le W\), direct integration gives
\[
 C_W(s)=\int_0^{W-s}h_W(x)h_W(x+s)\,dx
   =2 e^{-s/2}(1-e^{-(W-s)})+2(W-s)e^{-W/2}\cosh(s/2).
\]
Thus \(L_W=2\sum_n w_n C_W(s_n)/C_W(0)\le\|P_W\|\), with the same finite inventory as (4). A proposed whole-filter floor \(\mu\) satisfying \(\alpha_M-L_W<\mu\) is impossible. At width one, \(\log 2\) is the only prime displacement and exceeds half the width. The two disjoint endpoint intervals are exchanged with weight \((\log 2)/\sqrt2\), giving that exact prime norm as a separate small-window check. [Width-one operator](WeilCenteredCosineSchur.md).

## Consequence for every finite transfer truncation

With \(a_j=2j+1/2\) and \(c=\gamma+\log(8\pi)+\pi/2\), the scalar is \(\alpha_M=-c+\sum_{j<M}2/a_j\). Write \(H_l=\sum_{k=1}^l1/k\). Separating the odd denominators modulo four gives
\[
 \sum_{j<M}\frac{1}{j+1/4}
   =2H_{4M}-H_{2M}+2\sum_{j<2M}\frac{(-1)^j}{2j+1}.
\]
The harmonic expansion and the alternating series for \(\pi/4\) yield \(\alpha_M=\log(M/\pi)+O(1/M)\). Every lower bound \(H_{W,M}\ge-D_WI\) forces \(\alpha_M\ge\|P_W\|-D_W\). Combining this with (1) proves (2). When \(\log M=o(e^{W/2})\), the bounded filter already has necessary deficit at least \((1-o(1))e^{W/2}\). The result also applies to bounds on all smooth interior tests by their \(L^2\) density and boundedness of the fixed filter.

The implemented scalar path requires a sufficiently large \(\alpha_M\) compared with its prime-norm upper allowance \((2+o(1))e^A\). Formula (1) identifies the genuine necessary prime edge \((1+o(1))e^A\), independent of that allowance. Increasing \(M\) past this necessary threshold leaves the finite block and possible discrete negative spectrum to be checked. The omitted infinite transfer tail is positive and unbounded in frequency, so the argument imposes no transfer-count lower bound on methods that use that tail in their complementary estimate. [Existing finite-filter gates](WeilCenteredSchurExhaustion.md).

These are analytical results for the specified arithmetic operator. Lean formalization and kernel verification of (1)–(4) are **NOT_RUN**.
