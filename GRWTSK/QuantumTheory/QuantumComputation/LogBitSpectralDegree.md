# Exact spectral degree and output precision of subgroup observables

Let $p,q$ be primes with $q\mid p-1$ and $g$ an element of order $q$ in $\mathbb F_p^\times$. For a real observable $R$ on $H=\langle g\rangle$, write $F(e)=R(g^e)$, $e\in\mathbb Z/q$. Let $c_j=q^{-1}\sum_e F(e)\zeta^{-je}$, where $\zeta=\exp(2\pi i/q)$, and put $M=\sum_j|c_j|$. Under the uniform distribution, $v=\operatorname{Var}(F)=\sum_{j\ne0}|c_j|^2$. A uniformly computable bounded observable with $M$ and $1/v$ polynomial in the binary input length suffices for deterministic logarithm recovery. We give two restrictions on exact arithmetic models for such an observable and an example that tests both. [Unlabeled recovery criterion](LogBitUnlabeledObservables.md)

## Degree of one nonzero-frequency coefficient

Suppose $F(e)\in\mathbb Q$ for every $e$ and let $d=[\mathbb Q(c_1):\mathbb Q]$. Then

$$
v\ \le\ \frac{d}{q-1}\left(\sum_{j\ne0}|c_j|\right)^2.
\tag{1}
$$

In fact $d$ is the index in $U=(\mathbb Z/q)^\times$ of the subgroup of powers $a$ such that $R(y^a)=R(y)$ for every $y\in H$. This also gives a way to apply (1) by proving power symmetries directly in the field representation.

