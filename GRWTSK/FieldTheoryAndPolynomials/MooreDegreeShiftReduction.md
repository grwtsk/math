# Recovering formal shifts of succinct circuits with a binary degree oracle

Let $K=\mathbb F_{2^m}$ be given by an explicit irreducible binary polynomial. The input consists of two division-free circuits over $K$ for $f,g\in K[X_1,\dots,X_n]$, with $n$ in unary. Constants, additions and multiplications have their ordinary formal polynomial semantics. The binary **degree-threshold oracle** takes a division-free univariate circuit over $\mathbb F_2$ and a nonnegative binary integer $t$. It answers whether its polynomial has degree at least $t$. The zero polynomial has degree $-\infty$, including at threshold zero.

**Theorem.** There is a deterministic polynomial-time Turing reduction that returns all $a\in K^n$ satisfying $f(X+a)=g(X)$ as formal polynomials. Its output is empty or an offset and a binary basis of the space of periods. The reduction uses the degree-threshold oracle above and performs at most $nm$ proper restrictions of the search space. This applies when the degree and the number of monomials are exponential in the circuit length. The oracle's own bit cost is outside the polynomial bound. [Succinct shift problem and its quantum upper bound](../QuantumTheory/QuantumComputation/SuccinctFormalShifts.md)

## One binary equation per restriction

For $u\in K^n$ write $T_u f=f(X+u)$ and $D_u=T_u f-f$. Keep a candidate coset $a+H$, initially $K^n$, and a binary basis $h_1,\ldots,h_r$ of $H$. Form circuits for $P=T_a f-g$ and $D_{h_i}$ by substituting constants into translates of the original circuit. They satisfy

$$
D_{u+v}=D_u+T_uD_v,\qquad T_{a+u}f-g=P+T_aD_u .
$$

Take $B$ a power of two strictly larger than the total degree bound $D=2^s$, where $s$ bounds the input gate count. Translating by a constant does not raise degree. Assign a monomial $X^e$ weight $w(e)=\sum_{i=1}^n e_i B^{i-1}$. The weights distinguish all monomials in these circuits. In a translate of $X^e$, the coefficient at $X^e$ is one and every other term has strictly smaller weight.

Use the supplied binary basis of $K$ to assign the $j$th coefficient bit of $X^e$ the label $mw(e)+j$, $0\le j<m$. For a polynomial $Q=\sum_{j<m}\beta_j Q_j$ in this basis, construct

$$
U_Q(Z)=\sum_{j<m} Z^j Q_j\bigl(Z^m, Z^{mB},\ldots,Z^{mB^{n-1}}\bigr)\quad\text{over }\mathbb F_2 .
$$

Each nonzero bit contributes at a distinct exponent. The all-zero case is detected at threshold zero. Otherwise binary search finds the largest nonzero label from $\deg U_Q$. The bounds have $O(n\log B+\log(m+1))$ bits. Compute all $m$ coefficient circuits gate by gate, replacing a field multiplication by its binary structure constants in the given basis. Compute the displayed powers by repeated squaring, with shared intermediate gates. These operations take polynomial bit time even if the actual expansion is dense.

Let $d$ be the largest label present among $P,D_{h_1},\ldots,D_{h_r}$. If all are zero, every $a+h$ is a solution by the two translate identities, and the search is complete. Otherwise define $\lambda(Q)$ as the bit of label $d$. For any polynomial among these or their binary sums and translates, all its labels are at most $d$. Translation preserves $\lambda$ on this subspace. Indeed, translation retains each coefficient at its original monomial, and every additional monomial has smaller weight, which lowers its label even when its coefficient acquires other basis bits.

The first translate identity now gives $\lambda(D_{\sum b_i h_i})=\sum b_i\lambda(D_{h_i})$ for binary $b_i$, and bounds all its labels by $d$. The second identity makes

$$
\sum_i b_i\lambda(D_{h_i})=\lambda(P)
$$

a necessary condition for a solution in the current coset. For each circuit $Q$ on our list, $\lambda(Q)=1$ exactly when $\deg U_Q\ge d$. If every direction bit is zero, the target bit must be one by attainment of $d$, so return the empty set. Otherwise solve this one binary equation, update $a$ by a particular solution and take a basis of the kernel for $H$. This preserves every full solution and drops the dimension by one. The next iteration rebuilds translate circuits from $f,g$ and the updated binary vectors. Consequently circuit size does not accumulate across iterations. If $r=0$, testing $P$ suffices. At most $nm+1$ iterations, including the stopping test, recover the full coset. A malformed input can be rejected before the search by the encoding checks for the succinct shift problem.

## A whole homogeneous layer from one orbit-product rank test

