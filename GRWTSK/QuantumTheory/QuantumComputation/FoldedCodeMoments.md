# Opposite folded circuit signs with matching code moments

For every $r\ge1$ there are two real circuits of the form $U^\dagger ZU$ with exact expectations $+1$ and $-1$. Their compiled doubly even codes have the same length $34r+4$, dimension $4r$, and normalization exponent $6r$. The uniform codeword weights have identical moments of orders $0,\ldots,r+1$. The two dual codes also have identical counts at every weight up to $r+1$. The first difference in each sequence occurs at $r+2$. The total variation distance of the **entire** sampled weight distributions is exactly $2^{-r}$. These statements concern the generator matrices returned by the real Clifford/CCZ compiler. [Compiler and definitions](DoublyEvenEcho.md) · [Full verification fixture](../../../verification/folded_code_moments.py)

## Source circuit and the local column calculation

In each of $r$ separate five-qubit blocks, prepare primary bits $(1,1,c_i)$ and two zero work bits. Apply a Toffoli from the first two primaries into the first work bit, then a Toffoli from that bit and $c_i$ into the second work bit. Realize each Toffoli as $H,\mathrm{CCZ},H$ on the target. After these $2r$ gates, XOR the second work bits into one additional zero qubit and measure its $Z$ expectation. The positive instance uses $c_i=0$ throughout. The negative instance uses $c_r=1$ with all other $c_i=0$. The measured qubit contains $\sum_i c_i\pmod2$, which gives the two unit margins.

For one block in the folded circuit, let $a,d$ denote the Hadamard path bits between the gates of the forward and reverse first Toffolis. Write $b$ for the first work bit between them. For the second Toffolis let $z,z'$ be the Hadamard path bits and $v$ the intermediate second work bit exposed to measurement. The eight Hadamards contribute the Clifford phase $ab+bd+v(z+z')$. The parity measurement adds $v$ per block. Summing $v$ imposes $z'=z+1$ and contributes a factor two. The four record triples in chronological order are now $(1,1,a),(b,c_i,z),(b,c_i,z+1),(1,1,d)$. The remaining free variables are $a,b,z,d$, with all $16$ assignments admitted. The total phase is

$$
b(a+d)+a+d+c_i b .
$$

