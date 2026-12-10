# A rank-two endpoint with exponentially many entries in every Clifford frame

For every $m\ge1$ there is a uniformly constructible polynomial-size circuit $F$ on $m+13$ qubits with

$$
 F^2=I,\qquad \operatorname{rank}(F-I)=\operatorname{rank}(F-\Pi)=2,
 \qquad \|F-\Pi\|_{\rm op}=\sqrt{1023}/256<1/4.
$$

Here $\Pi$ flips a tag bit if the work register is zero, independently of a target bit. Put $a=\cos(\pi/8)$. For **any** pair of Clifford unitaries $C_1,C_2$, some computational-basis column of $C_2^\dagger F C_1^\dagger$ has at least $a^{-2m}/12$ nonzero entries. In a common input and output Clifford frame $C$, some column of $C^\dagger F C$ has at least $a^{-2m}/4-1$. The bounds concern exact nonzero entries in matrices of the **completed** circuit. This family has the known endpoint $\Pi$ on every input. [Endpoint definition and gate model](TwoPointReflection.md)

## Full-space gate construction

Use $k=10$ flag qubits, $m$ data qubits, one scratch qubit, one target and one tag. The work register consists of flags, data and scratch. The two orthonormal negative eigenvectors of $\Pi$ are $v_b=|0_{\rm work}\rangle|b\rangle_{\rm target}|-\rangle_{\rm tag}$ for $b=0,1$. Construct a unitary $W$ as follows, in chronological order.

