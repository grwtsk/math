# Quadratic approximation of compiled four-wire echo codes

Authors — grwtsk contributors

For each $m\ge1$, two circuits on four physical wires have respective acceptance probabilities at most $2/7$ and at least $5/7$. Apply the real Clifford/CCZ amplitude compiler to their measurement echoes. On the **emitted doubly even code**, every affine flat on which the sign $(-1)^{\mathrm{wt}(c)/4}$ is quadratic has codimension at least $4m$. A cover by exactly $2^{4m}$ quadratic flats exists. Even a predictor that only agrees on a fraction $1/2+\epsilon$ of uniform codewords needs at least $4\epsilon^2(16/9)^{4m}$ leaves in an affine partition with one quadratic sign per leaf. The circuit family itself has a polynomial-time exact acceptance formula. [Code compiler](DoublyEvenEcho.md) · [Python verification](../../../verification/compiled_echo_quadratic_correlation.py)

## The four-wire circuit and the code that it emits

On three data qubits prepare $|S\rangle=|+\rangle^{\otimes3}$. Write $H_3=H^{\otimes3}$, $O=I-2|000\rangle\langle000|$, and $D=2|S\rangle\langle S|-I$. Perform $m$ chronological repeats of $O,H_3,O,H_3$. One repeat implements $-DO$. The global sign cancels in the measurement echo. Realize $O$ with three $X$ gates, a CCZ, and the same three $X$ gates. The marked amplitude $a_m$ and the common amplitude $b_m$ on the other seven labels for $(DO)^m$ obey the recurrence below, since diffusion reflects about their mean after changing the sign of $a_m$.

$$
 \binom{a_{m+1}}{b_{m+1}}=\tfrac14
  \begin{pmatrix}3&7\\-1&3\end{pmatrix}\binom{a_m}{b_m},
 \qquad a_0=b_0=1/\sqrt8.
$$

Into a clean fourth wire compute $q(w)=w_0(w_1+w_2)$, where the sum is binary. Use $H$ on that wire, the CCZs with data-control pairs $(0,1),(0,2)$, and a final $H$. Optionally complement the result. This readout selects precisely two of the seven unmarked labels, so the uncomplemented probability is $p_m=2b_m^2\le2/7$. Explicitly $p_m=y_m^2/2^{2m+2}$, with $y_0=y_1=1,\ y_{m+2}=3y_{m+1}-4y_m$. Its complement is $1-p_m$. The earlier four-wire construction selects two unmarked labels using just two data controls. Here exposing the third data bit in the readout ensures that **all three middle data bits survive the record projection**. [Earlier circuit and recurrence](DyadicBranchDepth.md)

For $U$ just described use the zero-to-zero amplitude of $U^\dagger Z_3 U$. The compiler copies the three arguments of each CCZ to a distinct record, keeps the other gates Clifford, and later reinstates their recorded signs. Between successive marked-oracle CCZs in either half there is a full $H_3$, and full layers also separate them from the boundary and the readout. Each of the $r=4m$ marked-oracle occurrences therefore has its own unconstrained three-bit label $v_j$. Use the actual CCZ arguments for these labels, absorbing the three surrounding $X$ offsets into the Hadamard matrix entries. Those entries have bilinear sign in affine labels.

Let $w$ be the middle three-bit data label and $u$ the readout's target label before crossing the central matrix $HZH=X$. An optional output flip changes its overall sign, since $XZX=-Z$. The middle target label on the other side is $u+1$. Each of the four middle CCZ records now has data coordinates specified by $w$ and target $u$ or $u+1$. Together they recover $w,u$ uniquely. Their total phase is $u q(w)+(u+1)q(w)=q(w)$. Every tuple $(v_1,\ldots,v_r,w,u)$ gives a different record and occurs with nonzero coefficient. Indeed every intervening data Hadamard matrix entry is nonzero, the middle target matrix fixes its output uniquely, and the two outer target Hadamards each contribute $1/\sqrt2$. This proves bijectivity with the whole record support, including lower-order signs and boundary conditions.

