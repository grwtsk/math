# Deterministic echo signs from differences between forward paths

For a real circuit on a basis input over $H,X,Z,\mathrm{CX},\mathrm{CZ},\mathrm{CCZ}$, let $E=1-2p$ be the signed expectation of a measured output bit. The following algorithm computes $E$ exactly in $2^r\operatorname{poly}(L)$ bit operations, where $L$ is circuit input length and $r$ is a rank computed from the circuit. An infinite family has $r=2$ and $|E|=3/4$ while its actual compiled doubly even code has ordinary bias exponentially small in the number of wires. Thus a lower bound on that bias is unnecessary for this subclass. [Code compiler and normalization](DoublyEvenEcho.md)

## Pairing paths with the same output

Let $h$ be the number of forward Hadamards and let $V=\mathbb F_2^h$. A path $x$ has amplitude $2^{-h/2}(-1)^{\phi(x)}$, final bit string $Ax+c$, and measured bit $l(x)=\lambda(x)+c_o$ with $\lambda$ linear. To compute these quantities, introduce one new variable at each Hadamard, add the product of its old and new bit to the phase, and update affine wire labels for $X$ and $\mathrm{CX}$. The diagonal gates add products of up to three affine labels. Collecting squarefree terms leaves a polynomial-size Boolean cubic $\phi$. [Montanaro, circuit-to-cubic path expansion](https://arxiv.org/pdf/1607.08473#page=3)

Expand the square of each real output amplitude. The paired paths $x,x+v$ have the same output exactly when $v\in K=\ker A$. With $\Delta_v\phi(x)=\phi(x+v)+\phi(x)$, the expectation is
$$
 E=2^{-h}\sum_{v\in K}\sum_{x\in V}(-1)^{\Delta_v\phi(x)+l(x)}.
$$
The factor $2^{-h}$ averages over $x$ alone. Averaging over $v$ as well would change the expectation by the factor $|K|$. The inner exponent is quadratic for every $v$. [Lean pair reindexing](FoldedPathDisplacements.lean)

## Discarding and combining displacements by linear algebra

Let $T(a,b,c)=\Delta_a\Delta_b\Delta_c\phi(0)$ be the alternating trilinear form of the cubic. Compute
$$
 W=\{w\in V:T(k,w,z)=0\text{ for every }k\in K,z\in V\}.
$$
This uses ordinary Gaussian elimination with a basis of $K$ and the coordinate directions for $z$. For $w\in W$ and $v\in K$, the second derivative $B(w,v)=\Delta_w\Delta_v\phi(0)$ has the same value at every base point, since all its first differences vanish. On $W\times K$ this pairing is bilinear. Indeed $\Delta_{a+b}f(x)=\Delta_a f(x)+\Delta_b f(x+a)$; after applying the other difference, the translated term is constant. Evaluate $B$ on basis pairs using four values of $\phi$.

Translating $x$ by $w$ multiplies the inner summand by $(-1)^{B(w,v)+\lambda(w)}$. A negative multiplier forces its entire sum to vanish. Solve $B(w,v)=\lambda(w)$ on $K$ for all basis elements $w$ of $W$. An inconsistent system gives $E=0$. Otherwise let $v_0+H$ be its solution set. This uses the same affine character cancellation as the general cubic pivot rule, applied here to the two copies of the forward circuit. [Affine pivot identity](AffinePivotConfluence.md)

Define $H_0=\{u\in H:T(u,V,V)=0\}$ and $r=\dim H-\dim H_0$. Choose a complement $J$ with $H=J\oplus H_0$. For each of its $2^r$ elements $a$, evaluate just one joint quadratic sum, on $(x,u)\in V\times H_0$, with exponent
$$
 G_a(x,u)=\phi(x)+\phi(x+v_0+a+u)+l(x).
$$
Its third derivative on any three directions $(x_i,u_i)$ is
$T(x_1,x_2,x_3)+T(x_1+u_1,x_2+u_2,x_3+u_3)=0$. Each $u_i$ is in the radical and the two remaining copies cancel. A Boolean polynomial of degree at most three with zero third derivative has degree at most two. This absorbs all $2^{\dim H_0}$ displacements in the same sum without enumerating them.

Recover the coefficients of $G_a$ by evaluations on zero, coordinate vectors and pairs of coordinate vectors. A quadratic pivot $st+sA+tB+D$ sums over $s,t$ to $2(-1)^{AB+D}$. A final affine phase has sum zero or a signed power of two. Add the resulting exact integers and divide once by $2^h$. Kernel construction, quadratic sums, accumulators and the gate scan have polynomial bit cost per representative. In particular $r=O(\log L)$ suffices for a deterministic sign on any promised family, whatever the sign bias of the compiled code. Large $r$ can still require exponential work.

One can also charge an additive error for omitting a specified block $a+J'$ of representatives. Let $b=\dim H_0$ and let $P_a$ be the binary polar matrix of $G_a$. For each basis vector $e$ of $J'$, the difference $P_{a+e}-P_a$ is the form $T(e,x,x')$ on the $V$ coordinates, zero on the $H_0$ coordinates. It follows by taking two differences of $\Delta_e\phi(x+v_0+a+u)$. Thus the polar family is affine-linear in $a$. Compute the common kernel $S$ of these direction matrices and let $\rho$ be the rank of the rows $P_a(s,-)$ for a basis $s$ of $S$. All block members have at least this polar rank. A quadratic phase of rank $R$ on $h+b$ bits has signed sum of magnitude either zero or $2^{h+b-R/2}$ by the same pair elimination. The entire block contributes at most $2^{\dim J'+b-\rho/2}$ to $|E|$ by the triangle inequality. Add these bounds over disjoint omitted blocks. The computed sign is certified when the retained absolute value exceeds that total. Constructing the block cover, computing every rank and evaluating all retained terms count toward runtime. This optional bound can exceed the decision margin.

## A family with a constant decision margin and tiny compiled bias

Take odd $n\ge3$. Partition the $n-1$ non-output wires into two sets $I,J$ of odd sizes differing by at most two. Let $D$ use one gate $\mathrm{CCZ}(0,i,j)$ per pair $(i,j)\in I\times J$. Choose one wire $i_*\in I$ and one $j_*\in J$. Apply the following layers in time order:
$$
 H^{\otimes n},\quad D,\quad Z_{i_*}Z_{j_*},\quad H^{\otimes n},\quad D,\quad H_0,\quad X_0^\epsilon .
$$
Measure wire zero. A uniform circuit may instead use a CNOT from a basis input carrying $\epsilon$ for the final flip. Write $P(x),Q(x)$ for the two block parities and $p,q$ for their bit masks. The free forward labels are $x,y\in\mathbb F_2^n$ and the final Hadamard output $z\in\mathbb F_2$. The phase and readout are
$$
 x_0P(x)Q(x)+x_{i_*}+x_{j_*}+x\cdot y+y_0P(y)Q(y)+y_0z,\qquad z+\epsilon.
$$
The common output permits displacements $(a,se_0,0)$, leaving $n+1$ binary parameters. Summing over $z$ forces $s=1$. Translation of $y$ in the joint kernel of $P$ and $Q$ then forces $a$ into $\langle p,q\rangle$. These translations belong to $W$. All four choices survive the mixed linear equations: in the $x$ block $W$ consists of directions annihilating the independent forms $x_0,P(x),Q(x)$, and their pairing with $se_0$ vanishes. The two independent remaining $a$ directions have independent nonzero contractions with the cubic since the blocks are disjoint and each has odd size. Thus $r=2$.

For $a=cp+dq$, summing the $y$ sign $(-1)^{P(y)Q(y)+a\cdot y}$ gives normalized value $(-1)^{cd}/2$. In the $x$ block the exponent is $x_0(1+cQ(x)+dP(x)+cd)+c+d$, apart from the output flip. Its mean vanishes at $(c,d)=(0,0)$ and equals $(-1)^{c+d}/2$ otherwise. The three nonzero combined contributions are all $-1/4$. Consequently $E=(-1)^{\epsilon+1}3/4$ and the two acceptance probabilities are $7/8$ and $1/8$. Both non-Clifford layers affect the measurement: removing either full $D$ layer gives an unbiased output. With the first removed, the state before the second $D$ is a basis state. With the second removed, the $y$ sum forces $a=0$ and the remaining $x_0$ character averages to zero.

In the literal circuit $U^\dagger Z_0 U$, the two adjacent innermost $H_0$ gates enclose $Z_0$ (up to the sign of the optional $X_0$ conjugation). Summing their intermediate path bit imposes the flip between the two middle labels and contributes a factor two. The two outer $D$ layers record every bit of the first and third $n$-bit path labels. The two inner $D$ layers record both middle labels, now related by that flip. No further constraints couple the three independent $n$-bit labels. With the final basis output fixed, the remaining Clifford phases are $x\cdot y+x'\cdot(y+e_0)$ up to relabeling $y$. The two $Z_{i_*}Z_{j_*}$ layers add linear forms. At zero all these terms vanish, as do all CCZ products even for the middle label $e_0$. Thus the unflipped phase has constant zero, and the optional output flip changes its constant by one. The [actual compiler](../../../verification/compile_echo_code.py) uses homogeneous columns and appends its two-bit negative-sign code exactly for that constant. Starting with $4n+2$ Hadamards, the one singleton elimination therefore gives the returned parameters
$$
 d=3n+2\epsilon,\qquad K=4n+2\epsilon,\qquad
 \left|S(C)/2^d\right|=3\cdot 2^{-n-2-\epsilon}.
$$
These parameters describe the source as supplied to that compiler. A different circuit simplification can change the compiled code. The fixed sign cost above uses neither a general small-bias estimate at this precision nor an algorithm for arbitrary code signs.

These same codes have superlogarithmic binary branch-width. For each first-layer CCZ the seven-column compiler block includes $x_i+x_j$. The path bit forms $x_i$ are independent on the surviving record slice. These columns represent the edge vectors of the complete bipartite graph on the two data blocks. Let $m=\min(|I|,|J|)$; retain a balanced $K_{m,m}$ restriction. Contracting $m-1$ matching edges gives $K_{m+1}$ after deleting duplicate edges: the vertex sets are the $m-1$ matched pairs and the two unmatched singleton vertices. In the binary representation contraction quotients by the span of the matched edge, identifying its endpoint vectors.

For the cut convention $\dim(\operatorname{span}A\cap\operatorname{span}B)$, removing columns cannot increase the restricted cut, and contracting an edge also cannot increase it. If the contracted column $e$ lies on side $A$ of an original cut, the quotient intersection dimension is $\dim\langle A\rangle+\dim\langle B,e\rangle-\dim\langle A,B\rangle-1$ for nonzero $e$. This is at most the original cut dimension. Prune the removed leaves of an original branch tree, suppress vertices of degree two, and restrict each surviving cut from an original edge. Hence the complete-graph lower bound gives width $\Omega(m)=\Omega(n)$ for the original tree. This family simultaneously has exponential inverse bias and linear width, while the folded calculation uses four quadratic sums. [Complete-graph cut bound and convention](CodeSignBranchWidth.md)

## Verification

The [executable verifier](../../../verification/folded_path_displacements.py) compares 429 folded values with integer statevector simulation and tests a nonzero case that sums over a positive-dimensional $H_0$. It checks the reported dimensions and both signs through 39 wires, enumerates all words of the actual compiled codes through five wires, and checks the family directly by statevector through nine wires. Its optional `--scaffold` run compiles the two signs at three, five and seven wires with the self-hosted native circuit compiler, then checks the exact acceptance probabilities from its optimized OpenQASM. Sixty finite blocks checked both the shared-row rank and the aggregate omission bound. The [Lean companion](FoldedPathDisplacements.lean) formalizes the finite pair reindexing and the exact zero-sum implication of a sign-reversing translation. Warnings-as-errors elaboration and fresh transitive kernel replay passed for both theorems; the axiom audit reported `propext`, `Classical.choice` and `Quot.sound`. The rank algorithm, optional error budget, compiler scale and circuit-family evaluation are analytical.
