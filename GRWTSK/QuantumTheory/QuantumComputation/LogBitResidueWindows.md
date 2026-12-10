# How much of a public residue can predict a logarithm bit?

Authors: grwtsk contributors

Let $p$ be prime, let $H=\langle g\rangle\subseteq\mathbb F_p^*$ have odd prime order $q$, and let $e$ be uniform on $0,\ldots,q-1$. The target sign is $w(e)=(-1)^e$. Consider predictors that see specified binary windows or comparisons of public transforms of $g^e$. On infinitely many such groups, every decoder of a single contiguous window of at most $(0.354-\varepsilon)\log_2 p$ bits has negligible correlation, uniformly in the window position. This includes decoders with unlimited computation, group-dependent advice, arbitrary public powering by a nonzero exponent modulo $q$, and a Möbius transform before the readout. Several windows, rational transforms and ordinary comparisons admit the quantitative bounds below. [Explicit total logarithm-bit problem](EncodedLogBit.md) · [Related result for shifted multiplicative-character probes](LogBitSpectralRecovery.md)

## Completion on the exponent and the public residue

Write $\mathrm e_N(x)=\exp(2\pi i x/N)$. On any finite abelian group use normalized Fourier coefficients and write $\|f\|_A=\sum_k|\widehat f(k)|$. Set $L_N=4+\log(2N)$ with natural logarithm. For any real $\theta$, the function $x\mapsto\exp(2\pi i\theta x)$ on the $N$ canonical residues has Fourier norm at most $L_N$. The geometric sum bounds its coefficient at $k$ by the minimum of one and $1/(2\operatorname{dist}(N\theta-k,N\mathbb Z))$, interpreting zero distance as giving the bound one. There are at most two grid points at distances in each half-open annulus $[j,j+1)$. Summing the harmonic tail proves the claim, including grid frequencies. In particular $\|w\|_A\le L_q$ and its mean is $1/q$. For $u\ne0\bmod q$, reindexing by $e\mapsto ue$ preserves both quantities.

Choose rational functions $R_1,\ldots,R_r$ over $\mathbb F_p$. Write $D$ for the sum of their degrees, using the maximum of numerator and denominator degrees in lowest terms for each function. Assume $1\le D<p$. All features use a common $Y=g^{ue}$ for some public $u\ne0\bmod q$. At any pole one may use a public fallback value. For any complex readout $F$ on $\mathbb F_p^r$ with $|F|\le1$, put $A=\|F\|_A$. Then
$$
 \left|\mathbb E_e w(e) F(R_1(Y),\ldots,R_r(Y))\right|
 \le \frac Dq+
   A L_q\frac{2(D+1)\sqrt p+D+1}{q}. \tag{1}
$$

Remove all finite poles of the individual features first. Their total contribution to the original bounded readout is at most $D/q$. Expand $F$ in additive characters on $\mathbb F_p^r$. Each frequency vector yields a single phase $\mathrm e_p(R(Y))$ for $R=\sum_j t_j R_j$, of degree at most $D$. A constant combination, even one produced by algebraic dependence among the features, contributes at most $(D+1)/q$ against $w$ on the restricted domain, by its full-domain mean. For a nonconstant combination, expand the reindexed $w$ into its multiplicative characters on $H$. To bound one term, extend its character to $\mathbb F_p^*$ and average its extensions over the $(p-1)/q$ characters trivial on $H$. Orthogonality restricts the resulting complete sums exactly to $H$ before normalization by $q$.

