# Recovering discrete logarithms from two short arcs

Let $p,q$ be primes, let $q$ divide $p-1$, and let $g$ generate the subgroup of order $q$ in the multiplicative group of the prime field. The input includes $p,q,g,h$ in binary. Write $h=g^x$ with $0\le x<q$, and let $\|t\|$ be distance to the nearest integer. A deterministic classifier on the public group description and a residue is promised to return

- zero at $g^e$ whenever $\|e/q\|\le\rho$,
- one at $g^e$ whenever $\|e/q-1/2\|\le\rho$.

Take a known rational $0<\rho\le 1/8$. Values on the rest of the subgroup may be arbitrary bits. A deterministic decoder finds every $x$ with $O(\rho^{-1}\log q)$ **nonadaptive** classifier calls and bit time polynomial in the input length, the bit length of $\rho$, and $1/\rho$, in addition to the cost of the calls. A polynomial clock for the classifier on all queries suffices. Equivalently one can truncate a machine with a known promised-input clock and supply a default bit on timeout.

This is a restricted decision oracle for the explicit-residue logarithm. Long and Wigderson give the related *t-left-right* predicate for short intervals separated by half the order in the full multiplicative group, with a probabilistic imperfect-oracle reduction. Schnorr's shift-bit identity supplies the modular halving operation for odd order. Here the intervals are symmetric and only the labels on the two promised arcs are assumed correct. The proof keeps every address independent of the replies and includes validation and integer rounding. [Long and Wigderson, SIAM J. Comput. 17 (1988), §2, Definition 2.1 and Theorem 2.1](https://www.math.ias.edu/~avi/PUBLICATIONS/MYPAPERS/LW88/LW88.pdf#page=2) · [Schnorr, equation (1)](https://eccc.weizmann.ac.il/report/1998/033/download/) · [Canonical inputs and subgroup validation](PrimeOrderLogBit.md)

## The decoder

Reject malformed tuples by the public validation procedure. Order two takes one comparison. For odd $q$, put $w=\lfloor\rho q\rfloor$. If $w=0$, enumerate the $q<1/\rho$ powers. Otherwise partition the integers $[0,q)$ into bins of width $w+1$, beginning at $a=0,w+1,2(w+1),\ldots$. Truncate the final bin at $q$. Take the grid of anchors $A=\{0,w,2w,\ldots\}\cap [0,q)$ and let $L=\lceil\log_2(w+1)\rceil$. For each $0\le j<L$ and every $A_i\in A$, query the classifier on the field residue

$$
       h^{k_j}g^{-A_i}\pmod p,\qquad k_j=2^{-(j+1)}\bmod q .
$$

Try each bin start $a$ against this same table. Set $r_0=0$. At step $j$ take the representative $s_j=k_j(a+r_j)\bmod q$ and find its nearest grid anchor in circular distance, breaking a tie either way. If the bit in row $j$ at that anchor is $b_j$, set $r_{j+1}=r_j+2^j b_j$. Return the first $a+r_L$ in its bin with $g^{a+r_L}=h$. All checks use integer or field arithmetic, including rounding grid indices across the last gap.

For the bin containing $x$, induction gives $r_j=(x-a)\bmod 2^j$. Thus $t_j=(x-a-r_j)/2^j$ is an integer between zero and $w$. At the exact shift $s_j$ the exponent of the query is the canonical representative of $2^{-1}t_j\bmod q$. For odd $q$ this is

$$
        z_j=\frac{t_j+(t_j\bmod2)q}{2}.
$$

Its distance from the center $(t_j\bmod2)q/2$ is $t_j/2\le w/2$, measured in exponent units. Consecutive grid points have gaps at most $w$, including across zero. Replacing the exact shift by the nearest anchor moves the exponent by at most $w/2$ circularly. The total distance to the required center is at most $w\le\rho q$. The bit read for this bin therefore equals the parity of $t_j$, establishing the next step even at a boundary. Once $2^L>w$, $a+r_L=x$. The powering check suffices to discard all incorrect outputs from other bins.

For $w\ge1$, $w\ge\rho q/2$, so the grid has at most $\lceil2/\rho\rceil$ points. The number of bins is at most $\lceil1/\rho\rceil$. Precompute the grid powers of $g$ and the inverse powers of two modulo $q$. Each query then costs at most a polynomial in $\log p$ and $\log q$. Each visited bin uses $O(L)$ table accesses and one modular powering. Even if the classifier is adversarial on the entire subgroup, both time and memory stay within the asserted bounds.

