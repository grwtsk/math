# Boolean degree at the modular-exponentiation cut of order finding

Shor's order-finding circuit prepares an exponent and its modular power, then applies the cyclic Fourier transform to the exponent. On an explicit sequence of composite inputs, a bit of the ordinary binary residue has Boolean degree equal to the entire exponent width or one less. There is a separate approximation obstruction at the same cut. For every order of the form $3\cdot2^k$, a bounded-degree polynomial in the physical displacement makes errors on at least a quarter of the seeds at every sufficiently large exponent width relative to $k$ and the degree in the canonical graph formula for the zero Fourier outcome. This second statement allows any injective binary encoding of the modular powers. It applies also to semiprimes whose order is exponential in their bit length. [Shor, Sections 4–5](https://arxiv.org/abs/quant-ph/9508027) · [Folded projector formula (1)](FlatProjectorEcho.md#pulling-both-sides-back-to-uniform-bits)

## An almost maximal native coordinate

Let $k\ge1$, $r=3\cdot 2^k$, $N=2^r-1$, $a=2$, $t=2r$, and $Q=2^t$. Then $N$ is an odd composite divisible by $7$, and $N^2\le Q<2N^2$. The order of $2$ modulo $N$ is exactly $r$, since $2^r\equiv 1$ and $0<2^j-1<N$ for $0<j<r$. The $r$-bit residue $F(x)=2^x\bmod N$ has its only one at position $x\bmod r$, counting from position zero. This family is uniformly constructible from its bit length. Its order also gives the factors $2^{r/2}-1$ and $2^{r/2}+1$ by the usual gcd step.

Represent an exponent by its $t$ binary coordinates, and write $x=2^k y+u$ with $0\le u<2^k$ and $h=t-k$. The least significant output bit is
$$
 b(x)=[u=0]\,[y\equiv0\pmod3].
$$
Its Boolean degree over $\mathbb F_2$ is **$t$ for odd $k$ and $t-1$ for even $k$**. Indeed, the full multilinear coefficient of the second factor is the parity of its truth-table weight $C_h=\lceil 2^h/3\rceil$. For $h\ge1$ that parity equals $h\bmod2$, as follows from $C_1=1$, $C_2=2$ and $C_{h+2}=C_h+2^h$. For even $h$ the restriction with highest bit zero has full degree $h-1$. The first factor has degree $k$ on disjoint variables, so the degrees add. An invertible affine change of exponent bits, including translation to any fixed center, preserves Boolean degree by substitution in both directions. Whenever this degree exceeds four, interpolation by a quartic at any single center must fail somewhere. [Fixed-center interpolation](QuarticCoordinateProbe.lean)

This exact coordinate can be sparse. A dense, elementary linear readout of the same native register is the parity of all bit positions divisible by three. Its value is $[x\equiv0\pmod3]$, because $3\mid r$. The character estimate below bounds the error of every degree-$d$ approximation to this readout from below by $1/3-2\eta_{t,d}/3$.

## The canonical diagonal for a Fourier outcome

More generally, let $a$ be a unit of exact order $r=3\cdot2^k$ modulo $N$ and let $F(x)$ be any injective binary encoding of the orbit, extended periodically in $x$ with period $r$. Let $b$ be the output width, take $t>k$, and prepare
$$
 2^{-t/2}\sum_{v=0}^{2^t-1}|v\rangle|F(v)\rangle .
$$
The canonical reversible graph chart is $(v,w)\mapsto(v,w\oplus F(v))$, its own inverse. For the **zero outcome of the cyclic Fourier transform**, the projector before the transform is $|+\rangle\langle+|^{\otimes t}=2^{-t}\sum_z X^z$ on the exponent. This identity uses the constant zero-frequency row. Other cyclic Fourier outcomes generally have different phases. Keeping the graph output as clean workspace in the inverse chart gives the folded Boolean sign bit
$$
 B(v,z,\lambda)=\lambda\cdot(F(v)\oplus F(v\oplus z)).
$$
Here $v,z$ are independent uniform $t$-bit strings, $\lambda$ is an independent uniform $b$-bit multiplier, and $\oplus$ means binary XOR. Summing the multiplier enforces equality of the two orbit labels. Consequently the desired probability is $\mathbb E(-1)^B$.

