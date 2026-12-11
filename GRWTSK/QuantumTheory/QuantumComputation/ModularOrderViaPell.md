# Exact modular order from one quadratic-order regulator

Authors — grwtsk contributors

Let $n\ge 2$ be a binary integer and let $a$ be a unit modulo $n$. There is a deterministic polynomial-time reduction from the exact multiplicative order $\operatorname{ord}_n(a)$ to **at most one rational approximation, of absolute error at most $1/8$, to a real quadratic regulator**. The queried order is $\mathbb Z[\sqrt D]$, with $D\equiv3\pmod4$ and $O(\log n)$ input bits. The construction works for arbitrary composite moduli, including repeated prime factors. Every regulator answer within the specified tolerance gives the same exact integer order.

Hallgren's Theorem 2 supplies the regulator oracle in quantum polynomial time for the discriminant $4D$ of the actual order. The total comparison language of the companion article supplies it by deterministic binary search using $O(\log D)$ decision queries. Thus a deterministic polynomial-time algorithm for that language would also compute exact modular orders in FP. The one-query count refers to a numerical answer. [Hallgren, Theorem 2](https://www.cse.psu.edu/~sjh26/pell.pdf#page=12) · [Regulator thresholds and their reductions](RegulatorThresholds.md)

## Isolating the odd prime powers

Normalize $a$ modulo $n$. Write $n=2^s m$ with $m$ odd. The order on the $2^s$ component is a power of two, since the unit group has order $2^{s-1}$ for $s\ge1$. Starting at $a\bmod 2^s$, count its successive squarings until reaching one. After $i$ squarings the exact order is $2^i$ if this is the first occurrence of one. Assign order one to any modulus-one component below.

On the odd part set $u=a^2$ and $\ell=\operatorname{bitlength}(m)$. Form

$$
h=\gcd\bigl(m,(u-1)^\ell\bmod m\bigr),\qquad q=m/h .
$$

For every $p^e\Vert m$, one has $e\le\ell$. Consequently $h$ contains the full factor $p^e$ precisely when $p\mid u-1$. Hence $\gcd(h,q)=\gcd(q,u-1)=1$. Modular powering and Euclid's algorithm suffice for this split.

On $h$ the exact order of $u$ is $h/\gcd(h,u-1)$. Indeed for an odd $p\mid u-1$ with $u\ne1$, the binomial expansion of $(1+v)^p$ gives $v_p((1+v)^p-1)=v_p(v)+1$ when $p\mid v$. Raising to an exponent prime to $p$ preserves that valuation. Thus $v_p(u^k-1)=v_p(u-1)+v_p(k)$ for positive $k$. Taking the least $k$ meeting all prime-power requirements gives the formula. For $u=1$ the formula gives one directly.

Discarding this step can give an incorrect order. With $m=9$, $a=4$, and the trace lift $B=10$ used below, the square of $a$ has order three modulo nine. The coefficient sequence of $(10+\sqrt{99})^j$ is congruent to $j$ modulo nine because it starts at $0,1$ and satisfies $Y_{j+2}=20Y_{j+1}-Y_j$. Its first zero at positive index occurs at nine.

## Choosing a Pell order whose regulator records the remaining order

If $q=1$, no oracle query is needed. Otherwise compute $a^{-1}\bmod q$ and choose the unique even $B\in[4,2q+4)$ satisfying

$$
B\equiv (a+a^{-1})/2\pmod q.
$$

Set $d=B^2-1$, $D=q^2d$, $\alpha=B+\sqrt d$, and $\beta=\ln\alpha$. Both $d$ and $D$ are $3$ modulo four. For either radicand $v$, a unit of norm $-1$ in $\mathbb Z[\sqrt v]$ would satisfy $x^2+y^2\equiv3\pmod4$, which is impossible. The ordinary regulator therefore equals the logarithm of the least norm-one unit greater than one.

