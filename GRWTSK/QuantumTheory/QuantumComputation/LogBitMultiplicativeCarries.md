# Recovering a prime-order logarithm from a multiplicative carry

Let $H=\langle g\rangle\subset\mathbb F_p^*$ have odd prime order $q$. Given a residue $h=g^x$, an efficiently computable integer carry on the **public field residues** suffices to recover $x$ deterministically if its associated subgroup character is nontrivial. Constant-precision phases with uniformly small multiplicative defect also suffice. This gives a different target for constructing a public logarithm coordinate and tests that distinguish a useful carry from a plausible arithmetic proxy. [Explicit subgroup encoding](PrimeOrderLogBit.md)

## Computing an exact coordinate by binary powering

An integer carry $c\colon H^2\to\mathbb Z$ satisfies
$$
 c(y,z)+c(yz,t)=c(z,t)+c(y,zt).
$$
We may normalize $c(1,t)=c(y,1)=0$ by subtracting $c(1,1)$, since the identity row and the identity column in this equation have that constant value. Write $a(y)=q^{-1}\sum_t c(y,t)$. Averaging the equation in $t$ gives
$$
 c(y,z)=a(y)+a(z)-a(yz).
$$
In particular $\lambda(y)=q a(y)\bmod q$ is a homomorphism $H\to\mathbb F_q$. Subtracting an integer constant from $c$ leaves $\lambda$ unchanged. The average only appears in the proof. The algorithm multiplies pairs by
$$
 (y,m)(z,n)=(yz,m+n+c(y,z)).
$$
The cocycle identity supplies associativity. With the normalized carry, $(1,0)$ is the identity. The integer coordinate of $(y,0)^q$ is $\sum_{i=0}^{q-1}c(y^i,y)=q a(y)$ by telescoping. Binary powering therefore evaluates $\lambda$ with $O(\log q)$ public group products and carry evaluations. If $|c|\le C$, a power of exponent $j$ has coordinate of size at most $jC$. The intermediate integers use $O(\log q+\log(2+C))$ bits.

Compute $\lambda(g)$ once. If it is nonzero, the answer is $x=\lambda(h)/\lambda(g)\pmod q$ and modular powering verifies it. A polynomial list of public carry candidates suffices if one meets the hypotheses and each has a polynomial evaluation cost and output bit bound. Trying a candidate only requires its lifted powering algorithm and checking the proposed answer. Conversely, given the logarithm, the ordinary wrap of the canonical exponents $c(y,z)=[\log_g y+\log_g z\ge q]$ has $\lambda(g)=1$. A uniform successful exact-carry constructor on every such explicit group would therefore solve the original deterministic search problem.

## Correcting constant-precision phases

Suppose the public algorithm returns dyadic turns $\theta(y)\in[0,1)$ and there is an $\eta<1/4$ such that
$$
 \|\theta(y)+\theta(z)-\theta(yz)\|_{\mathbb R/\mathbb Z}\le\eta
 \qquad(y,z\in H).
$$
Round the displayed sum of the three real representatives to its nearest integer $c(y,z)$. Its associativity defect is an integer of absolute value at most $4\eta$, since all four unrounded terms cancel. Thus $c$ is an exact integer carry. Averaging the unrounded expression in $z$ gives $\theta(y)$, so $|a(y)-\theta(y)|\le\eta$ before normalization. If some $\theta(y)$ lies farther than $\eta$ turns from zero modulo one, the corrected character $\exp(2\pi i a(y))$ is nontrivial. The algorithm tests nontriviality directly with $\lambda(g)$. Its phase oracle needs only fixed precision when the defect and nontriviality conditions hold with fixed slack.

One way to obtain such a phase, conditional on an existing constructor, starts with a public $R$ as in the variance and Fourier-norm criterion. Write $A(s)=R(g^s)$, $\sum_j|\widehat A(j)|\le M$, and $\operatorname{Var}A\ge v$. The deterministic frequency list and direct coefficient estimates give a nonzero $k$ with $|\widehat A(k)|\ge v/(2M)=b$. Indeed a coefficient of size at least $v/M$ exists and every listed candidate can be estimated to accuracy $v/(8M)$. Use the fixed frequency $k$ for every target. For $y=g^e$ the following coefficient carries its phase:
$$
 T_y=\mathbb E_s R(yg^s)\,\exp(-2\pi i ks/q)
     =\exp(2\pi i ke/q)\widehat A(k).
