# Selecting a permutation endpoint for a monomial gate block between two Clifford circuits

Consider a quantum gate list $F=C_2 M C_1$ on $n\ge2$ wires. The Clifford circuits $C_1,C_2$ act before and after a monomial circuit $M$, whose gates permute computational-basis labels and multiply them by phases. Let $\Pi$ flip a tag bit when the work register is zero, with a distinct free target bit. This permutation exchanges two disjoint pairs and fixes the remaining labels. Assume $F$ is within operator norm $1/4$ of either $I$ or $\Pi$.

**A deterministic polynomial-time algorithm selects the endpoint from the gate list.** It allows arbitrary Toffoli depth and arbitrarily many diagonal phase gates inside $M$. It uses the distance promise alone. For the usual Clifford and eighth-root monomial gates there is also an exact conclusion: at every width each promised word of this form equals its endpoint on the entire space.

## The selection algorithm

Take wire width in unary, or otherwise bound it by a polynomial in source length. Use standard Clifford generators $H,S,X,\mathrm{CNOT}$ and their inverses. For the algorithm the middle block can be any efficiently forward- and inverse-evaluable basis permutation with phases computable to $s$ bits in polynomial time in source length and $s$. A list of bounded-arity reversible and diagonal gates with these properties is one such source. For a raw word over the Clifford, $T,T^\dagger$ and Toffoli alphabet, take the gates from the first to the last non-Clifford gate as the middle block and check the required syntax. If all gates are Clifford, use an empty middle block. The algorithm applies whenever the word itself admits that split.

Let $K=C_2^\dagger C_1^\dagger$. The state $K|0\rangle$ is flat on a binary affine support, up to phases. All columns of $K$ have the same support size since $K X^a K^\dagger$ is a Pauli and permutes coordinates with phases. If this size exceeds one, every entry has modulus at most $1/\sqrt2$. Every column of $M$ is a phased basis vector. Thus $\|M-K\|_{\rm op}\ge\sqrt{2-\sqrt2}>1/4$, whereas $\|M-K\|_{\rm op}=\|F-I\|_{\rm op}$. The algorithm returns $\Pi$ in this case. The alternative is that $K$ itself is monomial. The Clifford tableau determines the support rank in polynomial time. [Dehaene and De Moor, Theorem 5](https://arxiv.org/pdf/quant-ph/0304125#page=6) · [Aaronson and Gottesman](https://arxiv.org/abs/quant-ph/0406196)

In the monomial case put $N=M K^\dagger$ and $J=C_2^\dagger \Pi C_2$. We have $F=C_2 N C_2^\dagger$. Choose two known basis labels $e,e'$ exchanged by $\Pi$, for instance work zero, target zero and opposite tags. Set $v_-=C_2^\dagger(|e\rangle-|e'\rangle)/\sqrt2$. It is a stabilizer state and $Jv_-=-v_-$. The following argument limits the size of its support on the $\Pi$ side.

Suppose $\|N-J\|_{\rm op}\le1/4$. Let $D$ consist of the labels $y$ with $\|(N-I)|y\rangle\|\ge4/3$. On each such column the triangle inequality gives $\|(J-I)|y\rangle\|\ge13/12$. The squared Frobenius norm $\|J-I\|_F^2=8$ is the sum of squared column norms of $J-I$, since each of the two transpositions contributes four. It follows that $|D|\le6$. Every label moved by the permutation part of $N$ is in $D$, because its displacement has norm $\sqrt2$. Consequently the complement of $D$ is an invariant coordinate subspace where $N$ acts diagonally. Its unit phases $z_y$ satisfy
$$
 |1+z_y|^2=4-|1-z_y|^2>20/9.
$$
Since $\|(N+I)v_-\|=\|(N-J)v_-\|\le1/4$, the probability mass of $v_-$ outside $D$ is at most $9/320$. A flat affine state with mass at least $311/320$ on six labels has support size less than eight. Its support size is a power of two, so it is at most four. This proof uses $D$ only for counting.