For $d\ge0$, put $s=d+1$, $h=t-k$ and
$$
 \eta_{h,d}=\left(1-\frac{3}{2^{s+1}}\right)^{h/2^s}.
$$
For every Boolean predictor $P$ of degree at most $d$ in $z$ at each fixed $(v,\lambda)$,
$$
 \Pr[P(v,z,\lambda)\ne B(v,z,\lambda)]
 \;\ge\;\frac14-\frac{\eta_{h,d}}2. \tag{1}
$$
The predictor may depend arbitrarily on $v,\lambda$. The proof also permits arbitrary dependence on the low $k$ physical shift bits, imposing the degree bound only on each remaining $h$-bit section. For the original degree-in-$z$ hypothesis, an invertible affine reparameterization of shifts leaves the bound valid. Redundant binary-linear generators spanning the same displacements also preserve it: condition on a uniform kernel coordinate, then substitute a linear section of the physical shift. For fixed degree, $\eta_{h,d}$ decreases exponentially in $h$. More generally $\eta_{h,d}\le\exp(-3h/(2\cdot4^{d+1}))$.

**The three orbit labels.** Fix $v$ and the low $k$ bits of $z$. The low $k$ bits $j$ of $v\oplus z$ are now fixed. Writing $y$ for the remaining high bits of $v\oplus z$, its orbit label is $F(j+2^k c)$ with $c=y\bmod3$. The translation from the high shift bits to $y$ preserves their degree and the uniform measure. The labels $A_0,A_1,A_2$ at these three positions are distinct. Their two differences from $A_0$ are linearly independent over $\mathbb F_2$. Thus for uniform $\lambda$ the triple of bits $\lambda\cdot A_c$ is nonconstant with probability $3/4$. This statement holds even when one label is zero or the three labels are linearly dependent. Every nonconstant triple, up to complement, is the indicator of one class modulo three. The term $\lambda\cdot F(v)$ only adds a constant. Choosing a multiplier that singles out class zero also shows that the exact folded degree in $z$, maximized over the other seeds, is at least $h-1$.

