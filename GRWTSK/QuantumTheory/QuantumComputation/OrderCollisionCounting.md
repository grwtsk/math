# Which observations of modular order finding recover the order?

For a binary modulus $N\ge2$ and a unit $a$ modulo $N$, prepare $Q^{-1/2}\sum_{x=0}^{Q-1}|x\rangle|a^x\bmod N\rangle$, Fourier transform the first register over $\mathbb Z/Q$, and measure its value $Y$. Write $r=\operatorname{ord}_N(a)$. Every individual Fourier coefficient of the distribution of $Y$ can be computed **exactly** in deterministic polynomial time, and every interval probability can be estimated deterministically in time polynomial in $\log N,\log Q$ and the inverse additive error. Both statements hold on all valid inputs. In contrast, approximating a single specified, efficiently computable predicate of 64 independent copies to absolute error $1/8$ on every input is deterministically polynomial-time Turing equivalent to computing the exact modular order.

The mathematical formulas allow any positive integer $Q$. The quantum decision family below uses powers of two. Its circuit consists of ordinary modular exponentiation, a Fourier transform, and polynomial-time classical postprocessing. This builds on Shor's order-finding algorithm and its continued-fraction postprocessing. Ekerå studies high success from one run with additional bounded searches. Here a constant number of independent runs supplies a verified threshold predicate with no false positives for the ideal distribution. [Shor, §5](https://arxiv.org/pdf/quant-ph/9508027) · [Ekerå](https://arxiv.org/abs/2201.07791)

## Exact collisions and high-precision recovery

For $0\le u<Q$ the measured character has the simple exact mean

$$
\chi(u)=\mathbb E e^{2\pi i uY/Q}=
\frac{Q-u}{Q}\,[a^u=1\bmod N]+\frac uQ\,[a^{Q-u}=1\bmod N].
$$

Indeed, expanding the squared Fourier amplitudes and summing over $Y$ leaves the fraction of $x$ with $a^x=a^{(x+u)\bmod Q}$. There are $Q-u$ ordinary additions and $u$ wrapped additions. Two modular powers and integer arithmetic compute the answer with $O(\log Q)$ output bits. More generally, the expected value of an explicitly given polynomial-size Fourier sum is obtained by linearity, to the precision of the supplied coefficients.

The **zero-frequency probability** $p_0=\Pr(Y=0)$ instead equals the number $C_Q$ of ordered collisions divided by $Q^2$. Write $Q=kr+s$ with $0\le s<r$. Class sizes are $k+1$ for $s$ residues and $k$ for the other $r-s$, giving

$$
C_Q=(r-s)k^2+s(k+1)^2,\qquad
p_0=\frac1r+\frac{s(r-s)}{rQ^2}.
$$

Thus $0\le p_0-1/r\le r/(4Q^2)$. If $Q\ge N^2$, any rational $v$ with $|v-p_0|\le1/(8N^2)$ recovers $r$ by rounding $1/v$ to the nearest integer. Indeed $|v-1/r|\le1/(4N^2)$ and $|1/v-r|\le(1/4)/(1-1/(4N))<1/2$. This is inverse-polynomial accuracy in the *numerical modulus*. A constant-error estimate of $p_0$ alone can erase the difference between all sufficiently large orders.

There is also a precise counting comparison on arbitrary moduli: $C_Q>Q$ exactly when $r<Q$. An off-diagonal pair exists precisely then. The strictly positive integer $1+C_Q-Q$ equals one below the onset of collisions and is at least three above it, as off-diagonal pairs come in both orientations. Even a factor-$3/2$ approximation (between the value divided by $3/2$ and the value multiplied by $3/2$) distinguishes the cases. Binary search for the first $Q$ with $C_Q>Q$ gives $r$, and knowing $r$ computes the count exactly. Approximating this shifted count relatively is a different input guarantee from approximating the ordinary Fourier probability additively.

## An unconditional classical interval algorithm

For a cyclic interval $I$ of the discrete output labels let $\hat I(u)=Q^{-1}\sum_{y\in I}e^{-2\pi iuy/Q}$. If $0<u<Q$, the finite geometric sum gives

$$
|\hat I(u)|\le[2\min(u,Q-u)]^{-1}.
$$

Inverting the character expansion, the discrepancy from $|I|/Q$ is $2\operatorname{Re}\sum_{r\mid u,\,0<u<Q}(1-u/Q)\hat I(u)$. Each summand has absolute value at most $1/(2u)$: above $Q/2$, its numerator factor cancels the potential singularity at $Q$. Therefore

$$
\left|\Pr(Y\in I)-|I|/Q\right|\le H_{\lfloor(Q-1)/r\rfloor}/r
\le (1+\ln Q)/r ,
$$

where $H_0=0$. This includes the exact uniform law for $Q\le r$.

