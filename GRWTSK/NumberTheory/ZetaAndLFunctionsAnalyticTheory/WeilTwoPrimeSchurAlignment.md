# Two-prime Schur alignment for the centered Weil form

Local mathematical attribution is **grwtsk contributors**. AI-assisted Lean formalization and certificate construction. The source baseline is the one-prime grouped transfer and affine Schur argument at commit `9d157d067d488ea278b5d25b960c66fa9d0148eb`. [Issue #1880](https://github.com/grwtsk/math/issues/1880) · [One-prime source](https://github.com/grwtsk/math/commit/9d157d067d488ea278b5d25b960c66fa9d0148eb)

## What the formal statements prove

| Source | Mathematical statement and consumer |
| --- | --- |
| [Alignment](WeilTwoPrimeSchurAlignment.lean) | `cut_closed` and `cuts_minimal` give the forced grid. `cell_action` certifies all 28 signed cell images. `graph_rayleigh` gives the sharp bound for the seven-cell adjacency form. |
| [Physical projection](WeilTwoPrimeSchurProjection.lean) | `compressed_adjoint`, `physical_commutes`, `prime_mixed_zero`, and `two_prime_mixed_zero` realize the shifts and broken-affine projection on Lebesgue $L^2(\mathbb R;\mathbb C)$. Orthogonal projection uses the actual physical mass. |
| [Integer checker](WeilTwoPrimeSchurPacket.lean), [cosine data](WeilTwoPrimeSchurCertificate.lean), [affine data](WeilTwoPrimeSchurAffineCertificate.lean), [matrix theorem](WeilTwoPrimeSchurMatrix.lean) | `floor_of_checked` derives a quantitative quadratic lower bound for **every** real realization inside the checked boxes. The three concrete witnesses cover the even and odd charged cosine matrices and the affine $K-10^{-10}G$. |
| [Arithmetic window](WeilTwoPrimeSchurWindow.lean) | `primeSum_eq_operator` identifies the repository's own von Mangoldt sum with the physical two-prime diagonal on a centered test. `complex_matrix_floor` covers complex coordinates, and `form_floor_of_enclosures` returns the checked matrices and a supplied analytic comparison to the original Weil form. |
| [Infinite tail](WeilTwoPrimeSchurTail.lean) | `power_tail` proves summability and the bound $T/m$ by a discrete telescoping argument. `moment_charge` bounds the energy of infinitely many rows from their finite moment majorant. Section 6 specifies the ten moments and their arithmetic amplitudes. |
| [Obstruction](WeilPrimeOrbitObstruction.lean), [return tables](WeilPrimeReturnData.lean), [path coverage](WeilPrimeReturnCharts.lean) | `infinite_of_threshold` exhibits infinitely many endpoints when $B\ge27/5$. `first_return_covered` applies the checked rational tables to arbitrary-length first-return words, including words started at any real point. The final recurrence argument for finiteness below the threshold is in Sections 7–8. |

The graph calculation and the integer Gram calculation are local constructions. The weighted-rate lower comparison uses the existing [compression algebra](WeilQuantumSchurCompression.lean). The argument returning the fixed-width estimate to the [original full form](WeilCenteredArithmetic.lean) uses the Fourier and tail estimates in Sections 3–6. Those analytic identifications and the generation of the transcendental interval endpoints are external to the Lean proof of the matrix signs. The result concerns a fixed window and its subwindows. Independent analytical review and novelty assessment are unperformed.

Write $A$ for the *full support width*. For every $\log 3<A<\log 4$, seven intervals suffice to align both prime translations and their adjoints. At $A=\log(7/2)$, every complex smooth compactly supported test in an interval of that width satisfies

$$
\boxed{\displaystyle \mathcal Q(f)\ \ge\ 10^{-10}\int_{\mathbb R}|f(x)|^2\,dx.}
$$

The verification uses signed arithmetic, physical mass and a bound on every omitted mode. A separate exact computation locates the first obstruction to a finite common interval partition for all active prime powers at width $\log(27/5)$.

## Formal verification

The project uses Lean 4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The twelve project modules in this continuation include the rewritten nonnegativity step in the one-prime source. The three concrete Gram decisions and the scalar endpoint comparisons have empty transitive axiom lists. The analytical theorems use the standard Lean foundations `propext`, `Classical.choice`, and `Quot.sound`.

The four build targets are `WeilTwoPrimeSchurWindow`, `WeilTwoPrimeSchurTail`, `WeilPrimeOrbitObstruction`, and `WeilPrimeReturnCharts`, under `GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory`. Their imports include the geometric, physical, and certificate modules. The coordinating [issue](https://github.com/grwtsk/math/issues/1880) records the exact publication revision, per-module kernel replay, and transitive audit.

## 1. The common partition

Set $u=\log2,\ v=\log3,\ \delta=v-u,\ r=A-u$. The lower strip $[0,r]$ and upper strip $u+[0,r]$ are disjoint. The shift $+u$ matches equally labeled points. The shift $+v$ goes from label $y$ below to label $y+\delta$ above whenever $0\le y\le r-\delta$. The middle interval has no prime neighbors. Every two-step return to the same strip changes its label by $0$ or $\pm\delta$.

In this range $\delta<r<2\delta$. Indeed $A<2u$ and $3u<2v$ follows from $8<9$. Thus the endpoint labels below are exactly $0,r-\delta,\delta,r$, in that order. They come from the endpoint label $0$, the label $r$ above, their $u$-matches, and one $v$-step in each direction. No other neighboring label stays in the strip. Adding $u$ gives all upper endpoints. In multiplicative coordinates $B=e^A$, the ordered endpoint closure is

$$
1,\quad B/3,\quad 3/2,\quad B/2,\quad
                 2,\quad 2B/3,\quad 3,\quad B .
$$

Every listed point is forced, so eight endpoints and seven cells are exact. At $B=7/2$ the list is $1,7/6,3/2,7/4,2,7/3,3,7/2$.

| Forward shift | Matched cells, numbered from the left | Adjoint                  |
|:--------------|:--------------------------------------|:-------------------------|
| $+u$          | $1\to5,\quad 2\to6,\quad 3\to7$       | reverses all three pairs |
| $+v$          | $1\to7$                               | reverses this pair       |

Splitting each cell into $m$ equal pieces gives $7m$ cells and $14m$ broken-affine coordinates. Subdivisions need only agree on matched cells. Each extra seed cut has at most four points in its orbit. Closing $k$ additional cuts therefore gives at most $7+4k$ cells.

## 2. Reduction of the prime operators

Work on $L^2[0,A]$, extend by zero, and put $S_d f(x)=f(x-d)$ on the window. Its adjoint is $S_{-d}$. Let $E$ be the physical $L^2$-orthogonal projection onto all independent affine functions on the cells. A translated affine piece occupies a whole matched cell, or is zero. The table proves invariance of $\operatorname{ran}E$ under all four shifts. For $w\perp\operatorname{ran}E$ and $y\in\operatorname{ran}E$, $\langle S_d w,y\rangle=\langle w,S_{-d}y\rangle=0$. Hence $E$ commutes with each orientation individually. For $p=2,3$, write

$$
P_p=w_p(S_{\log p}+S_{-\log p}),\qquad w_p=\frac{\log p}{\sqrt p}.
$$

The two mixed blocks satisfy $(I-E)P_pE=EP_p(I-E)=0$. This proof also applies to any fixed degree of broken polynomials with matched refinements.

The graph of $P=P_2+P_3$ is a four-vertex path $5,1,7,3$ with edge weights $w_2,w_3,w_2$, the edge $2,6$ of weight $w_2$, and the isolated cell $4$. Each component acts identically on the local interval coordinate. On the path, reflection yields two $2\times2$ real symmetric matrices with diagonal entries $0,\pm w_3$ and off-diagonal $w_2$. Thus the physical norm is exactly

$$
p_*=\frac{w_3+\sqrt{w_3^2+4w_2^2}}2
                  \in(0.90092761,0.90092762).
$$

## 3. Signed transfer and the retained matrix

With $c=\gamma+\log(8\pi)+\pi/2$, the bounded lower operator uses the positive transfer rates $a_j=2j+1/2$, $0\le j<M$. For each group $g$ put

$$
W_g=\sum_{j\in g}2/a_j,\qquad b_g^2=\frac{\sum_{j\in g}2a_j}{W_g},
 \qquad c_g=W_g b_g/2,\qquad \alpha=\sum_gW_g-c .
$$

Jensen’s inequality for $x\mapsto z/(x+z)$, $z\ge0$, gives the grouped lower Fourier multiplier $W_g z/(b_g^2+z)$. The discarded original rates have nonnegative transfer energy. On the original smooth test domain this proves

$$
\mathcal Q(f)\ge\langle f,Hf\rangle,\qquad
 H=\alpha I-P+R-\sum_g c_g C_{b_g},\qquad
 R(x,y)=2\cosh((x-y)/2),\quad C_b(x,y)=e^{-b|x-y|}.
$$

In the original form the transfer is the integral $\int_0^\infty e^{-t/2}(1-e^{-2t})^{-1}\|\tau_t f-f\|_2^2\,dt$ on the full line. To it one adds $-c\|f\|_2^2+\langle f,(R-P)f\rangle$. The two signed pole orientations together have eigenvalues $A\pm2\sinh(A/2)$ on their span. The lower one is negative. The original $\Lambda(p^k)/\sqrt{p^k}$ convention counts exactly $2$ and $3$ in this window. Translation of a test preserves its autocorrelation, norm, and pole pairing.

For a cell of length $h$, use $\phi_0(s)=1,\ \phi_1(s)=2s/h-1$. With synthesis $T_E$, its mass block in $G=T_E^*T_E$ is $\operatorname{diag}(h,h/3)$. A matched pair contributes $w_p G_{\rm cell}$ to each transposed position in $T_E^*P_pT_E$. On putting $p^\pm_i=\int\phi_i(x)e^{\pm x/2}\,dx$, the pole matrix is $p^+(p^-)^t+p^-(p^+)^t$. Thus the retained form is

$$
K=T_E^*HT_E=\alpha G-P_{2,E}-P_{3,E}+R_E-\sum_g c_g C_{b_g,E}.
$$

## 4. Physical entries and complementary estimates

The affine fixture supplies all lower-triangular entries of these six real symmetric matrices, including the summed kernel matrix and $K$, with denominator $2^{150}$. It uses two equal subdivisions of each original cell, for 28 physical coordinates.

For the exponential integrals put $m_d=\int_0^h\phi_d(s)e^{-bs}ds$. Explicitly

$$
m_0=(1-e^{-bh})/b,\qquad
 m_1=2[1-(1+bh)e^{-bh}]/(h b^2)-m_0 .
$$

The right-end moment equals $(-1)^d m_d$. For distinct ordered cells the kernel entry is the right-end moment of the left cell times the left-end moment of the right cell times $e^{-b\,\mathrm{gap}}$. Reflection kills the same-cell cross entry. The two diagonal entries are

$$
2h/b-2m_0/b,\qquad
  2h/(3b)+2\bigl(1/b+2/(b^2h)\bigr)m_1 .
$$

They follow by integrating the kernel against $1$ and $2s/h-1$, or by solving $y''-b^2 y=-2b\phi_d$ with the two decaying-exterior boundary conditions.

### An affine complementary bound

Write $\beta(z)=\sum_g W_g z/(b_g^2+z)-c$. For zero cell means, the compression of $H-\mu I$ is bounded below by

$$
d_E=\beta((\pi/h_{\max})^2)+A-2\sinh(A/2)-p_*-\mu .
$$

Indeed, $C_b$ is the restricted full-line inverse $2b(-\partial_x^2+b^2)^{-1}$. Its variational supremum enlarges when $H^1$ competitors may break at every cell boundary and the exterior is freed. The enlarged inverse on each cell has Neumann boundary conditions. In its cosine basis a mean-zero input has first squared frequency at least $(\pi/h_{\max})^2$. The positivity of each $c_g$ and monotonicity of $\beta$ give the bound. Orthogonality to the affine space implies zero cell means. At $\mu=10^{-10}$ the recorded $d_E>0.39651288$.

### The one-sided affine Schur gate

Put $V=R-\sum_g c_g C_{b_g}$. Interpolation on each cell and two Poincaré inequalities give

$$
b_E=\frac{h_{\max}^2}{\pi^2}\left(\sum_g W_g b_g^2+\frac{A+2\sinh(A/2)}4\right)
 \ \ge\ \lVert (I-E)V\rVert.
$$

In fact $\lVert (C_b f)''\rVert\le2b\lVert f\rVert$ by its full-line multiplier, and $(Rf)''=Rf/4$. For interpolation error, the error vanishes at both endpoints and its derivative has mean zero. Projection is at least as accurate as interpolation. The contact and prime mixed terms vanish, so the mixed charge is at most $2b_E\lVert Ef\rVert\lVert (I-E)f\rVert$. For any complementary floor $d>0$ after subtracting $\mu I$, square completion suffices if $K\succeq(\mu+b_E^2/d)G$.

At 28 coordinates the derivative allowance exceeds $8.79\times10^8$. The successful whole-window decision on the following pages uses a second, cosine projection of the same grouped operator. It pays the mixed prime and compact contributions for that projection explicitly. The 28-coordinate sign is an additional retained-matrix check.

## 5. A whole-window decision at $A=\log(7/2)$

Use $M=524\,288$ original rates. Indices below $1536$ are singletons. Starting at $j\ge1536$, group up to but excluding $\min(M,\lfloor101j/100\rfloor)$. This gives $2126$ groups with largest-to-smallest original rate ratio at most $\lambda=101/100$. For a group $[j,k)$ the weighted squared-rate budget is the integer $(k-j)(2(k+j)-1)$.

Use the orthonormal Neumann cosines $e_j(x)=v_j\cos(t_jx)$, $t_j=j\pi/A,\ z_j=t_j^2,\ v_0=A^{-1/2},\ v_{j>0}=(2/A)^{1/2}$. All terms preserve midpoint reflection. Within parity $s=(-1)^j$ define

$$
\begin{aligned}
 U_s(z)&=\sum_g c_g(1-s e^{-b_gA})\frac{z}{b_g^2+z},\\
 L_s(t)&=U_s(t^2)+\sum_{p\in\{2,3\}}w_p t\sin(t\log p)
             -\frac{s\cosh(A/2)-1}{2(t^2+1/4)} .
 \end{aligned}
$$

For unequal indices $k,j$ of this parity the *signed* physical coefficient is

$$
H_{kj}=2v_kv_j\,\frac{L_s(t_k)-L_s(t_j)}{z_k-z_j}.
$$

To derive it, integration of the exponential kernel on either side of $x=y$ gives

$$
C_b e_j(x)=\frac{2b e_j(x)-v_j b(e^{-bx}+s e^{-b(A-x)})}{b^2+z_j}.
$$

The diagonal bulk becomes $\beta(z_j)$. The remaining boundary matrix equals the sum of rank-one Grams with entries

$$
2v_kv_j\sum_g\frac{c_g(1-s e^{-b_gA})b_g^2}
                         {(b_g^2+z_k)(b_g^2+z_j)} .
$$

The shift overlap on $[\log p,A]$ gives the sine divided difference by product-to-sum. The pole entry is $v_kv_j(s\cosh(A/2)-1)/[(z_k+1/4)(z_j+1/4)]$. These three identities give $L_s$. On the diagonal use the displayed Gram, pole entry and $\beta(z_j)$, then subtract the prime entries

$$
w_p v_j^2\big[(A-\log p)\cos(t_j\log p)-\sin(t_j\log p)/t_j\big]\quad(j>0),
 \qquad 2w_p(A-\log p)/A\quad(j=0).
$$

### Infinite complementary block

Retain $0\le j\le N=56$. Every gamma boundary Gram is positive semidefinite. With the exact physical prime norm, the lower pole eigenvalue, and the monotonicity of $\beta$, every complementary mode together satisfies the compression inequality

$$
H-\mu I \succeq d I,\qquad
 d=\beta(z_{57})+A-2\sinh(A/2)-p_*-\mu>2.14007966,\qquad \mu=10^{-10}.
$$

Here the inequality is restricted to the orthogonal complement. The generator uses the certified lower dyadic endpoint of $d$. The residual matrix $J$ contains every signed entry $H_{kj}$ with $N<k\le T=3072$ and $j\le N$ in the given parity.

## 6. Bounding every row beyond 3072

For $k>T$, $|L_s(t_k)|\le B_0t_k$ with $B_0=3$. To see this, $c_g\le\lambda\,\#g$ and $b_g\ge a_j/\lambda$ for each $j\in g$. The decreasing-integrand comparison bounds $\sum_j t^2/((a_j/\lambda)^2+t^2)$ by $1+\pi\lambda t/4$. Thus the part without an exponential is at most $\lambda(1+\pi\lambda t/4)$. The exponential excess is at most $\lambda e^{-A/(2\lambda)}/(1-e^{-2A/\lambda})$. Add $t(w_2+w_3)$ and $(1+\cosh(A/2))/(2(t^2+1/4))$. Division by $t$ and evaluation of the constant terms at $t_T$ gives the strict bound used in the computation.

For a low vector $x$ in one parity write $Z=z_N,\ \rho=Z/z_T$, and form the real coordinate vectors

$$
X_{m,j}=v_j(z_j/Z)^m,\qquad Y_{m,j}=X_{m,j} L_s(t_j).
$$

Expand $(1-z_j/z_k)^{-1}$ through powers $m=0,1,2,3$, keeping its exact geometric remainder. The following table gives terms $C(T/k)^e |F(x)|$ whose sum majorizes $|(Hx)_k|/v_k$. In the last two rows $|F(x)|=\lVert x\rVert$.

| Functional $F$  | $C$                                        | $e$    | weight $\omega$ |
|:----------------|:-------------------------------------------|:-------|:----------------|
| $X_m^t x$       | $2 B_0\rho^m/t_T$                          | $2m+1$ | $(9/50)^m/2$    |
| $Y_m^t x$       | $2\rho^m/z_T$                              | $2m+2$ | $(9/50)^m/4$    |
| norm, remainder | $2B_0\rho^4\lVert X_4\rVert/[t_T(1-\rho)]$ | $9$    | $1/100$         |
| norm, remainder | $2\rho^4\lVert Y_4\rVert/[z_T(1-\rho)]$    | $10$   | $1/100$         |

For the remainder, bound the individual denominators below by $1-\rho$, then apply Cauchy–Schwarz. For the leading terms the signed coordinate sums stay inside the absolute value. With $\Omega=\sum\omega$ over the ten rows, weighted Cauchy and $\sum_{k>T}(T/k)^{2e}\le T/(2e-1)$ give the tail form

$$
x^*D x=\frac{2T}{A}\sum_{\rm rows}\frac{\Omega C^2}{\omega(2e-1)}\,|F(x)|^2
          \ \ge\ \sum_{\substack{k>T\\(-1)^k=s}} |(Hx)_k|^2 .
$$

The formal tail check gives a second derivation of the integral-test allowance. Write $m=2e-1$, $t=T+k$, and $b_k=(T/m)(T/t)^m$. Bernoulli's inequality gives $(1+1/t)^m\ge1+m/(t+1)$. Multiplication by the positive factor $(T/m)(T/(t+1))^m$ gives

$$
\left(\frac{T}{t+1}\right)^{m+1}+b_{k+1}\le b_k.
$$

The partial sums telescope and $b_0=T/m$. This proves summability and the stated bound for every positive $T$ and positive integer $m$. Applying weighted Cauchy–Schwarz to each row before summing gives the infinite residual charge in `moment_charge`. Identifying the actual arithmetic rows with the displayed majorants still uses the kernel and prime coefficient formulas above.

The two norm terms contribute scalar multiples of the identity. This bound includes complex $x$. For each parity the executed finite decision is

$$
K_{\cos}-\mu I-(J^tJ+D)/d_{\rm low}\ \succ\ 0.
$$

Indeed the norm squared of the complete mixed vector is bounded by $x^*(J^tJ+D)x$. Minimizing the complementary quadratic $d_{\rm low}\lVert y\rVert^2-2\lVert y\rVert\lVert H_{\rm mix}x\rVert$ proves $H\succeq\mu I$ on all of $L^2[0,A]$.

| Exact integer replay                       |             Even |              Odd |
|:-------------------------------------------|-----------------:|-----------------:|
| Positive leading principal minors          |               29 |               28 |
| Lower bound on smallest physical LDL pivot | $0.000151918439$ | $0.003378475624$ |

The pivots describe the charged matrices in their stated coordinate order. The whole-window margin is the chosen $\mu$. All narrower support intervals inherit this floor by inclusion.

## 7. Exact obstruction for additional shifts

For the full arithmetic family, a finite endpoint-closed cell partition exists precisely when $e^A<27/5$ (for positive width). This statement concerns interval alignment. It has no implication of a sign change of the Weil form.

### Powers and two independent shifts

Truncated positive shifts satisfy $S_{ku}=S_u^k$ because every intermediate point stays between the two endpoints of the move. This identity also holds for the adjoints. Closing the endpoint set under $p$ therefore closes it under $p^k$. Each active prime power still has its own coefficient in the arithmetic form. The $4$-term has weight $(\log2)/2$ and positive overlap as soon as $A>\log4$. At equality its overlap has measure zero. For two shifts $u<v$ of irrational ratio, collapsing the $u$-chains projects the window to the circle of length $u$. A $+v$ edge has its source in the image of $[0,A-v]$ and implements rotation by $v\bmod u$. If $A<u+v$, the allowed arc misses an open interval (or there is no $v$ edge). The irrational orbit hits the missing arc in both directions with bounded gaps, by density and compactness. The undirected chains therefore have bounded length. Each lifted fiber has at most $\lfloor A/u\rfloor+1$ points. At $A\ge u+v$ the entire rotation lifts, yielding an infinite endpoint orbit. For primes 2 and 3 alone this threshold is $\log6$.

### The earlier obstruction from prime 5

Use multiplicative coordinates. Put $H_*=27/5,\ r_*=16/15,\ s_*=81/80,\ J=[1,r_*s_*]=[1,27/25]$. The following words list multiplication by a positive entry and division by the absolute value of a negative entry.

| Word from 1              | Net factor | Least and greatest prefix products |
|:-------------------------|:-----------|:-----------------------------------|
| $2,2,-3,2,2,-5$          | $r_*$      | $1,\ 16/3$                         |
| $3,-2,3,-2,-2,3,-2,3,-5$ | $s_*$      | $1,\ 81/16$                        |

Scale the first path by $x\in[1,s_*]$ and the second by $x\in[1,r_*]$. Both paths fit in $[1,H_*]$ since $(16/3)s_*=(81/16)r_*=27/5$. On $J$, multiply by $r_*$ below $s_*$, and divide by $s_*$ above it by reversing the second path. In log coordinates, identifying the ends of $J$, this is rotation by $\log r_*$ modulo $\log(r_*s_*)$. Irrationality follows because the prime exponent vectors $(4,-1,-1)$ and $(-4,4,-1)$ are linearly independent over $\mathbb Q$. Starting at 1 gives infinitely many endpoints at and above $H_*$.

### Finite return calculation for the converse

Examine paths from $J$ back to $J$ with intermediate coordinates outside its interior, in $[1,H_*]$. The exact rational enumeration gives the following positive net factors and their full starting sets. The last column repeats the enumeration with every relative prefix product required to be strictly below $16/3$.

| Net factor | Starting interval | With relative cap |
|:-----------|:------------------|:------------------|
| $1$        | $J$               | $J$               |
| $s_*$      | $[1,r_*]$         | $[1,r_*]$         |
| $r_*$      | $[1,s_*]$         | empty             |
| $r_*/s_*$  | $[1,s_*]$         | empty             |

The first column of factors lists those at least one. For the uncapped search the exact inverse domains are their translated images.

## 8. Why the return table gives the threshold

Here is a finite verification of the table. Start with $(f,I)=(1,J)$, where $f$ is the accumulated multiplier and $I$ is a possible interval of starting points. For each generator $q=2,3,5,1/2,1/3,1/5$, form $g=qf$ and $I'=I\cap[1/g,H_*/g]$. Record $I'\cap[1/g,(27/25)/g]$ as a return with factor $g$. Continue on $I'\cap[(27/25)/g,H_*/g]$. Discard empty intervals and continuations contained in an already visited interval with the same factor. For the capped table also discard $g\ge16/3$. Each continuation describes genuine paths and extends every possible first return by induction on word length. Including the common boundary in both cases is safe. The queues exhaust at 61 and 41 distinct continuing factors, respectively. The supplied verifier checks the joined rational intervals exactly.

Take any window top $B<H_*$. For $B<27/25$ every shift is inactive. For $B\ge27/25$ the window contains $J$. A component staying strictly above $J$ uses only 2 and 3, since a 5-edge has its lower endpoint at most $B/5<27/25$. Two-shift components there are uniformly finite by the circle argument at $H_*<6$.

On $J$, project to the circle and index each irrational rotation orbit by integers in the positive rotation direction. The full return table allows steps $0,\pm1,\pm2$ only. Multiplication by $r_*,s_*,r_*/s_*$ corresponds to $+1,-1,+2$. Consider an orbit point with representative

$$
\max(1,3B/16)<x<s_* .
$$

This is a nonempty open arc. A return beginning there has every relative prefix at most $B/x<16/3$. A $+1$ edge cannot cross from $x$ to its successor since multiplication by $r_*$ is excluded by the capped table, and $x/s_*<1$. The $+2$ edge starting at $x$ is also excluded. The only other forward edge that could cross this cut has length two and starts at the predecessor $xs_*>s_*$, outside its allowed starting interval. These statements cover the reverse edges by symmetry. Irrational rotation encounters this open arc in both directions with bounded gaps. The integer orbit graph consequently breaks into finite pieces. Identifying the two ends of $J$ has fibers of size at most two. Reattaching finitely many adjacent exterior components of bounded size preserves finiteness. Thus all starting points, in particular both endpoints, have finite closure below $H_*$.

Conversely, a finite partition whose space of independent cell polynomials reduces every shift must include each admissible translated cut. Translating a cell indicator, or its neighbor at an exterior endpoint, forces a jump at every such interior image. Finite endpoint closure is therefore necessary and sufficient for this class of partitions. At $H_*$ the infinite orbit proved above precludes them.

## 9. Verification and scope

The generator uses integer interval arithmetic at 150 dyadic fractional bits, correctly rounded decimal $\exp,\log$ with outward neighbors, a Machin formula for $\pi$, and an enveloping harmonic-sum expansion for $\gamma$. The Euler remainder argument appears below. It checks independent coefficient formulas, constant-test contractions, and positive complementary bounds. The replay subtracts a maximum absolute row-radius from each midpoint diagonal and checks every leading minor of that integer lower matrix by exact fraction-free elimination. This proves the inequalities for every matrix inside the input enclosures.

## 10. Relation between the two projections

The $28$-coordinate retained matrices use the aligned affine projection of Section 2. The $29$- and $28$-coordinate cosine sectors use a different projection. The mixed prime blocks vanish in the affine decomposition. The cosine verification includes their exact low and mixed entries, the physical norm of their sum on the complement, and an all-frequency tail bound.

There is also a direct quantitative corollary for the scalar affine gate of \#1880. The grouped operator itself satisfies $H\succeq10^{-10}I$ by Sections 5–6. Hence on *every* aligned mesh $K_m\succeq10^{-10}G_m$. For $m=2^{24}$ equal pieces on each of the seven cells, set $\mu'=5\times10^{-11}$. The same dyadic data, with $b_m$ scaled by $(2/m)^2$ relative to the 28-coordinate calculation, verify

$$
d_m=\alpha-p_*-b_m-\mu'>0,\qquad
                   \mu'+b_m^2/d_m<10^{-10}.
$$

This certifies the sufficient aligned gate at $\mu'$ without constructing its 234,881,024-coordinate dense matrix. The stronger $10^{-10}$ decision uses the small cosine matrices. This fine-mesh corollary depends on that independent retained lower bound for the same grouped operator.

At the coarser 28-coordinate mesh, writing $C=(I-E)HT_E$ and $D=(I-E)H|_{\operatorname{ran}(I-E)}$, one can also bound the exact Schur complement. For $0\le\nu<10^{-10}$, minimization over $w\perp\operatorname{ran}E$ gives

$$
K-\nu G-C^*(D-\nu I)^{-1}C\succeq(10^{-10}-\nu)G.
$$

The complementary estimate in Section 4 ensures invertibility, and for each retained coefficient vector $a$ the full bound applies to $T_Ea+w$. Both mixed prime summands in $C$ are identically zero.

## Certificate arithmetic and reproducibility

The maintained [verification source](../../../scripts/two_prime_schur/) uses Python's standard library. The canonical enclosures have inclusive integer endpoints on the grid $2^{-150}$. The affine Gram check consumes $K-10^{-10}G$. The cosine Gram checks consume the matrices *after* all retained, residual, and tail charges. For each scaled matrix, Lean checks the approximate integer Gram factor entrywise with diagonal allowance $2^{103}$ and uniform error $2^{95}$. Young's inequality bounds the error form below by $-n 2^{95}\|x\|^2$. This route accepts nonsymmetric real choices from the boxes as well. Applied to complex coordinates, apply the real bound to their real and imaginary parts for a real symmetric realization.

Run these from the root of the checkout:

```sh
python3 scripts/two_prime_schur/geometry.py
python3 scripts/two_prime_schur/replay.py
python3 scripts/two_prime_schur/verify.py
python3 scripts/two_prime_schur/lean_matrices.py
```

The first command recomputes the return domains. The second checks the two cosine signs by fraction-free elimination. The third reconstructs both JSON fixtures from the physical formulas, with independent coefficient and constant-vector checks. The last compares all generated Lean matrix witnesses byte-for-byte to the canonical sources. A changed negative first pivot is rejected by the elimination check. The determinant and Gram routes share the enclosures.

### Euler's constant

The generator uses $n=4096$. Define
$$
 r(x)=-\frac1{2x}+\frac1{12x^2}-\frac1{120x^4}+\frac1{252x^6}-\frac1{240x^8},
 \qquad r_+(x)=r(x)+\frac1{132x^{10}} .
$$
Then $H_n-\log n+r(n)\le\gamma\le H_n-\log n+r_+(n)$. To verify this directly, for $t=r,r_+$ let
$$
 D_t(x)=\frac1{x+1}-\log(1+1/x)+t(x+1)-t(x).
$$
For $t=r$, its derivative is the negative of
$$
 \frac{175x^6+525x^5+709x^4+543x^3+247x^2+63x+7}{210x^9(x+1)^9}.
$$
For $t=r_+$, the derivative is positive, with numerator
$7601x^8+30404x^7+58388x^6+68750x^5+53570x^4+28028x^3+9548x^2+1925x+175$
and denominator $2310x^{11}(x+1)^{11}$. Both differences tend to zero at infinity. The two bounding sequences therefore approach their common limit $\gamma$ from the indicated sides.

The one-prime width-one estimate uses a different window and margin. The retained affine sign alone at the coarse mesh does not pay its mixed charge. The cosine proof pays that charge for its own projection. [Width-one predecessor](https://github.com/grwtsk/math/issues/1864)
