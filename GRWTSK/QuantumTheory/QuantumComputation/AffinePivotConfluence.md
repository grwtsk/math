# Confluence of affine-character elimination for Boolean cubics

Authors — grwtsk contributors

Every exhaustive sequence of affine-character reductions of a Boolean cubic with nonzero signed gap gives the same residual up to affine isomorphism, with the same counts of pivots and free bits. For the connected circuit family below, the residual still has a precision exponent linear in the number of gates, and every affine slice on which the residual becomes quadratic has linear codimension. Both sides of the usual bounded-error decision promise occur.

## The reduction and its normal form

Amy and Stinchcombe prove confluence of a rewrite system for Boolean path sums up to permutations and translations of variables. Their HH rule replaces a variable by a function of at most one other variable. They also discuss allowing an arbitrary affine replacement and establish compatibility results for affine substitutions. The theorem below considers scalar cubic sums of nonzero gap, allows each pivot to follow an arbitrary translation direction, and tracks both kinds of dimension loss. [Amy and Stinchcombe, *Polynomial-Time Classical Simulation of Hidden Shift Circuits via Confluent Rewriting of Symbolic Sums*, Definitions 9–10 and Theorem 19](https://arxiv.org/pdf/2408.02778)

Let $V$ be a finite binary affine space and $F:V\to\mathbb F_2$ a function of degree at most three in squarefree algebraic normal form. Write $G(F)=\sum_{x\in V}(-1)^{F(x)}$. A nonzero translation direction $d$ is eligible when $\Delta_d F(x)=F(x+d)+F(x)$ is affine. Equivalently, $d$ belongs to the radical of the alternating third differential $T_F$, since the quadratic coefficients of $\Delta_dF$ are the entries of $T_F(d,-,-)$. [Affine-character elimination](EchoCharacterElimination.md)

Set $H_d=\{x:\Delta_dF(x)=0\}$. It is a union of $d$-orbits. On each orbit outside $H_d$ the two signs cancel. Inside $H_d$ they agree, so $F$ descends to $F_d$ on $H_d/\langle d\rangle$, with $G(F)=2G(F_d)$. The hypothesis $G(F)\ne0$ ensures $H_d$ is nonempty. When $H_d=V$ this deletes a free bit. When $H_d$ is a hyperplane this performs one pivot. Choosing a coordinate in its equation gives an affine section of the quotient and recovers the usual substitution rule. The count of pivots is $r$, and the count of free bits is $s$.

**Confluence theorem.** For $G(F)\ne0$, every maximal sequence of these steps ends with affinely isomorphic residual functions and the same $(r,s)$. The assertion includes arbitrary affine coordinate changes between steps.

To prove it, compare two distinct eligible directions $d,e$. They are independent over $\mathbb F_2$, and $b=\Delta_d\Delta_eF$ is a constant.

- If $b=1$, both $H_d$ and $H_e$ are hyperplanes. Every $d$-orbit in $H_d$ meets $H_e$ exactly once, because translating by $d$ toggles $\Delta_eF$. Interchanging $e,d$ gives the other section. Thus either single pivot yields the same function on $H_d\cap H_e$, up to affine isomorphism. Both branches have used one pivot.
- If $b=0$, each translation preserves both constraints. After reducing in direction $d$, the image of $e$ is a nonzero eligible direction in the quotient, since its difference is the affine function induced by $\Delta_eF|_{H_d}$. Do the second reduction, or take the two in the opposite order. Both results identify with $F$ on $(H_d\cap H_e)/\langle d,e\rangle$. Nonzero gap at each stage guarantees the intersection is nonempty. In either ordering, the number of pivots in these two steps equals the codimension of $H_d\cap H_e$ in $V$. Each independent affine constraint contributes one, and a redundant constraint contributes zero. The remaining steps delete free bits.

Each step lowers dimension, and affine isomorphisms carry eligible directions and their constraints to each other. Induct on dimension. In each of the two cases the first-step descendants reach a common descendant with equal cumulative counts. By induction, continuing to exhaustion from either first-step descendant gives the same residual and counts as continuing through that common descendant. This proves the theorem, including the case of identical first directions. A deterministic choice of any eligible direction therefore attains the maximum possible pivot count among exhaustive schedules. The statement assumes the signed gap is nonzero throughout, which holds in particular for promised measurement echoes.

## A connected family with a linear residual exponent

Fix $m\ge2$, $k=\lfloor m/3\rfloor$, and $\ell=2m+1$ wires $(t,a,b)$ with $a,b\in\mathbb F_2^m$. The wire $t$ is measured. Put

$$
 q(a,b)=a\cdot b,\qquad f(a)=\sum_{j=1}^k a_{3j-2}a_{3j-1}a_{3j}.
$$

Starting at zero, apply in chronological order a full Hadamard layer, a diagonal phase with exponent $d_1=f(a)+tq(a,b)$, a full Hadamard layer, a diagonal phase with exponent $d_2=tq(a,b)+\epsilon t$, and a final full Hadamard layer. Here $\epsilon\in\{0,1\}$, and a phase with exponent $d$ multiplies each basis vector by $(-1)^d$. Each data wire participates in a CCZ with $t$. The circuit $U$ has $3\ell$ individual Hadamards, $2m+k$ CCZ gates and $\epsilon$ Z gates. Its gate list is uniformly generated.

In the measurement echo $C=U^\dagger Z_t U$, label successive Hadamard path registers $x,y,z,u,v$, each of width $\ell$. The four internal full Hadamard layers give $h=4\ell$, and the six layers including the initial and final ones give the denominator $2^{3\ell}$. The matrix entry $2^{-\ell/2}(-1)^{x\cdot y}$ for a single full layer gives

$$
 E=\langle0|C|0\rangle=2^{-3\ell}G(F),\qquad
 F=d_1(x)+d_2(y)+z\cdot(y+u+e_t)+d_2(u)+d_1(v)+x\cdot y+u\cdot v ,
$$

where $e_t$ selects the measured wire. The acceptance probability of $U$ is $(1-E)/2$. [Montanaro, *Quantum circuits and low-degree polynomials over* $\mathbb F_2$, Propositions 1 and 8](https://arxiv.org/pdf/1607.08473v1)

First use the $\ell$ directions of $z$ as pivots to impose $u=y+e_t$. The two $d_2$ terms sum to $q(y_a,y_b)+\epsilon$. The linear $y_t$ constraint now forces $x_t=v_t$ in one further pivot. Write their common bit as $\sigma$ and the data coordinates of $x,v$ as $X=(A,B)$, $V'=(A',B')$. For each $i$, the remaining $y$-pair enters as $y_{a,i}y_{b,i}+y_{a,i}(A_i+A'_i)+y_{b,i}(B_i+B'_i)$. Pivot on $y_{a,i}$ to contribute the product $(A_i+A'_i)(B_i+B'_i)$ to the residual. These $m$ pivots produce

$$
 g=\epsilon+\sigma+f(A)+f(A')+
          \sigma\bigl(q(X)+q(V')\bigr)+q(X+V').
$$

The radical of $T_g$ is zero. For a direction $d$ in the radical, testing $T_g(d,e_{A_i},e_{B_i})$ forces $d_\sigma=0$. With $e_\sigma$ and an arbitrary data direction in the other two slots, contraction then gives the polar form of $q(X)+q(V')$ paired against the data component of $d$. This polar form is nondegenerate. The $f$ terms have no $\sigma$ coordinate, so the data component vanishes as well. The schedule is exhaustive. Confluence gives, for **every** maximal schedule on these echoes once the nonzero gap is calculated below,

$$
 r=\ell+1+m=3m+2,\quad s=0,\quad
 N'=5\ell-2r=4m+1,\quad h-2r=2m .
$$

In particular $E=G(g)/2^{3m+1}=2^m\,\mathbb E[(-1)^g]$. Estimating this residual sign mean with a uniform absolute error guarantee sufficient for $1/8$ probability accuracy requires a tolerance of order $2^{-m}$ in the direct rescaling method.

## Quadratic slices and exact decision

The **minimum codimension** of an affine slice on which $g$ is quadratic is $1+2k$. To prove it, let $W$ be the direction space of such a slice, so $T_g|_{W^3}=0$, and put $K=\ker(d\sigma)$ in the ambient direction space. On $K$, $T_g$ restricts to the third differential $C_f$ of $f(A)+f(A')$. This is the sum of the volume forms of $2k$ disjoint triples. If $W\subseteq K$, the divided-power codimension lemma gives $\operatorname{codim}_{K}W\ge2k$ (immediate for $k=0$). The codimension in the full space is at least $1+2k$. [Divided-power lemma and its behavior under restriction](CubicEchoAffineRestrictions.md)

Otherwise choose $w=(1,\xi)\in W$ and put $J=W\cap K$. The bilinear form $T_g(w,-,-)|_{K\times K}$ vanishes on $J\times J$. It is the polar form of $q(X)+q(V')$ plus $C_f(\xi,-,-)$. Ordering the data directions as $(A,A';B,B')$ gives its matrix in blocks as $\left(\begin{smallmatrix}M&I\\I&0\end{smallmatrix}\right)$, since $C_f$ involves only the $A,A'$ directions. This matrix is nonsingular, hence the isotropic subspace $J$ has dimension at most $2m$ in $K$ of dimension $4m$. Therefore $W$ has codimension at least $2m\ge1+2k$. For equality in the overall minimum, fix $\sigma$ and one coordinate of each cubic triple in $A,A'$. These choices partition the space into $2^{1+2k}$ quadratic pieces, and the codimension bound forces at least that many even in a cover with overlaps. Affine isomorphism transfers both conclusions to every exhaustive residual.

The remaining character sum admits a short mixed calculation. Fix $\sigma$ first and sum over $B,B'$. At $\sigma=0$ the only dependence on those two registers is $(A+A')\cdot(B+B')$. Their sum forces $A=A'$, so the two terms $f(A)+f(A')$ cancel. This branch contributes $(-1)^\epsilon2^{3m}$. At $\sigma=1$ the bilinear expression is $A\cdot B'+A'\cdot B$. Both $A,A'$ must be zero, and this branch contributes $(-1)^{\epsilon+1}2^{2m}$. Consequently

$$
 E=(-1)^\epsilon(1-2^{-m})/2,\qquad
 p_0=1/4+2^{-m-2},\qquad p_1=3/4-2^{-m-2}.
$$

For $m\ge2$ these give $p_0\le5/16<1/3$ and $p_1\ge11/16>2/3$, as required. A single branch bit and subsequent affine-character pivots evaluate the answer exactly in polynomial time. The lower bounds concern exhaustive pivots alone and covers with wholly quadratic leaves. The complexity of unrestricted deterministic decision remains open.

**Check by grouping differences.** Change variables to $u=A+A'$ and $v=B+B'$. The same expectation becomes

$$
 E=(-1)^\epsilon 2^{-m}\sum_{u,v}(-1)^{u\cdot v}W(u,v),\qquad
 W(u,v)=\tfrac12\,\mathbb E_{A,B}(-1)^{\Delta_u f(A)}
 \bigl[1-(-1)^{A\cdot v+B\cdot u+u\cdot v}\bigr].
$$

For $u\ne0$ the second term averages to zero over $B$. Within each cubic triple touched by $u$, translation toggles the cubic on exactly two of its eight inputs. Disjoint triples are independent, so $W=2^{-1-c(u)}$, with $c(u)$ the number of touched triples. For $u=0$, $W=1/2$ when $v\ne0$ and $W=0$ otherwise. Thus $4^m-1$ summands have nonzero weight. Their total absolute contribution, including $2^{-m}$, is

$$
 \tfrac12(9/2)^k 2^{m-3k}-2^{-m-1},
$$

since each triple contributes $1+7/2$ to $\sum_u 2^{-c(u)}$. Yet summing the character $(-1)^{u\cdot v}$ over $v$ cancels every $u\ne0$, leaving the same $E=(-1)^\epsilon(1-2^{-m})/2$. This check identifies an exponential amount of cancellation in one explicit expansion of the promised family.

## Formal statement and checks

The companion theorem `GRWTSK.QuantumComputation.AffinePivotConfluence.terminalGap_eq` sums the displayed terminal sign over the selector and all four binary registers. For every register length and every Boolean function on the first register it yields $(-1)^\epsilon 2^{2m}(2^m-1)$. The function need not be cubic for this identity. The proof sums both independent $B$ bits in each coordinate, then identifies the surviving $A$ registers. [Lean source](AffinePivotConfluence.lean)

Warnings-as-errors elaboration and the module build passed at Lean 4.34.1 and Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. Fresh native-kernel replay of the module and its imports passed. The terminal theorem's transitive axioms are `propext`, `Classical.choice` and `Quot.sound`. The source SHA-256 is `09bc40ac22dffef3216d0e0addcdcbceba8944d8b0ff858a9e888c8c100b298c`. The circuit-to-polynomial derivation, confluence proof and affine-cover lower bound are analytical. Direct integer state-vector evolution of the original circuit separately confirmed the two stated probabilities for every $m$ from one through seven. Independent external review is pending.
