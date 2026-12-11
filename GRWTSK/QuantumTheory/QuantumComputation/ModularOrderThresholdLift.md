# Full modular order from one comparison in a rank-three order

Authors — grwtsk contributors

Given any binary $n\ge2$, a unit $a\bmod n$ and an integer $0\le k<n$, one can construct in deterministic polynomial time a unital rank-three order $\mathcal R$ in $\mathbb Q\times K$ for a real quadratic field $K$, and an **integer** $t$, such that

$$
 \operatorname{ord}_n(a)>k \quad\Longleftrightarrow\quad R(\mathcal R)>t,
 \qquad |R(\mathcal R)-t|>15/16.
$$

Here $R(\mathcal R)$ is the least positive logarithm of the absolute value of a unit in the larger real embedding of $K$. The logarithms in the three embeddings have the form $(0,x,-x)$, so this definition specifies the regulator normalization. The input to the target comparison can consist of the explicit multiplication table below and its designated embedding. The source needs neither an order multiple nor a factorization, including for even $n$ and repeated prime factors. This is a one-bit reduction to an order in a **product algebra**. Hallgren's quadratic-order regulator algorithm applies to a different input type. [Ordinary quadratic regulator reductions](ModularOrderViaPell.md) · [Hallgren, Theorem 2](https://www.cse.psu.edu/~sjh26/pell.pdf#page=12)

## A residue map and a second modulus for the sign

Take $h=2n+1$ and $M=nh$. Compute $A\bmod M$ by $A\equiv a\bmod n$, $A\equiv1\bmod h$. For example $1+h((a-1)\bmod n)$ has these residues. Compute $A^{-1}\bmod M$ by Euclid. Let $b_0$ be the least nonnegative representative of $A+A^{-1}\bmod M$. If $b_0$ is odd, add $M$: this case requires odd $M$, since a unit and its inverse are both odd modulo even $M$. Divide this even representative by two and add $81M$ to get $B$. Thus $2B\equiv A+A^{-1}\bmod M$, $B\equiv1\bmod h$ and $B\ge81$. Put

$$
 d=B^2-1,\quad O=\mathbb Z[\sqrt d],\quad \alpha=B+\sqrt d,\quad
 C=A-B,\quad \pi(x+y\sqrt d)=x+Cy\bmod M.
$$

We have $(B-1)^2<d<B^2$, so $K=\mathbb Q(\sqrt d)$ is real quadratic. Since $C^2-d=A^2-2BA+1\equiv0\bmod M$, $\pi$ is a surjective ring map and $\pi(\alpha)=A$. The integers $2$, $C$ and the discriminant may be nonunits modulo $M$.

The units of $O$ are exactly $\{\pm\alpha^j:j\in\mathbb Z\}$. If $B$ is odd then $d\equiv0\bmod4$, and a solution of $x^2-dy^2=-1$ would give $x^2\equiv3\bmod4$. If $B$ is even then $d\equiv3\bmod4$, and it would give $x^2+y^2\equiv3\bmod4$. Both are impossible. A norm-one unit $u>1$ in the designated embedding has conjugate $u^{-1}>0$. Its radical coefficient $y=(u-u^{-1})/(2\sqrt d)$ is a positive integer and $u=\sqrt{1+dy^2}+y\sqrt d$ increases with $y$. The case $y=1$ gives $\alpha$. Dividing any positive unit by a suitable power of $\alpha$ leaves one in $[1,\alpha)$, which must be one.

Define $\mathcal R=\{(z,u)\in\mathbb Z\times O:z\equiv\pi(u)\bmod M\}$. This subring has index $M$. Its integral basis consists of $e=(1,1)$, $v=(M,0)$ and $w=(C,\sqrt d)$. Indeed $(z,x+y\sqrt d)=xe+yw+((z-x-Cy)/M)v$. The identity is $e$, and the remaining products are

$$
 v^2=Mv,\qquad vw=Cv,\qquad w^2=de+((C^2-d)/M)v .
$$

The table uses $O(\log n)$-bit integers. In the distinguished embedding $v$ maps to zero and $w$ maps to $+\sqrt d$.

Any unit of $\mathcal R$ is an ambient unit $(z,s\alpha^j)$ with $z,s\in\{1,-1\}$. Conversely, if an ambient unit satisfies the residue equality, its inverse satisfies it as well. Modulo $h$ that equality forces $z=s$, since $A\equiv1\bmod h$ and $h>2$. Modulo $n$ it then requires $a^j=1$. It follows for $r=\operatorname{ord}_n(a)$ that