The automorphisms $\sigma_a$ of $\mathbb Q(\zeta)$ satisfy $\sigma_a(\zeta)=\zeta^a$ for $a\in U$. These are all the automorphisms since $\Phi_q(X)=1+\cdots+X^{q-1}$ is irreducible over $\mathbb Q$, by Eisenstein applied to $\Phi_q(X+1)$. Rationality gives $\sigma_a(c_1)=c_a$. Thus the nonzero-index coefficients take $d$ distinct conjugate values, each repeated $s=(q-1)/d$ times. In particular every $|c_j|$ with $j\ne0$ is at most $s^{-1}\sum_{k\ne0}|c_k|$. Multiplying this maximum by the same sum bounds the sum of squares, proving (1). [Conrad, *Galois group of cyclotomic fields over Q*](https://math.stanford.edu/~conrad/210BPage/handouts/cyclotomic.pdf)

To identify the stabilizer, $c_a=c_1$ implies that the rational polynomial with coefficients $F(a^{-1}e)-F(e)$ at degrees $e=0,\ldots,q-1$ vanishes at $\zeta^{-1}$. Its degree is at most $q-1$, so it is a constant multiple of $\Phi_q$. Its constant coefficient is zero, hence all coefficients are zero. The reverse implication follows by changing variables in the Fourier sum. This proves the index assertion, including the case of a constant observable.

For a normalized positive definite observable, $c_j\ge0$ and $\sum_j c_j=F(0)=1$, as happens for $R(y)=|A\cap yA|/|A|$ with nonempty $A\subseteq\mathbb F_p^\times$. For the latter example, write the overlap as the sum of cyclic autocorrelations of the indicator of $A$ on each $H$-coset. Their Fourier coefficients are nonnegative squared moduli. Equation (1) now gives $v\le d(1-c_0)^2/(q-1)$. For a general rational observable with $M\le M_0$ and $v\ge v_0$, its single exact coefficient $c_1$ must therefore have degree at least $(q-1)v_0/M_0^2$. The degree can be large even when evaluating the observable at one residue is easy.

## Exact output grids

Suppose $|F|\le1$ and $D F(e)\in\mathbb Z$ for every $e$, with a common positive integer $D$. Let $T=\max(1,DM)$. Sanders's Theorem 1.1 gives a bound $L(T)\le\exp(T^{4+o(1)})$ as $T\to\infty$, uniform over finite abelian groups, for the total absolute weight in a signed integer coset decomposition of an integer-valued function of Fourier algebra norm at most $T$. For bounded $T$ the bound is an absolute constant depending on $T$. Applied on this prime-order group, it implies

$$
 v\ \le\ \min\left(1,\frac{2L(T)}{Dq}\right).
\tag{2}
$$

Indeed, the only subgroup cosets are the whole group and singletons. Thus $D F(e)=b+z_e$ for integers $b,z_e$ with $\sum_e |z_e|\le L(T)$. In particular $F$ equals the same value except at at most $L(T)$ points. For independent uniform $e,e'$, boundedness gives

$$
 v=\tfrac12\mathbb E (F(e)-F(e'))^2\le \mathbb E|F(e)-F(e')|
 \le \tfrac{2}{Dq}\sum_e|z_e|.
$$

This argument uses the finite-abelian-group theorem. Its exponent $4+o(1)$ is sufficient for (2). [Sanders, *Bounds in Cohen's idempotent theorem*, v5, Theorem 1.1](https://arxiv.org/pdf/1610.07092v5#page=2)

For each fixed $0<\epsilon<1/4$, if $DM\le(\log q)^{1/4-\epsilon}$ then $v\le q^{-1+o(1)}$ as $q\to\infty$. Consequently a norm-one positive definite observable whose exact outputs lie on such a grid has negligible variance when $q$ is superpolynomial in the group input length. The denominator bound concerns exact values. An algorithm that outputs successively finer approximations to $R$ has no obligation to preserve its Fourier norm on any one fixed approximation grid. If a grid-valued $F'$ *does* obey (2) and $\|F-F'\|_2\le\eta$ under the uniform measure, orthogonal projection off the constants gives $\sqrt{\operatorname{Var}(F)}\le\sqrt{\operatorname{Var}(F')}+\eta$.

## A computable short progression and a constant-variance limit

For $2\le K\le(q-1)/2$, take the geometric progression $A=\{1,g,\ldots,g^{K-1}\}$ inside $H$ and $R_K(y)=|A\cap yA|/K$. For $0\le e<q$ write $t=\min(e,q-e)$. Counting pairs of indices with the given difference gives

$$
 F_K(e)=\max(0,1-t/K),\quad M=1,\qquad
 \operatorname{Var}(F_K)=\frac{2K^2+1}{3Kq}-\frac{K^2}{q^2}.
\tag{3}
$$

In detail, $F_K(0)=1$ and the nonzero distances $1,\ldots,K-1$ occur twice each. The mean is $K/q$. Summing $1+2\sum_{t=1}^{K-1}(1-t/K)^2$ and dividing by $q$ gives the second moment in (3). Alternatively, the coefficients are $|\sum_{a=0}^{K-1}\zeta^{ja}|^2/(Kq)$, which proves the asserted Fourier norm. Since $(K-1)/K$ occurs only at $e=\pm1$, the power stabilizer is exactly $\{1,-1\}$ and $[\mathbb Q(c_1):\mathbb Q]=(q-1)/2$ for **every** such $K$.

For $K$ polynomial in the input length, evaluation requires only checking $y$ and $y^{-1}$ against the first $K$ powers of $g$, which is deterministic polynomial time. Already $K=2$ has maximal real cyclotomic degree but variance $O(1/q)$. Conversely for $K=(q-1)/2$ the variance tends to $1/12$. Here $K(1-R_K(y))$ gives the exact unsigned circular distance $t$, including at the two zero-overlap targets. Trying $g^t$ and $g^{-t}$ recovers the logarithm. Exact polynomial-time evaluation on all such prime-order inputs is therefore equivalent to polynomial-time logarithm recovery. Even evaluation to every inverse-polynomial additive precision would suffice by the unlabeled recovery criterion and (3). The short-progression algorithm leaves this large-$K$ evaluation open. The ambient *residue* interval gives a different set whose overlaps admit a Euclidean counting algorithm. [Residue intervals](LogBitUnlabeledObservables.md) · [Bounded exponent search](LogBitWindowConstruction.md)

## One-eighth additive error on the half-orbit overlap suffices

Take $K=(q-1)/2$ and odd prime $q$. Suppose a deterministic evaluator, given $(p,q,g,y)$, returns a polynomial-bit-length rational number within $1/8$ of $R_K(y)$ on every $y\in H$. Then one can recover the exact logarithm $x$ of any $h=g^x$ in deterministic polynomial time with at most $32(\lceil\log_2 q\rceil+1)$ **nonadaptive** evaluator calls, provided the evaluator runs in polynomial time. The answers may be coarse dyadics. Only the pointwise error matters, including when many answers tie. Conversely, knowing $x$ gives $R_K(h)$ exactly by (3). Small orders $q<32$, including $q=2$ where this half-orbit definition is unnecessary, are solved by enumeration.

For $q\ge32$, write $\|t\|_{\mathbb T}=\min_{n\in\mathbb Z}|t-n|$. Equation (3) gives $R_K(g^e)=1-(q/K)\|e/q\|_{\mathbb T}$ for every residue. Choose $m=32$ fixed anchors $a_j=\lfloor jq/m+1/2\rfloor\bmod q$ for $0\le j<m$. Every point on the circle is within $1/(2m)+1/(2q)$ of some $a_j/q$. For every $0\le i\le n=\lceil\log_2 q\rceil$ and every anchor, query the original evaluator on

$$
 (p,q,g,\ h^{2^i}g^{-a_j}\bmod p).
$$

All these elements are public computations by modular powering and repeated squaring before seeing any answers. At each level choose any maximizing answer, and let $u_i=a_j/q$ be its anchor in turns. Compare the winning answer with the one for an anchor nearest $t_i=2^ix/q\bmod1$. Two errors of $1/8$ each can decrease the true winning overlap relative to that nearest one by at most $1/4$. Inverting the slope $q/K$ gives

$$
 \|u_i-t_i\|_{\mathbb T}\le E=\frac1{64}+\frac1{2q}+\frac K{4q}
 =\frac9{64}+\frac3{8q}\le\frac{39}{256}<\frac16.
$$

Start at $u_n$ and work backwards. Given a refined angle within $e\le E$ of $t_{i+1}$, one of its two modular halves is within $e/2$ of $t_i$. This half is within $E+e/2<1/4$ of $u_i$. The other half is half a turn away, so choosing the half closest to $u_i$ selects the correct one. Induction gives a final estimate within $E/2^n$ of $x/q$. Multiply by $q$, round to the nearest integer modulo $q$, and verify the result by exponentiation. The reconstruction uses rationals of denominator at most $2^n q$ and polynomial bit time. The earlier phase-lifting argument obtains coarse angles from Fourier coefficients; here the explicit slope supplies them from shifted overlaps. The Fourier norm of the returned approximate values may be arbitrary. This establishes a reduction; constructing the uniform $1/8$ evaluator on all large valid groups remains open. [Earlier modular phase lifting](LogBitSpectralRecovery.md) · [Public group encoding](PrimeOrderLogBit.md)

## Evidence

The degree bound is a cyclotomic orbit count, the grid bound specializes Sanders's theorem, and the example counts differences of a finite progression. These analytic deductions do not assert prior-art priority. The finite fixture used exact polynomial remainders modulo $\Phi_q$ to distinguish conjugates, enumerated all 2,212 nonempty subsets for orders 3, 5, 7 and 11, and independently checked overlap counts and variances for 167 progression lengths through order 53. For the one-eighth reduction it exhausted every possible winning-anchor history (merging equal refined angles) for 270 exponents in four small prime groups and five exponents at 61-bit order. It also verified the nonadaptive queries on all 270 small-group elements against four fixed dyadic response tables with pointwise error at most $1/8$. Lean elaboration, fresh kernel checking and transitive axiom auditing for the statements here are `NOT_RUN`. Independent human review is unrecorded. [Verification fixture](../../../verification/log_bit_spectral_degree.py)
