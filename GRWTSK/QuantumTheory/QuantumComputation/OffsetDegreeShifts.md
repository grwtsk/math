# Classical shift recovery at low Boolean degree

Let two division-free circuits over $K=\mathbb F_{2^m}$ compute formal polynomials $C_0,C_1$ in $n$ variables. A shift is an $s\in K^n$ with $C_0(X+s)=C_1(X)$ as polynomials. Use the explicit field and circuit encoding of [SuccinctFormalShifts](SuccinctFormalShifts.md).

**Theorem.** Suppose a known $d$ bounds the Boolean algebraic degree of the tagged map $(b,x)\mapsto C_b(Z+x)$ on $\mathbb F_2\times K^n$ for every offset $Z$ in the extension used below. There is a classical randomized algorithm that returns the whole affine space of formal shifts, or reports that it is empty, with probability at least $1-\delta$. Its bit cost is $2^d\operatorname{poly}(L,\log(1/\delta))$, where $L$ is the input length. The algorithm takes $0<\delta<1/2$, for example $\delta=2^{-k}$ with an integer precision parameter $k$. The result applies to a single variable with growing field dimension, as well as to many variables. A source-computable bound given below yields a polynomial-time algorithm whenever it is $O(\log L)$.

Boolean degree means the largest degree among the unique multilinear binary polynomials for the output coordinates. Changing binary bases by invertible linear maps preserves this degree. Polynomial degree in the formal variables can be exponential even for Boolean degree one. Directions with an unusually large degree drop for a Boolean derivative are studied as fast points. The binary cube test is also used in Reed–Muller testing. [Duan and Lai, *Distinguishing properties and applications of higher order derivatives*](https://doi.org/10.1016/j.ins.2014.02.108) · [Bhattacharyya et al., *Optimal Testing of Reed–Muller Codes*](https://people.csail.mit.edu/madhu/papers/2009/bkssz-full.pdf)

## From circuit values to an ordinary binary period space

Let $V=\mathbb F_2\times K^n$, $N=1+mn$, and let $D$ bound the formal degrees, for instance $2^L$. Construct an explicit extension $E/K$ with $|E|\ge 2^{N+1}D/\delta$ by the quadratic tower in the source specification. The binary dimension and arithmetic cost are polynomial in $L+\log(1/\delta)$. Draw one uniform $Z\in E^n$ and evaluate the vector label $F(b,x)=C_b(Z+x)\in E$ on demand.

A formal period $t=(a,s)$ satisfies $C_b(X)=C_{b+a}(X+s)$ for both $b$. It fixes $F$ for every offset. For each false $t$, fix a tag where the formal difference is nonzero. If $t$ fixes $F$, the difference vanishes at $Z$, as seen by taking $x=0$ at this tag. The polynomial root bound gives probability at most $D/|E|$ for this event. A union bound over $2^N$ directions gives probability at least $1-\delta/2$ that the period space of $F$ is exactly the formal period space. This condition suffices even if some labels at individual inputs coincide. Its tag-one slice, with the tag removed, is precisely the desired coset because a shift in characteristic two is its own inverse.

## Finding all periods of the evaluated label

For $s\in V$ write $\Delta_s F(v)=F(v+s)+F(v)$. Set $H=V$. For $r=d-1,d-2,\ldots,0$, start with the invariant that every $s\in H$ satisfies $\deg\Delta_s F\le r$. The zero function has degree $-\infty$. The initial invariant follows by taking a difference of a multilinear polynomial of degree at most $d$. A constant label can return $V$ immediately.

For a tuple $U=(u_1,\ldots,u_r)$ define
$$
 M_U(s)=(\Delta_{u_1}\cdots\Delta_{u_r}\Delta_s F)(0).
$$
Under the invariant $M_U$ is binary-linear on $H$. Indeed $\Delta_{s+t} F(v)=\Delta_s F(v)+\Delta_t F(v+s)$, and $r$ derivatives of a function of degree at most $r$ give a constant. Thus querying $M_U$ on a basis of $H$ permits a binary kernel calculation. The intersection of these kernels over all tuples consists exactly of the $s$ with $\deg\Delta_s F<r$. At $r=0$ one evaluation per basis element computes the exact kernel of the constant differences.

For $r\ge1$, a scalar function $G$ of degree exactly $r$ gives a nonzero alternating $r$-linear form in the tuple $U$, namely $(\Delta_{u_1}\cdots\Delta_{u_r}G)(0)$. On a degree-$r$ squarefree monomial the result is the determinant of the $r$ directions in that monomial's coordinates: only terms assigning a distinct direction to each coordinate survive the cube sum, and signs disappear in characteristic two. Lower-degree monomials vanish. Coordinate tuples detect each top coefficient. For a vector label with degree $r$, use any coordinate of degree $r$ in this argument; the algorithm retains all output bits.

A nonzero scalar alternating $j$-form has a radical of codimension at least $j$. Choose a $j$-tuple of nonzero evaluation. Those $j$ vectors are independent modulo the radical, since contracting their linear combination with the other $j-1$ vectors in turn extracts each coefficient. Therefore contraction by a uniform vector leaves a nonzero $(j-1)$-form with probability at least $1-2^{-j}$. Successive independent directions give
$$
 \Pr_U[(\Delta_{u_1}\cdots\Delta_{u_r}G)(0)\ne0]
 \ \ge\ \prod_{j=1}^r(1-2^{-j})\ >\ 1/4.
$$
For the last inequality, the product over $j=2,\ldots,r$ is at least $1-\sum_{j=2}^r2^{-j}>1/2$. A single squarefree monomial attains the product bound.

For each positive $r$ use $T=4\lceil N+\log_2(2(d+1)/\delta)\rceil$ fresh tuples whose entries are independent uniform vectors of $V$. Replace $H$ by the intersection of the corresponding kernels on the current $H$. Conditional on the preceding stages being correct, any direction of difference degree $r$ survives with probability at most $(3/4)^T$. All lower-degree directions survive that stage. Since $(3/4)^4<1/2$, a union bound over at most $2^N$ directions and at most $d$ stages gives total stage error at most $\delta/2$. The final $H$ equals the period space on the good event. Gaussian elimination extracts the tag-one slice or proves it empty in the returned space.

Each cube evaluation costs $2^r$ label evaluations. Each kernel needs at most $N+1$ cubes by evaluating the $r$-fold difference of $F$ at the origin and each basis vector. Binary vector operations, circuit evaluations and the field construction have polynomial bit cost. Summing $2^r$ over stages gives the claimed bound. One may cap $d$ at $N$. The procedure has **two-sided bounded error**. A missed upper-degree constraint can invalidate the linearity used at the next stage. For example $F(b,x,y)=(b+x)(b+y)$ has period $(1,1,1)$. If all order-one tests use the zero direction, the final basis evaluation restricts $b$ to zero and loses all mixed periods. This can occur for the two formal translates $xy$ and $(x+1)(y+1)$ at offset zero.

For fixed $d$ one can instead use every tuple of $r$ distinct coordinate vectors in sorted order. These tuples read all coefficients of the alternating form. Every stage is then exact on the evaluated label. Only the offset can err, by enlarging the period space, so this variant accepts every yes instance with certainty. Its cost is $\operatorname{poly}(L,\log(1/\delta))\sum_{r<d}2^r\binom Nr$. This gives polynomial time at fixed $d$ and a weaker bound for growing $d$.

## A bound read from the source

For a fixed offset, each variable input $Z_i+x_i$ is affine in the binary coordinates of $x$. Assign constants degree zero and variables degree one. For an addition take the maximum of the input bounds, and for a product of distinct input gates take their sum, capped at $nm$. A square with the same input gate on both sides preserves its bound: field squaring acts linearly on binary output coordinates. General field multiplication is bilinear, which proves the product rule. If the two outputs have bounds $d_0,d_1$, the label $C_0(Z+x)+b(C_0(Z+x)+C_1(Z+x))$ has degree at most $\min(N,1+\max(d_0,d_1))$. These rules evaluate in a single pass on the original circuit. In particular, if each path has at most $h$ products of distinct gates then each branch has bound $2^h$, irrespective of the number of squarings. The semantic theorem also applies when a sharper bound has been proved separately.

For example, consider one formal variable and
$$
 P(X)=\prod_{i=0}^{k-1}\left(\sum_{j=0}^{J-1}X^{2^{iJ+j}}\right).
$$
A shared chain of squarings and $O(kJ)$ operations compute the circuit. Every choice of one bit position in each of the $k$ disjoint blocks gives a distinct monomial, so there are exactly $J^k$ of them. Both this source and the source obtained by replacing $X$ by $X+c$ have branch degree bound $k$. For $k=\lfloor\log_2 J\rfloor$ the tagged algorithm takes polynomial time in the circuit encoding, although explicitly listing the reference monomials costs superpolynomial space when the field degree and other parameters have polynomial size in $J$. One may take $m$ growing proportionally to $J$, so enumerating the base-field shifts also takes superpolynomial time. The method accepts arbitrary pairs within the stated degree bound and checks whether a shift exists.

There is a limit to replacing the random tuples with a universal deterministic list of binary tuples. The scalar alternating $r$-forms on $V$ have dimension $\binom Nr$, as one sees from the coordinate wedges. Each tuple evaluation gives one linear functional on this space. Fewer than $\binom Nr$ tuples miss some nonzero form, and every such form occurs as the top cube derivative of a homogeneous Boolean polynomial. This lower bound applies to a fixed hitting list for arbitrary scalar forms. It leaves open other deterministic algorithms on succinct circuit inputs.

The [finite fixture](../../../verification/offset_degree_shifts.py) compared both tuple algorithms against exhaustive period search on 331 Boolean tables, checked the contraction bound for all 93 nonzero homogeneous forms of degrees one, two and three in four bits, and checked 64 tagged labels over a finite extension. The field examples include formal degree $2^{81}$ and offsets where distinct formal branches coincide. The [Lean companion](OffsetDegreeShifts.lean) verifies the iterated-difference commutation and the sampled constraint’s additivity under the constant-derivative hypothesis. Both lemmas passed warnings-as-errors elaboration and fresh transitive kernel replay; each axiom report contained only `propext`. The degree, probability and complexity arguments are analytic.
