# A dyadic lower bound on branching in exact path sums

Authors — grwtsk contributors

For each $m\ge1$, two four-wire quantum circuits give opposite bounded-error decision answers. On either circuit, every exact path-sum reduction tree using the rules below has a branch with at least $4m-2$ binary splits. The gate lists have length linear in $m$. A two-amplitude recurrence evaluates both answers exactly in polynomial time.

## Divisibility along a branch

For a Boolean phase $F$ on $N$ bits write $G(F)=\sum_x(-1)^{F(x)}$. Consider finite trees that start at $G(F)$ and permit the following operations on unnormalized integer gaps.

- Reparametrize the current Boolean cube by any bijection. A reparametrization preserves both the dimension and the gap.
- Remove two variables using an exact identity $G(P)=2G(P')$, or remove one free variable with the same factor of two. The two-variable rule allows substitutions of any degree. For example, summing $u$ in $u(v+A(w))+R(v,w)$ enforces $v=A(w)$ for an arbitrary Boolean $A$.
- Split one bit, sum the two resulting gaps, and continue on both children. A leaf may return zero by an exact cancellation or evaluate a Boolean polynomial of degree at most two on its remaining variables.

The argument allows arbitrary interleavings and intermediate phase degrees. It uses the dimensions and integer weights specified by these rules. In particular, the single scalar passed to a quadratic leaf is the product of the factors extracted on its branch. Free-bit and character reductions of this kind occur in the symbolic-sum rewrite literature. [Amy and Stinchcombe, Definition 10](https://arxiv.org/pdf/2408.02778v2)

**Theorem.** If $G(F)\ne0$, some nonzero leaf reached after $b$ splits and $s$ free-bit deletions satisfies

$$
 b-s\ \ge\ N-2\nu_2(G(F)),
$$

where $\nu_2(z)$ is the exponent of two in a nonzero integer $z$.

A quadratic phase $Q$ on $d$ bits has gap divisible by $2^{\lceil d/2\rceil}$. To see this, factor its sign as the overall constant sign times $\prod_M(1-2M)$ over its nonconstant squarefree monomials. A product of $j$ monomials uses $u\le\min(2j,d)$ bits. Summing over all inputs gives the term $(-2)^j 2^{d-u}$, whose exponent $j+d-u$ is at least $\max(j,d-j)\ge\lceil d/2\rceil$. This includes $d=0$ and zero gaps.

The Lean leaf specification also records the signed power of two. To obtain it, let $B(x,a)=Q(x+a)+Q(x)+Q(a)+Q(0)$ be the alternating bilinear form of $Q$ over $\mathbb F_2$. Squaring the gap and pairing $x$ with $x+a$ gives $G(Q)^2=2^d\sum_{a\in\operatorname{rad} B}(-1)^{Q(a)+Q(0)}$. Indeed the sum over $x$ of $(-1)^{B(x,a)}$ vanishes outside the radical. On the radical, $Q(a)+Q(0)$ is linear, so its character sum is zero or the size $2^j$ of the radical. In the second case $d+j$ is even because an alternating form has even rank $d-j$. Thus $G(Q)=\pm 2^{(d+j)/2}$ whenever the gap is nonzero.

After $r$ two-variable eliminations, $s$ free deletions and $b$ splits the leaf dimension is $d=N-2r-s-b$. Including the extracted scalar, its contribution is divisible by

$$
 2^{\,r+s+\lceil d/2\rceil}
   =2^{\,\lceil(N-b+s)/2\rceil}.
$$

The root is the sum of the leaf contributions. If every nonzero leaf were divisible by $2^{1+\nu_2(G(F))}$, so would be their sum. Choosing a leaf with valuation at most $\nu_2(G(F))$ proves the claim. Beverland, Campbell, Howard and Kliuchnikov use dyadic valuations of Pauli expectations to bound exact non-Clifford resource costs. Here the cost is the number of branch operations in an exact scalar-gap computation. [Beverland et al., Definition 6.1 and Appendix A.10.1](https://arxiv.org/pdf/1904.01124v2)

## From a dyadic expectation to a branch bound

Let $C=U^\dagger Z_t U$ be a real measurement echo on $\ell$ wires over $H,Z,CZ,CCZ$, with a full Hadamard layer at each boundary. Fix those two layers and let $h$ count all individual Hadamard gates between them. Its path polynomial has $N=\ell+h$ variables. Each internal Hadamard introduces a fresh bit and a quadratic input-output phase. Each diagonal gate contributes its phase on the current bits. The $2\ell+h$ Hadamard matrix entries give

$$
 E=\langle0|C|0\rangle=2^{-\ell-h/2}G(F).
$$

For a mirrored echo, $h$ is even. Suppose $E$ has reduced denominator $2^k$ and odd numerator. Then $\nu_2(G(F))=\ell+h/2-k$, so the theorem gives $b-s\ge2k-\ell$ on some branch. Padding that changes the number of internal Hadamards preserves this bound whenever the same width and exact expectation are retained. [Montanaro, Propositions 1 and 8](https://arxiv.org/pdf/1607.08473v1)

## Two promised four-wire circuits at every iteration count

Use three data wires and an output wire $t$ initialized to zero. Prepare the data in the uniform state $|S\rangle=H^{\otimes3}|000\rangle$. Mark $|000\rangle$ by the reflection $O=I-2|000\rangle\langle000|$, and use $D=2|S\rangle\langle S|-I$ for diffusion. Apply $(DO)^m$ and XOR the AND of the first two data bits into $t$. Optionally flip $t$ once more, with option $\epsilon\in\{0,1\}$. The construction uses the two-reflection amplitude-amplification iterate. [Brassard, Høyer, Mosca and Tapp, §2](https://arxiv.org/pdf/quant-ph/0005055)

Let $a_m$ be the amplitude of the marked label and $b_m$ the common amplitude of each of the other seven labels. Both initially equal $1/\sqrt8$. The oracle negates $a_m$, and diffusion reflects each amplitude about their new mean $(-a_m+7b_m)/8$. Hence

$$
 \binom{a_{m+1}}{b_{m+1}}
 =\frac14
 \begin{pmatrix}3&7\\-1&3\end{pmatrix}
 \binom{a_m}{b_m}.
$$

The matrix has trace $3/2$ and determinant $1$. Writing $b_m=y_m/(2^m\sqrt8)$ gives

$$
 y_0=y_1=1,\qquad y_{m+2}=3y_{m+1}-4y_m.
$$

All $y_m$ are odd by induction modulo two. Exactly two unmarked labels, $110$ and $111$ in the chosen wire order, satisfy the AND. For the unflipped circuit the acceptance probability and expectation are

$$
 p_m=2b_m^2=\frac{y_m^2}{2^{2m+2}},\qquad
 E_m=1-2p_m=\frac{2^{2m+1}-y_m^2}{2^{2m+1}}.
$$

Normalization gives $7b_m^2\le1$, so $p_m\le2/7<1/3$ for every $m$. Flipping the output gives $1-p_m\ge5/7>2/3$ and replaces $E_m$ by $-E_m$. The odd numerator fixes $k=2m+1$ on both sides of the promise. With $\ell=4$, **some branch has $b-s\ge4m-2$**.

## Gate synthesis and normalization check

Write $H_3=H^{\otimes3}$ and implement $X$ as $HZH$. Realize $O$ as $X^{\otimes3}\,CCZ\,X^{\otimes3}$. Then $H_3 O H_3=-D$. One chronological iterate consisting of $O,H_3,O,H_3$ realizes $-DO$. The overall factor $(-1)^m$ cancels in $U^\dagger Z_t U$, including when the optional output flip is present. The final AND is a Toffoli, implemented by conjugating a CCZ by $H$ on $t$. The fourth wire holds the answer and the circuit needs no additional workspace.

For an explicit unsimplified gate list, each $O$ uses twelve individual Hadamards from the six $X$ gates. An iterate uses thirty Hadamards. The preparation, AND, and optional flip bring the count in $U$ to $5+30m+2\epsilon$. Prepend two full **four-wire** Hadamard layers to $U$, whose product is the identity. Use the reverse on the other side of the echo. The padded $U$ has $13+30m+2\epsilon$ Hadamards and the echo has twice that number. Subtracting the eight boundary Hadamards gives $h=18+60m+4\epsilon$. Thus the raw echo has $N=22+60m+4\epsilon$ variables, and its gap is exactly

$$
 G(F)=2^{13+30m+2\epsilon}(-1)^\epsilon E_m .
$$

This yields $\nu_2(G(F))=12+28m+2\epsilon$ and independently recovers $N-2\nu_2(G(F))=4m-2$. For a direct small check, after one ideal iterate the amplitudes are $5/(2\sqrt8)$ on the marked label and $1/(2\sqrt8)$ on each unmarked label, so $p_1=1/16$. The next iterate gives $b_2=-1/(4\sqrt8)$ and $p_2=1/64$. The squared amplitudes keep the denominators even when an unmarked amplitude changes sign.

The theorem forces one long branch. A binary tree with one long branch can have only linearly many leaves, so an exponential leaf bound needs a separate argument. If an interval algorithm also constructs both endpoints as normalized integer sums of leaf contributions of depth at most $B$, the same divisibility calculation puts its endpoints on $2^{-\lfloor(\ell+B)/2\rfloor}\mathbb Z$. Enclosing an expectation off that grid requires at least one grid spacing in interval width. This bound concerns algorithms with that endpoint restriction. The recurrence above uses $O(m)$ updates on $O(m)$-bit integers because $|b_m|\le1$. Exact computation therefore has polynomial bit cost on this family. An additive estimator can ignore low binary digits, and a promise decider can read the flip bit in this presentation. The cost of either task on unrestricted circuits remains open.

## What an unrestricted change of variables can hide

In fact, with arbitrary uncharged bijections every Boolean phase has a tree with at most $N+1$ leaves. Let $A$ be the number of zero-phase assignments. There exists a permutation of the cube sending the first $A$ binary integers to those assignments and all remaining integers to the one-phase assignments. In the new coordinates the phase changes value at a single threshold. Split successively on the highest remaining bit. At most one child of each split contains the change of value, and the other is constant. This constructs a tree with one continuing branch and at most $N$ splits. It also explains how a long branch and a small tree coexist on the four-wire examples.

Producing the permutation is a computational obligation. Even if $A$ is unknown, an efficient uniform procedure that supplied an efficiently evaluable permutation in this order for each cubic would give an exact counting algorithm. Binary search for the first one-phase input evaluates the transformed phase only $O(N+1)$ times, including the constant cases. The resulting boundary determines the original gap $2A-2^N$. Exact cubic-gap computation is #P-hard under polynomial-time oracle reductions. Thus a universal polynomial-time construction of these permutations for arbitrary explicit cubics would compute #P functions in deterministic polynomial time. This implication concerns exact counting on all cubics. An estimator tailored to the promised circuit input has a different obligation. [Montanaro, Proposition 7](https://arxiv.org/pdf/1607.08473v1)

## Verification

An independent integer simulation of the four-wire $H,Z,CCZ$ circuit checked normalization, $p_m=y_m^2/2^{2m+2}$, the $2/7$ bound, the reduced denominator of $E_m$, and the normalized valuation identity for $0\le m\le64$. At $m=0,1,2,3,7$ it gave $1/4,1/16,1/64,49/256,7921/65536$, respectively. The accompanying Lean module proves the divisibility bound on the root from the recursive values and split depths of the tree, and proves parity of every scaled numerator in the recurrence. Its quadratic leaves encode the permitted signed power-of-two values. The derivation of those leaf values for actual quadratic phases, the exact Grover circuit correspondence and the stronger bound that counts free eliminations on a single branch are analytical. [Lean statements](DyadicBranchDepth.lean)

Warnings-as-errors elaboration, the module build, module-local kernel replay and fresh kernel replay with dependencies passed on Lean 4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. The source SHA-256 is `efc5a79a4b3f8ac27b9c1fe1ca1bdf82da2bc2ae8f94c2b531305e6c24850e58`. Axiom inspection found `propext` and `Quot.sound` for `Tree.dvd_value`, `Tree.depth_lower_bound` and `numerator_mod_two`, and also `Classical.choice` for `Tree.depth_of_odd`. Independent external review is pending.
