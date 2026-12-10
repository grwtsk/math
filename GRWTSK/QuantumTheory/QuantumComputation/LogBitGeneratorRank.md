# Generator dependence and short prime ratios for discrete logarithms

Let $p,q$ be primes with $q\mid p-1$, $H$ the subgroup of order $q$ in $\mathbb F_p^\times$, and $g$ any generator of $H$. The target $h=g^e$ has a unique exponent $0\le e<q$. We study the sign $(-1)^e$ on the ordinary binary residue encoding. The two results below quantify which information a classical predictor needs. A dense set of targets has a recognizable arithmetic representation, while a short fixed list of target features cannot supply a uniformly correlated response for every generator. [Group encoding and validation](PrimeOrderLogBit.md) · [Weak predictor criterion](LogBitSpectralRecovery.md)

## A rank bound across generators

Assume $q$ is odd, fix any reference generator $g_0$, and put $U=\mathbb F_q^\times$, $n=q-1$, $m=n/2$, and $H_m=\sum_{j=1}^m 1/j$. For any real response $A(g,h)\in[-1,1]$, define

$$
D_{r,z}=A(g_0^r,g_0^z)\quad(r,z\in U),\qquad
c_r=\frac1q\sum_{e=0}^{q-1}(-1)^e A(g_0^r,g_0^{re}).
$$

The matrix omits the identity target. The correlation includes it. Let $R=\operatorname{rank}_{\mathbb R}D$. For $\gamma>1/q$,