## What the error allowance buys

Put $K=(q-1)/2$ and $S=\{g^0,\ldots,g^{K-1}\}$. The half-orbit observable $R(y)=|S\cap yS|/K$ has normalized cyclic Fourier norm one and variance tending to $1/12$. For $d=\|e/q\|$, its exact value is $R(g^e)=1-(q/K)d$. This follows by counting differences of indices in the interval of length $K$. [Overlap formula and the one-eighth decoder](LogBitSpectralDegree.md)

Suppose the rational reply $v(y)$ satisfies $|v(y)-R(y)|\le 1/2-\epsilon$ for every $y$, for known $0<\epsilon\le1/2$. Take $\rho=\epsilon/4$. On the arc near zero, $q/K\le3$ implies $v\ge1/2+\epsilon/4$. On the arc near half a turn, $d\ge1/2-\rho$ and $q/K\ge2$ imply $v\le1/2-\epsilon/2$. Reading zero above $1/2$ and one below it supplies the classifier. Consequently $O(\epsilon^{-1}\log q)$ nonadaptive evaluations suffice in deterministic bit time polynomial in $1/\epsilon$, the input length and the bit lengths of the replies. The proof permits arbitrary Fourier norm of the approximate replies. At error exactly $1/2$, the constant $1/2$ is an admissible answer for every group element.

Conversely, an arbitrary completion of the two-arc classifier itself supplies an estimate. For $q\ge1/\rho$, return $1/2+\rho/2$ on bit zero and $1/2-\rho/2$ on bit one. The tent $1-2d$ differs from $R$ by at most $1/q$ on residues, since $d\le K/q$. A zero bit excludes the arc at half a turn, giving $R\ge2\rho-1/q\ge\rho$. A one bit excludes the arc at zero, giving $R\le1-2\rho$. Since $0\le R\le1$, the pointwise error is at most $1/2-\rho/2$. Enumerate the smaller groups to obtain their exact values.

## The requested predictor on one bin

Given the classifier, one can construct the low-bit predictor without searching all bins. Try just the first bin and verify the candidate by exponentiation and the bin bound. On success output its parity as a constant polynomial over the seed bits. Otherwise output one unbiased seed bit. The mean sign in exponent coordinates is then exactly $(-1)^e\mathbf1_{0\le e\le w}$. The correct bin is decoded at every $e$ inside, while verification makes a false match outside impossible. For $w=0$, enumerate to return exact parity. For $q=2$, use direct comparison.

The seed degree is at most one, the correlation with canonical parity is $(w+1)/q\ge\rho$ for $w\ge1$, and the normalized cyclic Fourier norm is $O(1+\log(w+1))$ by the geometric-sum estimate for the modulated interval. The constructor may use only the correct bin's $L$ queried bits adaptively at their **exact** shifts, or use the nonadaptive table above. This supplies a sufficient source-level target for the predictor. The all-group deterministic two-arc classifier, the half-minus-inverse-polynomial overlap evaluator and full log recovery are equivalent in deterministic polynomial time for known inverse-polynomial parameters. The separate weak-predictor theorem gives the reverse implication from the originally specified predictor to full log recovery. [Interval Fourier bound](LogBitWindowConstruction.md) · [Uniform predictor equivalence and seed-degree convention](LogBitSpectralRecovery.md)

## A two-query predictor from a local difference of means

Let $C(r)\in\{-1,1\}$ be any deterministic public-residue probe evaluated at $g^r$. For $1\le s\le q/8$, use two queries on $g^r=h^{2^{-1}\bmod q}$ and $g^{r+s}$. Form the response $A(e)=(C(r)-C(r+s))/2$ at $h=g^e$. This value is $-1,0$, or $1$ and can be realized exactly as the mean sign of a constant or a single unbiased seed bit. Its correlation is
$$
 \mathbb E_e A(e)(-1)^e
 = \frac1q\left(\sum_{r=0}^{s-1}C(r)-
              \sum_{r=K+1}^{K+s}C(r)\right).
$$
Indeed $(-1)^{2r\bmod q}$ is $+1$ at $0,\ldots,K$ and $-1$ elsewhere. Move the shift from $C$ to this square wave by a change of summation variable. The difference of the two waves equals $+2$ and $-2$ on the respective displayed intervals and vanishes elsewhere. Thus even an inverse-polynomial difference of the **conditional means** suffices for inverse-polynomial correlation when $s/q$ is inverse-polynomial. Under the pointwise arc guarantee and $s=\lfloor\rho q\rfloor\ge1$, using sign $+1$ on label zero gives correlation exactly $2s/q$.

