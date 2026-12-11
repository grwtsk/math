# Exactly what the leading Fourier bit determines about modular order

One sufficiently precise probability for **one measured bit** of Shor’s ideal order-finding register determines the exact order of any modular unit, with a single nonadaptive query on a classically computed base. At the original base the same reduction uses at most logarithmically many single-bit probabilities of **one unchanged circuit**. The required additive error is $1/(16N^2)$ for numerical modulus $N$, hence exponentially small in its bit length. Exact order also computes each of these probabilities exactly. [Shor, order finding and the Fourier measurement](https://arxiv.org/abs/quant-ph/9508027) · [Zero-bin collision identity and interval estimates](OrderCollisionCounting.md)

## The exact signed leading bit

Let $a$ be a unit modulo $N\ge2$ of order $r$. For an even power of two $Q$, prepare $Q^{-1/2}\sum_{x=0}^{Q-1}|x\rangle|a^x\bmod N\rangle$, Fourier transform the first register over $\mathbb Z/Q$, and denote its measured value by $Y$. Write $p_y=\Pr[Y=y]$ and $M=\Pr[Y<Q/2]$, the probability that the most significant bit is zero. The probability formula is
$$
 p_y=Q^{-2}\sum_{c=0}^{r-1}
 \left|\sum_{0\le x<Q,\ x\equiv c\pmod r} e^{2\pi ixy/Q}\right|^2.
$$
It gives $p_y=p_{(-y)\bmod Q}$ by conjugation. Pairing interior bins of the two halves leaves only the endpoints, so $2M-1=p_0-p_{Q/2}$.

For even $r$, the sign $(-1)^x$ is constant on each class modulo $r$. The squared zero and Nyquist amplitudes are equal on every class, hence $M=1/2$ exactly. For odd $r$, set
$$
 \delta=\min_{j\in\mathbb Z}|Q-2rj| .
$$
Then the exact probability satisfies
$$
 \boxed{\quad 2M-1=\frac1r\left(1-\frac{\delta^2}{Q^2}\right).\quad} \tag{1}
$$
In particular $0\le 1/r-(2M-1)\le r/Q^2$. This includes $r=1$ and $Q\le r$, where in the latter case the Fourier distribution is uniform.

To prove (1), write $Q=kr+s$ with $0\le s<r$. There are $s$ fibers of length $k+1$ and $r-s$ of length $k$. Thus $Q^2 p_0=(r-s)k^2+s(k+1)^2=(Q^2+s(r-s))/r$. With odd $r$, successive elements of each fiber alternate signs at $Q/2$. A fiber contributes one to $Q^2 p_{Q/2}$ exactly when it has odd length. This gives $s$ if $k$ is even and $r-s$ if $k$ is odd, in both cases equal to $\delta$. Substitution gives $rQ^2(p_0-p_{Q/2})=Q^2-\delta^2$.

## Exact order from a single probability call

Choose the least power of two $Q\ge2N^2$. Write $r=2^v u$ with $u$ odd. The algorithm obtains a base of odd order without knowing either factor: with $n$ the bit length of $N$, compute $a'=a^{2^n}\bmod N$ by $n$ squarings. Its order is exactly $u$, since $2^v\le r<N$ and exponentiating by $2^n$ removes all powers of two from the order.

Ask for $M$ on $(N,a',Q)$ to additive error $1/(16N^2)$, and let $w$ be twice the answer minus one. Formula (1) yields
$$
 |w-1/u|\le 1/(8N^2)+u/Q^2\le 1/(4N^2).
$$
In general if $u\ge1$ and $|u^2w-u|\le1/4$, then $uw\ge3/4$ and $|1/w-u|=|u-u^2w|/(uw)\le1/3$. Consequently rounding $1/w$ to the nearest integer gives $u$. Compute $a^u$ and repeatedly square until reaching one. The first such exponent is $2^v$, giving $r$. All surrounding operations use polynomial time in $n$. A dyadic output with $O(n)$ fractional bits suffices.

Conversely, given $r$, the even-order case or the two integer divisions in (1) compute the exact rational $M$ with $O(\log Q+\log N)$ bits. Thus computing the modular order and estimating this leading-bit probability on all units at the stated precision are deterministic polynomial-time equivalent. Algorithms polynomial in $1/\epsilon$ for additive error $\epsilon$ can take exponential time at this setting. The equivalence addresses strong numerical simulation of the ideal law. It supplies neither a classical lower bound for modular order nor a way to reconstruct the order from samples of this one bit at this precision in polynomially many trials.

## Keeping the original modular base and gate list

Let $Q=2^m$ as above. For $0\le j<m$, bit $m-j-1$ of $Y$ is the leading bit of $Y\bmod Q_j$, where $Q_j=Q/2^j$. This residue has the order-finding Fourier law for base $a^{2^j}\bmod N$ at window $Q_j$. Indeed, for $0\le t<Q$, finite character orthogonality gives
$$
 \mathbb E e^{2\pi i tY/Q}
 = (1-t/Q)[a^t=1]+(t/Q)[a^{Q-t}=1],
$$
with equalities of group elements modulo $N$. Summing the Fourier probabilities enforces equality of the modular powers at input addresses differing by $t$ modulo $Q$. The two coefficients are the proportions of unwrapped and wrapped address pairs. Substituting $t=2^j b$, $0\le b<Q_j$, gives every character of the claimed reduced law. [Character and residue identities](OrderCollisionCounting.md)

Scan downwards from the most significant bit. For $j<v$ the reduced base still has even order, so the signed bias is exactly zero. At $j=v$ the reduced order is $u$ and $Q_v=Q/2^v\ge2u^2$. The signed bias is at least $1/u-u/Q_v^2\ge 3/(4u)$. Each individual probability call with the same allowed error changes its signed bias by at most $1/(8N^2)$. The first observed signed bias exceeding $1/(2N)$ therefore occurs at $j=v$. For $u\ge2$ its distance from $1/u$ is at most $1/(8N^2)+1/(4u^3)\le1/(4u^2)$. For $u=1$ the exact signed bias is one. Reciprocal rounding again gives $u$, and multiplying by $2^j$ gives $r$. This uses at most $1+\lfloor\log_2 N\rfloor$ marginal estimates of the same original measurement. The requested bit positions and all queries can be fixed in advance.

A single preassigned bit also suffices on the original base if the register may be enlarged by $n$ qubits. Use window $2^nQ$ and measure bit $\log_2 Q-1$. The residue law just proved identifies its marginal with the leading bit at window $Q$ for $a'=a^{2^n}$. Thus the one-query reduction can equivalently use this interior bit of the enlarged register.

## Verification

The Lean companion proves the signed-half identity for any normalized symmetric law on an even cyclic window, the odd-fiber count, the endpoint count identity, and the reciprocal-rounding guarantee. All four theorems compiled with warnings as errors on Lean 4.34.1 and passed fresh kernel replay. Their transitive axiom audits list only `propext`, `Classical.choice` and `Quot.sound`. The identification of the modular Fourier law and the two algorithms are analytical. [Lean source](ShorLeadingBitPrecision.lean)

The finite fixture computes 4,845 individual-bit probabilities directly in the cyclotomic basis at powers of two, checks 1,020 pairs of exact zero and Nyquist counts, and recovers every order for all modular units with $2\le N\le120$. Both reductions pass all 8,770 tests with the approximation perturbed to either endpoint of its allowed interval. The direct Fourier checks require no floating-point arithmetic. [Exact fixture](../../../verification/shor_leading_bit_precision.py)