**A bound independent of register resolution.** For every $Q$, a single interval has discrepancy at most $10/r$. Suppose $M=Q/r>1$ and denote $e(x)=e^{2\pi i x}$. The geometric formula for $\hat I$ writes the discrepancy as a difference of two endpoint expressions of the form

$$
\frac{2}{Q}\operatorname{Re}\sum_{1\le b<M}\frac{(1-b/M)e(Ab/M)}{1-e(b/M)}
$$

up to conjugation and the convention for endpoints. Use $1/(1-e(z))=(1+i\cot(\pi z))/2$. For $0<z<1$ the difference $(1-z)\cot(\pi z)-1/(\pi z)$ has absolute value less than two. On $0<z\le1/2$, use $0\le1/x-\cot x\le 2/\pi$ for $0<x\le\pi/2$ (the difference increases to $2/\pi$), and $0\le z\cot(\pi z)\le 1/\pi$. On $1/2\le z<1$, bound $(1-z)|\cot(\pi z)|$ by $1/\pi$ and $1/(\pi z)$ by $2/\pi$. Also every partial sum $\sum_{b=1}^h\sin(b\theta)/b$ has absolute value at most $1+\pi$. Reduce the angle to absolute distance $0<\delta\le\pi$ from a full turn, omitting the trivial zero case. The terms up to $\lfloor1/\delta\rfloor$ sum in absolute value to at most one. Every unweighted sine sum on a consecutive block is at most $1/|\sin(\delta/2)|\le\pi/\delta$ in absolute value by the geometric formula. Summation by parts bounds the remaining harmonic tail by $\pi/[\delta(\lfloor1/\delta\rfloor+1)]\le\pi$. In the endpoint expression, the cosine terms now cost at most $M/Q$, the cotangent remainder at most $2M/Q$ and the sine harmonic sum at most $(1+\pi)M/(\pi Q)$. Each endpoint thus contributes less than $5/r$.

For a union of $s$ disjoint intervals, sum the bounds. Test by modular multiplication all positive exponents up to $R=\lceil40s/\epsilon\rceil$, stopping early at $N$ or at the first return to one. If none returns, the uniform answer has error less than $\epsilon/4$. The preceding elementary harmonic-number bound instead permits $R=O(s(1+\log Q)/\epsilon)$.

When this finds $r$, a sum over all $Q$ outcomes could still be exponentially long. Use the equivalent mixture over a uniform integer $0\le j<r$. Conditional on $j$ the probability of $Y=y$ is

$$
F_{Q,j}(y)=Q^{-2}\left|\sum_{x<Q}e^{2\pi i x(j/r-y/Q)}\right|^2.
$$

The formula follows by expanding and averaging the characters in $j$, which tests equality of the two modular powers. At circular distance $d>0$ from $Qj/r$ the geometric sum gives $F_{Q,j}(y)\le1/(4d^2)$. At most two integer labels lie in each annulus $b\le d<b+1$, so labels with $d\ge B\ge2$ have total conditional mass at most $1/[2(B-1)]$. Enumerate the bins near each of the $r$ peaks with $B=2+\lceil 2/\epsilon\rceil$, including all $Q$ bins if that costs less. Keep the bins in the given union and average the conditional sums. Different peaks contribute separately to a common bin. There is no normalization of the retained tail.

Use deterministic rational sine approximations in the geometric formula. Reduce its rational arguments modulo their periods and use the exact limiting value one at zero distance. Any nonzero denominator sine has magnitude at least $2/(Qr)$. Evaluating each retained term to error $\epsilon/[16(B+1)]$ therefore needs only $O(\log Q+\log r+\log(1/\epsilon))$ bits up to constant factors. Dyadic evaluation with this precision and a polynomial number of elementary series operations suffices. With the tail budget above the result has error at most $\epsilon$. All loops cost polynomially many bit operations in the stated parameters and the interval description length.

Two extensions clarify the observations covered by this algorithm.

- For a bounded $g:\mathbb Z/Q\to[0,1]$ with an efficiently evaluable value oracle and a known bound $V$ on its total cyclic variation, summation by parts bounds $|\mathbb E g(Y)-\mathbb E_{\rm unif}g|$ by $V$ times the interval discrepancy. Approximate the uniform mean by one evaluation in each of $O((V+1)/\epsilon)$ nearly equal consecutive blocks, weighted by block size. The error is at most the largest block fraction times $V$. For small order use the same peak enumeration with the additional factor $g(y)$. This is polynomial for polynomially bounded $V$.
- For $d\mid Q$, the law of $Y\bmod d$ is precisely the length-$d$ Fourier law for the base $a^{Q/d}\bmod N$. Its $u$th character is the original character at $uQ/d$, and the displayed exact formula is the one for the new base. An interval in these residues includes a contiguous binary digit window when $Q$ is a power of two. One must transform the base along with the modulus of the Fourier register.