1. When the target is zero, reflect the flags by $I-2|+^k\rangle\langle+^k|$. Apply $H$ on all flags, phase-flip the simultaneous zero address of flags and target, and undo those Hadamards. This realizes the specified control on every basis state. The zero-address phase has the native borrowed-wire synthesis in the endpoint construction.
2. On each data qubit in turn apply $H$, then $T$ controlled on the first flag, then $H$. Implement the middle operation by Toffoli from flag and data into scratch, $T$ on scratch, and the same Toffoli. On either distinguished input the scratch starts at zero and returns to zero at each use. On arbitrary scratch inputs the actual three gates still define a unitary; use its actual inverse in $W^\dagger$.
3. Set $F=W\Pi W^\dagger$. The middle $\Pi$ tests **every** work bit, including scratch. Invert its zero controls by $X$ gates and use the target as a borrowed bit to implement the multi-controlled tag flip, restoring the target on all inputs. The borrowed-bit construction gives $O((m+k)^2)$ native gates in the whole circuit, with $T^\dagger=T^7$ if required. [Borrowed-wire synthesis](TwoPointReflection.md#exact-gate-synthesis-on-all-wires) · [Barenco et al., Lemma 7.3 and Corollary 7.4](https://arxiv.org/pdf/quant-ph/9503016#page=20)

Write $D=2^k$ and $w=Wv_0$. The reflected flag amplitude at address $f$ is $\mathbf1_{f=0}-2/D$. On first flag zero the data output is unchanged. On first flag one the data output is $|u\rangle^{\otimes m}$ with $u=HTH|0\rangle$. Thus $\langle v_0,w\rangle=1-2/D$. Conditioning on first flag one has probability $2/D$ and gives, up to a global phase, the normalized state

$$
 |1\rangle|+\rangle^{\otimes(k-1)}\,|u\rangle^{\otimes m}
 |0\rangle_{\rm scratch}|0\rangle_{\rm target}|-\rangle_{\rm tag}.
\tag{1}
$$

Also $Wv_1=v_1$. The negative eigenspace of $F$ is exactly $\operatorname{span}(w,v_1)$. For $P_z=|z\rangle\langle z|$ one has $F-\Pi=-2(P_w-P_{v_0})$. The two unit vectors have distinct lines, so the projector difference has rank two and eigenvalues $\pm\sqrt{1-(1-2/D)^2}$ on their span. Hence the operator distance is $4D^{-1/2}\sqrt{1-D^{-1}}$, giving the stated value. The same construction with $k\ge 2r+4$ gives distance less than $2^{-r}$ while retaining the nonzero branch (1).

## The branch forces large support

Every Clifford image of a basis vector is flat in modulus on an affine binary support. For a state with stabilizer ancillas tensored with $|u\rangle^{\otimes m}$, the absolute overlap with **any** stabilizer state is at most $a^m$. To see the ancilla step, first use local Cliffords to send the stabilizer ancillas in (1) to zeros and $u$ to $a|0\rangle+b|1\rangle$ up to a scalar, where $b=\sin(\pi/8)$ (apply $S$ to $u$). In a stabilizer test vector, the slice at zero ancillas has squared norm at most one and is flat on an affine data support if nonempty. If that support has dimension $l$, choose $l$ coordinate positions bijecting it onto $\{0,1\}^l$. Summing absolute amplitudes on these coordinates bounds the normalized overlap by $a^{m-l}((a+b)/\sqrt2)^l=a^m$. This includes tests entangled across data and ancillas. [Affine-support bound](WeakTrajectory.md#an-exact-obstruction-for-affine-supports) · [Dehaene and De Moor, Theorem 5](https://arxiv.org/pdf/quant-ph/0304125#page=6)

It follows that (1) has support on at least $a^{-2m}$ labels in **every** Clifford basis, since the squared amplitudes sum to one. In any such basis, the projector onto first flag one is $(I-P)/2$ for a signed Pauli $P$. Every Pauli sends a basis label to one label up to phase. Thus this projector at most doubles the number of occupied labels. A nonzero normalization leaves the support unchanged.

Suppose every column of $C^\dagger F C$ has at most $s$ nonzero entries. Each column of $C^\dagger(F-I)C$ has at most $s+1$. Two columns span the range by rank two, so every vector in the range is supported on their combined set of at most $2(s+1)$ labels. This applies to $C^\dagger w$. Projecting and normalizing it yields (1) in that frame, giving $4(s+1)\ge a^{-2m}$.

## Independent input and output frames

Let $B=C_2^\dagger F C_1^\dagger$, $K=C_2^\dagger C_1^\dagger$ and $d=2^{m+k+3}$. Then $\operatorname{rank}(B-K)=2$, and $\|B-K\|_F^2=8$ since $F-I$ has exactly two eigenvalues $-2$ and all others zero. The Clifford $K$ has a common column width $t$ and each nonzero entry has modulus $1/\sqrt t$. Indeed $K|0\rangle$ is a stabilizer state, and all other columns are its images under Paulis $KX^xK^\dagger$.

If every column of $B$ has width at most $s$, its missing entries relative to each column of $K$ alone contribute at least $\max(0,1-s/t)$ to the squared column error. Thus $d\max(0,1-s/t)\le8$, implying $t\le2s$ for $d\ge16$. Each column of $B-K$ now has width at most $3s$. Its range is $C_2^\dagger\operatorname{ran}(F-I)$ and is spanned by two such columns. In particular $C_2^\dagger w$ has support on at most $6s$ labels. The same Pauli projection gives $12s\ge a^{-2m}$ as claimed.

The promise admits a one-sparse approximation $\Pi$ at its prescribed error. The proof uses exact zeros and a normalized projected branch, and establishes a representation bound for this gate family. It gives no time lower bound for reading its source or selecting its endpoint. The stabilizer overlap and borrowed-wire synthesis are prior results. The combination with the range of a rank-two perturbation is the local argument here. Priority and independent external review are unassessed.

## Both endpoints with infinite-order gate words

A second construction realizes the same two exact support lower bounds for **each** endpoint, with an infinite-order unitary in both cases. Add one marker to the work register. The vectors $v_0,v_1$ again have all work zero and tag $|-\rangle$. Write $R_z=I-2|z\rangle\langle z|$ for a unit vector $z$, and choose a spectator $z$ equal to $v_0$ except that its marker is one. In particular $\Pi=R_{v_0}R_{v_1}$.

Define a new $W$ by applying $H$ on all $k$ flags, flipping the target when all flags and the marker are zero, and undoing those flag Hadamards. For each data qubit apply $H$, then $T$ controlled jointly on first flag one and marker zero, then $H$. For this middle gate, toggle scratch conditioned on the first flag, the negative marker control and the data bit, apply $T$ to scratch, and repeat the toggle. The previous borrowed-bit construction implements that toggle and the target flip. All borrowed bits are restored on every input. Scratch starts clean in $v_0,v_1,z$. On $z$ the control is disabled and $Wz=z$.

Put $p=2^{-k}$, $w_b=Wv_b$. Immediately before the data gates the flag and target state on this input is

$$
 |0^k\rangle|b\rangle+p\sum_f|f\rangle(|1-b\rangle-|b\rangle).
$$

In particular $\langle v_b,w_b\rangle=1-p$ and $\langle v_{1-b},w_b\rangle=p$. The branch where the first flag is one has squared norm $p$. Its normalized state consists of the data $|u\rangle^{\otimes m}$ and stabilizer ancillas, now with target $|-\rangle$ up to a global sign. Marker and scratch remain zero in this branch.

For either choice $b$, use the full-space native word for

$$
 F_b=(R_{v_0}R_z)W(R_{v_b}R_z)W^\dagger=R_{v_0}R_{w_b}.
$$

For the equality, $Wz=z$ and $w_b\perp z$ imply that the two spectator reflections cancel. To implement a balanced factor $R_{v_i}R_z$, first apply $H$ on the tag. The two marked vectors are then distinct computational addresses. A reversible affine transformation sends them to zero and a single standard coordinate vector: translate the first to zero, select one nonzero bit of the difference, and clear its other nonzero bits with CNOTs. Phase-flip the zero address on the remaining wires using that freed coordinate as a borrowed bit. Undo the affine transformation and the tag Hadamard. This implements both marks on the entire Hilbert space with the same polynomial gate bound. Introducing the balanced factors avoids any requirement for a full-width phase flip at one isolated address.

Let $\alpha_b=\langle v_0,w_b\rangle$, equal to $1-p$ for $b=0$ and $p$ for $b=1$. Multiplication on the left by $R_{v_0}$ turns $F_b-I$ and $F_b-\Pi$ into differences of distinct line reflections. Both ranks are exactly two. Moreover

$$
 \|F_b-\Pi^b\|_{\rm op}=2\sqrt{1-(1-p)^2}<\sqrt{8p}.
$$

Taking $k\ge7$ gives the $1/4$ promise, and $k\ge2r+3$ gives error less than $2^{-r}$. The range of $F_b-I$ is $\operatorname{span}(v_0,w_b)$: the product acts as the identity on its orthogonal complement, preserves the span, and the defect has rank two. On that span the determinant is one and the trace is $4\alpha_b^2-2$, by expanding the product of the two line reflections. For $k\ge2$ this rational trace has reduced denominator $2^{2k-2}$ because $\alpha_b$ has odd numerator over $2^k$. If $F_b$ had finite order its two active eigenvalues would be roots of unity and their sum would be a rational algebraic integer, hence an integer. This proves infinite order on both sides.

Finally $\|F_b-I\|_F^2=8(1-\alpha_b^2)\le8$. The two-column range proof above uses $w_b\in\operatorname{ran}(F_b-I)$, its nonzero projected product branch, and this upper bound on the Frobenius defect. It therefore gives $s\ge a^{-2m}/4-1$ in a common Clifford frame and $s\ge a^{-2m}/12$ with independent Clifford flanks, for both $b=0$ and $b=1$. The descriptions explicitly specify $b$ and are uniform in $m,k,b$; these examples isolate the exact representation requirement even on nonperiodic families approaching either known endpoint.

## Verification

The accompanying fixture compared all 20,480 entries of two completed native gate words (64 and 128 dimensions) with the rank-two formula in exact cyclotomic arithmetic. It checked both distinguished vectors and the projected branch also at $k=10,m=2$, including the squared operator-distance constant. For the infinite-order extension it also compared all 163,840 entries of four complete words (both bits at dimensions 128 and 256), and checked both branch vectors, the spectator and the trace denominator at $k=7,m=1$. The all-Clifford and all-width bounds are analytic. Lean elaboration, fresh kernel replay and axiom auditing for this construction are `NOT_RUN`. [Verification fixture](../../../verification/sparse_endpoint_magic_obstruction.py)
