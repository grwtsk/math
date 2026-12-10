# Uniform collision asymptotics and the scope of the signed mask

Authors: grwtsk contributors.

## Source pins and status

This continuation of issue [#1876](https://github.com/grwtsk/math/issues/1876)
uses [f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783](https://github.com/grwtsk/math/commit/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783)
and the exact source reduction at [85f1d5bc6da50437de75b910bd15938b3b628b79](https://github.com/grwtsk/math/commit/85f1d5bc6da50437de75b910bd15938b3b628b79).
The publication base is 37b682cfca6be3609ed7037f6fe3376ef01d5d0e.
The exact companion source is [ShiftTwoUniformMaskScope.lean](ShiftTwoUniformMaskScope.lean),
Git blob 33dbfc23a9b197fe02ff7154d08d59e05e62ab04.

**SOURCE_CANDIDATE / NOT_RUN / NOT_KERNEL_AUDITED.** The local execution
agent was offline and no Lean or Lake executable was available in this
session. No new compilation, axiom audit, kernel replay or independent
human review is claimed. The intended pins remain Lean 4.34.1 and
Mathlib d13f23b723b8a846827a245b89c10fc7d3f11612. Neither pin nor the root
import surface is changed. Prior verified results keep their prior scope.

The new source is an explicit candidate for the finite ordered-pair
partition, sign-coherent prime-port lemma, uniform logarithmic error
budget, cutoff comparison, and retained-line trace identity. The complete
analytical argument follows. In particular, a broad uniform statement
over arbitrary growing CRT masks is false. The unrestricted dyadic
source with its intrinsic incidence CRT conditions remains an unresolved
cancellation problem.

## 1. Actual ports, collisions and the uniform error scale

Use all the definitions of [ShiftTwoCofactorReduction.md](ShiftTwoCofactorReduction.md).
Write \(L=\log X\), \(h=L^{-32}\),
\(R=\lceil\sqrt X\exp((\log L)^2)\rceil\),
\(D=Re^{2h}\), and \(D_0=\lfloor D\rfloor\).
Use the literal active mask, \(b_{m,n}=\beta_V(n)w_X(mn)\), and
\(a_h(d)=Q_h(\log R-\log d)-W_h\mathbf 1_{d=1}\).

For a port \(p=(m,n,d,u)\), put \(w(p)=b_{m,n}a_h(d)\mu(u)\).
For every ordered pair in one row, exactly one of the following holds:
\(u_1=u_2\); \(u_1\ne u_2,n_1=n_2\); or
\(u_1\ne u_2,n_1\ne n_2\). The last class defines the literal signed
remainder in the new source. Expanding the row squares proves the exact
identity
\[
H_{44}=D_{\rm cof}+D_{n,\ne u}+\mathcal R.
\]
No symmetry or independent signs are assumed. The finite port identities
at the publication base supply the reassembly into the original row.

Here are the elementary counting estimates, with fixed uniform constants.
Grouping the active pairs by \(t=mn\) gives
\[
\sum_{I^+}\tau(mn+2)\ll XL^3,\qquad
\sum_{I^+}\tau(mn+2)^2\ll XL^7.
\]
Indeed each \(t\) has at most \(\tau(t)\) factorizations, and
\(\sum_{j\le X+2}\tau(j)^2\ll XL^3\),
\(\sum_{j\le X+2}\tau(j)^3\ll XL^7\) follow from
\(\tau^2\le d_4,\tau^3\le d_8\) and
\(\sum_{j\le Y}d_k(j)\le Y(1+\log Y)^{k-1}\).
Cauchy--Schwarz and Hölder give the two mixed moments.

The port orbit gives at most \(1+D/(2m)\) ports per fixed \((m,u)\).
Together with \(|a_h(d)|\ll L\) for \(d>1\),
\(|a_h(1)|\ll L^2\), \(|b_{m,n}|\ll L\), this gives
\[
D_{\rm cof}\ll X(M+D)L^7,\qquad
|D_{n,\ne u}|\ll MXL^{11}.
\]
The first estimate uses Cauchy--Schwarz inside each actual fiber and sums
the squared amplitudes; the second bounds by the square of the absolute
divisor sum at each \((m,n)\). Thus the complete collision error is at most
a uniform constant times
\[
B_{\rm coll}=X[(M+D)L^7+ML^{11}].
\]

For every fixed \(A\ge0\), divide this expression by \(X^2/L^A\).
In the coordinate \(X=e^L\) the result is exactly
\[
[(M+D)L^{A+7}+ML^{A+11}]e^{-L}.
\]
If \(M,D\le C e^{9L/10}\) and \(L\ge1\), it is at most
\(3C L^{A+11}e^{-L/10}\), tending to zero. This places the threshold
before the varying block parameters, not after them.

The actual cutoff satisfies \(D\le e^{3L/5}\) eventually. For
\(L\ge100\) and \((\log L)^2\le L/20\), set \(z=L/2+(\log L)^2\).
Then \(\lceil e^z\rceil\le2e^z\le e^{1+z}\), so
\[
D\le \exp(1+z+2/L^{32})\le\exp(3L/5).
\]
The logarithmic premise holds eventually by
\((\log L)^2=o(L)\). With fixed \(C\ge1\), the collision bound is
therefore \(o(X^2/L^A)\), uniformly over \(M\le C X^{9/10}\) and the
original admissible blocks. This analytic decay is unconditional.
The Lean candidate formalizes the scale comparison and eventual
quantifiers; it does not yet formalize all divisor-moment suppliers.

In particular, positivity of the row squares yields
\[
\mathcal R\ge-o(X^2/L^A)
\]
for every fixed \(A\), with the precise interpretation that the negative
part is uniformly bounded by a nonnegative little-o error. The
positive upper bound is a separate obligation.

## 2. An unconditional obstruction to arbitrary growing CRT masks

This is a scope counterexample, not a counterexample to the unmasked
source. Use \(X\) tending through positive integers, \(V=\lfloor
X^{1/10}\rfloor\), \(N=2V\), \(M=\lfloor X/(2N)\rfloor\), and the
original odd dyadic ranges. These obey \(MN\asymp X\) and the required
power bounds, with fixed comparison constants. Impose the additional
mask
\[
\gcd(mn+2,P_X)=1,\qquad P_X=\prod_{p\le\sqrt{X+2}}p.
\]
It is a union of residue classes modulo \(P_X\), which grows far beyond
the moduli in classical Bombieri--Vinogradov. This mask is only used
to exhibit a failure of unrestricted mask uniformity. It is not inserted
into the intended intrinsic CRT source.

On the original active radial window, \(v=mn+2>\sqrt{X+2}\), \(v\le
X+2\). The mask selects exactly the prime values there, since every
composite \(v\) has a prime divisor at most \(\sqrt v\). Also \(v>D\)
for sufficiently large \(X\). Each such value has only \(d=1,u=v\)
as a divisor port. Its amplitude is exactly
\[
-b_{m,n}a_h(1),\qquad a_h(1)=\log R-W_h.
\]
All nonzero terms have the same sign.

For completeness, \(W_h=O(1)\) here, with no twin-prime hypothesis.
The centering restoration in the earlier note gives
\(W_h-W_R=O(h^2+hL/R)\). Let
\(W_0(y)=\sum_{n\le y}\mu(n)n^{-1}\log(y/n)\).
The quantitative classical prime number theorem gives
\(\sum_{n\le y}\mu(n)/n=O(e^{-c\sqrt{\log y}})\) (decrease \(c>0\)
to absorb logarithms), and
\(\sum_{n\ge1}\mu(n)\log n/n=-1\).
The latter identity follows by differentiating \(1/\zeta(s)\) for
\(s>1\) and taking the limit \(s\downarrow1\) by partial summation
using that same PNT error. Consequently \(W_0(y)\to1\), and it is
bounded for \(y\ge1\). As a Dirichlet convolution,
\[
\frac{\mathbf1_{n\ {\rm odd}}\mu(n)}{\varphi(n)}
=(\mu(n)/n)*b(n),
\]
where \(b\) is multiplicative, \(b(1)=1\), \(b(2^k)=2^{-k}\) and,
for odd primes, \(b(p^k)=-1/(p^k(p-1))\), \(k\ge1\).
These local identities follow by dividing the corresponding local
series by \(1-z/p\). The series \(\sum|b(n)|\) converges by the
Euler product. Thus \(W_R=\sum_{k\le R}b(k)W_0(R/k)\) is bounded
(and tends to the usual twin-prime singular series). In particular
\(a_h(1)=(1/2+o(1))L>0\).

Count the portion of the actual mask with prime columns
\(5N/4\le n\le7N/4\), and prime \(v\) in
\(J_X=(X-X/L+2,X+2]\), \(v\equiv2\bmod n\).
Then \(m=(v-2)/n\) is odd and lies in \([M,2M)\) for sufficiently
large \(X\); the column lies in \([N,2N)\) and exceeds \(V\).
Both are within the actual radial support. For prime \(n\),
\(\beta_V(n)=\log n\asymp L\). Also \(w_X(mn)\gg1\) on this terminal
interval: the binomial ratio is the product of \(k_X=\lfloor L\rfloor+1\)
factors \(1-(X-mn)/(X-j)\) for \(0\le j<k_X\); each is at least
\(1-2/L\) for large \(X\). The exponential factor is at least \(e^{-1}\).

Classical Bombieri--Vinogradov, applied at the two endpoints of \(J_X\)
with precision \(A=5\) or stronger, gives
\[
\sum_{\substack{5N/4\le n\le7N/4\\ n\ {\rm prime}}}
\sum_{\substack{p\in J_X\\p\equiv2\ ({\rm mod}\ n)\\p\ {\rm prime}}}
\log p
=
\frac XL \sum_{\substack{5N/4\le n\le7N/4\\ n\ {\rm prime}}}\frac1{n-1}
+O(X/L^5).
\]
The endpoint moduli are \(O(X^{1/10})\), well below the
square-root range. The total correction from prime powers is bounded
by \(O(N\sqrt X L^2)\), hence absorbed. Ordinary PNT on the prime-column
interval gives the reciprocal sum \(\asymp1/\log N\asymp1/L\).
It follows that the prime incidence count is \(\asymp X/L^3\).

The actual port amplitudes on this counted subset have size \(\gg L^2\).
They are all of one sign, as are every other retained nonzero amplitude.
So \(\sum_m|Z_{m,4}|\gg X/L\), and Cauchy--Schwarz over at most
\(O(M)\) rows gives
\[
H_{44}\gg X^2/L^2,\qquad
\boxed{\mathcal R\gg X^2/L^2}.
\]
The second conclusion uses the uniform absolute collision error proved
above. This disproves a theorem uniform over the entire arbitrary finite
mask family supported by the exact port API. Even phrasing those masks
as arbitrary growing congruence restrictions does not save that theorem.
It does **not** disprove the estimate with no additional prime-selecting
mask, with fixed prescribed restrictions, or with a suitably restricted
modulus/weight class.

The external analytic input is the classical prime PNT and
Bombieri--Vinogradov (for example K. S. Kedlaya, MIT 18.785,
[theorem statement](https://kskedlaya.org/18.785/bombieri.pdf), Theorem 1).
This is a written analytical proof with those classical inputs. The
Lean candidate proves only the finite sign-coherence statements, not
the prime distribution or the resulting asymptotic lower bound.

## 3. Actual connection to the historical radial trace

Use the exact five-state normalized Gram matrix \(H\) from
[FourthDifferenceGram.lean](../../LinearAndMultilinearAlgebraMatrixTheory/FourthDifferenceGram.lean).
On its retained fourth coordinate line the bilinear form is
\(A_H(x,y)=H_{44}xy\). In the historical
[RadialLimits.lean](../../FunctionalAnalysis/RadialLimits.lean) and
[RadialWeightedTrace.lean](../../FunctionalAnalysis/RadialWeightedTrace.lean)
take unit directions all equal to \(1\) in the real line, and summable
weights \(w_j=2^{-j-1}\). Their sum is one. The weighted trace of this
actual pullback is
\[
\sum_{j\ge0}w_j A_H(1,1)=H_{44}
=h^{-8}c^TKc.
\]
The last equality is the exact previously formalized five-state
identity, so all twenty-five signed coefficients remain included.
The finite truncation error is exactly \(2^{-J}|H_{44}|\) in absolute
value. From the earlier coarse bound \(H_{44}=O(X^2L^{11})\),
choosing \(J=\lceil 30\log_2 L\rceil\) gives
\(O(X^2/L^{19})\). This is a uniform approximation estimate for the
actual direction, not a small-energy estimate. Normalizing trace
weights leaves the target unchanged, and the tail estimate in
RadialWeightedTrace requires an independent operator norm bound.

The historical commit also proves the higher radial derivative
formulas under the corresponding differentiability hypotheses,
topological boundary transport, and the failure of uniform
operator-norm approximation for its coordinate projections. None
supplies arithmetic cancellation across distinct CRT fibers.
The positive-part quintic is \(C^4\) but generally not \(C^5\) at
its divisor knots. The existing fourth-order finite difference identity
does not silently apply the historical all-order smoothness results.

## 4. Declarations and provenance

All declarations below have namespace
GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformMaskScope.
They are locally authored proof candidates based on the exact port and
matrix identities from 85f1d5bc6da5 and the radial sources from
f6e7d2f18ccba. No paper theorem is attributed to these local declarations.

| Declaration | Mathematical content / consumer |
| --- | --- |
| rowPorts, amplitude | Actual same-row port filter and signed coefficient. |
| equalCofactor, equalColumnOnly, distinctTerm | Disjoint ordered-pair classes of Section 1. |
| pair_partition, row_partition | Pointwise partition and finite square expansion. |
| aggregate, rowEnergy, remainder | Literal weighted sums and actual distinct-fiber remainder. |
| aggregate_partition, rowEnergy_nonneg | Global exact partition and positivity. |
| remainder_lower_of_collision_bounds | Finite one-sided estimate using independently supplied collision bounds. |
| prime_port_divisor_one, prime_port_amplitude | Prime above cutoff forces the divisor-one port with Möbius sign minus one. |
| prime_mask_remainder_nonneg | Actual finite distinct-fiber terms have one coherent pair-product sign on prime masks with nonnegative \(b\). |
| normalizedCollision, collisionBudget, targetScale, collision_scale_identity | Exact normalized error scale in logarithmic coordinates. |
| normalizedCollision_le, eventually_uniform_normalizedCollision | Exponential domination of every fixed log power, with common threshold across blocks. |
| divisorCutoff, cutoff_le_of_log_square, eventually_cutoff_le | Actual natural ceiling and radial cutoff, eventual power envelope. |
| eventually_uniform_actual_collision | Uniform eventual collision error comparison. |
| retainedLineForm, retainedLineForm_apply, retainedLineTrace, normalized_fourth_trace | Exact selected-line weighted trace using the cited historical RadialWeightedTrace and RadialLimits declarations, composed with the existing fourth energy identity. |

All new formal checks are NOT_RUN. These declarations do not prove the
classical arithmetic distribution inputs, the full divisor-moment
suppliers in Lean, or the open signed cancellation for the intrinsic
mask. No unproved analytic cancellation is imported as an axiom.

## 5. Correct remaining target

Fix the intrinsic mask to the original dyadic, parity and radial support
conditions, with the exact divisor and cofactor incidences and any
explicitly prescribed additional progressions. If extra progression
parameters vary, their allowed range and weights must be stated; the
counterexample rules out unrestricted variation.

For that fixed family, the target is still
\[
\mathcal R(X;M,N)\ll X^2/L^{10}
\]
with all actual signs retained. The collision estimates and the
regularized determinant comparison from the preceding reduction make
this equivalent to Equation (38) for the original source.
A proof of the arithmetic upper bound in this restricted setting has
not been obtained. The mask obstruction does not provide such a proof.
