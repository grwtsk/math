# Local verification of weak overlaps along a quantum circuit

A list of classically described vectors can certify a decision without closely approximating any of its intermediate states. The verifier checks an overlap with the known input, local discrepancies at the actual gates, and a final projection. For vectors represented by bounded-degree Boolean phases on affine supports, these checks reduce to deterministic estimates of classical sign means. The construction below also gives a fixed, linear-size identity circuit on which even arbitrary phases on affine supports require exponential coefficient weight to furnish this certificate.

## The decision criterion

Fix one uniform total bounded-error quantum decision family, with its input hardwired into a circuit starting in a known basis state $v_0$. Write $N=|x|+2$. Fix polynomially bounded, uniformly computable rational resource bounds $B\ge1$ and $1/\gamma\ge1$ as functions of $N$. Amplify before generating witnesses so the probability of the incorrect output on every input is at most $(\gamma/(4B))^2$. Independent repetitions and reversible majority use $O(1+\log(B/\gamma))$ repetitions. Use a fixed finite gate alphabet of bounded arity with entries computable to $s$ bits in polynomial time in $s$. Let its amplified gates be $U_1,\ldots,U_T$, its true states $v_t=U_tv_{t-1}$, and its computational-basis output projectors $P_b$.

A candidate supplies a claimed output $b$ and vectors $w_0,\ldots,w_T$ on the circuit register. They may be unnormalized. Require $\|w_T\|\le B$. Put
$$
D_t=\|w_t-U_tw_{t-1}\|,\qquad
S_b=|\langle v_0,w_0\rangle|-\sum_{t=1}^T D_t-\|(I-P_b)w_T\|.
$$
For every prefix $j$, preservation of inner products by $U_t$ and Cauchy–Schwarz give
$$
 |\langle v_0,w_0\rangle|
 \le |\langle v_j,w_j\rangle|+\sum_{t=1}^j D_t.
$$
Indeed the two successive overlaps differ in magnitude by at most $D_t$, since $\|v_t\|=1$. At the endpoint, split $w_T$ by $P_b$ and move the self-adjoint projector to $v_T$ in the first term. This gives $S_b\le B\|P_bv_T\|$. In particular every incorrect candidate scores at most $\gamma/4$. A score of at least $\gamma$ may certify the correct bit with input overlap as small as $\gamma$. Phases of neighboring witnesses affect their local discrepancies and are part of their descriptions.

Suppose a polynomial-clock deterministic procedure generates a list of candidates on every input, at least one of which has score at least $\gamma$. Suppose each score can be deterministically approximated to error at most $\gamma/8$ within a polynomial bit clock. Return the bit of the first candidate whose approximate score exceeds $\gamma/2$. The inequalities prove soundness and coverage. The bounds, clocks, and constructor are fixed for the family. Generating the entire list, including unsuccessful candidates, counts toward the clock. A polynomially long witness whose construction is unknown supplies only an existential certificate. Applying the sufficient condition to every total family would put total-language BQP in P. [Total-family quantifiers](TotalLanguageEchoSigns.md)

## A concrete polynomial verifier

On $n$ wires, represent a unit vector by an affine coset $A=a+V$ of dimension $k$ over $\mathbb F_2$, together with a binary polynomial $P$ of degree at most a fixed $d$ in its $k$ coordinates. Its amplitude at the point with coordinates $s$ is $2^{-k/2}(-1)^{P(s)}$, and it vanishes outside $A$. List the offset, independent basis vectors and squarefree monomials explicitly. Each $w_t$ is an explicit sum of polynomially many such vectors with complex dyadic coefficients $c_i$. Require polynomial description length, including the ordinary binary numerators and denominators, and check $\sum_i(|\Re c_i|+|\Im c_i|)\le B$ at each time. These syntactic and rank checks give $\|w_t\|\le B$ and let the verifier skip malformed candidates. For instance, take a circuit with a zero output wire and basis permutations on $k=\lceil\log_2 N\rceil$ work wires, initially zero. The flat witness on all work strings with output zero is unchanged by every gate. It has score $2^{-k/2}$ although its overlap with the true basis state at every time tends to zero.

To compute a gate overlap between two listed unit vectors, expand an $s$-wire gate in its at most $4^s$ terms $U_{uv}|u\rangle\langle v|\otimes I$. For one term, the left and right strings must agree on all untouched wires and have the specified $u,v$ on the operated wires. These are affine equations in the two sets of coordinates. Binary Gaussian elimination either finds inconsistency or returns an injective parameterization of the solutions by $z\in\mathbb F_2^j$. Each point of either support has at most one matching point in the other, so $j\le\min(k_1,k_2)$. The matrix element of the matrix unit is
$$
 2^{j-(k_1+k_2)/2}\;\mathbb E_z (-1)^{P_1(s_1(z))+P_2(s_2(z))}.
$$
The prefactor is at most one. Both coordinate maps are affine, preserving the fixed degree bound on the exponent. A zero-dimensional solution space gives one sign directly. For positive dimension, a deterministic enumeration of Viola's small-bias generator yields additive error $\epsilon$ in time polynomial in $n$, the representation size and $1/\epsilon$ for fixed $d$. Binary field construction is included in this cost. [Viola, Theorem 2](https://www.khoury.northeastern.edu/home/viola/papers/d.pdf) · [Concrete generator and bit cost](TotalLanguageEchoSigns.md)