Each block thus contributes four dimensions and a scalar denominator $2^3$. Its seven-column simplex gadgets use the linear parts of these triples. The two end gadgets give four copies each of $a,d$ and three zero coordinates each. The two middle gadgets together give four copies each of $b,z,b+z$, and two more zero coordinates. These 28 columns contribute $a+d$ to the sign exponent. Put $u=a+d$. To realize the remaining quadratic $ub$, the compiler adds two copies each of $u,b,u+b$, with sign exponent $ub+u+b$. The last required linear correction is $\ell_i=u+(1+c_i)b$. Both $\ell_i$ are nonzero. There is exactly one independent quadratic pivot per block. Either choice of its monomial $ab$ or $db$ gives the same pair of linear forms $u,b$, up to order. All eliminations other than the final linear correction stay within their own blocks. [Compiler implementation at the source revision](https://github.com/grwtsk/math/blob/25a5ce9a95efe0758c3f3a1e70ba4e5c04c72ab4/verification/compile_echo_code.py)

The emitted matrix has $r$ copies of the same 34 local columns $B$ and **four** copies of the single global form $\ell=\sum_i\ell_i$. In masks for $(a,b,z,d)$ the multiplicities in $B$ are

| Mask | 0 | 1 | 2 | 4 | 6 | 8 | 9 | 11 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Multiplicity | 8 | 4 | 6 | 4 | 4 | 4 | 2 | 2 |

The two local linear corrections are mask 11 when $c_i=0$ and mask 9 when $c_i=1$. The local columns have full rank four and doubly even weights. No independent sign block is added, since the phase at zero is zero. Puncturing the $8r$ zero coordinates gives common length $26r+4$ and preserves every primal weight.

## Exact spectra and central weights

Use $q$ for a formal variable whose exponent is Hamming weight divided by four. For a message $y\in\mathbb F_2^4$, let $j(y)=\mathrm{wt}(yB)/4$. Summing the 16 local messages gives $W=\sum_y q^{j(y)}$ and $T_c=\sum_y(-1)^{\ell_i(y)}q^{j(y)}$:

$$
\begin{aligned}
W&=1+4q^2+2q^3+7q^4+2q^5,\\
T_+&=1-2q^3+3q^4-2q^5,\\
T_-&=1+2q^3-5q^4+2q^5.
\end{aligned}
$$

The global form adds one to the quarter-weight precisely when its message evaluations have odd parity. Splitting those evaluations into even and odd gives the quarter-weight enumerator

$$
F(q)=\tfrac12\bigl[(1+q)W^r+(1-q)\prod_{i=1}^{r} T_{c_i}\bigr].
$$

In particular $F_+(-1)=8^r$ and $F_-(-1)=-8^r$. Dividing by $2^{6r/2}$ recovers the signs of the actual echoes. For their difference,

$$
D(q)=F_+(q)-F_-(q)=-2q^3(1-q)^3T_+(q)^{r-1}.
$$

The polynomial $T_+=(1-q)(1+q+q^2-q^3+2q^4)$ has a simple root at one since its second factor takes value four. Therefore $D$ has a root of order exactly $r+2$. The ordinary weight enumerator difference is $D(x^4)$ and has the same root order. Its derivatives at one give factorial moments, and ordinary moments are related by an invertible triangular change of basis. The MacWilliams identity gives the difference in weight-$j$ dual counts as $2^{-4r}\sum_w(A^+_w-A^-_w)K_j(w)$, where $K_j$ is the binary Krawtchouk polynomial for the common length. Its leading coefficient is $(-2)^j/j!$, as follows by taking the degree-$j$ part in $\sum_{i=0}^j(-1)^i\binom{w}{i}\binom{N-w}{j-i}$. This proves exact agreement through $r+1$ and a discrepancy at $r+2$ for both sets of statistics. [MacWilliams, *A Theorem on the Distribution of Weights in a Systematic Code*](https://doi.org/10.1002/j.1538-7305.1963.tb04003.x)

The coefficients of $D(-q)=2q^3(1+q)^3T_+(-q)^{r-1}$ are all nonnegative. Thus the sum of absolute coefficient differences is $D(-1)=2\cdot8^r$. Uniform messages yield uniform codewords, so total variation is $D(-1)/(2\cdot16^r)=2^{-r}$.

There is also a quantitative loss around the mean weight $13r+2$, which is half the punctured length. Normalize the absolute histogram difference to a probability distribution and divide its weight coordinate by four. Its probability generating function is $D(-q)/D(-1)$. This is the distribution of three plus three independent fair bits plus $r-1$ independent variables taking values $(0,3,4,5)$ with probabilities $(1,2,3,2)/8$. Its mean is $7r/2+1$, corresponding to ordinary weight $14r+4$. Within $r/2$ of the actual mean weight, the quarter-weight is at least $r/8$ below this difference-distribution mean. The sum of squared ranges is $3+25(r-1)\le25r$. Consequently the contribution of this central window to total variation is at most $2^{-r}\exp(-r/800)$. This bounds the *absolute* information in those histogram bins. It does not assert that the two exact central bin counts are equal. [Hoeffding, Theorem 2](https://doi.org/10.1080/01621459.1963.10500830)

## An observation bound and an exact generator-matrix algorithm

Even a sample reporting every individual local weight together with the global parity has little distinguishing power. Conditioned on local quarter-weight $j$, the expected local parity sign is $t_\pm(j)=[q^j]T_\pm/[q^j]W$. The base weights are independent, and their law $W/16$ is the same in both cases. On the first $r-1$ common blocks put $a=\prod_i t_+(j_i)$. Conditional on all weights, the two global parity distributions have biases in $[-|a|,|a|]$. Their affinity (the sum of square roots of pointwise probability products) is at least $\sqrt{1-a^2}$: the probability square-root vectors lie on the unit circle in the first quadrant and are farthest apart at the two endpoint biases. Hence one minus the conditional affinity is at most $a^2$. Averaging gives

$$
1-\operatorname{Aff}\ \le\ \Bigl(\sum_{j:[q^j]W>0}
 \frac{([q^j]T_+)^2}{16[q^j]W}\Bigr)^{r-1}
 = (11/28)^{r-1}.
$$

Reporting only total weight can only increase affinity by Cauchy–Schwarz. For $s$ independent observations affinities multiply. The standard bound $\mathrm{TV}\le\sqrt{1-\operatorname{Aff}^2}$, another application of Cauchy–Schwarz, gives $\mathrm{TV}\le\sqrt{2s(11/28)^{r-1}}$. Thus success at least $2/3$ on both signs requires $s\ge(28/11)^{r-1}/18$ in this sampling model.

With the actual matrix as input, the full histogram is computable in deterministic polynomial time on this family, even after hiding its generator basis and coordinate order. Try each distinct nonzero repeated column as the global mask $g$, remove all $k$ copies, and form a basis of the remaining columns. Express the remaining columns in that basis. Join basis elements occurring in the same column, taking transitive closure. The resulting connected components span independent summands and each remaining column lies in one summand. For the true global mask at $r>1$, no local column equals the global mask; hence each summand has dimension at most four. At $r=1$ the entire rank is four.

For any trial with maximum summand dimension $b$, enumerate local messages in $2^b\operatorname{poly}(N)$ time. If $g$ lies in the remaining span, its basis coordinates decompose as a sum of local linear forms. Compute each local weight enumerator $W_i(x)$ and signed enumerator $T_i(x)$ for that local linear form, here using **ordinary** weight. The answer is $[(1+x^k)\prod W_i+(1-x^k)\prod T_i]/2$ by the same parity split. If deleting $g$ dropped rank, the extra bit is independent, giving $(1+x^k)\prod W_i$. Returning the first trial within budget is sound because the factorization applies to any such trial. Integer coefficient bit lengths and intermediate polynomial degrees are polynomially bounded in the matrix length. This algorithm also handles any family with a repeated form whose deletion leaves components of known logarithmically bounded rank. Neither the indistinguishability result for summaries nor the sample bound applies to a procedure that reads the generator matrix. Other families can fail this decomposition.

## Verification

The Lean companion verifies the two local factorizations, the all-$r$ difference identity with denominators cleared, and the remaining values at $+1$ and $-1$. All five public identities elaborated in Lean 4.34.1 with warnings as errors and passed fresh kernel replay. Their transitive axiom audits list only `propext` and `Quot.sound`. The circuit translation, moment, distance, sampling and algorithmic claims have analytical proofs. Independent external review remains open. The fixture compares 16 emitted matrices at eight block counts from one to twenty with the complete predicted spectra, after invertible generator changes and coordinate permutations. Six small cases also agree with direct enumeration of every codeword. It checks the exact total variation and the first moment discrepancy in all 16 matrices taken in pairs. [Lean identities](FoldedCodeMoments.lean) · [Executable checks](../../../verification/folded_code_moments.py)