**The character estimate.** Let $\omega=\exp(2\pi i/3)$, $A(y)=\omega^y$ for the integer with binary digits $y_i$, and let $p$ be any degree-$d$ Boolean polynomial on those digits. The iterated Cauchy–Schwarz bound is $|\mathbb E(-1)^p A|\le\|A\|_{U^s}$, where the $2^s$-th power of the norm averages the alternating conjugate product on a uniform binary additive cube. The order-$s$ derivative of the sign of $p$ is one. This is the standard low-degree correlation argument for modular characters. [Viola and Wigderson, Lemma 2.3, Fact 2.7 and Section 2.3](https://theoryofcomputing.org/articles/v004a007/v004a007.pdf#page=10)

The cube average factors across the $h$ independent coordinates since $A(y)=\prod_i\omega^{2^i y_i}$. In one coordinate the cube product is one if any of its $s$ directions is zero. If all are one, the alternating sum of the $2^s$ one-bit entries equals $\pm 2^{s-1}$, with the sign determined by the base bit. After multiplication by $2^i$ this is nonzero modulo three. Averaging the resulting character over the base bit gives $-1/2$. The single-coordinate average is therefore $1-3/2^{s+1}$, and $\|A\|_{U^s}=\eta_{h,d}$. The same bound holds for its conjugate. For each class $c$,
$$
 (-1)^{[y\equiv c\bmod3]}
   =\tfrac13-\tfrac23(\omega^{-c}A(y)+\omega^c\overline{A(y)}).
$$
Its absolute correlation with $(-1)^p$ is at most $1/3+4\eta_{h,d}/3$, giving error at least $1/3-2\eta_{h,d}/3$ for the class or its complement. Averaging over the $3/4$ nonconstant multiplier tables proves (1).

### An exact quarter-error threshold

At fixed degree the error is at least **exactly $1/4$** for all sufficiently large $h$. In fact, if the low $k$ bits are supplied freely, the optimal error is $1/4$. For $d\ge1$ it suffices that
$$
 \eta_{h,d}+2^{-h}\le 2^{-d-1}.
$$
For a nonconstant polynomial $p$ of degree at most $d$, both Boolean values occur on at least a $2^{-d}$ fraction of inputs. To see this, take the variables of a highest-degree monomial. Fixing the other variables preserves the full monomial on that subcube. Its truth-table weight is odd, so both values occur there. Consequently $|\mathbb E(-1)^p|\le1-2^{1-d}$. The character expansion above now bounds its absolute correlation with a singleton class by $(1-2^{1-d}+4\eta_{h,d})/3$. The constant predictor that takes the majority of the three class labels has correlation at least $(1-4\cdot2^{-h})/3$, since every residue class has size at most $2^h/3+2/3$. The displayed condition makes this predictor optimal even with arbitrary dependence on the fixed variables. For $d=0$ the majority predictor is already optimal for $h\ge2$.

Relative to the first label, the four pairs of multiplier differences are equiprobable. One is constant. Each of the other three singles out one of the three classes up to complement. The majority predictor errs on precisely that class. Conditional on the low bits, its average error over the multipliers is therefore $(1/4)\sum_c\Pr[y\equiv c\bmod3]=1/4$. Imposing the degree bound on all of $z$ can only increase the minimum error. Equality for the relaxed model describes a prediction obstruction even on inputs where the modular order is known exactly.

For a concrete quartic instance take $k=9$, $r=1536$, $N=2^{1536}-1$, $t=3072$ and $h=3063$. The native low bit has degree $3072$. The integer inequality $61^{3063}<64^{3031}$ gives $\eta_{3063,4}=(61/64)^{3063/32}<1/64$, hence the sufficient threshold holds. Every quartic predictor therefore misses at least one quarter of this canonical fold's seeds. The modulus and base specify the instance without an exponentially large truth table.

## Exponentially large orders on semiprime inputs

The explicit Mersenne example has order equal to its modulus bit length. There are also odd semiprimes $N$ with $r=2^{\Omega(\log_2 N)}$ to which (1) applies. For $k\ge2$, take the least primes $p\equiv1\pmod{2r}$ and $q\equiv1+r\pmod{2r}$. The two residues are coprime to $2r$, so the least-prime theorem of Linnik gives $p,q\le C(2r)^L$ with absolute constants. They are distinct and both are $1$ modulo $r$. By cyclicity of the prime-field unit groups, choose elements of orders $r$ modulo $p$ and $r/2$ modulo $q$, and combine them by the Chinese remainder theorem into $a$ modulo $N=pq$. Then $a$ has order $r$, and $\gcd(a^{r/2}-1,N)=q$ since $a^{r/2}$ is $-1$ modulo $p$ and $1$ modulo $q$. Moreover $\log_2 N=\Theta(k)$ and at Shor's width $t=\lceil\log_2 N^2\rceil$ we have $h=t-k=\Omega(\log N)$. This is an unconditional existence statement about inputs to the uniform order-finding circuit. The least-prime bound supplies the size of the examples, without a polynomial-time procedure in $k$ to find these particular primes. [Xylouris, *On Linnik's constant*](https://arxiv.org/abs/0906.2749)

The bounds concern the canonical single graph chart and prediction of its individual seed signs. They permit polynomial tests for accepting Fourier frequencies by other methods, different coherent branch descriptions, other circuit cuts and direct arithmetic computation of the scalar. In particular, summing the workspace multiplier first gives the collision probability, which is directly computable from the order. The result alone gives no complexity-class separation.

## Verification

Lean checks the Mersenne power congruence, the exact natural-number residue, its least bit, and the two-step recurrence and parity theorem for the integer count used in the degree argument. All five theorems compiled with warnings as errors and passed fresh transitive kernel replay on Lean 4.34.1. Their axiom audits use only `propext`, `Classical.choice` and `Quot.sound`. The analytical arguments above supply the ANF, Gowers and folded-sign conclusions. [Lean arithmetic lemmas](ModularPowerCoordinates.lean)

The exact fixture compares 49 native coordinate tables by Boolean Möbius inversion, averages 5,036 binary cubes in the third roots of unity, and checks 2,370 polynomial correlations. It also compares 204,800 folded seeds with modular graph evaluations, tests all 560 unordered triples of distinct four-bit labels, and recovers a nontrivial factor in nine semiprime examples. At the full order-finding width for $N=63$, it computes all Walsh coefficients on each of the eight possible high-bit sections. The minimum affine prediction error is exactly $1/4$ even after granting the predictor free dependence on the low shift bit. The section optima use their majority bit, which is itself affine as a function of the single low bit at fixed $v,\lambda$. [Exact fixture](../../../verification/modular_power_coordinates.py)
