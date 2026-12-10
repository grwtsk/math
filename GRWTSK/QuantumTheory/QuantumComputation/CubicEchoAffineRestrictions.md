# Sharp affine restriction bounds for cubic quantum echo polynomials

For every $m\ge1$ there are explicit circuits on $\ell=3m+1$ wires with one-bit acceptance probabilities $1/4$ and $3/4$. For either circuit, **every nonempty affine piece on which its raw echo polynomial has degree at most two has codimension at least $2m$**. Fixing $2m$ specified coordinates attains equality. Consequently a cover by quadratic affine pieces needs exactly $2^{2m}$ pieces. Summing a linear character first evaluates the same polynomial gap in polynomial time.

## An alternating-form certificate in characteristic two

Use the unique squarefree algebraic normal form of a function $f:V\to\mathbb F_2$ on a finite-dimensional binary vector space. Write $\Delta_uf(s)=f(s+u)+f(s)$. If $f$ has degree at most three, its third differential
$$
T_f(u,v,w)=\Delta_u\Delta_v\Delta_w f(s)
$$
is independent of $s$ and is an alternating trilinear form. Indeed terms of degree below three disappear. On a cubic $abc$ of three coordinate functionals it equals the determinant of the $3\times 3$ matrix obtained by evaluating $(a,b,c)$ on $(u,v,w)$. The six terms assign the three directions bijectively to the three coordinates. In particular, the coefficients of $T_f$ on triples of distinct basis vectors are exactly the cubic coefficients in that basis. Thus $f|_{s+W}$ has degree at most two if and only if $T_f|_{W^3}=0$. This also shows why translating a slice cannot change this test.

For $r\ge1$ define the **divided exterior power** used here directly on an alternating 3-form $T$. Its value on $3r$ vectors is
$$
\Gamma_r(T)(v_1,\ldots,v_{3r})
=\sum_{\mathcal P}\;\prod_{\{i,j,k\}\in\mathcal P}T(v_i,v_j,v_k),
$$
where $\mathcal P$ ranges over unordered partitions of the argument positions into triples. Every argument occurs once per summand, giving multilinearity. If two arguments agree, partitions placing them together have value zero. For every remaining partition, exchanging those positions gives a distinct partition with the same value. The two blocks involved contain different remaining positions, so this pairing has no fixed points. It follows that $\Gamma_r(T)$ is alternating. Its definition by evaluation commutes with pullback by every linear map. Counting each unordered partition once avoids any division by $r!$ in $\mathbb F_2$.

**Codimension lemma.** If $\Gamma_r(T)\ne0$ and $T|_{W^3}=0$, then $\operatorname{codim} W\ge r$.

Choose a basis extending a basis of $W$. If $\operatorname{codim}W<r$, every tuple of $3r$ distinct basis vectors contains fewer than $r$ outside $W$. Each partition into $r$ triples then has a triple contained in $W$. Every summand vanishes, so the alternating multilinear form vanishes on every basis tuple. This contradicts $\Gamma_r(T)\ne0$.

For $g=\sum_{i=1}^r a_i b_i c_i$ on $3r$ independent coordinates, $T_g$ is the sum of the $r$ volume forms on the respective coordinate triples. Evaluate $\Gamma_r(T_g)$ on all $3r$ coordinate directions, each appearing once. Exactly one partition survives, namely the partition into the original triples, and its value is one. The same certificate applies to any larger cubic whose pullback to a linear subspace is $g$ up to quadratic terms, by naturality. The lemma allows arbitrary changes of basis throughout the full space.

## Two circuits with a connected measured wire

Take data registers $a,b,c\in\mathbb F_2^m$ and one measured bit $t$. Put
$$
 L(a)=a_1,\quad M(a,b,c)=\sum_{i=2}^m a_i+\sum_{i=1}^m(b_i+c_i),\qquad
 d_\epsilon(t,a,b,c)=\sum_i a_i b_i c_i+tL(a)M(a,b,c)+\epsilon t
