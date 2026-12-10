# A sharp budget for separate prefix and suffix readouts

Authors — grwtsk contributors

A positive Gram matrix gives useful error bounds once a circuit readout is represented by a pairing of two feature vectors. The project’s Weil comparison also asks how to construct those vectors and bound their costs. Here a fixed, uniformly generated family with a deterministic output tests one possible construction. When the prefix and suffix supply their vectors separately, a polynomial number of branches and polynomial bounds on both squared norms cannot give a constant readout margin. The conclusion holds even in an infinite-dimensional Hilbert space. [Weil simulation contract](WeilSimulationContract.md)

## The circuit and the charged representation

For $x,y\in\{0,1\}^n$, let $H_{xy}=(-1)^{x\cdot y}$ with the dot product taken modulo two, and put $N=2^n$. The decision bit is obtained by toggling an output qubit by $x_i y_i$ for each $i$. The $n$ Toffoli gates form a uniform exact circuit on classical data. Rejecting odd input lengths gives a total language on all bit strings, with a direct linear-time parity algorithm. Equivalently a prefix can prepare $|x\rangle$ and a suffix specified by $y$ can XOR the selected data bits into an output qubit.

Allow a deterministic interaction in which one party sees $x$ and the other sees $y$. Each transcript $j$ is reached on a rectangle $R_j=A_j\times B_j$. The leaf rectangles are disjoint, because each message restricts only the sending party's set at that node. Conditional on $j$, let the predicted signed readout be
\[
 M_{xy}=\mathrm{Re}\,\langle u_x^j,v_y^j\rangle
 \quad (x,y)\in R_j,\qquad
 \|u_x^j\|^2\le E,\quad \|v_y^j\|^2\le K .
\]
Each transcript may choose its own Hilbert space. A positive semidefinite Gram matrix $G_j$ gives this setup whenever the comparison uses separately constructed coordinates and the pairing $\mathrm{Re}\,a_y^*G_jz_x$. Take $u=G_j^{1/2}z_x$, $v=G_j^{1/2}a_y$ and use realification if needed. No algorithm for computing a matrix square root is required for this mathematical implication. A Gram form depending on both inputs beyond the transcript has a different hypothesis.

## Signed correlation and the cost of branching

Suppose there are $L$ leaves and the total correlation satisfies
\[
 \sum_{x,y} H_{xy}M_{xy}\ \ge\ \gamma N^2,\qquad \gamma\ge0 .
\]
For example, a pointwise signed margin $H_{xy}M_{xy}\ge\gamma$ suffices. So does mean absolute error at most $\delta<1$ with $\gamma=1-\delta$, since $H_{xy}M_{xy}\ge1-|M_{xy}-H_{xy}|$. For a probability estimator, convert to a signed estimator by $M=1-2\widehat p$. For the circuit above, mean probability error at most $\delta_p<1/2$ gives $\gamma=1-2\delta_p$.

**Theorem.** The three budgets satisfy
\[
                  L E K\ \ge\ \gamma^2 N .
\]