There is a second implementation of the restriction step that can remove several dimensions at once. Let $k$ be the maximum total degree of $P,D_{h_1},\ldots,D_{h_r}$, with the common zero case already settled. Translation fixes the degree-$k$ homogeneous part of every polynomial of degree at most $k$. Consequently $h\mapsto[D_h]_k$ is a binary linear map on $H$, and the equation for the entire layer is $[D_h]_k=[P]_k$. The challenge is to compute its kernel and a preimage with succinct circuits.

Given $Q_1,\ldots,Q_t$ of degrees at most $k$, form the orbit product of binary combinations

$$
N(Q_1,\ldots,Q_t)=\prod_{0\ne b\in\mathbb F_2^t}\Bigl(\sum_{i=1}^t b_i Q_i\Bigr),\qquad N()=1 .
$$

Each of its $2^t-1$ factors has degree at most $k$. Nonzero polynomial products add degrees, so

$$
\deg N\ge k(2^t-1)
\quad\Longleftrightarrow\quad
[Q_1]_k,\ldots,[Q_t]_k\text{ are linearly independent over }\mathbb F_2 .
$$

This includes $k=0$ and dependencies that make the product identically zero. The prime field matters. For $\beta\in\mathbb F_4\setminus\mathbb F_2$, $X$ and $\beta X$ have binary rank two despite lying on one $K$-line.

The norm has a division-free circuit with $O(t^2)$ gates beyond the input circuits. Set $A_0(Y)=Y$ and $A_i(Y)=\prod_{b\in\mathbb F_2^i}(Y+\sum_{j\le i}b_jQ_j)$. Grouping tuples by their final bit gives

$$
A_{i+1}(Y)=A_i(Y)A_i(Y+Q_{i+1})
           =A_i(Y)^2+A_i(Q_{i+1})A_i(Y).
$$

Inductively $A_i$ is additive in $Y$ in characteristic two. Repeated factors remain in the product when the generators are dependent. Each nonzero binary tuple has a last nonzero bit, giving $N=\prod_{i=1}^t A_{i-1}(Q_i)$. Keep the values $A_i(Q_j)$ for all $j>i$ and update them by the displayed recurrence. The formal product is also the Moore determinant $\det(Q_i^{2^j})_{1\le i\le t,\,0\le j<t}$: as a polynomial in independent $Q_i$, the determinant is divisible by each nonzero binary linear form (set that form to zero to make the rows dependent). These distinct irreducible factors have combined degree equal to the determinant's degree. The determinant has a monomial of coefficient one, and the only nonzero scalar in the binary coefficient field is one. The recurrence suffices to implement the test without constructing a matrix. [Subspace polynomials and linearized polynomials, Ben-Sasson et al., §II](https://arxiv.org/pdf/1404.7739)

Build an independent sublist of the direction layers by testing each appended column. Appending the target also tests consistency. To express a dependent column in the selected basis, replace basis element $j$ by that column and apply the test. The new list is independent exactly when its $j$th coordinate is one. This gives coordinates of every dependent direction and the target. Ordinary binary linear algebra yields a particular solution and the full kernel. If the image is zero and the target is inconsistent, stop. Otherwise any consistent nonterminal step has positive image rank by the definition of $k$ and drops the dimension by that rank. The successful outcome and iteration bound follow as in the scalar construction. The zero-target and empty-basis cases obey the same rank test.