$$
for $\epsilon\in\{0,1\}$. All displayed sums inside phase polynomials are in $\mathbb F_2$. Let $D_\epsilon|x\rangle=(-1)^{d_\epsilon(x)}|x\rangle$ and $U_\epsilon=H^{\otimes\ell}D_\epsilon H^{\otimes\ell}$. The input is the all-zero basis state and the measured bit is $t$. Expanding the squarefree polynomial implements $D_\epsilon$ with $m+(3m-1)=4m-1$ CCZ gates and $\epsilon$ single-wire Z gates. In particular, each data wire appears in a CCZ with the measured wire. Counting a Hadamard on each wire as one gate, $U_\epsilon$ has $10m+1+\epsilon$ gates and a uniform gate list of linear length.

The echo $C_\epsilon=U_\epsilon^\dagger Z_t U_\epsilon$ starts and ends with full Hadamard layers. In chronological order, between these layers occur $D_\epsilon$, a full Hadamard layer, $Z_t$, a full Hadamard layer and $D_\epsilon$. Give the wires successive independent labels $x,y,z\in\mathbb F_2^\ell$. Each internal Hadamard contributes the product of its incoming and outgoing labels. The resulting polynomial and amplitude are
$$
 F_\epsilon(x,y,z)=d_\epsilon(x)+d_\epsilon(z)+y\cdot(x+z+e_t),
 \qquad \langle 0|C_\epsilon|0\rangle
   =2^{-2\ell}\sum_{x,y,z}(-1)^{F_\epsilon(x,y,z)} .
$$
Here $e_t$ selects the measured coordinate. There are $h=2\ell$ internal Hadamards and $N=\ell+h=3\ell$ path variables. We use the unnormalized gap, so the denominator is $2^{\ell+h/2}=2^{2\ell}$. This follows directly from the four layers of matrix entries $\langle u|H^{\otimes\ell}|v\rangle=2^{-\ell/2}(-1)^{u\cdot v}$ and agrees with Montanaro's Proposition 1. [Montanaro, *Quantum circuits and low-degree polynomials over* $\mathbb F_2$, arXiv:1607.08473v1, §2](https://arxiv.org/pdf/1607.08473v1)

On the linear subspace $x_t=z_t=0,\ y=0$, the restriction of $F_\epsilon$ is the sum of $2m$ cubic monomials on disjoint triples of the $x$ and $z$ data variables. The divided-power certificate gives $\Gamma_{2m}(T_{F_\epsilon})\ne0$ in the full $N$-dimensional path space. The lemma gives the claimed lower bound for every nonempty affine quadratic slice. Conversely, fix the $m$ bits $a$ in each of $x,z$. Every cubic term then has degree at most two, including $tL(a)M(a,b,c)$. These $2m$ coordinates give a partition into $2^{2m}$ quadratic pieces. By cardinality, even a cover allowing overlaps or pieces of different dimensions requires at least this many pieces. The same bound applies to an affine linear-query tree all of whose leaves have quadratic restrictions. The unabridged echo contains $G=20m+3+2\epsilon$ gates, so the leaf bound is $2^{(G-3-2\epsilon)/10}$, exponential in the gate count.

## Exact promise and the scope of the bound

Summing over $y$ gives $2^\ell$ precisely when $z=x+e_t$, and zero otherwise. Hence
$$
 \langle 0|C_\epsilon|0\rangle
 =2^{-\ell}\sum_x (-1)^{d_\epsilon(x)+d_\epsilon(x+e_t)}
 =\mathbb E_{a,b,c}(-1)^{L(a)M(a,b,c)+\epsilon}
 =(-1)^\epsilon/2.
$$
The two linear forms are nonzero on disjoint sets of uniformly random bits, so they are independent fair bits. Their product is one with probability $1/4$. Thus $\Pr[U_\epsilon(0)_t=1]=(1-(-1)^\epsilon/2)/2$, giving $1/4$ for $\epsilon=0$ and $3/4$ for $\epsilon=1$. Every data variable can change this phase derivative for a suitable choice of the other variables.

The exponential cost applies to covering the *raw* polynomial by affine pieces with quadratic restrictions. The character sum above uses cancellation between paths and avoids that cost. This example establishes a limitation of this particular quadratic-leaf strategy. Computational complexity class equality and general deterministic estimation remain open.