$$
 \mathcal R^\times=\{\pm(1,\alpha^{jr}): j\in\mathbb Z\},\qquad
 R(\mathcal R)=r\log\alpha .
$$

The extra rational coordinate imposes a unit residue with a single global sign. In the quadratic order alone the corresponding positive units satisfying $\pi(u)=1$ form a ray-unit subgroup, with both real signs required positive. The guarded product realizes the same positive logarithmic period using the ordinary full unit group of $\mathcal R$. Congruence unit groups also occur in the classical exact sequences for ray classes of nonmaximal orders. [Kopp and Lagarias, §6, especially Corollary 6.7](https://msp.org/ent/2025/4-1/ent-v4-n1-p01-s.pdf#page=44)

## Computing the integer cutoff

Set $\beta=\ln(B+\sqrt{B^2-1})>4$ and compute a rational $b$ with $|b-\beta|\le1/(16n)$. Use $t=\lfloor(k+1/2)b\rfloor$. The change from approximating the logarithm before flooring has magnitude less than $1/16$ on the scaled midpoint. For $r\ge k+1$ the gap $r\beta-t$ is at least $\beta/2-1/16$. For $r\le k$ the gap $t-r\beta$ exceeds $\beta/2-1-1/16>15/16$. Either case tolerates a numerical regulator error of $1/8$. The cutoff itself uses the floor of a specific computed rational, so a logarithm close to an integer causes no ambiguity.

Square roots can be enclosed on a dyadic grid by integer square root. For the logarithm, scale its argument into $[1,2]$, use the series $\ln x=2\sum_{j\ge0}z^{2j+1}/(2j+1)$ for $z=(x-1)/(x+1)$ and bound its positive tail geometrically using $|z|\le1/3$. The scaling correction uses the same series for $\ln2$. The needed precision is $O(\log n)$ bits, and all steps have polynomial bit cost. Invalid source inputs and $k\ge n$ in the nonnegative-threshold language can map to the fixed no instance arising from $(2,1,1)$. A single numerical estimate of this rank-three regulator also recovers $r$ by rounding after division by $b$: if $|y-r\beta|\le1/8$, then $|y/b-r|\le(1/8+r|b-\beta|)/b<1/2$.

## What the classical sources decide

The threshold condition $\operatorname{ord}_n(a)>k$ and exact order are deterministic polynomial-time Turing equivalent by binary search in $[1,n]$. Both signs of the threshold have polynomial-size verifiable certificates: a no instance with valid unit has a positive $j\le k$ with $a^j=1$, and an exact order $r$ is certified by its prime factorization, $a^r=1$, and $a^{r/p}\ne1$ for every distinct $p\mid r$. Primality of the listed factors can be checked deterministically. If a positive **factored** exponent multiple is supplied and passes the modular power test, repeatedly divide out a prime whenever the reduced exponent still annihilates $a$. This yields the exact order. When $r$ is smooth with primes bounded by a given $B_0=\mathrm{poly}(\log n)$, use the completely factored trial exponent $\prod_{p\le B_0}p^{\lfloor\log_p n\rfloor}$ and check it before stripping factors. A different source restriction is a small threshold $k$: baby steps $a^i$ and giant steps $a^{j\lceil\sqrt k\rceil}$ test for the existence of any exponent in $[1,k]$ in $O(\sqrt{k+1}\,\mathrm{poly}(\log n+\log(k+2)))$ deterministic bit operations using sorting. None of these tests assumes that finding a unit with large order provides the order of the *given* base. [Agrawal, Kayal and Saxena](https://doi.org/10.4007/annals.2004.160.781) · [Sutherland, *Order Computations in Generic Groups*](https://math.mit.edu/~drew/sutherland-phd.pdf)

With a general factoring oracle one can factor $n$, calculate $\varphi(n)$, and factor that exponent to compute the exact order deterministically. Factoring has a randomized polynomial-time reduction in the other direction. Ekerå proves that the exact order of a single **uniform random unit**, with probabilistic classical postprocessing, suffices for complete factorization with high probability. The one-oracle-call count in that result is for a numerical order of the randomly chosen unit. Shor gives a quantum polynomial-time order algorithm on unrestricted units. The reductions here give neither a deterministic classical polynomial-time algorithm for all orders nor a deterministic-versus-quantum separation. [Long, *Random Equivalence of Factorization and Computation of Orders*](https://www.lix.polytechnique.fr/Labo/Francois.Morain/Introuvables/long-orders.pdf) · [Ekerå, Theorem 1](https://arxiv.org/abs/2007.10044) · [Shor, §§5–6](https://arxiv.org/abs/quant-ph/9508027)

## Why an ordinary quadratic comparison is a separate question

Write $s=\operatorname{ord}_n(a^2)$. If the parity of $r$ is supplied or certified, an ordinary quadratic-regulator threshold for $s$ suffices: query at $k$ for odd $r$, and at $\lfloor k/2\rfloor$ for even $r$. For example a public Jacobi symbol $-1$ on any known odd divisor of $n$ forces $r$ even by multiplicativity. If a square root $b^2=a\bmod n$ is supplied, apply the square-order threshold directly to $b$. [Existing one-bit square-order construction](ModularOrderViaPell.md#a-single-decision-bit-for-an-order-threshold)

In contrast, on $n=pq$ for distinct primes $p,q\equiv3\bmod4$, the subgroup of squares in each prime field has odd order. Hence $r$ is odd precisely for quadratic residues modulo both primes. On a Jacobi-$+1$ input exactly one of $a,-a$ is such a residue, yet they have the same square. Their full orders are $s$ and $2s$ in some order. This rules out deducing the missing parity from $(n,a^2)$ alone. The full input includes $a$, and the quadratic residuosity assumption is an unproved computational assumption. [Goldwasser and Micali, *Probabilistic encryption*](https://doi.org/10.1016/0022-0000(84)90070-9)

On a promised safe Blum semiprime, one fixed order threshold already decides this residuosity bit. Suppose $p=2u+1$ and $q=2v+1$ are distinct primes, with $u,v$ odd primes, and the unit $a$ has Jacobi symbol $+1$. If $g=\gcd(a^2-1,n)=1$, neither field component is $1$ or $-1$. Its order is therefore $u$ or $2u$ modulo $p$, and $v$ or $2v$ modulo $q$. The two Legendre symbols agree. Thus $r=uv$ when $a$ is a quadratic residue and $r=2uv$ otherwise. Since $uv<n/4$ and $2uv/n=(1-1/p)(1-1/q)/2\ge18/49>1/3$, the latter case is exactly $r>\lfloor n/3\rfloor$. A proper $g>1$ reveals a factor and permits direct Euler tests in both fields. If $g=n$, both components are signs and their matching Legendre symbols force $a=1$ or $-1\bmod n$, immediately decidable. These exceptional cases can map to fixed yes/no instances. The result is a deterministic one-query reduction from *nonresiduosity on this promised subclass*, with no assertion of its classical hardness.

There is a local obstruction even to replacing the usual trace lift with an arbitrary determinant-one matrix over the **same** prime field. For $p\ge5$, an element of $\mathrm{SL}_2(\mathbb F_p)$ with distinct eigenvalues has eigenvalues $\lambda,\lambda^{-1}$. Its projective order is the order of $\lambda^2$. In the split case it divides $(p-1)/2$; in the nonsplit case Frobenius interchanges the eigenvalues and it divides $(p+1)/2$. For a repeated eigenvalue the projective order is one or $p$, by the Jordan form in characteristic $p$. None equals $p-1$, the order of a primitive root. This argument applies specifically to this projective target with unchanged residue characteristic. A full-order many-one reduction to a single **ordinary quadratic-order** regulator threshold for arbitrary moduli and bases without a supplied multiple is not established here.

## Verification

Lean constructs the two quadratic algebra specializations and their subring in the product. The integral-sign guard and the exact signed membership criterion for every nonnegative power require no coprimality of the discriminant and the modulus. All eight public declarations elaborated with warnings as errors under Lean 4.34.1. Module-local and fresh kernel replay with dependencies passed. Transitive axiom inspection reported only `propext`, `Classical.choice` and `Quot.sound`. The source SHA-256 is `fe447d6b3f81ccc3b27c7ac975cd730b12d7469f2edbfa91d3e8282d5f15f48b`. The regulator identification in characteristic zero, the CRT construction, the bit costs and the same-prime obstruction above are analytical. [Lean declarations](ModularOrderThresholdLift.lean)

The finite fixture checks all 1,259 unit inputs with $2\le n\le64$, all 54,066 valid thresholds in that range, and all sign combinations through twice each true order. It multiplies in the emitted integral basis, independently checks powers in the quadratic algebra, tests invalid inputs and verifies large instances at $2^{128}$ and $3^{50}$ by their known order formulas. Ten safe semiprimes give 2,968 nondegenerate Jacobi-$+1$ comparisons and 548 exceptional gcd cases. [Verification fixture](../../../verification/modular_order_threshold_lift.py)