Ordinary inner products use the same calculation with no operated wires. For $\|(I-P_b)w_T\|^2$, impose the opposite output bit on that common string. For $|\langle v_0,w_0\rangle|^2$, impose the entire known basis string on both sides. Finally
$$
 D_t^2=\langle w_t,w_t\rangle+\langle w_{t-1},w_{t-1}\rangle
        -2\Re\langle w_t,U_tw_{t-1}\rangle .
$$
All these expressions have polynomially many terms. To make the numerical cost explicit, let $e=\gamma/(16(T+2))$, $\delta=(e/2)^2$, and $C=4^{s_{\max}}$ for the fixed arity bound. Compute each matrix-unit contribution including its gate entry and prefactor to absolute error $\delta/(8CB^2)$. This can be done by computing its three factors to one eighth of that error and multiplying the dyadics exactly. Their true magnitudes are at most one, so the product error, including a final rounding of the same precision, stays below the requested bound. The powers of two and square roots of two in the prefactor are efficiently approximable. Complex dyadic coefficients can be used exactly in the remaining sums.

The pairwise coefficient weights sum to at most $B^2$. Thus an entire gate bilinear form has error at most $\delta/8$, and the error in each displayed squared norm or squared overlap is at most $\delta$. Take the real part, clip below at zero, and approximate the nonnegative square root to error $e/2$ by rational bisection. Its total error is at most $\sqrt\delta+e/2=e$, including at zero. The $T+2$ scalar terms in the score incur at most $\gamma/16$ error. All requested reciprocal precisions are polynomial in $N$ under the stated resource caps. This procedure estimates correlations of explicitly supplied phases using the given circuit descriptions.

## An exact obstruction for affine supports

Put $a=\cos(\pi/8)$, $b=\sin(\pi/8)$ and $|H\rangle=a|0\rangle+b|1\rangle$. For any unit vector $|A,\theta\rangle$ flat on a $k$-dimensional affine binary support with arbitrary unit-modulus complex phases,
$$
 |\langle A,\theta\mid H^{\otimes n}\rangle|
   \le a^{n-k}\left((a+b)/\sqrt2\right)^k=a^n.
$$
Choose $k$ coordinate positions giving a bijection of $A$ onto all $k$-bit strings, using a nonsingular minor of a basis matrix. Each of the other $n-k$ tensor factors has magnitude at most $a$. Summing the products on the chosen positions gives $(a+b)^k$. The equality follows from $b/a=\sqrt2-1$. Coordinate subspaces with all other bits zero and positive phases attain the bound at each dimension. Consequently any coefficient-weight-$B$ sum of these vectors has overlap at most $B a^n$.

In fact the minimum sum of absolute coefficient values in an exact expansion of $|H\rangle^{\otimes n}$ over the enlarged set of arbitrary affine-support phases is $a^{-n}$. Taking the inner product with $|H\rangle^{\otimes n}$ proves the lower bound. The upper bound tensors the expansion $|H\rangle=(a-b)|0\rangle+\sqrt2 b|+\rangle$, whose positive coefficient sum is $1/a$. In conventional stabilizer terminology, fidelity squares the maximum overlap and extent squares the minimum coefficient weight. This product state already attains both values with stabilizer vectors. The information-coordinate argument bounds the larger class with unrestricted phases on affine supports. [Bravyi, Browne, Calpin, Campbell, Gosset and Howard, §6](https://arxiv.org/pdf/1808.00128#page=37)

For an actual fixed total family, take an $n$-bit input, ignore its value, initialize $n$ zero work wires, apply the same single-qubit sequence Hadamard, $T$, Hadamard, $S$ on each wire, then apply all inverses and measure the first wire. Take $n=1$ on the empty input. Here $S=\operatorname{diag}(1,i)$ and $T=\operatorname{diag}(1,e^{i\pi/4})$. The middle state is $|H\rangle^{\otimes n}$ up to a global phase, and the output is certainly zero. The circuit already has zero wrong-output probability. Its size is linear in $n$.

At this middle time every such trajectory obeys $S_b\le|\langle v_{\rm mid},w_{\rm mid}\rangle|\le B a^n$ by the prefix bound and nonnegativity of all remaining penalties. Hence for polynomial $B$ no inverse-polynomial score is available for either bit on these literal gate lists at all sufficiently large lengths. This includes phases of unbounded degree on the affine supports. The answer is inexpensive to compute by cancelling the circuit, and product-state descriptions also track it directly. The lower bound concerns this verifier's affine-support representation of intermediate vectors. More generally an unrestricted flat subset has much more expressive support. Every pure state on $n$ qubits has an inverse-polynomial overlap with some subset state, without a guaranteed efficient construction or local-overlap algorithm. [Grilo, Kerenidis and Sikora, subset state approximation lemma](https://arxiv.org/abs/1410.2882)

The Lean module proves prefix propagation, the endpoint inequality and the score bound in a complex inner product space. Lean 4.34.1 compiled all three theorems with warnings as errors. A module-local kernel replay passed, and the transitive axiom audit reported only `propext`, `Classical.choice` and `Quot.sound`. The exact finite fixture tests all 29,210 affine supports on one through six qubits in $\mathbb Z[\sqrt2]$, and compares 512 matrix-unit numerators computed by binary elimination with direct enumeration. The constructor criterion, its bit complexity and the arbitrary-size obstruction above have analytic proofs. End-to-end Lean formalization is `NOT_RUN`. [Hilbert-space inequalities](WeakTrajectory.lean) · [Finite verifier](../../../verification/weak_trajectory.py)
