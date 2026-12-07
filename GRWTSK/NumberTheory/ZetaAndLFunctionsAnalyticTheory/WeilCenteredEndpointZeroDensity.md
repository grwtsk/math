# Zero-density bounds for the endpoint prime discrepancy

grwtsk contributors

For fixed complex \(g,h\in C_c^\infty(\mathbb R)\) let \(C(v)=\int\overline{g(x)}h(x+v)\,dx\). For \(X>1\), \(L=\log X\), consider the signed sum tested at frequency \(t\),
\[
 U_X(t)=\frac1X\sum_{n\ge2}\frac{\Lambda(n)}{\sqrt{n/X}}\,
           e^{it\log(n/X)} C(\log(n/X))
       -\int_{\mathbb R} e^{(1/2+it)v}C(v)\,dv.
\]
The fixed \(7/8\) zero-free half-plane gives the uniform estimate
\[
      |U_X(t)|\ll_{g,h}X^{-1}+X^{-1/8}\log(2+|t|).                    \tag{1}
\]
In particular \(U_X(t)=o(1)\) uniformly for \(\log(2+|t|)\le H_X\) whenever \(H_X=o(X^{1/8})\). A separate argument from classical zero density works up to \(L^{3/2}/(\log L)^{1/2+\epsilon}\) for every fixed \(\epsilon>0\), without using a fixed zero-free half-plane. A bound outside an explicit exceptional set reaches \(\log |t|=o(\sqrt X)\). The whole physical bound \(d(A)=o(e^A)\) requires the signed endpoint inequality for every frequency, including sequences with \(\log(2+|t|)\) comparable to \(\sqrt X\). Here \(2A=\log X\). [Precise endpoint criterion and its physical return](WeilCenteredEndpointPrimeCriterion.md) · [Complete arithmetic form](WeilCenteredArithmetic.lean)

## The fixed half-plane input