$$
\frac{\#\{r:|c_r|\ge\gamma\}}{q-1}
\le \frac{4qH_m^2 R}{(q\gamma-1)^2}.
\tag{1}
$$

In particular, absolute correlation at least $\gamma$ for **every** generator requires $R\ge(q\gamma-1)^2/(4qH_m^2)$. This allows arbitrary algorithmic power and generator-dependent response signs. Changing $g_0$ only permutes the rows and columns.

**Character estimate.** Write $s(t)=(-1)^{[t]_q}$, where $[t]_q$ is the representative in $\{1,\ldots,q-1\}$ for $t\in U$. The truth matrix $S_{r,z}=s(z/r)$ acts diagonally on the multiplicative characters of $U$. Indeed, evaluating it on the vector $z\mapsto\chi(z)$ gives the vector $r\mapsto\chi(r)\sum_{t\in U}s(t)\chi(t)$. These characters form an orthogonal basis. The trivial eigenvalue is zero. For a nontrivial character the complete character sum vanishes, so its eigenvalue is $2\chi(2)\sum_{j=1}^m\chi(j)$.

For completeness set $\omega=e^{2\pi i/q}$ and $G_k=\sum_{x\in U}\chi(x)\omega^{kx}$. Then $G_0=0$ and $|G_k|=\sqrt q$ for $k\ne0$. Indeed, substituting $x=ty$ in the squared modulus gives inner sum $\sum_{y\in U}\omega^{k(t-1)y}$ equal to $q-1$ at $t=1$ and $-1$ elsewhere. Fourier inversion on $\mathbb F_q$ and the geometric series bound now give

$$
\left|\sum_{j=1}^m\chi(j)\right|
\le \frac{\sqrt q}{q}\sum_{k=1}^{q-1}
 \left|\sum_{j=1}^m\omega^{-kj}\right|
\le \frac{\sqrt q}{q}\sum_{k=1}^{q-1}
 \frac{q}{2\min(k,q-k)}=\sqrt q\,H_m.
$$

Thus $\|S\|_{\mathrm{op}}\le 2\sqrt q\,H_m$. This is the elementary completion argument for the Pólya–Vinogradov bound applied to the exponent modulus $q$. Sharper partial-character-sum constants are available. [Bordignon, *Partial Gaussian sums and the Pólya–Vinogradov inequality for primitive characters* (2020)](https://arxiv.org/abs/2001.05114v1)

**From the norm to correlation.** Let $P$ be the orthogonal projection onto the row space of $D$. The nonidentity contribution to $q c_r$ is the scalar product of row $D_r$ with $S_r$. For every row counted in (1) its absolute value is at least $q\gamma-1$. Its square is at most $\|D_r\|_2^2\|S_rP\|_2^2\le n\|S_rP\|_2^2$. Summing and taking an orthonormal basis of the $R$-dimensional projection space gives $\|SP\|_F^2\le R\|S\|_{\mathrm{op}}^2$. This proves (1), including the loss of one for the identity column.

A response $\sum_{j=1}^b u_j(g)v_j(h)$ has $R\le b$, irrespective of individual coefficient magnitudes if the resulting response is bounded. Thus a polynomial-sized linear dictionary of target features, including any choice of one feature per generator, fails on some generator when $q$ is superpolynomial in $\log p$ and $\gamma$ is inverse-polynomial in $\log p$. Joint nonlinear computations on $(g,h)$ can have large real rank. The per-generator additive Fourier norm in the weak predictor criterion is a different quantity. The exact sign, for example, has per-generator additive Fourier norm $O(\log q)$ and must satisfy this large-rank bound. The rank in (1) also differs from the sign rank of a classifier that applies a final threshold to an unbounded score.

## A dense set of targets with unique prime ratios

Put $d=(p-1)/q$, $B=\lfloor\sqrt{(p-1)/2}\rfloor$, and $N=\pi(B)$. Let $T$ consist of the $h\in H$ of the form $a/b\pmod p$ for **distinct positive primes** $a,b\le B$. The following finite bound holds without any distribution assumption on primes in individual cosets:

$$
\frac{|T|}{q}\ \ge\ \max\!\left(0,\frac{N^2}{p-1}-\frac Nq\right).
\tag{2}
$$

Indeed, let $n_C$ count the primes at most $B$ in each of the $d$ cosets of $H$. An ordered pair has ratio in $H$ exactly when the two primes belong to the same coset. The number of ordered unequal pairs is $\sum_C n_C(n_C-1)\ge N^2/d-N$. All these pairs give distinct residues. If $a/b=a'/b'\pmod p$, the integer $ab'-a'b$ is divisible by $p$ and has absolute value less than $p$. It is zero, and reduction of the two positive fractions gives $a=a'$, $b=b'$. The diagonal pairs all yield the identity and have already been removed.

As $p$ grows, the prime number theorem gives $N\sim\sqrt{2p}/\log p$. In particular for each fixed $\epsilon>0$, uniformly over $q\ge p^{1/2+\epsilon}$, (2) gives $|T|/q\ge (2-o(1))/(\log p)^2$. The exact bound can be zero for small subgroups. For example $p=7$ has $B=1$. [Hadamard, *Sur la distribution des zéros de la fonction ζ(s) et ses conséquences arithmétiques* (1896)](https://numdam.org/articles/10.24033/bsmf.545/)

**Deterministic recovery of the pair.** Validate the binary group input as in the companion note. Use the representative $1\le h<p$. For a valid pair write $hb-kp=a$. Then $k/b$ is reduced and $|h/p-k/b|=a/(pb)<1/(2b^2)$ because $2ab\le 2B^2<p$. By the continued-fraction criterion, $k/b$ occurs among the convergents of $h/p$. Enumerate the convergents with positive denominator at most $B$, and accept a pair precisely when $a=hb-kp$ and $b$ pass the size, positivity, primality and distinctness tests. The determinant argument above proves uniqueness. The Euclidean algorithm has $O(\log p)$ steps with operands of $O(\log p)$ bits, and both primality tests admit deterministic polynomial bit time. Thus even when $N$ is exponential in the input length, recognition and recovery on a supplied $h$ take uniform polynomial time. [Monagan, ISSAC 2004, bounded rational reconstruction](https://www.sigsam.org/issac/2004/abstracts/2.html) · [Agrawal, Kayal and Saxena, *PRIMES is in P* (2004)](https://annals.math.princeton.edu/2004/160-2/p12)

**The missing labels.** Suppose a deterministic polynomial-time routine also gives $\lambda_g(\ell)=\log_g(\ell^d)$ on these primes. Each $\ell^d$ belongs to $H$. For $h=a/b=g^e$, it gives $d e=\lambda_g(a)-\lambda_g(b)\pmod q$. When $q\nmid d$, this recovers $e$ in its canonical range. This hypothesis on $d$ holds whenever $q>\sqrt p$. If $q\mid d$, the projection kills $H$ and the difference is zero for every $h\in H$. With the additional label routine and invertible $d$, returning $(-1)^e$ on $T$ and zero elsewhere has correlation exactly $|T|/q$. A fair sign on an uncovered input realizes this zero expectation. The label routine and a polynomial bound for the cyclic Fourier norm of the resulting response are both open premises in the deterministic weak predictor criterion. Listing the $N$ labels has exponential size for this choice of $B$. In particular, the prime pair alone does not resolve the sign. The mask of $T$ is invariant under inversion, and $s(q-e)=-s(e)$ for $e\ne0$, so the mask alone has exactly zero signed correlation.

For example, take $p=23$, $q=11$, and $g=2$. The two primes at most $B=3$ give the ratios $2/3=16=2^4$ and $3/2=13=2^7$ in the field. Their representations are equally recognizable and their signs are opposite.

The first result applies whenever the responses on prime pairs factor through a common low-dimensional linear dictionary of the target. The second supplies coverage independently of that dictionary. Classical factor-base methods use relations to obtain logarithmic labels. Related extractor results study product bits of independent field sources. Here the quantifiers concern one target representation and simultaneous correlations over all generators. We claim the consequences above of standard Fourier, rank and counting arguments. We make no priority claim for these formulations. [Gaudry, *Integer factorization and discrete logarithm problems* (2014)](https://cristal.univ-lille.fr/jncf2014/files/lecture-notes/gaudry.pdf) · [Kamp, Rao, Vadhan and Zuckerman, Theorem 4.3](https://www.cs.utexas.edu/~diz/pubs/small-space.pdf#page=13)

## Verification scope

The proofs above apply to all indicated primes and are analytic. The finite regression checked character-matrix identities and real ranks for the 13 odd prime orders through 43, and the count and reconstruction of prime ratios in 94 odd prime fields below 500 with 233 prime-order subgroups. Run `python3 verification/log_bit_generator_rank.py` from the repository root. Its primality tests use trial division only on the bounded fixture domain. Lean elaboration, fresh kernel checking and transitive axiom auditing for these two statements are `NOT_RUN`. Independent human review is unrecorded. [Verification fixture](../../../verification/log_bit_generator_rank.py)