The normalized cyclic Fourier norm of this response is exactly $\sum_k |\widehat C(k)|\,|\sin(\pi ks/q)|$. This follows by transforming the difference and permuting frequencies by the invertible dilation. A uniform polynomial bound on this weighted sum, together with the conditional-mean gap and an efficiently chosen $s$, would suffice for the requested predictor even with errors on the arcs. A conditional-mean gap alone controls the correlation. The first-bin construction gives a Fourier guarantee under its stronger pointwise hypothesis.

## Tests of a classical classifier

In an opaque group with multiplication, inversion and equality, every label obtained from $1,g,h$ has formal exponent $a+be$ modulo $q$. A deterministic run given fresh, distinct opaque labels for formally distinct expressions makes at most $\binom{T+3}{2}$ collisions possible in $T$ group operations. Each pair of distinct forms can coincide for at most one $e$, since $q$ is prime. If the count is less than the number of residues in each promised arc, choose an exponent from each arc avoiding all these coincidences. Both partial labelings extend injectively and produce the same transcript, requiring the same answer on opposite labels. This gives a worst-case $\Omega(\sqrt{\rho q})$ bound for correctness under all opaque encodings when $\rho q$ grows. A search of the known short exponent intervals with baby-step/giant-step takes $O(\sqrt{\rho q}+\log q)$ group operations. The lower bound concerns opaque encodings. [Shoup, generic discrete-log lower bound](https://www.shoup.net/papers/dlbounds1.pdf)

There is also an obstacle on actual field residues. If each nonconstant normalized cyclic Fourier coefficient of an observable $F(e)$ has modulus at most $\kappa$, the absolute difference of its mean on the two arcs is $O(\kappa(1+\log q)/\rho)$ for $\rho q\ge2$. Each arc is a circular interval of size $\Theta(\rho q)$ with indicator Fourier norm $O(1+\log q)$. Pair its transform with that of $F$ and divide by the density of the arc. The constant coefficient cancels in the difference. A correct bit-valued selector has difference one. For affinely shifted Legendre symbols with nonzero offset and slope, $\kappa\le\sqrt p/q$ by a complete Jacobi sum bound. The same argument applies to a signed product of $r$ distinct patched shifts with $\kappa\le(r\sqrt p+r+1)/q$, and to polynomial total absolute weight combinations by linearity. This excludes such an observable as a bounded response with an inverse-polynomial separation of conditional means along infinitely many valid $q>p^{0.677}$. It leaves open predicates using other operations on the public integer encoding. [Detailed character bounds and exceptional points](LogBitSpectralRecovery.md) · [Baker and Harman, Theorem 2](https://matwbn.icm.edu.pl/ksiazki/aa/aa83/aa8342.pdf#page=2)

The algorithm treats the classifier as a supplied subroutine. A classical constructor valid on all prime-field group inputs remains open. Its existence would place this particular total BQP language in P. Establishing the equality for all total languages still requires a classical decision procedure for each uniformly generated family with its bounded-error promise on every source input. [Total discrete-log language](PrimeOrderLogBit.md) · [Endpoint characterization for general families](TwoPointReflection.md)

## Verification

The exact integer fixture exhausted all 4,096 completions of the promise at order 23 and all 23 logarithms for each completion, checking that the query lists were identical across completions at a fixed input. It also recovered all 1,155 exponents in three larger groups, 21 planted exponents with adversarial overlap errors, and one exponent at 61-bit order from 3,575 distinct supplied labels. The fixture also checked the first-bin predictor at all 1,155 targets and the two-query correlation identity on exact sign tables. The mock classifiers use known exponents at the promised addresses. [Verification fixture](../../../verification/half_orbit_accuracy.py)

Six Lean lemmas establish the inverse-doubling identity, its canonical representative and endpoint distance, the triangular approximation bound, and two noisy threshold statements. Their Lean 4.34.1 elaboration with warnings as errors and fresh transitive kernel replay passed. The axiom audit reported only `propext`, `Classical.choice` and `Quot.sound` across the six declarations. The grid decoder, bit complexity, Fourier estimates and generic lower bound have analytic proofs here. End-to-end Lean verification of those statements is `NOT_RUN`. Independent human review is unrecorded. [Lean source](HalfOrbitAccuracy.lean)
