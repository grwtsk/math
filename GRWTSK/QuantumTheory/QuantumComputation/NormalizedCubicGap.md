# A normalized cubic-gap criterion for BQP decision circuits

A polynomial-time uniform BQP decision circuit can be associated with a Boolean cubic polynomial whose **signed** exponential sum distinguishes the two answers. The scale depends on both the number of path variables and the number of wires. This note gives the reduction, its error margins, and a deterministic exact evaluator under a constructive hypothesis on the cubic terms. The consumer is a classical decision algorithm given the original input and its uniform circuit generator. The hardness and hitting-set arguments come from Montanaro. [Montanaro, Propositions 1, 8, 13 and 14](https://arxiv.org/pdf/1607.08473v1)

## Uniform reduction to real gates

Fix a BQP language with polynomial-time circuit generator, a finite constant-arity gate set with efficiently computable entries, zero-initialized workspace and acceptance on output bit 1. Hardwire the classical input into state preparation if needed. Amplify to acceptance probability $p\ge 9/10$ on yes inputs and $p\le 1/10$ on no inputs. For example, take 99 independent copies and reversibly compute majority into an output qubit. Starting with error at most $1/3$, Hoeffding's bound gives majority error at most $\exp(-99/18)<1/10$. The registers holding the copies may be retained.

Suppose the resulting complex unitary $U$ has $m\ge1$ gates. Use the complex basis consisting of Hadamard $H$ and controlled-$S$, where $S=\operatorname{diag}(1,i)$. For this strictly universal basis, the constructive Solovay–Kitaev algorithm compiles each constant-arity gate with operator-norm error at most $1/(40m)$ up to global phase. Use at least two wires for synthesis, tensoring with identity on a spare wire when needed. The inverse of controlled-$S$ is its third power. At fixed arity, synthesis and target-entry computation to the required precision take polynomial time in $\log(40m)$ under the stated gate assumption. The product telescoping inequality then gives $\|U'-e^{i\phi}U\|\le 1/40$ for the synthesized circuit $U'$. [Aharonov, Theorem 1 and Section 3](https://arxiv.org/pdf/quant-ph/0301040v1) · [Dawson and Nielsen, Sections 3–5](https://arxiv.org/pdf/quant-ph/0505030v2)

Encode a state $a+ib$ as $|0\rangle a+|1\rangle b$ using one extra qubit. A gate $A+iB$ acts on this encoding through the real block matrix

$$
\begin{pmatrix}A&-B\\B&A\end{pmatrix}.
$$

Summing the two flag probabilities recovers every computational-basis probability on the data. Realification is exact even when a global complex phase rotates the flag. The real form of $H$ simply applies $H$ to the data. For controlled-$S$, let $K$ be Toffoli on the flag, controlled by the two data bits. In rightmost-first matrix order, $K H_f K H_f$ is identity when either control is zero and $XHXH=XZ$ when both are one. This last matrix sends $(a,b)$ to $(-b,a)$ as multiplication by $i$ requires. Replace each Toffoli by $H_f\,CCZ\,H_f$ on its target. These are constant-size substitutions made by a deterministic classical generator. [Aharonov, Definition 1 and Theorem 2](https://arxiv.org/pdf/quant-ph/0301040v1)

Let $W$ be the resulting real circuit, $p_W$ its acceptance probability, and $Z_o$ the Pauli $Z$ on the output. For unit vectors $u,v$,
$|\langle u,Z_o u\rangle-\langle v,Z_o v\rangle|\le2\|u-v\|$ by inserting one cross term and using $\|Z_o\|=1$. Hence $|(1-2p_W)-(1-2p)|\le1/20$. The real circuit has $1-2p_W\le-3/4$ on yes inputs and $1-2p_W\ge3/4$ on no inputs.

## A signed integer and its denominator

Form the echo $V=W^\dagger Z_o W$. Pad both ends with two columns of $H^{\otimes\ell}$, where $\ell$ counts all data, flag and workspace wires. Each pair acts as identity. Designate the outermost columns as boundaries, and count the $h$ remaining Hadamard gates as internal. In the resulting path expansion, start with one variable on each wire and introduce a fresh variable after each internal Hadamard. There are $n=\ell+h$ variables. An internal Hadamard between segments $u,v$ contributes the monomial $uv$. Each diagonal $Z,CZ,CCZ$ contributes the product of its current segment variables. Add modulo two, retaining the declared domain even if coefficients cancel. This constructs a multilinear degree-at-most-three function $f$ in polynomial time.

Every assignment $z$ now specifies one path. Its sign is $(-1)^{f(z)}$ by the Hadamard matrix entries and the diagonal phases. Each of the $2\ell+h$ Hadamards contributes $1/\sqrt2$ to its magnitude. Thus the signed sum and the decision amplitude satisfy

$$
G=\sum_{z\in\mathbb F_2^n}(-1)^{f(z)}
 =\#\{f=0\}-\#\{f=1\},\qquad
D=2^{\ell+h/2}=2^{(n+\ell)/2},\qquad
\frac{G}{D}=\langle 0|V|0\rangle=1-2p_W.
$$

Here $h$ is even since $W$ and $W^\dagger$ contribute equally and the internal padding contributes $2\ell$. Thus $D$ is an integer power of two with a polynomial-length binary representation. For a general boundary-padded circuit $C$, Proposition 1 gives $G/D=\langle 0|C|0\rangle$ with the displayed real denominator even when $h$ is odd. [Montanaro, Section 2 and Proposition 1](https://arxiv.org/pdf/1607.08473v1)

A deterministic algorithm returning $\widehat G$ with $|\widehat G-G|\le D/3$ can decide this input by testing $\widehat G<0$. On either side the estimated signed amplitude is at least $3/4-1/3=5/12$ away from zero. If a probability value is wanted, $(1-\widehat G/D)/2$ has error at most $1/6$ against $p_W$ and at most $1/6+1/40$ against the amplified $p$. Montanaro's Proposition 8 states BQP-hardness for the tolerance $2^{(n+w(f))/2}/3$, where $w(f)$ is the minimum number of wires of a circuit representing $f$. The explicit echo witnesses $w(f)\le\ell$, so that tolerance suffices without computing an optimum representation. The estimator on the image of the reduction needs only the known $D/3$ tolerance. A polynomial-time deterministic estimator there would imply $\mathrm{BQP}\subseteq\mathrm P$ and hence equality using reversible classical computation. [Montanaro, Proposition 8 and the discussion following it](https://arxiv.org/pdf/1607.08473v1)

The usual Boolean bias is $G/2^n=2^{-h/2}(1-2p_W)$. A fixed additive tolerance for that bias loses the decision signal when $h$ grows. For a concrete check, take a one-wire circuit with arbitrarily many adjacent $HH$ pairs. It always measures zero, although the ordinary bias of the padded echo tends to zero. Squaring the amplitude also loses its sign.

## Finding a basis and a hitting set

In a fixed variable basis let $S$ contain a variable from each nonzero cubic monomial, and write $k=|S|$. For each assignment $a$ to $S$, form the restricted polynomial $q_a$. It has degree at most two, and $G=\sum_a \operatorname{gap}(q_a)$. Keep the constant and the number of remaining variables in every branch. To evaluate a quadratic gap, pick a term $uv$ and write $q=uv+uA(y)+vB(y)+C(y)$ with $A,B$ affine. Summing over $u,v$ gives $2(-1)^{C(y)+A(y)B(y)}$ for each $y$. The new exponent is still quadratic after multilinear reduction. An affine form on $r$ variables has gap zero if its linear part is nonzero and $(-1)^c2^r$ otherwise, with $c$ its constant. Each elimination costs $O(n^2)$ binary coefficient operations. At most $n/2$ are needed. Enumerating restrictions therefore costs $2^k\operatorname{poly}(n)$ bit operations, including summation of signed integers of $O(n+1)$ bits. [Montanaro, Proposition 13](https://arxiv.org/pdf/1607.08473v1)

A fixed-basis bound on the **minimum** hitting-set size $k_*$ already gives a deterministic $2^{3k_*}\operatorname{poly}(n)$ algorithm. Greedily select a maximal collection of pairwise disjoint cubic supports. Its union hits every remaining support by maximality, and every hitting set needs at least one distinct vertex per selected support. Thus its union has size at most $3k_*$. This search is polynomial even without knowing $k_*$.

For a specified $L\in GL_n(\mathbb F_2)$, substitution $z=Ly$ preserves $G$ by bijection. Check invertibility by elimination, expand $f(Ly)$ and reduce using $y_i^2=y_i$. There are $O(n^3)$ source monomials and at most $O(n^3)$ products to expand per monomial. These operations have polynomial bit cost even for dense $L$. Retain the denominator of the source circuit when using this transformed gap. [Montanaro, Proposition 14](https://arxiv.org/pdf/1607.08473v1)

If the uniform generator can also find, in time polynomial in the input length $N$, a basis in which $k_*=O(\log(N+2))$, the exact procedure decides the family in deterministic polynomial time. The same conclusion holds if a polynomial-time procedure returns a polynomial-length list of candidate bases containing one with this guarantee. Compute all greedy covers and choose the smallest. A supplied basis and cover can be verified and used for one instance. Their existence for each input by itself gives no deterministic construction bound. Enumerating $GL_n(\mathbb F_2)$ has $\prod_{j=0}^{n-1}(2^n-2^j)=2^{\Theta(n^2)}$ candidates. A uniform algorithm for the normalized gap over the full reduction image remains an additional premise. A related connected circuit family exhibits raw echo polynomials whose quadratic affine slices all have codimension linear in the width, while summation of a linear character evaluates their gaps. [Affine restrictions of cubic echoes](CubicEchoAffineRestrictions.md)

## Verification scope

The reduction and evaluator above are analytic arguments using the cited universality and synthesis theorems. Integer-state evolution and direct enumeration of the path polynomial gave the same normalized expectation for 87 small circuit/output pairs on one to three wires, covering positive, negative and zero answers. As a separate algebraic check, all 1,024 subsets of the ten cubic monomials on five variables, with fixed lower part $1+x_0+x_1x_2$, preserved their enumerated gaps under $x_0\leftarrow x_0+x_1$ and under summation over greedy-cover restrictions. Each greedy cover satisfied the factor-three bound against exhaustive minimum cover. The real controlled-$S$ substitution agreed on all eight basis vectors using integer Hadamard numerators. These are finite checks. Lean elaboration, kernel replay, axiom audit and external independent review of this note are `NOT_RUN`.