For each distinct nontrivial zero \(\rho=\beta+i\gamma\) write \(m_\rho\) for its multiplicity. The polarized explicit formula on two modulated compact packets, separated by \(L\), gives for each fixed \(k>1\)
\[
 |U_X(t)|\ll_{g,h,k} X^{-1}+
  \sum_\rho m_\rho e^{-L(1-\beta)}(1+|\gamma+t|)^{-k}.                \tag{2}
\]
The main growing pole cancels the continuous integral in \(U_X\). The residual pole and the archimedean cross term are \(O_{g,h}(X^{-1})\) after normalization. Integration by parts in each fixed packet gives arbitrary inverse powers in (2), uniformly in \(0<\beta<1\). The unconditional count of zeros in a unit ordinate interval around \(y\) is \(O(\log(2+|y|))\), including multiplicities. Therefore the sum of the decaying weights in (2), without the exponential factor, is \(O_k(\log(2+|t|))\). Indeed the two unit intervals at distance \(j\) from \(-t\) have total weight \(\ll (1+j)^{-k}(\log(2+|t|)+\log(2+j))\). [Polarized packet identity, (2) and the proof of (4)](WeilCenteredEndpointPrimeCriterion.md) · [Hasanalizade, Shen and Wong, zero count](https://doi.org/10.1016/j.jnt.2021.06.032)

Any bound \(\beta\le\theta\) on all these zeros thus yields (1) with \(X^{\theta-1}\) in place of \(X^{-1/8}\). For \(\theta=7/8\) the source is *The Quasi-Riemann Hypothesis*, 30 September 2026, Theorem 1.1, conductor-one case. The repository has the contrapositive of the upstream zeta declaration at revision `7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a`. The zeros in (2) lie in the open critical strip and the principal pole is outside this sum. This input precedes the external full RH proof. The local source record retains its original formal verification status. [Pinned upstream theorem](https://github.com/openai/math/blob/7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a/lean/OAI/NumberTheory/DirichletL/Nonvanishing.lean) · [Local statement and provenance](NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/SevenEighthsZeroFreeGap.provenance/zeta_zero_re_le.md)

Baiying Liu's 13 November 2026 preprint states a further fixed half-plane with boundary \(B_*=0.8733458561067185768\ldots\), defined by its (42), (44). Theorem 1.2 applies to the trivial Hecke character over \(\mathbb Q\), explicitly allowing the principal pole. Using that analytical input, (2) gives uniform convergence for \(H_X=o(X^{1-B_*})\). Its proof develops the earlier theta moment method and does not supply an independent verification of those inputs. This comparison uses the preprint's theorem statement. [Liu, *Joint marked moments and optimized zero-free half-planes for unitary Hecke L-functions*, v2, Theorem 1.2, p. 3](https://hexagonmath.org/pdf/2611.00421v2#page=3)

The smoothing in (2) already removes the cost of summing unit counts over a widening box. It leaves the unit count near the central ordinate. A profile with nonzero reading there has a weight bounded below on some fixed neighborhood. An absolute-value argument using only the strip and the unit count allows order \(\log |t|\) zeros at its right boundary in that neighborhood. Additional information on their horizontal locations or the phases in the unsummed formula is needed to improve this bound by smoothing alone.

## The Vinogradov–Korobov scale without a fixed half-plane

For every fixed \(\epsilon>0\),
\[
 \sup_{\log(2+|t|)\le L^{3/2}/(\log L)^{1/2+\epsilon}}
                       |U_X(t)|\longrightarrow 0.                    \tag{3}
\]
First discard \(|\gamma+t|>L^4\) using \(k=4\) in (2). The unit-interval estimate bounds this tail by \(O((\log(2+|t|)+\log(2+L))L^{-12})\). For the remaining zeros use
\[
 Y=10+|t|+L^4,\quad H=\log Y,\quad M=\log H,\quad
 K=H^{2/3}M^{1/3},\quad V=L/K .
\]
All relevant ordinates satisfy \(|\gamma|<Y\). Uniformly in (3), \(H\ll L^{3/2}/(\log L)^{1/2+\epsilon}\), \(H\gg\log L\), and \(M\to\infty\). Choose \(0<q<\min(1/2,2\epsilon/3)\). The upper bound on \(H\) and \(M\ll\log L\) give \(V\ge M^q\) for sufficiently large \(X\). The Vinogradov–Korobov zero-free region gives \(u_\rho=(1-\beta)K\ge c>0\) for \(|\gamma|<Y\). The finitely many low zeros have a fixed positive distance from the line \(\Re s=1\). [Mossinghoff, Trudgian and Yang, *Explicit zero-free regions for the Riemann zeta-function*, Theorem 1.1](https://arxiv.org/abs/2212.06867)

Chiara Bellotti's Theorem 1.1 in arXiv:2508.02041v1 counts *all* zeros with \(0<\gamma<Y\) and \(\beta>\sigma\). For each fixed \(0<a<1\), its application with parameter \(2M^a\) bounds the number with \(u_\rho\le M^a\) by \(O_a(M^a\exp(B_aM^a))\). The factor two includes the threshold in the paper's strict count, and conjugation covers negative ordinates. Theorem 1.2 also gives \(O(1)\) for \(u_\rho\le1\). All counts include multiplicity. These estimates are global in ordinate. The local disk estimate in Lemma 2.4 is a separate input in Bellotti's proof. [Bellotti, *A new zero-density estimate for ζ(s) and the error term in the prime number theorem*, v1, Theorems 1.1–1.2, pp. 1–2, and Lemma 2.4, p. 4](https://arxiv.org/pdf/2508.02041v1#page=1)

The zeros with \(u_\rho\le1\) contribute \(O(e^{-cV})\). Choose a finite partition \(0=a_0<a_1<\cdots<a_n=1-q/2\) with each increment smaller than \(q\). On \(M^{a_j}<u_\rho\le M^{a_{j+1}}\) the contribution is at most
\[
 O_{a_{j+1}}\!\left(M^{a_{j+1}}
 \exp\{B_{a_{j+1}}M^{a_{j+1}}-M^{q+a_j}\}\right)=o(1).
\]
We used the global count once for each layer and bounded the ordinate weight there by one. On the remaining zeros \(u_\rho>M^{1-q/2}\), retain the ordinate weight. Its total is \(O(H)\), giving \(O(\exp(M-M^{1+q/2}))\). This proves (3), uniformly since \(M\) tends to infinity even at \(t=0\). The exponents, their number and the constants may depend on \(\epsilon\). The proof supplies no value at \(\epsilon=0\). Bellotti PDF SHA-256 `39a39e3dbc73506cf5dfd0b8a18b24e85302d305fa3059a60abcfa6f23292568`.

## An exceptional set up to sub-root logarithmic heights

Let \(T=T(X)\to\infty\), \(H=\log(3T)=o(\sqrt X)\), and put
\[
 \delta=\frac{\log(\sqrt X/H)}{2L},\qquad \sigma=1/2+\delta .
\]
Eventually \(0<\delta\le1/4\). From \([T,2T]\) remove the closed intervals of radius \(H^2\) centered at each \(-\gamma\) with \(\beta>\sigma\), \(|\gamma|<3T\). Their union within the block is \(E_{X,T}\). With constants independent of \(T,X,\delta\), the uniform Ingham estimate for \(1/2\le\sigma\le3/4\) gives
\[
 \frac{|E_{X,T}|}{T}\ll H^7 e^{-4\delta H/3}=o(1).                    \tag{4}
\]
Indeed conjugation counts both signs, the interval length is \(2H^2\), and \(N(\sigma,3T)\ll(3T)^{3(1-\sigma)/(2-\sigma)}H^5\). The saving in the exponent of \(3T\) is \(2\delta/(3/2-\delta)\ge4\delta/3\). When \(H\le X^{1/4}\) we have \(\delta\ge1/8\). Otherwise \(\delta H\ge H/(2L)\) eventually, which dominates \(\log H\). [Ingham, *On the estimation of N(σ,T)*, 1940](https://doi.org/10.1093/qmath/os-11.1.201) · [Chourasiya and Simonič, *An explicit form of Ingham's zero density estimate*, v2, Corollary 1 and bounds following (3)](https://arxiv.org/html/2507.15184v2)

Outside these intervals the zeros with \(|\gamma+t|\le H^2\) have \(\beta\le\sigma\). Their weighted sum in (2) is \(O(H X^{-1/2+\delta})=O((H/\sqrt X)^{1/2})\). The unit-interval estimate bounds the remaining tail by \(O(H^{-5})\) with \(k=4\). Consequently
\[
 \sup_{t\in[T,2T]\setminus E_{X,T}}|U_X(t)|
       \ll_{g,h} (H/\sqrt X)^{1/2}+H^{-5}+X^{-1}.                     \tag{5}
\]
Reflection gives the corresponding negative block. One may modulate any fixed compact test to an exceptional height while preserving its support and norm. The small relative measure in (4) allows entire fixed-length intervals of exceptional heights. Thus (5) supplies no bound on the supremum over those intervals. The all-frequency endpoint criterion and the subexponential-in-radius Schur certificate continue to require further input. [Whole-window quantifiers](WeilCenteredEndpointPrimeCriterion.md) · [Cofinal Schur return](WeilCenteredSchurSemibounded.md)

These are written analytical deductions for the two-packet prime observable. Lean verification of (1)–(5), fresh checking of the external strip proofs, and independent human review of the deductions are `NOT_RUN`.