The $1/r$ dependence occurs on actual modular units. For $a=5\bmod 2^{b+2}$ the order is $2^b$: $5-1$ has valuation two, each squaring increases it by one by factorization, and an odd exponent preserves it. Taking a power-of-two $Q\ge N^2$ gives the uniform law on the $r$ points spaced $Q/r$ apart. Its mass at zero is exactly $1/r$, while its total variation distance from uniform on all $Q$ points is $1-r/Q$. Thus small interval discrepancies on this family coexist with a full sampling law nearly maximally far from uniform.

## A fixed clocked readout sufficient for every exact order

Use the least power of two $Q\ge2N^2$. For two independent outcomes $y_1,y_2$, list the positive denominators at most $N$ of the continued-fraction convergents of each $y_i/Q$. Accept the pair when some pair of listed denominators has least common multiple $d\le t$ with $a^d=1\bmod N$. Euclid's algorithm and binary modular exponentiation give a deterministic polynomial clock for this predicate. Any accepted $d$ is a positive multiple of $r$, so $r>t$ forbids acceptance.

Suppose $r\le t$. For a given center $j/r$, one nearest output integer to $Qj/r$ has conditional probability at least $4/\pi^2$. In the sine quotient for $F_{Q,j}$, its numerator at distance $0<d\le1/2$ is at least $2d$ and its denominator at most $\pi d$, with value one at $d=0$. The nearest output satisfies $|y/Q-j/r|\le1/(2Q)$ in ordinary coordinates (the zero center gives zero). Legendre's continued-fraction criterion therefore lists the reduced denominator $r/\gcd(j,r)$. This includes the denominator one at $j=0$. Two independent uniform center indices $j_1,j_2$ have $\gcd(j_1,j_2,r)=1$ with probability

$$
\prod_{p\mid r}(1-p^{-2})\ge\prod_{m=2}^{\infty}(1-m^{-2})=1/2.
$$

Under this condition their reduced denominators have least common multiple $r$, as is seen prime by prime. With both nearest bins observed, the check accepts. The pair's acceptance probability on a yes input is at least $8/\pi^4>2/25$. This argument uses no factorization in the algorithm. [Shor, continued fractions and combining denominators](https://arxiv.org/pdf/quant-ph/9508027#page=18)

Accept if any of **32 independent pairs** accepts. Its ideal probability is zero for $r>t$ and at least $1-(23/25)^{32}>7/8$ for $r\le t$. Reject malformed encodings, including $N<2$, a noncanonical residue, a nonunit or an invalid nonnegative binary threshold. A uniform, sufficiently accurate gate implementation keeps ordinary bounded error by this constant margin. The ideal probability, or a fixed gate implementation chosen with sufficiently small constant total error, suffices for the following equivalence. For the gate version choose total probability error below $\min(1/8,\,1-(23/25)^{32}-7/8)$, so that the true comparison bit remains a $1/8$ approximation in both cases.

**Equivalence.** Exact modular order on all units is in FP if and only if a deterministic polynomial-time routine estimates this one uniform family's acceptance probabilities on all inputs to absolute error $1/8$. Given such a routine, compare each estimate with $1/2$ and binary-search $r$ in $[1,N]$. Conversely, a routine for the order can simply return the true comparison bit, using the amplified margins. Even the single-pair predicate suffices with accuracy $1/32$, by the strictly positive yes bound above and zero no probability. The unconditional interval algorithm covers its specified restricted tests. No polynomial-time method for evaluating this threshold predicate on all modular inputs, or classical lower bound for it, is established here. The regulator reduction realizes the same order search through a different arithmetic observable. [Modular order via a real quadratic regulator](ModularOrderViaPell.md)

## Verification

The Lean source proves the collision identity, the precise onset of off-diagonal collisions, the DC error bound and the 32-pair amplification inequality. All four roots elaborated under Lean 4.34.1 with warnings as errors and passed fresh kernel replay. Their transitive axiom lists are contained in `propext`, `Classical.choice` and `Quot.sound`. The distribution identities, algorithms, complexity and reductions have analytical proofs. Independent external review remains open. The fixture checks 12,537 cyclic correlations with exact rational arithmetic, 1,675 numerical interval estimates, 1,384 nearest-bin denominators, 13,051 coprime numerator pairs, 3,472 residue-marginal probabilities and 42 full pair effects on modular units. It compares the mixture formula with independent direct Fourier sums and exercises both branches of the interval algorithm. Seven further windows test the maximum discrepancy over all cyclic intervals for base three modulo 257. [Lean source](OrderCollisionCounting.lean) · [Executable checks](../../../verification/order_collision_counting.py)