Each complete sum has multiplicative argument $X$ and additive argument $R(X)$. The nonconstant $R$ has a pole on the projective line, with order between one and $D<p$. A function of the form $c(S^p-S)+d$ with $c\ne0$ has all pole orders divisible by $p$. The additive hypothesis of the mixed Weil bound therefore holds for every multiplicative twist, including the trivial one. It bounds the modulus of the complete sum by $2(1+D)\sqrt p$. Excluding zero and any additional points where an individual feature had a canceled pole costs at most $D+1$. Summing the absolute Fourier coefficients of $w$ and $F$ proves (1). [Mérai, Shparlinski and Winterhof, arXiv:2211.08452v1, Lemma 3.1](https://arxiv.org/pdf/2211.08452v1#page=8)

A Möbius transform $(aX+b)/(cX+d)$ with $ad-bc\ne0$ has degree one. Formula (1) also covers shifts, dilations and inversion, and low-degree rational expressions in the common powered residue. In particular $u$ can have arbitrarily large canonical degree as a field exponent. It disappears by reindexing the *subgroup* before applying the rational-function estimate.

## Arbitrary decoders of contiguous windows

A window following $R_j$ returns $v_j=\lfloor [R_j(Y)]_p/B_j\rfloor\bmod K_j$, where $B_j=2^{a_j}$ gives its starting bit, $K_j=2^{k_j}$ gives its $k_j$-bit alphabet, and $[\cdot]_p$ is the representative in $[0,p)$. Use windows within the $\lceil\log_2p\rceil$-bit encoding. An arbitrary bounded decoder $f$ of the joint window values has Fourier norm at most $2^{k/2}$ on $\prod_j\mathbb Z/K_j$, where $k=\sum_j k_j$. This follows from Parseval and Cauchy–Schwarz even when some outcomes never occur. Its pullback to $\mathbb F_p^r$ satisfies
$$
 A\le \|f\|_A\prod_{j=1}^r L_{B_j}L_p
 \le 2^{k/2}L_p^{2r}. \tag{2}
$$
Indeed for one window character $v\mapsto\mathrm e_K(tv)$, put $P=BK$. On $\mathbb Z/P$ its staircase $x\mapsto\mathrm e_K(t\lfloor x/B\rfloor)$ has nonzero Fourier coefficients only at $s=t\bmod K$, by summing the complete $K$ blocks. There the coefficient is $B^{-1}\sum_{b=0}^{B-1}\mathrm e_P(-sb)$. As $s=t+jK$ ranges over those frequencies, the coefficients are precisely an off-grid $B$-point transform up to the frequency sign. Their absolute sum is at most $L_B$. Restrict each harmonic $\mathrm e_P(sx)$ to the $p$ canonical integer representatives and apply the off-grid bound again, giving $L_B L_p$. Tensoring the characters and summing the decoder coefficients proves (2). No divisibility relation between $P$ and $p$ is assumed.

For $q\ge p^\tau$, $\tau>1/2$, bounded $r$ and $D=\operatorname{poly}(\log p)$, equations (1)–(2) give correlation $p^{-\varepsilon/2}\operatorname{poly}(\log p)$ whenever $k\le(2\tau-1-\varepsilon)\log_2p$. The same conclusion with a smaller positive saving holds when $r=o(\log p/\log\log p)$. Several runs of bits on the same residue may be treated as separate windows, including overlapping runs. A randomized predictor with a bounded conditional response in $[-1,1]$ has success probability $(1+\mathbb E[wF])/2$. An inverse-polynomial advantage is thus impossible in this range. The constants are uniform in all public coefficients, positions and group-specific decoder choices.

The published Baker–Harman bound on prime factors of $p-1$ supplies infinitely many instances for every fixed window fraction below $0.354$. Theorem 1 of Runbo Li's preprint states an improved largest-factor exponent $0.679-\eta$ for each sufficiently small fixed $\eta>0$. Using that result in (1)–(2) gives every fixed window fraction below $0.358$. Neither application requires infinitely many safe primes. [Baker and Harman, *Shifted primes without large prime factors*, 1998](https://www.impan.pl/en/publishing-house/journals-and-series/acta-arithmetica/all/83/4/110107/shifted-primes-without-large-prime-factors) · [Li, arXiv:2508.18285v1, Theorem 1](https://arxiv.org/pdf/2508.18285v1#page=2)

## Ordinary comparisons and many inexpensive tests

An interval of canonical representatives in $\mathbb Z/N$ has indicator of Fourier norm at most $L_N$, by the same geometric-series estimate on the nonzero frequencies. A bounded function constant on $t+1$ intervals therefore has norm at most $(t+1)L_N$. Consequently arbitrary postprocessing of polynomially many fixed threshold comparisons on **one** full transformed residue is covered by (1), irrespective of its bit length. The same applies to thresholds on a single contiguous window by substituting this interval bound for $\|f\|_A$ in (2). Evaluation may select among a fixed polynomial-size pool of thresholds adaptively because the whole answer remains constant between consecutive distinct thresholds.

Comparing two canonical residues directly also costs little in this norm. For $J(x,y)=[x<y]$ on $\mathbb F_p^2$, its Fourier coefficient at $(a,b)$ for $b\ne0$ is
$$
 \widehat J(a,b)=
 \frac{\mathrm e_p(-b)[a+b=0]-[a=0]}{p(1-\mathrm e_p(-b))}.
$$
For $b=0,a\ne0$ it is $1/(p(1-\mathrm e_p(-a)))$, and the zero coefficient is $(p-1)/(2p)$. These formulas follow by summing first in $y$. The harmonic tail gives $\|J\|_A\le 2 L_p$. Applying (1) with two rational transforms bounds this comparison, including after addition of public field constants. These estimates also apply to linear combinations of tests by multiplying the individual bounds by the absolute weights and summing. This permits polynomially many different public powers across distinct tests when the sum of absolute weights is polynomial in $\log p$.

For an adaptive tree one may instead expand its bounded response as the sum of its leaf values times the indicators of the outcomes down each path. For example a window-equality indicator has norm one on its alphabet, even if the window is very wide. Its complement has norm at most two. Products of outcome indicators multiply their pullback norm bounds, and the final bound sums over the explicit leaves. Each path must have a common powered base and bounded total rational degree to use (1). General polynomial-time branching programs may have exponentially many leaves. Testing every raw bit, or allowing an unconstrained circuit to use all residues, carries no small-norm guarantee from this analysis.

## Affine readouts below square-root subgroup size

When every $R_j$ is affine in a common $Y$, every nonconstant combined phase has the form $aY+b$. Put $B=\max_{a\ne0}|\mathbb E_{y\in H}\mathrm e_p(ay)|$. For each multiplicative character $\chi$ on $H$ and $a\ne0$,
$$
 \left|\mathbb E_{x\in H}\chi(x)\mathrm e_p(ax)\right|^2
 =\mathbb E_{u\in H}\chi(u)\mathbb E_{y\in H}\mathrm e_p(a(u-1)y)
 \le 1/q+(1-1/q)B.
$$
Expand the square and set $x=uy$. The term $u=1$ is one and every other inner mean has modulus at most $B$. Thus for these readouts the correlation is at most $A L_q\sqrt{1/q+B}$, also absorbing the constant-frequency term. The same argument with the complete Gauss-sum bound gives $A L_q\sqrt{p}/q$ by direct character completion for affine phases. [Lean proof of the finite ratio substitution](LogBitResidueWindows.lean)

For each fixed $\delta>0$, Bourgain and Konyagin give $B\le p^{-\gamma(\delta)}$ whenever $q\ge p^\delta$, with $\gamma(\delta)>0$. In particular a fixed number of windows totaling at most $c\log_2 p$ bits has power-saving parity correlation for every $c<\min(\delta,\gamma(\delta))$ throughout these subgroups. This second bound applies even below $q=\sqrt p$. A common inverse or power can again be absorbed into $u$. [Bourgain and Konyagin, *Estimates for the number of sums and products and for exponential sums over subgroups in fields of prime order*, Theorem 2.1](https://www.numdam.org/item/10.1016/S1631-073X%2803%2900281-4.pdf#page=5)

## Information retained by a wider window

There is a nonuniform upper bound for comparison. Choose a random affine permutation $y\mapsto ay+b$ of the field, with $a\ne0$, and extract any one $k$-bit window. Every pair of distinct inputs maps to a uniform ordered pair of distinct canonical residues. Each window bin contains at most $p/K+B$ residues by separating complete periods from the remaining partial period. Since $BK\le2^{\lceil\log_2p\rceil}<2p$, its occupancy is at most $3p/K$. The collision probability for any pair is therefore at most $3p/((p-1)K)$. In a bin with $u$ positive and $v$ negative signs, a majority decoder makes $\min(u,v)$ mistakes, at most $\binom{u+v}{2}$. Averaging over affine permutations shows that some permutation and group-specific decoder have error fraction at most
$$
 \frac{3p(q-1)}{2(p-1)2^k}.
$$
Thus a suitable $\log_2 q+O(\log(1/\varepsilon))$-bit window, when available, can retain enough information for error $\varepsilon$ using an unrestricted table. This existence proof supplies neither the table nor a uniform polynomial-time algorithm to evaluate it. The lower bounds concern precisely the observed statistics and do not separate ordinary P from BQP.

## Verification

Lean 4.34.1 checked the finite group double-sum reindexing behind the small-subgroup argument with warnings as errors against Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. Native module replay passed. The transitive axioms of `twisted_ratio_sum` are `propext`, `Classical.choice` and `Quot.sound`. The Fourier interpolation, completion, asymptotic consequences and decoding bounds are analytic. The Python fixture tests 168 window spectra and all 435 comparator coefficients for three small primes. It checks multiplicative twisting and completion, including a pole on a subgroup, using finite Fourier sums with floating-point tolerance. Four affine collision averages are checked by exact integer enumeration. [Lean source](LogBitResidueWindows.lean) · [Finite verifier](../../../verification/log_bit_residue_windows.py)