In $\mathbb Z[\sqrt d]$, the unit $\alpha$ has norm one and coefficient $y=1$. Every norm-one unit greater than one has $x,y>0$, and its size $\sqrt{1+dy^2}+y\sqrt d$ increases with $y$. Thus $\alpha$ is the least such unit. Every positive norm-one unit is a power of $\alpha$, by division by the appropriate power to leave a unit in $[1,\alpha)$. The suborder $\mathbb Z[\sqrt D]=\mathbb Z+q\mathbb Z\sqrt d$ contains $\alpha^j=X_j+Y_j\sqrt d$ exactly when $q\mid Y_j$. Its regulator is $j\beta$ for the *least* such positive $j$. The Pell generator theorem in the repository gives the corresponding cyclicity statement for every positive nonsquare radicand. [Pell.existsUnique_pos_generator](https://github.com/grwtsk/math/blob/bf632369dc66292981624c9f92a6af41a897aa9a/GRWTSK/NumberTheory/Pell.lean#L637)

To identify $j$, put $C=(a-a^{-1})/2\bmod q$. Since $q$ is odd and $\gcd(q,a^2-1)=1$, $2C$ is a unit. Also $C^2\equiv d\pmod q$. Evaluation at $C$ and $-C$ gives an isomorphism

$$
(\mathbb Z/q)[T]/(T^2-d)\longrightarrow(\mathbb Z/q)^2,\qquad
X+YT\longmapsto (X+CY,X-CY).
$$

Its determinant is $-2C$. Under this map $B+T$ becomes $(a,a^{-1})$, and $Y=0$ is equivalent to the two components being equal. The first exponent making the components equal is $\operatorname{ord}_q(a^2)$, proving the exact identity

$$
R\bigl(\mathbb Z[\sqrt{q^2(B^2-1)}]\bigr)
     =\operatorname{ord}_q(a^2)\,\ln(B+\sqrt{B^2-1}).
$$

In particular $1\le j\le q$. This uses the regulator of the indicated suborder. Passing to the maximal order erases the suborder index that supplies $j$.

## Accuracy, input size and total decision consequence

Let $w$ be any rational satisfying $|w-j\beta|\le1/8$. Use a fixed-precision dyadic answer format of polynomial bit length, or charge for the actual rational answer length. Compute $b$ with $|b-\beta|\le1/(16q)$. Scaling the positive algebraic argument by powers of two and applying the convergent logarithm series on $[1,2]$ takes polynomial time in $\log q$ and $\log B$. Since $B\ge4$, $\beta>2$ and $b>1$. Consequently

$$
\left|w/b-j\right|
\le \frac{1/8+j/(16q)}{b}<3/16.
$$

Rounding to the nearest integer recovers $j$ for every allowed oracle answer. We have $D=q^2(B^2-1)<q^2(2q+4)^2$, so the query has $O(\log n)$ bits. The two-component split and the order on $h$ use deterministic polynomial bit time.

Take $t=\operatorname{lcm}(h/\gcd(h,u-1),j)$, setting $j=1$ for $q=1$. This is the order of $a^2$ modulo $m$. If $m>1$, the order of $a$ modulo $m$ is $t$ when $a^t\equiv1\pmod m$ and $2t$ otherwise. The least common multiple with the order on $2^s$ gives the answer for $n$. Returning zero for $n<2$ or a nonunit gives a total function. Its bit language rejects malformed encodings and out-of-range bit positions. The result has at most $\operatorname{bitlength}(n)$ bits.

A classical lower bound placing exact modular order outside FP would place this total regulator language outside P. Hallgren supplies its BQP upper bound. A further consequence is an *unconditional randomized* polynomial-time Turing reduction from integer factoring to this language, by composing the classical randomized reduction to modular order with the deterministic reduction above. The choice of a random unit enters the factoring reduction. An unconditional classical lower bound for either decision problem remains open. [Shor, §5](https://doi.org/10.1137/S0097539795293172) · [Total regulator language](RegulatorThresholds.md)

## A single decision bit for an order threshold

First take an odd $q>1$ with $\gcd(q,a(a^2-1))=1$, and set $j=\operatorname{ord}_q(a^2)$. For $0\le k<q$, use the same even $B$, radicand $D$ and rational approximation $b$ as above. Output the single instance $(D,i)$ of the companion language where

$$
i=\left\lfloor 8(k+1/2)b\right\rfloor .
$$

The language compares the regulator $R_D$ with either $i/8$ or $i/8+1/16$. Each possible cutoff is at distance less than $3/16$ from $(k+1/2)\beta$ since $(k+1/2)|b-\beta|<1/16$ and the final grid error is at most $1/8$. Meanwhile $R_D=j\beta$ differs from this midpoint by at least $\beta/2>1$. Therefore $(D,i)$ is accepted exactly when $j>k$. The index is nonnegative and $i<8(4D)^2$ since $(k+1/2)b<q(2B+1)<(4D)^2$. This is a deterministic many-one reduction between total languages. Malformed tuples, failed domain checks, and $k\ge q$ map to the fixed rejecting instance $(1,0)$. [Definition of the guarded comparison](RegulatorThresholds.md)

**Every modulus.** For general $n\ge2$ and $\gcd(n,a)=1$, the same kind of single comparison decides $\operatorname{ord}_n(a^2)>k$. Retain the earlier split $n=2^s hq$ and compute
$$
v=\operatorname{lcm}\bigl(\operatorname{ord}_{2^s}(a^2),\ h/\gcd(h,a^2-1)\bigr).
$$
The odd part of $v$ divides $h$, so $\gcd(v,q)=1$. Choose an odd $B\ge5$ equal to one modulo $v$ and to $(a+a^{-1})/2$ modulo $q$, omitting the second condition when $q=1$. The Chinese remainder theorem with coprime moduli $\operatorname{lcm}(2,v)$ and $q$ gives such a $B<5+2qv$. Put $M=qv$ and $D=M^2(B^2-1)$. Now $4\mid D$, which also rules out negative-norm units. The unit $\alpha=B+\sqrt{B^2-1}$ remains the least positive norm-one unit of the base order.

For its coefficients $Y_t$ the recurrence is $Y_0=0,\ Y_1=1,\ Y_{t+2}=2B Y_{t+1}-Y_t$. It yields $Y_t\equiv t\pmod v$, so $v\mid Y_t$ exactly when $v\mid t$. Modulo $q$ the two evaluations still give $q\mid Y_t$ exactly when $\operatorname{ord}_q(a^2)\mid t$. These statements include modulus one. The first positive index with $M\mid Y_t$ is therefore
$$
\operatorname{lcm}\bigl(v,\operatorname{ord}_q(a^2)\bigr)=\operatorname{ord}_n(a^2).
$$
In particular $M\le n$ because $v$ divides $2^s h$. The regulator at this radicand is exactly $\operatorname{ord}_n(a^2)\beta$. For $0\le k<n$ use $|b-\beta|\le1/(16n)$ and the same index formula. To enforce the companion language's upper index bound even when $M$ is tiny compared with $n$, return $(1,0)$ whenever the computed $i\ge8(4D)^2$. This is sound: both potential cutoffs are then at least $(4D)^2$, which is greater than $R_D$ by the regulator bound. Since the midpoint separation holds independently of index size, such an input necessarily has $\operatorname{ord}_n(a^2)\le k$. Invalid inputs and $k\ge n$ also map to $(1,0)$. All computations have polynomial bit cost, including when $n$ is a pure power of two or $q=v=1$.

**Full order with a supplied multiple.** Suppose the input also supplies a positive binary integer $E$ with $a^E\equiv1\pmod n$. Check this condition by modular powering and reject a failed check. Write $E=2^w H$ with $H$ odd. The element $a^H$ has order $2^e$, where $e=v_2(\operatorname{ord}_n(a))$. At most $w$ repeated squarings find $e$. Replace $v$ by $\operatorname{lcm}(v,2^e)$ in the Chinese remainder construction. This new modulus is still coprime to $q$, and the first index is now $\operatorname{lcm}(\operatorname{ord}_n(a^2),2^e)=\operatorname{ord}_n(a)$. The conductor is at most $n^2$ since $2^e\le n$. This gives a single many-one comparison for the full order in time polynomial in the bit lengths of $n,a,k,E$. On the total prime-modulus language, deterministic primality testing and $E=n-1$ provide the multiple directly. The general exact-order function reduction in the preceding section requires no supplied multiple. [Agrawal, Kayal and Saxena, deterministic primality testing](https://doi.org/10.4007/annals.2004.160.781)

## Source comparison and finite checks

The condition $q\mid Y_j$ is a Lucas sequence *rank of appearance*, a classical object even for composite $q$. Hallgren states the reduction from factoring to Pell's equation, and Lenstra gives the polynomial-time equivalence between a coarse regulator approximation and a power product for the least positive Pell solution. Here the even trace lift, the split according to $p\mid a^2-1$, and the rounding estimate give an explicit deterministic oracle reduction for **exact modular order**. The argument makes no priority claim. [Lucas rank of appearance for integer moduli](https://www.fq.math.ca/Papers1/44-3/quartluca03_2006.pdf#page=2) · [Hallgren, §1](https://doi.org/10.1145/1206035.1206039) · [Lenstra, §6, theorem (b)](https://library.slmath.org/books/Book44/files/01lenstra.pdf#page=12)

The finite fixture checks all 5,021 unit inputs with $2\le n\le128$ against repeated modular multiplication. Exactly 4,082 use one numerical query and 939 use zero. There are 1,076 cases containing both odd components and 1,695 with even modulus. It computes the least norm-one Pell solution independently by continued fractions, compares its first coordinate with the one at the first zero of the modular coefficient recurrence, and repeats the reduction with estimates near both extremes of the permitted error. For each of the 54,066 triples $(n,a,k)$ with $2\le n\le64$, $a$ a unit represented in $[1,n)$ and $0\le k<n$, both guard choices give the correct square-order comparison. The same triples give the correct full-order comparison when supplied with a verified order multiple. There are 10,991 and 18,469 yes answers respectively. A further check with $n=2^{80}$ exercises the fixed rejecting image for an out-of-range target index. The fixture also checks $n=8\cdot3^4\cdot5^3$, $a=7$, negative representatives, and invalid inputs. These are exact rational finite checks. Lean proves the split-evaluation identity for every power, the scalar criterion, and divisibility by the order of the squared base. The eight theorems compiled with warnings as errors and passed fresh kernel replay. The audit found only `propext`, `Classical.choice` and `Quot.sound`. The number-theoretic preprocessing, regulator identification, bit costs and many-one reductions are analytical. [Lean specialization](PellOrderSpecialization.lean) [Verification fixture](../../../verification/modular_order_via_pell.py)