For one rectangle, extend the vector data by zero outside the relevant row and column sets. Walsh orthogonality $H^\top H=NI$ gives the Hilbert-valued identity
\[
 \sum_x\Big\|\sum_{y\in B_j} H_{xy}v_y^j\Big\|^2
 = N\sum_{y\in B_j}\|v_y^j\|^2 .
\]
Cauchy–Schwarz over rows therefore bounds the absolute correlation on $R_j$ by $\sqrt{N E K |R_j|}$. Summing gives at most $\sqrt{NEK}\sqrt{L\sum_j|R_j|}\le N\sqrt{NEKL}$. Comparison with $\gamma N^2$ proves the theorem. The same argument applies to disjoint partial rectangles when the correlation target refers to their unnormalized sum. This is a Walsh instance of the spectral methods used for margin complexity and matrix factorization norms. [Linial, Mendelson, Schechtman and Shraibman](https://www.cs.huji.ac.il/~nati/PAPERS/complexity_matrices.pdf)

**Sharpness.** For $L=2^c$ with $0\le c\le n$, reveal $c$ row bits. Each leaf has $N/L$ row suffixes. Encode its row suffix by the corresponding standard basis vector. Encode $y$ by the vector of the corresponding $N/L$ signed Walsh entries in column $y$, scaled by $\gamma$. The pairing is exactly $\gamma H_{xy}$ throughout the leaf, with $E=1$ and $K=\gamma^2N/L$. This attains equality for every such $L$.

For a pointwise positive margin there is also a per-leaf bound. With $p_j=|R_j|/N^2$ under independent uniform inputs, $\gamma |R_j|\le\sqrt{N E_j K_j |R_j|}$ gives $p_j\le E_jK_j/(\gamma^2N)$. For nonempty leaves, averaging logarithms yields
\[
 H(J)+\mathbb E\log_2(E_JK_J)\ \ge\ \log_2(\gamma^2N),
\]
where $H(J)$ denotes Shannon entropy in bits. The expected length of a binary prefix-free transcript is at least this entropy. In the uniform-budget case the expected communication is at least $\log_2(\gamma^2N/(EK))$. This entropy conclusion uses pointwise margin. Average correlation alone gives the first theorem.

## Dimension when norms are unrestricted

Write $r_j$ for the **real** rank of a leaf's prediction matrix. Extending the leaf matrices by zero and summing gives an overall real matrix of rank at most $\sum_j r_j$. If normalized root-mean-square error is at most $\delta<1$, then
\[
                     \sum_j r_j\ \ge\ (1-\delta^2)N .
\]
Indeed if the total rank is $r$, choose $N-r$ orthonormal right-kernel vectors. On each, $H-M$ has squared output norm $N$ by Walsh orthogonality. Thus $\|H-M\|_F^2\ge N(N-r)$, while the error hypothesis bounds this by $\delta^2N^2$. A complex factorization through dimension $d$ can give real prediction rank up to $2d$ after taking real parts.

If only strict signs are required, Forster's theorem for Hadamard matrices gives the weaker $\sum_j r_j\ge\sqrt N$. The hypothesis allows arbitrarily small margins and unbounded prediction magnitudes. Cslib formalizes the inner-product sign-rank bound at the pinned source below. [Forster](https://doi.org/10.1016/S0022-0000(02)00019-3) · [Cslib sign-rank proof](https://github.com/cslib-community/cslib-frontier/blob/a8aa90b606a2221a99f529b7c8690f950dd3195a/CslibFrontier/Computability/Communication/Forster.lean#L307-L333)

The project permits the constructor to inspect the actual prefix and suffix jointly. On this example it can compute the parity directly and return the exact probability. The bound tests the additional assumption that the actual signed readout factors across the indicated rectangles with the stated norm budgets. An energy estimate for a residual alone need not factor the full signed answer. Applying the result to any particular source comparison requires identifying those vectors, transcripts and correlation target in that comparison. [Project readout conditions](WeilCircuitConversation.md)

## Verification

The Lean module proves Walsh orthogonality for Hilbert-valued sums, the single-rectangle correlation estimate, and the combined bound for pairwise disjoint rectangles. It derives the real scalar Walsh identity by factoring the sum over Boolean coordinates. The repository also contains a rational scalar version. Distinct leaf spaces can be placed in their finite Hilbert direct sum. The circuit realization, equality construction, entropy consequence and dimension arguments above are analytical. [Lean source](SplitReadoutBudget.lean) · [Related rational Walsh theorem](../../ProbabilityTheoryAndStochasticProcesses/FiniteWalshOrthogonality.lean)

Warnings-as-errors elaboration and fresh transitive kernel replay passed on Lean 4.34.1 for source blob `b99d852cfe2270b5dd01b84af14171fd949ac230`. The four public theorem roots use only `propext`, `Classical.choice` and `Quot.sound`.