$$
A deterministic $\delta$-biased list of exponents approximates every $T_y$ to error $M\delta$ because translation and modulation preserve the cyclic Fourier norm. Choose $\delta\le b/(1024M)$ and approximate the readouts and twiddles to yield total error at most $b/128$. Dividing by the estimate of $T_1$ gives complex error at most $2/127$ from the desired unit phase. Choose a closest $256$th root, allowing a further $1/512$ absolute error in its distance score by fixed-precision arithmetic. The resulting dyadic turn differs from $ke/q$ by less than $1/64$ turn. Its multiplicative defect is at most $3/64$, and one of the exact phases lies at least $1/3$ turn from zero because $k\ne0$ and $q\ge3$. All costs are polynomial in $\log p,M,1/v$ with the stated evaluator. One frequency search thus serves a whole public group. The missing construction is an observable with the required variance and norm, or a phase or carry with the required nontriviality on every input group. [Deterministic listing and precision bounds](LogBitUnlabeledObservables.md) · [Akavia, *Deterministic Sparse Fourier Approximation*](https://people.csail.mit.edu/akavia/akaviaCOLT10.pdf)

## Ordinary arithmetic carries

**The next base-$p$ digit of the product.** Lift canonical representatives to $(\mathbb Z/p^2)^*$. Write $xy=r+pt$ with $0<r<p$. The discrepancy between the product of the lifts and the lift of $r$ is $1+p\kappa$, with $\kappa=t/r\pmod p$. It gives an exact carry with values in the additive group $\mathbb F_p$. Indeed the Fermat quotient $Q(x)=(x^{p-1}-1)/p\bmod p$ obeys $Q(xy)=Q(x)+Q(y)$ and $Q(r+pt)=Q(r)-t/r$ by the binomial theorem. Consequently $\kappa=Q(r)-Q(x)-Q(y)$, and replacing the lift of $x$ by $x(1+pQ(x))$ makes it multiplicative. Reading the representative of $\kappa$ as an integer can destroy associativity. For $p=11$, $g=3$, $q=5$ and $(x,y,z)=(3,9,5)$ the two integer sums are 15 and 4.

More generally, for a central extension of a cyclic group of order $q$ with kernel $K$, a lift's $q$th power defines a homomorphism to $K/qK$. Indeed the extension is generated by a lift of $g$ and its central kernel, hence abelian. Changing a lift adds a $q$th power from $K$. For lifts modulo $p^j$ the kernel is a $p$-group and $q\ne p$, so the obstruction vanishes at every finite level. An exact character into a group of order coprime to $q$ is also trivial on $H$. This includes a fixed-argument bilinear Hilbert symbol whenever its value group has such order and the symbol descends multiplicatively to $H$.

**Testing whether multiplication overflows.** The symmetric bit $d(y,z)=[[y]_p[z]_p\ge p]$ is one except when some factor is smaller than $\sqrt p$. Put $B_H=\max_{s\ne0}|\mathbb E_H\exp(2\pi i s y/p)|$ and $L_p=4+\log(2p)$. A canonical interval has normalized additive Fourier norm at most $L_p$, so $\Pr[d\ne1]\le2(\lceil\sqrt p\rceil/p+L_p B_H)$. For each fixed $\delta>0$, $B_H\le p^{-\gamma(\delta)}$ when $q\ge p^\delta$, with a positive $\gamma(\delta)$. [Bourgain and Konyagin, Theorem 2.1](https://www.numdam.org/item/10.1016/S1631-073X%2803%2900281-4.pdf#page=5)

Every nontrivial integer carry differs from **every** constant integer $j$ on at least $(q^2-1)/4$ ordered pairs. To see this, the reals $a(y)-j$ form a set $S$ of $q$ distinct numbers since their fractional parts form the complete $q$-grid. Equality $c(y,z)=j$ requires $(a(y)-j)+(a(z)-j)\in S$. For the $i$th smallest of the $n_+$ positive numbers, at most $n_+-i$ positive addends yield an element of $S$. This gives at least $n_+(n_++1)/2$ failures, and likewise for the negatives. Since $n_++n_-\ge q-1$, the sum is at least $(q^2-1)/4$. Centered exponent representatives attain equality for $j=0$. Thus the ordinary overflow bit disagrees with any useful integer carry on at least $1/4-o(1)$ of pairs on polynomial-size subgroups $q\ge p^\delta$. For the related problem with digits modulo $q^2$, Alon proves the sharp minimum. [Alon, *Minimizing the number of carries in addition*](https://arxiv.org/abs/1209.1131)

**A wrap test on the ordered residues.** Try $d(y,z)=[[yz]_p<[y]_p]$, directly imitating exponent wrap. Its cocycle identity fails on a fraction
$$
 \frac{p^2-1}{2p^2}+O\big(L_p^2(B_H+1/q)\big)
$$
of independent uniform $x,y,z\in H$. Write $J(s,t)=[[s]_p<[t]_p]$. The two bits to compare are $U=J(xy,x)+J(xyz,xy)-J(xyz,x)$ and $V=J(yz,y)$. For any three ordered values transitivity makes $U$ a bit, even in ties. Treating the five coordinates $(x,y,xy,yz,xyz)$ as independent uniform field elements would give independent $U,V$, each of mean $(p-1)/(2p)$, and the displayed main term for disagreement. In the actual tuple, every nonzero additive frequency has bias at most $B_H+1/q$. For a phase $a x+b y+c xy+d yz+f xyz$ with $(d,f)\ne(0,0)$, average over $z$ with slope $y(d+fx)$, which vanishes for at most one $x$. When $d=f=0$, average over $y$ with slope $b+cx$, or use the remaining nonzero $x$ frequency directly. The XOR indicator $U+V-2UV$ has additive Fourier norm $O(L_p^2)$ because $\|J\|_A\le2L_p$. This proves the error estimate. Similarly $J(xy,x)$ and $J(xy,y)$ disagree on $(p^2-1)/(3p^2)+O(L_p^2(B_H+1/q))$ of pairs. For independent field coordinates, condition on $xy$ and sum the two possible strict/non-strict orderings. Any integer cocycle is symmetric by the row identity, so this bit is at distance at least $1/6-o(1)$ from every integer cocycle when $q\ge p^\delta$. [Comparator Fourier coefficients and interval norms](LogBitResidueWindows.md)

## An obstruction for approximating any nontrivial carry

Let $c$ be any integer carry with nonzero coordinate. Suppose $d$ is a public candidate with $|d|\le C$ for a fixed $C$. Use *mean absolute error* on independent uniform $y,z\in H$:
$$
 \epsilon=\mathbb E_{y,z}|d(y,z)-c(y,z)|.
$$
For bit-valued $d,c$ this is exactly disagreement probability. Each slice $d_z(y)=d(y,z)$ may use completely different parameters. If it extends to a function on $\mathbb F_p$ of normalized additive Fourier norm $B_z$, put $B=\mathbb E_z B_z$. Let
$$
 \beta=\min\{\sqrt p/q,\sqrt{1/q+B_H}\}.
$$
For each integer $m\ge1$ we have
$$
 1-2\pi\epsilon
 \;\le\; \frac{(2\pi C)^{m+1}}{(m+1)!}
         + \beta(1+2\pi B)^m.                                      \tag{1}
$$

In fact $b(y)=\mathbb E_z d(y,z)$ has a field extension of Fourier norm at most $B$. Let $\chi(y)=\exp(2\pi i a(y))$. The mean absolute error controls $\mathbb E_y|b(y)-a(y)|$, and the circle exponential is $2\pi$-Lipschitz. Thus $|\mathbb E_H\overline\chi(y)\exp(2\pi i b(y))|\ge1-2\pi\epsilon$. On $H$ the degree-$m$ Taylor polynomial for this exponential has uniform error at most the first bound on the right of (1), by the integral remainder along the real axis. Its additive Fourier norm is at most $\sum_{j=0}^m (2\pi B)^j/j!\le(1+2\pi B)^m$. Every nonconstant additive field mode has twisted mean at most $\beta$ against $\overline\chi$, by Gauss completion and the finite ratio identity; the constant mode vanishes by orthogonality. This proves (1). A common invertible powering $y\mapsto y^u$ is also allowed in every slice by reindexing $H$, which turns $\chi$ into another nontrivial character. [Twisted estimates and their hypotheses](LogBitResidueWindows.md)

For every fixed $\delta>0$, along $q\ge p^\delta$ one has $\beta\le O(p^{-\kappa(\delta)})$ for some $\kappa(\delta)>0$. If $B$ grows polynomially in $\log p$ and $C$ is fixed, first take $p\to\infty$ in (1) for fixed $m$, then $m\to\infty$. The limiting inferior error is at least $1/(2\pi)>1/8$. Equivalently, error at most $1/8$ already forces $B\ge p^{\Omega_\delta(1)}$ for fixed $C$, by taking a sufficiently large fixed $m=m(C)$. A bit candidate with polynomially many thresholds on the same affine residue in each slice therefore fails to approximate any nontrivial bit carry to one-eighth error. The thresholds, affine coefficients and postprocessing of their answers can all depend on $z,p,q,g$. An arbitrary polynomial-time circuit on all bits need not have low additive Fourier norm.

In fact the asymptotic lower bound on mean absolute error improves to **one quarter**. Fix an integer $t\ne0$. For $q>|t|$ the character $\chi^t$ is still nontrivial, and Taylor expansion with $2\pi |t|$ in place of $2\pi$ shows that $\mathbb E_y\exp(2\pi i t(b(y)-a(y)))\to0$ under the same hypotheses. Thus the fractional part of the row error tends to the uniform circle distribution. Explicitly, the distance-to-integer function has absolutely convergent Fourier series $1/4-(2/\pi^2)\sum_{t\ge1\text{ odd}}\cos(2\pi t x)/t^2$. Apply the finite-harmonic limit and then bound the remaining series by its absolute tail. We obtain $\liminf\epsilon\ge\lim\mathbb E_y\|b(y)-a(y)\|_{\mathbb R/\mathbb Z}=1/4$.

For $q\ge p^{1/2+\delta}$ a related conclusion allows rational features. Suppose $|d|\le1$, and each slice reads rational functions of a common $Y=y^u$, followed by a field-tuple function of modulus at most one and additive Fourier norm $B_z$. The sum of rational degrees in a slice is at most $D$, with arbitrary bounded values at poles. For $1\le j\le m$ and $jD<p$,
$$
 |\mathbb E_H\overline\chi\, b^j|
 \le \frac{jD}{q}+B^j\frac{2(jD+1)\sqrt p+jD+1}{q}.
$$
Indeed expand $b^j$ by drawing independent slices $z_1,\ldots,z_j$, remove their at most $jD$ poles, and expand the product readout with Fourier norm at most $\prod_i B_{z_i}$. A constant combined phase integrates to zero on the full subgroup and loses at most $jD/q$ under pole removal. For a nonconstant combined rational phase of degree at most $jD<p$, the mixed Weil bound applies to each complete multiplicative twist after extending $\chi$ to the field. The removed points and completion give the displayed constant. Averaging multiplies the mean norms. Substitution into the same Taylor proof for each fixed nonzero harmonic gives the same limiting inferior $1/4$ when both $D$ and $B$ grow at most polynomially in $\log p$. This includes threshold comparisons after inversion or a Möbius transform whose parameters depend on the other factor. [Mixed-sum bound, Mérai, Shparlinski and Winterhof, Lemma 3.1](https://arxiv.org/pdf/2211.08452v1#page=8) · [Degree, pole and completion calculation](LogBitResidueWindows.md)

## Classification and sharp slice bound for binary carries

A normalized nontrivial **bit-valued** integer carry is completely determined by $\lambda(g)$. Indeed $0\le a(y)\le1$, and for $y\ne1$ its fractional part $[\lambda(y)]_q/q$ lies strictly between zero and one. At the identity, normalization gives $a(1)=0$. Hence $c(y,z)=[[\lambda(y)]_q+[\lambda(z)]_q\ge q]$ exactly. In the trivial-coordinate case each row mean is zero or one and every row contains a zero at the identity, so the whole table is zero. An unnormalized bit carry with $c(1,1)=1$ reduces to this case by complementing both the carry and the candidate.

For a given $z$, the true bit is an interval on the cyclic exponent in the $\lambda$ coordinate, of mean $t_z=[\lambda(z)]_q/q$. Its cyclic Fourier norm is at most $L_q=4+\log(2q)$. Against a candidate slice of mean $m_z$ and field norm $B_z$, each nonconstant cyclic character has correlation at most $\beta B_z$. Therefore
$$
 |\mathbb E_y c(y,z)d(y,z)-t_zm_z|\le L_q\beta B_z.
$$
For a bit candidate, mismatch has mean at least $t_z+(1-2t_z)m_z-2L_q\beta B_z\ge\min(t_z,1-t_z)-2L_q\beta B_z$. Averaging over $z$ gives the sharper finite bound
$$
 \Pr[c\ne d]\ge\frac{q^2-1}{4q^2}-2L_q\beta B.
$$
For complemented carries one can use $1+B$ in the bound, or note that subtracting a constant has no effect on the nonconstant correlations. Each slice can even use a **different** nonzero public power $u_z$ before its affine statistics because reindexing merely permutes the multiplicative characters in that slice. For rational features the per-mode bound becomes $D/q+B_z(2(D+1)\sqrt p+D+1)/q$ by the same completion argument. The $1/4$ threshold is asymptotically sharp when preprocessing is unrestricted in $z$. The majority bit $[t_z>1/2]$ depends on $z$ alone, has slice norm at most one, and achieves exactly $(q^2-1)/(4q^2)$ error. Constructing that majority bit from the public residue is itself an exponent predicate.

## Verification

Lean 4.34.1 checked the finite-group row identity and the telescoping identity at every exponent with warnings as errors against Mathlib revision `d13f23b723b8a846827a245b89c10fc7d3f11612`. Kernel replay passed. Both theorems use `propext`, `Classical.choice` and `Quot.sound` transitively. The deterministic reductions and asymptotic character-sum arguments above are mathematical derivations. The executable separately checks small prime-order groups, noisy dyadic characters, coboundary changes, all target logs, Fermat quotient lifts, carry counts and the independent-field comparator formulas. It also enumerates all 65,552 normalized binary tables at orders three and five and checks that the exact carries are precisely the stated wraps. Run `python3 verification/log_bit_multiplicative_carries.py`. [Lean source](LogBitMultiplicativeCarries.lean) · [Finite verifier](../../../verification/log_bit_multiplicative_carries.py)