## Disjoint cubic triples for arbitrary real measurement echoes

Consider any zero-basis, one-bit measurement echo $C=U^\dagger Z_qU$ over $H,Z,CZ,CCZ$, written with fixed initial and terminal full Hadamard layers as in Proposition 1. If needed, begin $U$ with two full Hadamard layers whose product is the identity and use the corresponding mirrored pair in $U^\dagger$. Fix this presentation before counting $h$ and $N$. Let $M$ be the number of **CCZ gate occurrences in the entire echo**, counted before any cancellation, including occurrences on the same three wires.

Around each CCZ on three distinct wires insert $HH$ on each of its three operands, both immediately before and immediately after the gate. Reverse the order of the three pairs on the way out, so the gadget is palindromic and the padded echo is again the echo of a padded $U$. Each pair acts as identity. The same $\ell$ wires and outer boundary layers now have $h'=h+12M$ internal Hadamards and $N'=N+12M$ path variables. The unitary and one-bit acceptance probability are unchanged. Proposition 1 gives the **signed** equality
$$
\operatorname{gap}(F')=2^{6M}\operatorname{gap}(F).
$$
Montanaro's Proposition 7 inserts double Hadamards between gates on all wires to obtain a bounded-occurrence polynomial for exact gap counting. The incidence-specific padding here gives explicit echo normalization and isolates the cubic monomials. It places no occurrence bound on variables away from CCZ gates. [Montanaro, Proposition 7 and its proof](https://arxiv.org/pdf/1607.08473v1#page=8)

The segment through each CCZ operand now carries a private variable created by the preceding pair and ended by the following pair. Thus $F'$ has exactly $M$ pairwise disjoint cubic monomials, together with a quadratic-or-lower part determined by the circuit. Its third differential is a direct sum of $M$ determinant volume forms and a radical of dimension $N'-3M$. Indeed contraction by a nonzero vector inside a triple gives a nonzero bilinear form on that triple. Evaluating within a single block rules out cancellation with another block. The divided-power lemma yields **minimum quadratic-slice codimension $M$** in the full variable space, with equality on fixing one coordinate in each triple. The minimum number of quadratic affine pieces covering the raw padded polynomial is $2^M$. For $M=0$ the whole polynomial is already quadratic.

Conversely, let $u,v,w$ label the three successive segments of any inserted $HH$. Its intermediate variable $v$ occurs only in $uv+vw$. Summation over $v$ gives $2\mathbf 1_{u=w}$. Identifying $w$ with $u$ eliminates two variables and extracts the scalar 2. Reversing all $6M$ insertions recovers the original gap sum, even when identifying labels makes original cubic terms cancel.

The construction is uniform and adds a constant number of gates per CCZ. It maps every one-bit real echo presentation, including both sides of any inherited acceptance promise, into this disjoint-triples subclass. A method deciding the normalized promise on every such padded presentation therefore decides the same promise on every source presentation. For additive gap estimates the normalization supplied by $(\ell,h')$ is part of this statement. Composing this construction with uniform real-gate simulation shows that a deterministic polynomial-time promise decider for these normalized presentations would give $\mathsf{P}=\mathsf{BQP}$. The reduction only queries presentations produced by the circuit generator. A bare list of cubic triples omits both the quadratic couplings and the normalization. On an input retaining the insertion history, the character contractions above undo the padding in polynomial time. The remaining gap is the one specified by the original echo. [Uniform reduction and promise margins](NormalizedCubicGap.md)

The accompanying standard-library Python fixture reconstructs the polynomial from the actual gate sequence, checks its normalization by direct summation at $m=1$, and checks both probabilities using independent integer state evolution. It also tests every affine hyperplane of the six-variable two-triple example by direct algebraic-normal-form interpolation. For overlapping and repeated CCZ gates it checks both the signed gap scale and symbolic recovery of the original polynomial by reversing every inserted pair. These are finite regression checks for the analytical proof given above. Lean formalization, kernel checking and independent formal review are NOT_RUN. [Finite verification fixture](../../../verification/cubic_echo_affine_restrictions.py)
