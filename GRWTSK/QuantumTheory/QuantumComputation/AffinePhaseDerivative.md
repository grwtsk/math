# Exact single-Pauli probabilities through an affine phase circuit

Consider a basis input on $n$ qubits, a Clifford prefix, an arbitrary circuit of $X$, CNOT, SWAP, $T$ and $T^\dagger$, and a Clifford suffix. The expectation of one Hermitian Pauli observable, and hence either of its measurement probabilities, can be computed deterministically in time polynomial in $n$ and the gate count $m$. There is no restriction on the number of $T$ gates in the middle. The calculation below retains the phase of the expectation and uses integer arithmetic.

## Reduction to a quadratic sum

Put $\omega=e^{i\pi/4}$. The middle sends $|x\rangle$ to $\omega^{f(x)}|F(x)\rangle$, where $F(x)=Lx\oplus s$ is an invertible affine map over $\mathbb F_2$. Store each current wire as an affine parity of the original bits. Each $T$ or $T^\dagger$ contributes its current wire value $\ell_j(x)\in\{0,1\}$ with sign $w_j=+1$ or $-1$ to $f(x)=\sum_j w_j\ell_j(x)$ modulo eight. The other gates update the affine wires. This extends the CNOT and phase-gate representation by allowing bit flips and wire permutations. [Amy, Maslov and Mosca, Section 3, 2013 revision](https://arxiv.org/pdf/1303.2042v2)

Write the prefix state, up to one common phase, as
$$2^{-r/2}\sum_{t\in\mathbb F_2^r} i^{g(t)} |x(t)\rangle,\qquad x(t)=x_0\oplus Bt,$$
where $B$ has full column rank. The polynomial $g$ modulo four has arbitrary linear coefficients and even coefficients on its quadratic cross terms. The stabilizer normal form and polynomial-time Clifford update rules give $x_0,B,g$ from the prefix. [Dehaene and De Moor, Section V](https://arxiv.org/html/quant-ph/0304125#S5) · [de Beaudrap and Herbert, 2022, Sections 3–4](https://arxiv.org/pdf/2109.08629v3)

Pull the measured observable backwards through the suffix to $P=i^k X^a Z^b$, including its sign in $k$. Here $P|y\rangle=i^k(-1)^{b\cdot y}|y\oplus a\rangle$. Solve $Ld=a$. If $d$ is outside the column space of $B$, the displaced support is disjoint from the original support, so the expectation is zero. Otherwise solve $Be=d$. A ket at $x(t)$ meets the bra at $x(t\oplus e)$. Writing bit-valued exponents as integers gives the expectation
$$\frac{i^k}{2^r}\sum_t (-1)^{b\cdot F(x(t))} i^{g(t)-g(t\oplus e)}
\omega^{f(x(t))-f(x(t)\oplus d)}.$$

Each phase wire either changes for every $t$ or for none. Its flip flag is its linear part evaluated at $d$. For the set $J$ of flipped wires, the last exponent is exactly
$$-\sum_{j\in J}w_j+2\sum_{j\in J}w_j\ell_j(x(t)).$$
The offset in each affine wire contributes to its value in the second sum and drops out of its flip flag. In particular, the phase of the ket enters with a plus sign. [Checked signed difference](AffinePhaseDerivative.lean)

Set $\kappa=2k-\sum_{j\in J} w_j$ modulo eight. After extracting $\omega^\kappa$ the summand is $i^{Q(t)}$, where
$$Q(t)=2(b\cdot F(x(t)))+g(t)-g(t\oplus e)+\sum_{j\in J}w_j\ell_j(x(t))\pmod 4.$$
For selected bits $u_1,\dots,u_s$, their XOR modulo four is $\sum_j u_j-2\sum_{i<j}u_i u_j$; append a constant bit for an affine offset. Consequently every parity term has even quadratic cross coefficients. Substituting a fixed shift $e$ replaces each variable in $g$ by itself or its complement $1-t_j$, preserving the same form. This is the degree reduction that avoids expanding the $T$ gates into Pauli branches. [Checked parity lift](AffinePhaseDerivative.lean)

## Exact evaluation and cost

Write $Q=q_0+2q_1$ bitwise. The low bit $q_0$ is affine over $\mathbb F_2$. The high bit $q_1$ is quadratic over that field, including carries. Indeed, for $s$ low-bit contributions equal to one, the carry $\lfloor s/2\rfloor$ equals $\binom{s}{2}$ modulo two, as follows by checking $s$ modulo four. The odd constant term contributes its low bit in this rule as well. Define $G(h)=\sum_t(-1)^{h(t)}$. Then
$$\sum_t i^{Q(t)}=\big((1+i)G(q_1)+(1-i)G(q_1+q_0)\big)/2.$$
Both $G$ values are signed integers. Magnitudes alone would lose information about the measured bit. [Checked fourth-root identity](AffinePhaseDerivative.lean)

To evaluate a binary quadratic sign sum, select any cross term $xy$ and write the exponent as $xy+xA+yB+C$, where $A,B$ are affine forms of the other variables and $C$ is quadratic. Summing $x,y$ yields $2(-1)^{C+AB}$, leaving a quadratic form on two fewer variables. Once no cross term remains, a nonconstant linear part gives zero by cancellation along any nonzero coefficient. A constant on $s$ variables gives its sign times $2^s$. This also covers zero variables. [Checked pair-elimination identity](AffinePhaseDerivative.lean)

Multiply the result by $\omega^\kappa/2^r$ and form $p=(1-\langle P\rangle)/2$ for the negative outcome. Hermiticity makes the full expression real. It belongs to $\mathbb Z[\sqrt2,1/2]$, so rational threshold comparison can use exact integer arithmetic. [Quadratic-surd threshold](../../RealFunctions/QuadraticSurdThreshold.lean)

Gaussian elimination and the Clifford normal form require polynomially many operations. Each of at most $m$ phase records contributes coefficients on $O(n^2)$ monomials. Updating the remaining quadratic form after eliminating a pair costs $O(n^2)$ elementary coefficient operations, for $O(n^3)$ such operations over one sign sum. The integers encoding the signs and normalization have $O(n+m)$ bits. The representation therefore has polynomial bit cost, independently of caps on explicitly stored amplitudes or Pauli strings.

## Extending the exact prefix with a sparse suffix

A later Hadamard can be handled by ending the affine phase block immediately before it. Pull the remaining suffix backwards as a sum of Hermitian Paulis. Clifford gates permute its terms with signs; each later $T$ or $T^\dagger$ creates at most two children per term. With $k$ such later phase gates the exact expansion has at most $2^k$ terms at every step. Evaluate each surviving Pauli on the Clifford-plus-affine prefix by the formula above and add the results with their signed coefficients. These coefficients and expectations lie in $\mathbb Z[\sqrt2,1/2]$. The runtime is polynomial in the input size and $2^k$, giving a polynomial bound when $k=O(\log(n+m))$ even if the prefix contains arbitrarily many phase gates.

A term cap can instead produce a certified interval. If the cumulative upper bound on discarded absolute coefficients is $D$, exact evaluation of the retained terms introduces no additional truncation error. The normalized prefix expectation is contractive in the operator norm, so the probability radius from these omissions is at most $D/2$. A narrow enough interval decides a promised instance; the method can return inconclusive when its budget is exhausted. [Unitary truncation theorem](ObservableTruncation.lean)

## Dense intermediate support in a GHZ circuit

Starting with all zeros, apply $H_0$, then $H$ on every wire, then CNOT from each $j>0$ into wire 0, then $H$ on every wire again. Immediately before the CNOTs the state has $2^{n-1}$ nonzero amplitudes. The CNOTs create the uniform superposition on the even-parity subspace. Its binary Fourier transform, implemented by the second full Hadamard layer, is $(|0^n\rangle+|1^n\rangle)/\sqrt2$.

Apply $T$ to all wires, then $H$ to all wires and CNOT from each $j<n-1$ into wire $n-1$. Measuring that last wire reads $X^{\otimes n}$ immediately after the $T$ layer. The two GHZ components have relative phase $\omega^n$, giving $p=(1-\cos(n\pi/4))/2$. For example widths four and eight give opposite deterministic answers.

Every exact prefix-state/suffix-Pauli cut with explicit nonzero records sees a peak of at least $2^{n-1}$. A later cut already passed the dense prefix. An earlier cut pulls $X^{\otimes n}$ across all $n$ phase gates, giving $2^n$ distinct strings of nonzero equal magnitude. For $n\ge3$, a three-record greedy prefix cannot pass the dense prefix. In its backward pass the second $T$ then gives four terms of magnitude $1/2$. Discarding even one exceeds a discarded-mass budget of $1/4$. The quadratic evaluator uses the same gates and computes the exact answer with no such loss. The GHZ calculation from the two coherent branches supplies a separate check on both the magnitude and the sign.

Two modifications illustrate that the location of the extra phase matters. First insert $T_0,H_0$ after the final full Hadamard layer and before the final CNOTs. Only one phase gate lies beyond the affine prefix. For $n\ge2$, the measured Pauli pulls back across this suffix to $(Z_0+Y_0)X_1\cdots X_{n-1}/\sqrt2$ just after the middle phase layer. The $Z_0$ term takes the GHZ space to its orthogonal complement. The other term acts as its logical $Y$, giving expectation $\sin(n\pi/4)/\sqrt2$. Two exact prefix queries suffice.

Instead prepend the chronological gates $H_0,T_0,H_0,T_0$ to the original dense GHZ circuit. Now the first Hadamard after the first phase occurs in this preparation, and all $n$ later parallel phase gates lie beyond that cut. The specified backward Pauli expansion reaches $2^n$ terms before it can query that prefix. A separate identity still evaluates this family. Conjugating the CNOT fan-in by the two full Hadamard layers gives fanout from wire 0. Just before that fanout the prepared control, including the encoder's $H_0$, has Bloch components $(1/\sqrt2,1/2,1/2)$. They become the logical components on the GHZ space. The $n$ phases rotate the logical equator by $n\pi/4$. For widths divisible by eight this gives $p=(1-1/\sqrt2)/2$, and for widths congruent to four modulo eight it gives $p=(1+1/\sqrt2)/2$. This is an obstruction to the specified cut and representation, alongside a direct exact shortcut for the same family.

## Evidence and scope

The companion module checks the signed shift of any finite list of weighted phase observations (as an indexed finite sum), the modulo-four parity lift, the fourth-root split and the binary pair elimination. The circuit-to-sum reduction and its polynomial bound above are mathematical arguments. The Lean file does not formalize the stabilizer normal-form algorithm, certify a particular implementation, or establish an asymptotic claim about arbitrary quantum circuits. An intervening Hadamard between phase gates can destroy the affine-wire description. The sparse-suffix corollary bounds that branching by its later phase count. Independent formal verification of circuit extraction remains open.

Lean 4.34.1 elaborated the module with warnings as errors using Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. Module-local kernel replay and type/axiom inspection passed. The parity lemma uses `propext` and `Quot.sound`; the other three named statements also use `Classical.choice`. The full imported environment was not freshly replayed.
