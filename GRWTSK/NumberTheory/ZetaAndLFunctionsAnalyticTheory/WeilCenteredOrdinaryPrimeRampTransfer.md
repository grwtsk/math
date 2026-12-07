# From one-sided prime-ramp windows to the Schur samples

grwtsk contributors

Let \(M_n^{\rm pr}\) be the maximum absolute ordinary-prime discrepancy on the terminal cosine grid of the [sparse Schur criterion](WeilCenteredSparseFrequencyProbes.md). There are strictly increasing integers \(n_j\) such that
\[
             \lim_{j\to\infty}\frac{\log(1+M_{n_j}^{\rm pr})}{n_j}=0.       \tag{1}
\]
The estimate below controls **every displacement in the terminal interval** at each selected radius. The arithmetic input is Alpöge's cofinal upper bound for the principal prime ramp, extracted before the final zero-exclusion step. The proof of (1) allows off-line zeros throughout. Combined with the repository's detection theorem, it gives a Schur return to RH sharing the original arithmetic construction. A proof independent of that construction would need another source of prime cancellation.

## Which upstream arithmetic estimate enters

For \(x\ge1\) let \(G(x)=\sum_{m\le x}\Lambda(m)(x/m-1)-x\log x+(1+\gamma_E)x\), and set \(R(t)=e^{-t/2}G(e^t)\). The input, in precisely the normalization used below, is
\[
 \forall\epsilon>0\ \forall V>0\ \exists v\ge V\quad
 R(t)\le e^{\epsilon t}\quad\text{for every }v\le t\le 3v/2.                \tag{2}
\]
Here \(v=\log Y\), where the *same* geometric family supplies the estimate for every \(x\) between \(Y\) and \(Y^{3/2}\). The 21 November 2026 working guide directed by Michael O. Rubinstein derives the principal bound in §§II.4–5 from its main inequality (M) and auxiliary character estimates B and C. It quotes (M) from the original Lean development. The supplied edition has SHA-256 `667d88b3c375adf0466678094f452ca966aef0f4d368f6340d2bd5328b7fb706`. Its (M) is a weighted family inequality distinct from the sampled maximum in (1). The 22 November edition retains this dependency. [21 November guide](https://www.math.uwaterloo.ca/~mrubinst/alpoge_claude_grh/zeta-paper.pdf) · [22 November guide](https://math.uwaterloo.ca/~mrubinst/alpoge_claude_grh/zeta-paper_v2.pdf)

In the original archive at `40e56bab026552e089d7afcfeff08d2defb9c005`, the geometric packages supply `TopG` and the host for the principal character at exponent \(3/2\). For every sufficiently small \(\delta>0\) they supply a family with cofinal whole windows and tied chain inequalities. Applying `level_gm_le_on_family_scales` bounds the level ramp on those windows above a fixed cutoff by \(x^{1/2+(e_D+e_L+7)\delta}\). The constants \(e_D,e_L\) precede the choice of \(\delta\). Choose it small enough for \((e_D+e_L+7)\delta\le\epsilon\), and take the window start past the cutoff and \(e^V\). At the modulus-one cyclic level the retained nonprincipal set is empty, so its level ramp is exactly `Formalism.Gz`, the \(G\) above. These are the ingredients supplied to the original final argument before its call to `FormBAt`. This extraction is a mathematical consequence of the pinned declarations. [Geometric inputs, principal specialization and source locators](XiAlpogeFourthPowerBinary.md#the-geometric-source-before-zero-exclusion) · [Original ramp definition](https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Formalism/StatementOC.lean#L9-L13) · [Window and exponent quantifiers](https://github.com/leanprover-community/riemann-hypothesis/blob/40e56bab026552e089d7afcfeff08d2defb9c005/src/Formalism/SharpRestriction/RamificationFrobenius/TotientGaloisClasses/TopWin.lean#L58-L81)

## A lower bound for a positive average of the ramp

Fix \(0<\kappa<1/2\). There is a compactly supported probability density \(k_\kappa\) which equals a positive constant \(c_\kappa\) on \([-1,1]\) almost everywhere and satisfies, for all sufficiently large \(t\),
\[
       \left|\int k_\kappa(u)R(t+u)\,du\right|\le A_\kappa e^{\kappa t}.     \tag{3}
\]
This step uses no geometric window estimate. For the distinct nontrivial zeros let \(z_\rho=\rho-1/2\) and let \(m_\rho\) be the multiplicity. The integrated explicit formula gives
\[
 R(t)=\sum_\rho\frac{m_\rho e^{z_\rho t}}{\rho(1-\rho)}+O(e^{-t/2})
 \quad(t\ge1).
\]
The bounded factor in the remainder is \(\log(2\pi)-\sum_{\ell\ge1} e^{-2\ell t}/[2\ell(2\ell+1)]\). The zero count gives \(\sum_\rho m_\rho/|\rho(1-\rho)|<\infty\), hence local uniform absolute convergence. [Principal explicit formula and normalization](XiPrimeRampShortWindows.md#from-the-prime-ramp-to-a-fixed-window)

For each distinct right-hand pair \(z=d\pm i\gamma\), \(d>\kappa,\ \gamma>0\), put \(a=\pi/\gamma\). There are no real nontrivial zeros. Ingham's estimate at \(\sigma=1/2+\kappa\) has height exponent \(3(1-\sigma)/(2-\sigma)<1\), up to logarithms. Summing dyadically gives \(r=\sum a<\infty\). Use one probability \((\delta_0+e^{-da}\delta_a)/(1+e^{-da})\) per pair. Its transform \(\int e^{zu}\,d\mu(u)\) vanishes at both members. The convolution of all factors exists as the law of a sum of independent variables in \([0,a]\), with support in \([0,r]\). Bounded convergence computes the transform, so every designated pair is killed. The empty product is the point mass at zero. [Ingham's density theorem](https://doi.org/10.1093/qmath/os-11.1.201) · [Two-point filter for the principal ramp](XiPrimeRampShortWindows.md)

Convolve this law with the uniform probability density on \([-r-1,r+1]\). The resulting \(k_\kappa\) is bounded above by \(c_\kappa=1/[2(r+1)]\) everywhere and equals \(c_\kappa\) on \([-1,1]\) almost everywhere. It has support in \([-H,H]\), \(H=2r+1\), and retains every transform zero just constructed. Its transform throughout \(|\Re z|\le1/2\) has absolute value at most \(e^{H/2}\). For \(t\ge H+1\), integrate the explicit formula termwise. All surviving terms have \(\Re z_\rho\le\kappa\), so their absolute sum is at most a constant depending on \(\kappa\) times \(e^{\kappa t}\). The integrated remainder is \(O_\kappa(e^{-t/2})\). This proves (3).

On a window from (2) with \(\epsilon=\kappa\), take \(v+H\le t\le 3v/2-H\). On the shifted support of \(k_\kappa\), \(R\le U=e^{\kappa(t+H)}\). Since \(|R|\le 2U-R\) there, the lower half of (3) gives
\[
   c_\kappa\int_{t-1}^{t+1}|R(y)|\,dy
          \le 2e^{\kappa(t+H)}+A_\kappa e^{\kappa t}.                       \tag{4}
\]
The density floor bounds the entire local absolute integral, including negative excursions of the ramp. In the normalized-interval Lean statement the domination coefficient is \(2c_\kappa\), since the uniform probability on \([-1,1]\) has density \(1/2\). [Lean measure and interval inequalities](WeilCenteredRampAveraging.lean)

## Testing the signed ordinary-prime discrepancy

Write \(L=\partial_t^2-1/4\). As distributions on \(t>0\),
\[
             LR=\sum_{m\ge2}\frac{\Lambda(m)}{\sqrt m}\delta_{\log m}
                           -e^{t/2}\,dt .                                    \tag{5}
\]
Indeed the normalized ramp from \(m\) is \(\Lambda(m)(e^{t/2}/m-e^{-t/2})\mathbf{1}_{t\ge\log m}\). Its value is continuous at the breakpoint, its derivative jumps by \(\Lambda(m)/\sqrt m\), and \(L\) kills it elsewhere. The affine-in-\(t\) term \((1+\gamma_E-t)e^{t/2}\) contributes \(-e^{t/2}\). The sum is locally finite. In particular a direct ordering of ramps is inadequate here. For any nonzero compact smooth \(h\), the integral of \(Lh\) against \(e^{t/2}\) is zero, and \(Lh\) cannot vanish identically. Thus a real \(Lh\) must take both signs. Estimate (4) permits exactly these tests.

Use the fixed even smooth probability \(\phi\) of support radius \(1/2\) in the Schur criterion. Set \(T_n=w_n=\log\log(n+e^e)\), \(a_n=2/T_n\), and let \(\eta_n\) be the convolution of \(n\) uniform probabilities on \([-a_n,a_n]\). Put
\[
 b_n=\tfrac12+na_n,\quad h_0=\phi*\phi,\quad
 \lambda_n=\eta_n*\eta_n,\quad h_n=h_0*\lambda_n,\quad
 P_n=\int h_n(u)e^{u/2}\,du .
\]
Thus \(\mathrm{supp}\,h_0\subset[-1,1]\) and \(\lambda_n\) is a probability on \([-2na_n,2na_n]\). Write \(s_{\max}=2(n-b_n)\), \(J_n^{\rm end}=[s_{\max}-w_n,s_{\max}]\). Define the signed reading
\[
 \Delta_n^{\rm pr}(s)=P_n e^{s/2}
                   -\sum_p\frac{\log p}{\sqrt p}\,h_n(\log p-s).
\]
The maximum of its absolute value on the prescribed nodes in \(J_n^{\rm end}\) is \(M_n^{\rm pr}\). Replacing the prime sum by the von Mangoldt sum defines \(\Delta_n^\Lambda\). Pairing (5) against \(h_n(\,\cdot-s)\) yields
\[
    -\Delta_n^\Lambda(s)
      =\int d\lambda_n(y)\int R(t)(Lh_0)(t-s-y)\,dt .                       \tag{6}
\]
All tests used here are supported in \(t>0\) for sufficiently large \(n\). Fubini applies by compact support and local continuity of \(R\). Moving the derivatives onto the fixed \(h_0\) makes the constant \(\|Lh_0\|_\infty\) independent of the radius.

Choose a good start \(v\) in (2) and the integer \(n=\lfloor5v/8\rfloor\). Then \(2n=5v/4+O(1)\). For every \(s\in J_n^{\rm end}\) and \(y\in\mathrm{supp}\,\lambda_n\),
\[
         [s+y-1,s+y+1]\subset[2n-4b_n-w_n,2n].
\]
Since \(4b_n+w_n=o(n)\), this last interval lies inside \([v+H,3v/2-H]\) for all sufficiently large good \(v\) at fixed \(\kappa\). The integer rounding and both margins are also formalized for any sublinear support loss. [Lean radius selection](WeilCenteredRampRadii.lean)

Inserting (4) at the center \(s+y\) in (6) now gives \(\sup_{s\in J_n^{\rm end}}|\Delta_n^\Lambda(s)|\le B_\kappa e^{2\kappa n}\). The constant is independent of the chosen window, of \(n\), and of \(s\).

The proper prime powers change the signed reading by \(1/2+o(1)\), uniformly in this same interval. In detail, partial summation from the ordinary prime number theorem gives \(\sum_p(\log p)/p\,h_0(2\log p-q)=1/2+o(1)\) as \(q\to\infty\). Its main term is \(\int h_0(2\log u-q)\,du/u=1/2\). The error is \(o(1)\) times the fixed integral of \(|h_0|+2|h_0'|\). All \(q=s+y\) in the \(\lambda_n\) average tend uniformly to infinity. For powers \(p^j,\ j\ge3\), the weights \((\log p)p^{-j/2}\) are summable and \(\|h_n\|_\infty\le\|h_0\|_\infty\). Each fixed \(p^j\) eventually lies below the common support. This proves
\[
            \sup_{s\in J_n^{\rm end}}|\Delta_n^{\rm pr}(s)|
                         \le B_\kappa e^{2\kappa n}+O(1).                     \tag{7}
\]
Take \(\kappa_j\downarrow0\). For each \(j\), choose a good \(v_j\) sufficiently late that the support inclusions hold, \(n_j>n_{j-1}\), and the constant in \(1+M_{n_j}^{\rm pr}\le C_{\kappa_j}e^{2\kappa_j n_j}\) satisfies \(\log C_{\kappa_j}\le\kappa_j n_j\). Equation (2) permits this order of choices even if the filter radii or constants grow arbitrarily fast. The nonnegative logarithmic rate is then at most \(3\kappa_j\), proving (1).

## Return to the full form and dependence on the arithmetic input

The existing terminal sampling theorem gives \(\lim_n n^{-1}\log(1+M_n^{\rm pr})=2\sup_\rho|\Re\rho-1/2|\). A single fixed off-line quartet would force exponential growth of the terminal maximum at **every** sufficiently large radius. Equation (1) rules this out. This proves RH by the Schur probes. The square-sum identity for the full Weil form now gives physical deficit zero, and the rational residual-corrected deficits satisfy \(D_n\le5\) on all integer radii. The original fixed-window strict-floor and truncation arguments then imply existence of strictly positive residual-corrected certificates on each fixed window. These last conclusions use the RH consequence *after* the prime estimate. Estimate (7) itself concerns the terminal readings. The older grid extending to small displacements is covered by its separate detection theorem. [Terminal detection and the full-window grid](WeilCenteredSparseFrequencyProbes.md) · [Quantitative Schur truncation](WeilCenteredQuantitativeTruncation.md) · [Strict floors and corrected certificates](WeilCenteredSchurExhaustion.md)

A weaker target for an arithmetically independent proof follows from the same argument. It would suffice to find \(v_j\to\infty\) with \(\log(1+\int_{v_j}^{3v_j/2}R_+(t)\,dt)=o(v_j)\), where \(R_+=\max(R,0)\). Indeed \(\int k_\kappa|R|=2\int k_\kappa R_+-\int k_\kappa R\) for the translated averages, and \(0\le k_\kappa\le c_\kappa\). Throughout the interior in (4), its left side is at most \(2c_\kappa\int_v^{3v/2}R_+(t)\,dt+A_\kappa e^{\kappa t}\). Equations (6)–(7) and the same diagonal choice give (1). A signed integral of \(R\) permits cancellation between positive and negative excursions and cannot replace this estimate by the same argument. The sources inspected give cofinal positive-part control through (2). With that geometric input excluded, the positive mass has exact exponential rate \(3\sup_\rho|\Re\rho-1/2|/2\). A separate arithmetic estimate bounds its window mean by \(0.01\) for every real \(16\le v\le30\). An upper bound of rate zero on an unbounded sequence remains open here. [Positive mass, signed cancellation and finite-height bounds](WeilCenteredRampPositiveMass.md)

The arithmetic extraction, divisor filter, distribution identity, sample bound and Schur return are analytical arguments. Lean checks the measure inequality used in (4), including its interval normalization, and the cofinal radius selection with sublinear support loss. [Ramp averaging](WeilCenteredRampAveraging.lean) · [Integer radii](WeilCenteredRampRadii.lean) End-to-end Lean verification of the composite and independent human review are `NOT_RUN`. No growing sequence of certificate matrices was executed.