All total-degree tests here reduce to the stated univariate oracle. For any particular circuit with binary upper bound $E$, choose a power of two $B'>E$ and put $W=(B')^n$. Replace $X_i$ by $Z^{W+(B')^{i-1}}$. A degree-$d$ monomial maps injectively into the interval $[Wd,W(d+1))$. Compile its $K$ coefficients into their $m$ binary circuits and interleave using $Z\mapsto Z^m$ and offsets $0,\ldots,m-1$ as above. Total degree at least $k'$ is now the single binary threshold $mWk'$. For an orbit product of $t$ entries one may take $E=(2^t-1)D$, whose binary length is $O(s+t+1)$. Every query circuit and threshold therefore has polynomial description length. The number of list tests and arithmetic operations per refinement is polynomial in $nm$.

## Parity complexity of the threshold oracle

The binary degree-threshold language belongs to $\mathrm{NP}^{\oplus\mathrm P}$ and, more precisely, to $\mathrm{RP}^{\oplus\mathrm P}$. Here $\oplus\mathrm P$ answers the parity of the number of accepting paths of a polynomial-time nondeterministic machine. The following specialization of the parse-tree-type method handles cancellations and shared gates. [Fournier, Malod and Mengel, §3](https://doi.org/10.4230/LIPIcs.STACS.2012.362)

Give the output gate demand one and every other gate demand zero. Process gates in reverse topological order. A gate of demand $e$ represents the $e$th power of its output in the current product of powers. At a multiplication gate add $e$ to the demand of each incoming operand. At an addition gate with operands $U,V$, use

$$
(U+V)^e=\prod_{\ell:\ e_\ell=1}\bigl(U^{2^\ell}+V^{2^\ell}\bigr).
$$

For each set bit of $e$, choose which operand receives its value. Each partition defines one nondeterministic branch. Accumulate demands even when both operands are the same gate, retaining multiplicities of branches. A zero leaf with positive demand kills that branch. Every surviving branch contributes $Z^j$, where $j$ is the sum of demands at the variable leaves. Thus $[Z^j]Q$ is the parity of surviving branches producing exponent $j$. The maximum demand is bounded by the size of the unfolded formula (at most $2^{s+1}$ nodes). All demands, sums and nondeterministic tapes on each path have polynomial bit lengths. Guessing $t\le j\le 2^s$ and testing that parity already gives the nondeterministic-oracle upper bound.

For the one-sided randomized bound, construct an extension $E$ of $\mathbb F_2$ of size greater than $4\cdot2^s$, with $O(s+1)$ binary coordinates, and sample a uniform $y\in E$. An explicit field modulus can be found in polynomial time over the fixed prime field. For each output coordinate run a parity query as above, retaining a surviving path exactly when $j\ge t$ and that coordinate of $y^j$ equals one. Powering by a binary exponent takes polynomial bit time. The resulting bits are those of $\sum_{j\ge t}[Z^j]Q\,y^j$. This polynomial is zero whenever $\deg Q<t$. Otherwise it is nonzero of degree at most $2^s$ and the probability that $y$ is a root is less than $1/4$. Accept exactly when at least one output bit is one. This proves the oracle bound and gives a bounded-error polynomial-time coset search relative to $\oplus\mathrm P$ by amplifying each of the polynomially many adaptive oracle answers. The deterministic reduction first proved above uses exact threshold answers. [Shoup, deterministic construction in fixed characteristic](https://www.shoup.net/papers/detirred.pdf)

## Scope and verification

Dvir, Oliveira and Shpilka's Theorem 1.5 reduces shift equivalence to ordinary PIT for appropriate circuit classes in characteristic zero or above the degree, with polynomial dependence on the *numerical* degree. Here the characteristic is two, the degree enters the bit cost logarithmically, and the oracle decides degree thresholds. A deterministic polynomial-time implementation of this oracle would settle the classical shift problem on all the indicated circuit descriptions. The finite-field function $x\mapsto x^2+x$ vanishes on $\mathbb F_2$ despite its positive formal degree, so testing on base-field points does not implement the oracle. Earlier sparse-shift work provides an efficient coefficient procedure for explicitly listed monomials and the same underlying filtered-coset identity. [Dvir, Oliveira and Shpilka, Theorem 1.5](https://arxiv.org/pdf/1401.3714) · [Earlier sparse and filtered results](SparsePolynomialShifts.md)

There is also a direct deterministic polynomial-space implementation of the degree oracle. For a multiplication gate, compute coefficient $k$ by looping over $0\le i\le k$ and adding the products of the child coefficients $i$ and $k-i$ in $\mathbb F_2$. Addition is coefficientwise. Recursively evaluate one pair at a time and scan the candidate output degrees up to a binary syntactic bound. The recursion depth is bounded by circuit size and all counters have polynomially many bits. This supplies a space bound only. Koiran and Perifel define a related polynomial-family model by means of integer coefficient bits. [Koiran and Perifel, Definitions 1–2](https://perso.ens-lyon.fr/pascal.koiran/Publis/vpspace.pdf)

The companion Lean source proves additivity of the recurrence, its product over all binary choices with multiplicity, the factorization by successive pivots, and the domain criterion that the pivot product vanishes exactly when a nonempty choice sums to zero. All four roots elaborated in Lean 4.34.1 with warnings as errors and passed fresh kernel replay. Their transitive axiom lists contain only `propext`, `Classical.choice` and `Quot.sound`. The full algorithm and its complexity bound are analytical. Independent external proof review remains open. [Lean source](MooreDegreeShiftReduction.lean)

The proof-specific Python fixture uses expanded polynomials to emulate degree queries. It compares both reduction outputs to exact shift sets in 355 cases, covering every pair of binary univariate polynomials of degree at most three, examples over $\mathbb F_4$, and three explicitly derived shifts of $X^{2^{4096}+1}$. It compares 32 recurrence products against their literal enumerations, including dependent generators, and checks their total-degree packing. On 66 circuits it compares the parity of the binary-demand routes with independent forward polynomial arithmetic. [Finite verification](../../verification/moore_degree_shift_reduction.py)
