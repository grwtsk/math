# Total BQP decisions as rank-two perturbations of known classical permutations

Authors — grwtsk contributors

**Theorem.** Fix the following two reversible classical circuits on a tag bit, a target bit and a work register. The first is the identity. The second flips the tag exactly when the work register is zero, regardless of the target bit. As a permutation it exchanges two pairs of basis states. For every total BQP language $L$ and every polynomially bounded, polynomial-time computable positive integer precision $r(n)$, a deterministic polynomial-time generator maps an input $x$ to an exact quantum gate list $F_x$ with
\[
 \operatorname{rank}(F_x-I)\le2,\qquad \operatorname{rank}(F_x-\Pi)\le2,\qquad
 \|F_x-\Pi^{L(x)}\|_{\mathrm{op}}\le 2^{-r(|x|)}.
\]
Here $\Pi$ is the specified second circuit at the generated width. These are matrix statements on the **entire** Hilbert space, with no promise on the initial contents of any wire. Both ranks can be made exactly two on every input.

Consequently total-language $\mathrm P=\mathrm{BQP}$ holds if and only if **for each** polynomial-time generator whose gate lists meet the rank conditions and are within operator distance $1/4$ of one of the two permutations on **every** input, **one** deterministic polynomial-time machine identifies the right permutation across all input lengths. For the raw circuit-description problem, the width is included in unary, the tag and target positions are fixed, and the input is promised to meet both rank bounds and one of the two distance bounds. This problem is PromiseBQP-complete under deterministic polynomial-time many-one reductions. The reduction works over the standard finite gate set $X,H,S,T,\mathrm{CNOT},\mathrm{Toffoli}$ used in the pinned formal definition. [Formal uniform-circuit model](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/ConsistencyDefs/Circuits.lean#L75-L92)

## Two fixed diagonal reflections

Hardwire $x$ into the preparation of a uniform, amplified decision circuit $U=U_x$. All its inputs and computation wires are part of its work register, initialized to zero at this step. Denote its probability of result one by $p$. Let $P_0,P_1$ be the projectors of its physical answer qubit. Add a separate target bit and set
\[
 u=|0_{\rm work},0\rangle,\qquad v=|0_{\rm work},1\rangle,\qquad
 W=(U^\dagger\otimes I)(P_0\otimes I+P_1\otimes X)(U\otimes I).
\]
The two clean amplitudes of $\psi=Wu$ are exactly $\langle u,\psi\rangle=1-p$ and $\langle v,\psi\rangle=p$. This is the compute-copy-uncompute identity in the reduction to pure-state fidelity of Rethinasamy, Agarwal, Sharma and Wilde. [Theorem 12, equations (150)–(156)](https://arxiv.org/pdf/2108.08406#page=28) · [Coherent clean-input bound](CleanOracleError.md)

For a unit vector $z$, write $R_z=I-2|z\rangle\langle z|$. Add one tag qubit. In tag-block order $0,1$, define
\[
 A_0=(R_u,-R_u),\qquad A_1=(R_v,-R_u),\qquad K=(W,I).
\]
These parentheses denote block-diagonal matrices. Implement $K$ by replacing only the middle CNOT of $W$ with a Toffoli controlled on the answer and on tag zero. The unconditional $U$ and $U^\dagger$ cancel exactly when the tag is one. Thus the word $B=K A_0 K^\dagger$ has exact blocks
\[
                         B=(R_\psi,-R_u).
\]
It is a balanced Hermitian involution, meaning the multiplicities of $+1$ and $-1$ agree. Every change from either center occurs in the tag-zero block and is a difference of two rank-one projectors times two. In particular both ranks are at most two. A nonzero Hermitian matrix of rank one cannot have zero trace, so two is the smallest nonzero rank difference between balanced reflections of the same dimension.

For unit vectors $z,w$, the nonzero eigenvalues of $|z\rangle\langle z|-|w\rangle\langle w|$ are $\pm\sqrt{1-|\langle z,w\rangle|^2}$ when the lines differ. Indeed the matrix has range in their span, trace zero, and trace of its square $2(1-|\langle z,w\rangle|^2)$. Apply this with $e_0=u$, $e_1=v$ and $p_0=1-p$, $p_1=p$. Then
\[
 \|B-A_b\|_{\rm op}=2\sqrt{1-p_b^2},\qquad
 \|B-A_b\|_F^2=8(1-p_b^2).
\]
For the correct bit, choose the amplification so $1-p_b\le2^{-2r}/8$. The operator distance is then at most $2^{-r}$. Amplification takes a polynomial number of gates in the original input size and $r$. If exactly two rather than at most two is desired, first amplify to half the error allowance, and independently flip the answer with positive dyadic probability at most the other half. Fair Hadamard bits on separate registers and a reversible AND implement this flip coherently. It ensures $0<p<1$ for every source and keeps the same error bound. Both lines then differ from the corresponding center lines. The chosen precision is indexed by the original input length, not by the length of the expanded gate word.

## Exact gate synthesis on all wires

The circuit $A_0$ applies $Z$ to the tag and applies $R_u$ to work and target regardless of the tag. To synthesize $R_u$, move the zero address to all ones by $X$ gates, conjugate a multi-controlled NOT on the last logical bit by $H$, and undo the $X$ gates. Use the tag itself as a temporarily borrowed wire for that NOT. This introduces no extra idle tensor factor in the final rank claim.

For an explicit expansion, let $S,T$ partition the controls. Toggle the borrowed bit $d$ conditioned on all of $S$, then toggle the target conditioned on $d$ and all of $T$. Repeat both operations in the same order. The two target toggles sum modulo two to $(\bigwedge S)(\bigwedge T)$, and $d$ is restored. Inside either smaller control circuit one may borrow a wire from the unused group, restoring it before return. For $c\ge3$ controls choose $|S|=\lceil(c+1)/2\rceil$. The two subproblem arities are $|S|$ and $c-|S|+1$. Subtracting one from each gives sizes that are the two halves of $c-1$, rounded up and down. The recursion has four children per level, stops at native gates with at most two controls, and uses $O(c^2)$ gates. Short widths use $X$, CNOT or Toffoli directly. Equality on the full computational basis without relative phases gives equality also for a borrowed tag entangled with a reference.

Barenco et al. give the borrowed-wire construction and a sharper linear resource bound. Qatlib contains a formal source for their Corollary 7.4. The fixed gate set supplies inverses, including $T^\dagger=T^7$ and $S^\dagger=S^3$, as well as $Z=S^2$. [Barenco et al., Lemma 7.3 and Corollary 7.4](https://arxiv.org/pdf/quant-ph/9503016#page=20) · [Pinned Qatlib proof](https://github.com/quantum-atlas-ai/qatlib/blob/5d52b36c7d971c91b333adb9fa74cdfd7024288c/Qatlib/Papers/ElemGates95/MultiControl/Section7/MultibitNetworks.lean#L74-L89)

## From reflections to ordinary permutations

Put $J=H_tX_t$, where the rightmost factor acts first, and $F=J A_0 B J^\dagger$. Replacing $B$ by $A_0$ gives $I$. Replacing it by $A_1$ gives $JA_0 A_1J^\dagger=\Pi$. To verify the second identity, $A_0 A_1$ applies a minus sign only to tag-zero states with work zero, for both target values. Conjugation by $X_t$ moves that phase to tag one. Conjugation by $H_t$ turns $Z_t$ on that subspace into $X_t$. All other work addresses see the identity. Multiplication by fixed unitaries preserves rank and operator distance, proving the three conclusions for $F$. The exact reflection $B$ and the product $F$ play different roles. The latter can have a nontrivial rotation on a two-dimensional subspace.

For the **converse**, start any promised gate list $F$ on work zero, target zero and tag zero, then measure the tag. The ideal outputs of the two known permutations are orthogonal and label their respective cases. Operator distance at most $\eta$ bounds the amplitude norm in the wrong label subspace by $\eta$, hence error probability by $\eta^2$. This uses one ordinary run of $F$. With $\eta=1/4$ it succeeds with probability at least $15/16$. Thus every generator that satisfies the promise on all inputs defines a total BQP language. Equality gives a P decider for each such language, and the forward construction sends every total BQP language to one of these generators. The same construction maps arbitrary bounded-error promise problems on their yes and no inputs to the raw circuit promise, proving PromiseBQP-completeness. A uniform solver for all promised circuit encodings would also collapse the promise classes. [Total and promise statements](PromiseBisection.md)

## What the rank information gives a classical algorithm

The two endpoint circuits are jointly known, cheap to synthesize, and independent of the answer. The remaining task is selection from the supplied gate word. A basis computation on the exceptional address retains a constant decision gap. An ordinary normalized trace has exponentially smaller separation. For $d$ the full matrix dimension,
\[
 \operatorname{Tr}(F)=d-4+4(1-p)^2 .
\]
This follows by taking the trace of $R_uR_\psi$ in the active tag block. The other block is the identity. On the promised pair of exact endpoints, the unnormalized trace gap is four and the normalized gap is $4/d$. Likewise both candidates always lie within $2\sqrt{2/d}$ in normalized Frobenius distance. A fixed constant error in either normalized quantity cannot resolve the label for large widths. The mixed-workspace query theorem gives a sharp obstruction when the two exact endpoints are available only as oracles. A source-reading algorithm may use all the gate descriptions. [Mixed-workspace tradeoff](CleanOracleError.md)

The reduced operator acts nontrivially on a space of dimension at most two, but a basis for that space involves $\psi=Wu$. Its overlap with $v$ is the original acceptance probability. A low-rank simulation proof must recover enough of the exceptional action from the full gate word, uniformly across each total family, without already evaluating the original bounded-error decision.

## The cost of a selector that depends only on the spectrum

Suppose a deterministic polynomial-time procedure is correct on the raw $1/4$ promise and is defined on all well-formed gate words. For the additional invariance condition, apply the displayed wrapper to **arbitrary** underlying preparations $U$, including ones with acceptance probability strictly between the two promised bands. Require identical answers for any two such words of the same width and spectrum. **Such a procedure exists if and only if $\mathrm P=\mathrm{PP}$.** The family-wise selector on always-promised inputs is equivalent to $\mathrm P=\mathrm{BQP}$ as above.

To see the counting implication, use reversible Boolean evaluation of a fair-coin circuit with original acceptance probability $a$, retaining its random bits and workspace. Apply a fixed odd-repetition majority large enough to map $a\le1/3$ and $a\ge2/3$ into error at most $1/128$ on the corresponding sides. The new probability $p=g(a)$ depends only on $a$. The resulting word $F$ differs from $I$ in rank at most two and has determinant one, since $A_0$ and $B$ are unitarily conjugate involutions. Its potentially nontrivial eigenvalues form a conjugate pair whose sum is determined by $4(1-p)^2-2$. In particular equal $a$ and equal width give identical spectra. In the two outer bands the word meets the $1/4$ promise.

The shifted-count and isolation reductions for a probability-invariant separator now apply. For precision about width, carry them out as follows.

- A BPP computation on a fixed input already lands in a promised band. The selector makes this a P decision without using invariance.
- For a formula on $s$ variables use fair-coin comparators at denominator $D=16\cdot2^s$. At each isolation trial choose one polynomial workspace bound large enough for that trial's shifted formula circuit, every comparator indexed by an $O(\log D)$-bit integer, and the fixed amplification. Pad the underlying preparations **before** forming the reflection about the all-zero address. All comparisons in the trial now use one width and one label table. Equal-count circuits have equal spectra there. An adjacent zero/one change found by bisection distinguishes zero satisfying assignments from exactly one. Valiant–Vazirani gives $\mathrm{NP}=\mathrm{RP}=\mathrm P$.
- For exact counting, choose a common polynomial workspace bound for the comparator circuits with $z$ accepts and the shifted circuits with $z+S$ accepts, where $S$ is the unknown count. On $D/4\le z\le3D/4$ the least accepted index moves left by exactly $S$, since all labels through $D/4+S$ are zero. Both minima are found by binary search on prefix-existence predicates in NP. The width bound can be supplied in unary and stays fixed for all queries. As NP equals P, the two minima and their difference are computable in FP.

This repeats the needed reductions with padding tied to each instance. It requires no invariance between distinct matrix dimensions. Tensoring an already compiled word with the identity would increase the perturbation rank, which is why padding is inserted before the address test. [Shifted-count proof and calibration in Lean](AcceptanceSeparatorCalibration.md) · [Valiant and Vazirani](https://ics.uci.edu/~vazirani/ValVaz.pdf)

Conversely $\mathrm P=\mathrm{PP}$ gives deterministic exact #P counts by binary search on majority comparisons. To evaluate the real trace of an arbitrary word over the fixed gate set, sum over starting addresses and closed basis paths. If there are $h$ Hadamards, every surviving term is an eighth root of unity divided by $(\sqrt2)^h$. The eight phase counts are #P functions, with polynomially many bits in each count. Unary width bounds the number of address bits a counting path needs. Exact arithmetic in $\mathbb Q(\sqrt2)$ determines whether $\mathrm{Re}\operatorname{Tr}(I-F)>2$. This is invariant under unitary conjugation. On a promised input, the trace changes from the appropriate ideal by at most $2\eta$, because the difference from that ideal has rank at most two and operator norm at most $\eta=1/4$. The ideal trace defects are zero and four. Hence this one fixed threshold supplies the required selector. [Pinned circuit encoding](https://github.com/anthropics/formal-math/blob/44431b0b294e191241f480adc840c811fda1f44e/lattices/ConsistencyDefs/Circuits.lean#L53-L68)

## Verification

The accompanying Lean source proves the global rank bound, the balanced tagged reflection identities, and the exact Euclidean operator-norm distance in terms of the overlap of the two unit vectors. The clean amplitude construction, the uniform gate synthesis and both complexity reductions are analytical. The exact Python fixture checks the borrowed-wire circuit on all basis inputs for up to nine controls, and forms five complete 32-by-32 matrices at acceptance probabilities $0,1/4,1/2,3/4,1$. It checks the reflection blocks, both endpoint permutations and the displayed Frobenius distances. [Lean source](TwoPointReflection.lean) · [Exact verification fixture](../../../verification/two_point_reflection.py)

Warnings-as-errors compilation and fresh transitive kernel replay passed on Lean 4.34.1 for Git blob `0e816bff4b8c7c892c7a398541fb06dde9dd1094`. Nine named theorem roots were checked for axioms and used only `propext`, `Classical.choice` and `Quot.sound`. The fixture verified 4,092 borrowed-bit basis inputs and all entries of the five tagged matrices. The cited Qatlib source was inspected at its pinned revision. Independent external review of the complexity reductions is pending.