There are $r+2$ full data Hadamard layers in the echo. Thus the raw record dimension is $3r+4$, every record has magnitude $2^{-(3r+8)/2}$, and its signed CCZ-weighted phase in these coordinates is

$$
 f(v,w,u)=\sum_{j=1}^r v_{j,0}v_{j,1}v_{j,2}+Q(v,w,u),
 \qquad \deg Q\le2 .
$$

The compiler uses affine free coordinates for exactly this support. Its seven-column CCZ encoding preserves the cubic part pointwise, the correction columns encode the remaining quadratic and linear terms, and the resulting generator is injective because the record linear parts span its message coordinates. When a constant sign is absorbed, the compiler adds a separate two-bit quadratic phase (the doubled simplex block), increasing dimension and exponent by two. The stated form of $f$ therefore holds for the sign of the **actual output matrix** in an affine basis, with at most two additional coordinates in $Q$. Insertions of cancelling gates in a raw path polynomial need not survive this record compilation. Here the independent triples are identified after compilation. [Compiler implementation at the audited revision](https://github.com/grwtsk/math/blob/d584578b9cf69d24d1f89e847013ccfa9ad26108/verification/compile_echo_code.py#L90-L215)

## Exact affine pieces

The third binary differential of a cubic is independent of the point of evaluation. Vanishing on the direction space of a flat is equivalent to degree at most two on that flat, by evaluating on all triples of distinct basis directions. Thus a quadratic restriction stays quadratic on every parallel translate. Lower terms leave this test unchanged.

Suppose the sign exponent has a quadratic restriction of codimension $b$. Translate the flat through the origin and intersect its direction space with the coordinate space of the $3r$ triple bits. The intersection has codimension $b'\le b$ inside that space. On every parallel translate of this intersection the pure cubic $g=\sum_j v_{j,0}v_{j,1}v_{j,2}$ is quadratic. The signed gap on $k$ bits of a quadratic is divisible by $2^{\lceil k/2\rceil}$. Squaring its gap and averaging first differences shows this: each derivative is affine and has gap zero or $\pm2^k$. All parallel flats have $k=3r-b'$ free coordinates, so this divisibility passes to their sum. Yet the gap of $g$ is exactly $6^r$, of 2-adic valuation $r$. Hence $b\ge b'\ge r$. Fixing one coordinate per triple attains the bound and gives a partition of size $2^r$. A cover by smaller flats also needs at least $2^r$ members by counting their sizes. This argument applies directly in every generator basis. [Raw-path affine restriction bound](CubicEchoAffineRestrictions.md) · [Quadratic-gap divisibility](EchoConditioningDepth.md)

For other compiled echoes a weaker bound follows directly from the physical width. Suppose a nonzero dyadic expectation $E$ has reduced denominator $2^k$ and the compiler returns $E=2^{-K/2}S(C)$ on a $d$-dimensional code. Then every affine quadratic restriction has codimension at least $2k-s$, where $s=K-d$ lies between zero and the physical width. To see the width bound, consider the Clifford state on data and records before reinstating the CCZ phases. Its basis probabilities are uniform on an affine subspace. Project that subspace onto the physical data bits and let its image dimension be $s$. The probability of the specified data output is $2^{-s}$. Equivalently it is $2^d2^{-K}$, the sum of probabilities of its retained records. Absorbing a global sign adds two to both exponents. Since $S(C)$ is an integer and $E$ is nonzero dyadic, $K$ is even. The parallel-flat argument in the whole code gives $b\ge d-2\nu_2(S(C))=2k-s$. On the earlier four-wire readout with only two data controls this already gives $b\ge4m-2$, without needing its exact cubic tensor. [Stabilizer affine support, Dehaene and De Moor, Theorem 5](https://arxiv.org/pdf/quant-ph/0304125#page=7) · [Four-wire denominator calculation](DyadicBranchDepth.md)

## Approximate prediction and changes of center

Associate to the compiled code the normalized message state $|\psi_f\rangle=2^{-d/2}\sum_x(-1)^{f(x)}|x\rangle$. An affine change of bits is Clifford, as is multiplication by a quadratic sign using $Z$ and CZ. The displayed $f$ therefore makes this state Clifford equivalent to

$$
 |\mathrm{CCZ}\rangle^{\otimes r}\otimes |+\rangle^{\otimes(d-3r)},
 \qquad |\mathrm{CCZ}\rangle=\mathrm{CCZ}|+\!+\!+\rangle .
$$

Its maximum **squared** overlap with any stabilizer state is exactly $F=(9/16)^r$. This uses the published single-copy value and multiplicativity for products of stabilizer-aligned states, which include all pure states of at most three qubits. An injective code generator is also a Clifford encoding after adjoining zero ancillas and extending its columns in the encoding map to a binary basis. The same fidelity holds in the physical codeword basis. [Bravyi, Browne, Calpin, Campbell, Gosset and Howard, *Simulation of quantum circuits by low-rank stabilizer decompositions*, Eq. (33), Theorem 5 and Corollary 3](https://doi.org/10.22331/q-2019-09-02-181)

There is an elementary check of the sharp full-domain correlation with a real quadratic sign. After adding any quadratic twist, square the bias and average the biases of the first differences over uniform displacements. In each active triple a nonzero displacement produces alternating quadratic rank two, and a zero displacement produces rank zero. This follows by contracting the three-coordinate volume form with the displacement, whose kernel when nonzero is its one-dimensional span. Different triples have disjoint variables and a quadratic twist adds only an affine first difference. The absolute bias of a quadratic of rank $2h$ is at most $2^{-h}$, by summing its $h$ independent bilinear pairs. The squared bias is at most $(1/8+(7/8)/2)^r=(9/16)^r$. Cancelling $Q$ attains correlation $(3/4)^r$.

On an affine flat $A$, a normalized uniform superposition with a quadratic sign is a stabilizer state: prepare free bits in $|+\rangle$, apply the quadratic phase, then embed them by an affine reversible map with fixed ancillas. Write $\mu(A)=|A|/2^d$. For any partition predictor with $L$ such leaves, its normalized phase state is the sum of these states with coefficients $\sqrt{\mu(A)}$. Its correlation with the true sign has absolute value at most

$$
 \sqrt F\sum_A\sqrt{\mu(A)}\ \le\ \sqrt{F L}.
$$

An agreement of $1/2+\epsilon$ gives correlation $2\epsilon$ and yields the stated lower bound on $L$. The same estimate bounds the absolute conditional correlation on any single codimension-$b$ flat by $2^{b/2}(3/4)^r$. Lower bounds for approximating other specific path-sum residuals use a related affine-atom method. [Quadratic pivot and residual correlation bounds](QuadraticPivotObstruction.md)

The center may be moved even outside the linear code. For an ambient binary word $z$, codeword $c(x)$ and $\omega=e^{i\pi/4}$, the exact identity is

$$
 \omega^{\mathrm{wt}(c(x)\oplus z)}
  =\omega^{\mathrm{wt}(z)}\,(-1)^{\mathrm{wt}(c(x))/4}
    \prod_{j:z_j=1} i^{-c_j(x)} .
$$

It follows from $\mathrm{wt}(c\oplus z)=\mathrm{wt}(c)+\mathrm{wt}(z)-2|\mathrm{supp}(c)\cap\mathrm{supp}(z)|$. Each $c_j(x)$ is a linear parity. Computing it reversibly, applying $S^\dagger$, and uncomputing implements its factor by a diagonal Clifford. Consequently every such centered complex phase state has exactly the same stabilizer fidelity. On any affine flat the correction restricts to a Clifford phase in its free bits. A Clifford phase of constant modulus has the form $i^{\ell(x)}(-1)^{q(x)}$ up to a constant, with $\ell$ a parity and $q$ quadratic. If it takes only real signs up to a global phase, $\ell$ is constant there. Hence the exact codimension bound also applies to flats on which a centered phase agrees with a Clifford phase. For a partition predicting complex phases the bound $\sqrt{FL}$ applies to absolute correlation. The fraction of sign agreements refers to the real case.

These bounds charge the approximation of individual phase values across codewords. The normalized signed count can instead be determined from the two-amplitude recurrence above in polynomial bit time. Uniform codeword agreement and additive error of the rescaled total have different normalizations and allow different cancellations.

## High branch-width, small ordinary bias and quadratic prediction on one family

For each $m\ge2$, choose the Grover length $j\in\{m,m+1,m+2,m+3\}$ minimizing $p_j$, breaking ties by the smaller index. This is computable by the integer recurrence in polynomial bit time. In coordinates $(a,\sqrt7 b)$ the two-amplitude matrix is a rotation with $\cos\alpha=3/4$. Thus $p_j=(2/7)\cos^2(j\alpha+\phi)$ for a fixed $\phi$. The mean of four consecutive squared cosines is at most $1/2+|\sin(4\alpha)|/(8|\sin\alpha|)$, by summing the four double-angle exponentials as a geometric progression. Since $\cos(2\alpha)=1/8$, $\sin(4\alpha)/\sin\alpha=3/8$, giving $p_j\le (2/7)(35/64)=5/32$.

On disjoint wires prepare $m$ fair data qubits $y$ and a fair anchor $a$ using Hadamards. Apply CCZ to $a,y_i,y_k$ for every $i<k$, then apply $H$ to $y_1$. CNOT from $y_1$ into the Grover output and measure that output, optionally complementing it by one input bit. Conjugating the measured $Z$ through the CNOT gives a product of the two observables. On the clique part the middle $H Z H=X$ flips $y_1$. Each first-half assignment of $(a,y)$ is an unconstrained record of magnitude $2^{-(m+1)}$ from the two outer Hadamard layers, and the second-half record is determined by the flip. The sum of the two clique phases is the binary quadratic $a\sum_{k>1}y_k$, of sign mean $1/2$. The complete echo expectation is therefore $\pm(1-2p_j)/2$, of absolute value at least $11/32>1/3$. In particular both signs give the usual decision promise. The optional flip can be a CNOT from an unchanged basis input bit in a fixed gate list. [Clique construction](CodeSignBranchWidth.md)

The same middle CNOT cancellation holds with every CCZ replaced by record copies; no record gate occurs between that CNOT and its mirror. The joint record support and coefficients are thus products. Before the optional sign block the code has

$$
 d=(12j+4)+(m+1),\qquad K=(12j+8)+2(m+1).
$$

The ordinary absolute code bias is $2^{-6j}|E|$ before absorbing a sign and half this when the extra block is used. The clique adds only the indicated quadratic to the message phase. All $4j$ independent triples, their exact affine codimension and their stabilizer fidelity persist. For each first-half clique CCZ the compiler literally emits the XOR of the two vertex-record linear forms as the fourth column of its seven-column block. The vertex forms are independent by the product record support. Restricting the matrix to one such column per edge therefore represents the graphic matroid of $K_m$. Pruning any coordinate branch tree to these columns can only decrease each cut's span-intersection dimension. A balanced edge in the pruned tree splits the clique edges into two sets of at least a third of the total edges each. At least one side is connected and spanning. The other side of incidence rank $k$ has at most $k(k+1)/2$ edges. The cut width is therefore $k=\Omega(m)$. These are simultaneous obstructions for the literal compiler output, even though the sign of the displayed total family is immediately decidable from the input bit. [Branch-width proof and convention](CodeSignBranchWidth.md#a-measured-circuit-whose-compiled-width-grows)

## Verification

The fixture builds both gate lists for $m=0,\ldots,16$, invokes the repository's record compiler, and checks the cubic coefficients from triple row intersections of the emitted matrices against the independent marked-oracle record forms. It verifies double evenness, ranks, dimensions through 198, and both decision probabilities by exact four-wire state evolution. At $m=0,1$ it also enumerates every codeword and checks 128 sample ambient-center identities. For the pure sign on one and two cubic triples, it exhausts the quadratic twists on both full cubes and all 140 affine hyperplanes. Twelve joint cases at $2\le m\le7$ check the promise, cubic tensor, record dimensions and clique columns against the emitted matrices and exact circuit amplitudes. The unrestricted bounds above are analytical. Lean formalization and kernel replay of these combined conclusions are NOT_RUN. [Reproducible fixture](../../../verification/compiled_echo_quadratic_correlation.py)