The positive cat $v_+=C_2^\dagger(|e\rangle+|e'\rangle)/\sqrt2$ differs from $v_-$ by a conjugated tag $Z$, a Pauli. Their support sizes agree. It follows that the queried column $u=C_2^\dagger|e'\rangle$, a linear combination of these two cat states, has support size at most eight whenever the endpoint is $\Pi$. Compute its support rank first. If it exceeds three, return $I$.

Otherwise list the at most eight supported labels and evaluate the transition amplitude
$$
 |\langle e'|F|e\rangle|
   =\left|\sum_{y\in\operatorname{supp}(u)}
     \overline{u_y}\,\zeta(\pi^{-1}y)\,(C_1|e\rangle)_{\pi^{-1}y}\right|,
 \qquad M|x\rangle=\zeta(x)|\pi x\rangle .
$$
Affine support and relative stabilizer phases suffice for both Clifford columns, since each column's unknown global phase disappears in the modulus. All summands are obtained by Clifford elimination and a traversal of the inverse monomial word. For general computable phases, error at most $1/128$ per summand, including rounding, gives total amplitude error at most $1/16$; each factor has modulus at most one, so obtaining this precision costs polynomial bit time. In the standard eighth-root alphabet the fixture compares squared moduli exactly. Near $I$ the displayed modulus is at most $1/4$; near $\Pi$ it is at least $3/4$. Thresholding at $1/2$ completes the decision. The algorithm has a polynomial clock off promise as well.

## An exactly deterministic bit on a single input

There is also a gate-source test without any full-space endpoint promise. Suppose just that one designated bit of $C_2 M C_1|x\rangle$ is exactly deterministic on the supplied basis input $x$. Write $\psi=M C_1|x\rangle$. Clifford conjugation gives the Pauli $P=C_2^\dagger Z_j C_2=i^k X^u Z^v$. Determinism means $P\psi=(-1)^b\psi$. Find any support point of the first Clifford column by affine elimination, run the middle permutation forward, and call its output $y$. Then $\psi_y\ne0$ and
$$
 (-1)^b=i^k(-1)^{v\cdot y}\frac{\psi_y}{\psi_{y\oplus u}} .
$$
The denominator is nonzero by the eigenvector equation. The two amplitudes have the same magnitude by flatness. Evaluate their relative phases using the inverse monomial word and the input tableau; this avoids numerical division by a possibly exponentially small positive magnitude. Thus every uniform family with exactly deterministic output in this fragment decides a language in P, even if the gate word acts arbitrarily on other basis states. The companion implements the two-point phase test as well as the promised-endpoint test. Related probabilistic simulations estimate sparse observables on classically tractable states by sampling. Here the exact eigenvector equation fixes the answer at every occupied point. [Van den Nest, Theorem 3](https://arxiv.org/abs/0911.1624)

A small readout error alone does not justify this local test. For example, take both Clifford frames to be the full Hadamard and a middle sign that flips only the zero address. On zero input a row test for $X_j$ at the zero address gives sign $-1$. Its actual expectation on the middle state is $1-4/2^n$, since only the two endpoints of one edge have a negative sign product. The deterministic-bit hypothesis is used in the eigenvector equation.

## Exact rigidity in the eighth-root alphabet

Suppose $M$ uses $X,\mathrm{CNOT},\mathrm{Toffoli},S,T$ and their inverses, or any monomial gates all of whose nonzero entries are eighth roots of unity. The generator convention on the Clifford frames is as above, with their actual global phases. Write $d=2^n$. When $d\ge32$, closeness to either endpoint implies
$$
 \|M-K\|_F=\|F-I\|_F \le \sqrt d/4+\sqrt8\le3\sqrt d/4.
$$
A nonmonomial $K$ would give a lower bound $\sqrt{2-\sqrt2}\sqrt d>3\sqrt d/4$ by summing its column bounds. Thus $K$ is monomial on both sides. Every nonzero entry of this monomial Clifford is an eighth root. In a word with $h$ Hadamards, its entries have the form $(a+ib)/(\sqrt2)^h$ for integers $a,b$. A unit entry forces $a^2+b^2=2^h$. When $h\ge2$, reducing modulo four makes both integers even. Iterating to $h=0$ or $h=1$ gives exactly the stated phases. Hence $N$ is an eighth-root monomial.

To check the other center in this frame, write $J=I-2P$. Here $P$ is the pullback under $C_2$ of the subspace with tag $|{-}\rangle$, work zero and arbitrary target. It is the projector onto the common $+1$ space of $n-1$ independent commuting signed Paulis. The projector is their stabilizer group average. Let $L$ be the size of the image of this group in binary $X$-translation masks. It is a power of two. The diagonal stabilizers impose independent affine constraints of rank $n-1-\log_2 L$, leaving $2L$ allowed basis labels. Commutation leaves this set invariant under every translation in the image. It splits into two orbits of $L$ elements. Each allowed column of $P$ has one entry of modulus $1/L$ for each translation, with a fourth-root phase, and has diagonal $1/L$. Indeed all stabilizers with a given translation differ on the right by diagonal stabilizers fixing the allowed column. On excluded columns, averaging these diagonal signs gives zero. The block on each orbit is an orthogonal projector of trace one and rank one.

If $L\ge4$, the nonzero off-diagonal entries of $J$ have modulus at most $2/L\le1/2$. A monomial $N$ moving any allowed label would then differ on that column from $J$ by norm at least one. If instead $N$ fixes every allowed label, $1/4$-closeness gives $\Re N_{yy}\ge1-2/L-1/4\ge1/4$ there. Any unit vector in the image of an orbit projector would have $\Re\langle v,Nv\rangle\ge1/4$, while $Jv=-v$ forces this quantity to be at most $-3/4$. Thus on the $\Pi$ side $L\le2$. With $L=1$, $J$ is a diagonal sign; with $L=2$, each orbit block is an exchange with fourth-root phases. Both cases make $J$ an eighth-root monomial.

Two distinct eighth-root monomials differ on some basis column by at least $\min(\sqrt2,2\sin(\pi/8))>1/4$. Thus on the $I$ side $N=I$ and on the $\Pi$ side $N=J$. Conjugating back proves exact equality for this fragment at $n\ge5$.

For $2\le n\le4$, let $B$ be the promised center and set $V=C_2^\dagger B C_1^\dagger$. At these widths $\Pi$ is an $X$, a negative-control CNOT, or a negative-control Toffoli, each tensored with the identity on the free target. They and their inverses belong to the third level of the Clifford hierarchy. Thus $V^\dagger Z_jV$ is Clifford for every $j$, by conjugating a Pauli by the Clifford frame, the center, and the other Clifford frame. Because $\|M-V\|_{\rm op}\le1/4$, adding and subtracting $V^\dagger Z_j M$ gives
$$
 \|M^\dagger Z_jM - V^\dagger Z_jV\|_{\rm op}\le1/2 .
$$
The first operator is diagonal. Every nonmonomial Clifford has column distance at least $\sqrt{2-\sqrt2}>1/2$ from any diagonal unitary; a monomial with a moved label has column distance $\sqrt2$. Therefore $V^\dagger Z_jV$ is diagonal for all $j$. Every column of $V$ is now a simultaneous eigenvector of all $Z_j$, hence a phased basis vector. The entries of $V$ are Gaussian integers divided by $(\sqrt2)^h$, since its gates are Cliffords and a basis permutation. Its monomial phases are again eighth roots. The distance gap forces $M=V$, giving $F=B$ also for these three widths. [Gottesman and Chuang, hierarchy and Toffoli gate](https://arxiv.org/pdf/quant-ph/9908010#page=3)

The selection algorithm also covers middle phases of unrestricted order. General gate words with multiple non-Clifford blocks separated by nonmonomial Cliffords are outside this result. [General finite-order endpoint problem](EndpointTorsion.md) · [Gate-word reduction for unrestricted circuits](TwoPointReflection.md)

## Verification

The Python companion supplies a polynomial-time gate-list selector for the standard alphabet, including literal block detection. A separate dense simulator uses four integer coefficients for eighth roots and tracks Hadamard normalization. It compares all basis columns on 48 promised gate lists, checks an additional endpoint with a nonmonomial $K$, compares 96 transition decisions against dense arithmetic, checks all 18 single-wire Pauli generators conjugated by the small-width centers, and exercises both outcomes at 128 wires. The Lean module verifies the strong-column count, leakage bound, flat-support rank bound, nonmonomial column gap and orbit diagonal inequality. Lean 4.34.1 compiled all five scalar lemmas with warnings as errors. A module-local kernel replay passed, and their transitive axiom audit reported only `propext`, `Classical.choice`, and `Quot.sound`. The circuit algorithm, stabilizer-orbit argument and the complete rigidity implication are analytical. End-to-end Lean formalization is `NOT_RUN`. [Selector and finite checks](../../../verification/clifford_monomial_endpoint.py) · [Scalar lemmas](CliffordMonomialEndpoint.lean)
