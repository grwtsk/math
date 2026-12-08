# Retained prime pairs at a second selected cutoff

grwtsk contributors

At some integer \(N\) with \(0\le\vartheta(N)-N<1\), the selection parameter \(B=1\) gives \(33199<v=\tfrac32(\log N+\log\log N)<33208\). Write \(x=e^t\), \(h=e^{-\sqrt v}\), \(U=(e^h-1)x\), \(\Delta=h\sqrt x/v^2\), \(p=e^{-v/\log v}\), and \(b=v+\log v\) or \(3v/2\). Use the exact shift mask
\[
 x^{0.99}<d\le U-\Delta,\qquad \|d\xi\|\le p/2.
\]
For \(\xi=(\sqrt5-1)/2\) and either window the **uncentered** normalized mass of retained ordinary prime pairs exceeds \(p e^b/100\). For the same pairs of integer locations, the **signed centered** statistic satisfies \(|S_{v,b}(\xi)|<e^{b-3160}\). The first bound measures a positive term of the second statistic. The size and sign after cancellation are separate questions. At the earlier selected \(1101.812<v<1101.966\), both masks are empty for every \(\xi\), since \(\log(U/x^{0.99})\le0.01(1652.949)-\sqrt{1101.812}+h<-16\). [Centered coefficients and finite Fourier discrepancies](WeilCenteredPrimePairPhases.md) · [Earlier selected integer and its windows](WeilCenteredSelectedPrimeWindow.md)

## Two opposite signs from a certified zero table

Bays and Hudson's Table 1, row 16 and Figure 5 give a numerical prime-counting landmark near \(1.617\times10^{9608}\). We use that landmark to choose the first center and certify signs directly for \(\vartheta(x)-x\). Take \(\alpha=600000\), \(K(y)=\sqrt{\alpha/(2\pi)}e^{-\alpha y^2/2}\), and centers \(w_+=22123.71824\), \(w_-=22127\). Average \(e^{-u/2}(\psi(e^u)-e^u)\) on \(|u-w|\le1\) with weight \(K(u-w)\). For each nontrivial zero put \(z=\rho-1/2=a+i\gamma\), counted with multiplicity. By the explicit formula the zero contributes \(-e^{wz}\int_{-1}^1K(y)e^{zy}dy/\rho\). The elementary term has modulus at most \(2e^{-(w-1)/2}\) on this interval. The values exactly at prime powers have measure zero. [Bays and Hudson, pp. 1293–1295](https://www.ams.org/mcom/2000-69-231/S0025-5718-99-01104-7/S0025-5718-99-01104-7.pdf#page=9) · [Platt and Trudgian, equation (5) and Theorem 3](https://arxiv.org/pdf/1407.1914#page=2)

The full Gaussian multiplier is \(e^{z^2/(2\alpha)}\). On either complementary half-line the amplitude \(K(y)e^{ay}\) decreases away from the nearer endpoint, since \(|a|\le1/2\). Integration by parts bounds the two omitted integrals together by \(4K(1)e^{1/2}/|\gamma|\). Write \(S=\sum_\rho\gamma^{-2}<0.047\) and use \(|\rho|\ge|\gamma|\). The total truncation cost is at most \(4S K(1)e^{(w+1)/2}\). These bounds also justify the compact average of the distributional explicit formula. For example, convolve the compact weight in the variable \(u\) with a smooth probability of shrinking support in \([-1,1]\). Its zero multiplier is multiplied by a factor bounded by \(e^{1/2}\) tending to one, so the absolutely summable series passes to the limit. [Brent, Platt and Trudgian, Corollary 1, sum over positive ordinates](https://arxiv.org/pdf/2009.13791#page=9)

Set \(T=5400\), \(A=200000\). All zeros through \(A\) have \(a=0\) by Platt's finite verification. Above \(\sqrt\alpha\) the function \(y e^{-y^2/(2\alpha)}\) is decreasing. Consequently the full-Gaussian costs from \(T<|\gamma|\le A\) and \(|\gamma|>A\) are bounded respectively by
\[
 S T e^{-T^2/(2\alpha)},\qquad
 S A\exp\{w/2+1/(8\alpha)-A^2/(2\alpha)\}.
\]
Only \(|a|\le1/2\) was used above \(A\). Including the truncation and elementary term, the combined error at both centers is less than \(7.10\times10^{-9}\). [Platt, *Isolating some non-trivial zeros of zeta*, finite range and accuracy](https://research-information.bris.ac.uk/ws/files/78836669/platt_zeta_submitted.pdf#page=2)

The 4,948 positive ordinates below \(T\) give the following enclosures of the signed conjugate-pair sum
\[
 Z(w)=-\sum_{0<\gamma\le T}\frac{\cos(\gamma w)+2\gamma\sin(\gamma w)}{1/4+\gamma^2}\,e^{-\gamma^2/(2\alpha)}.
\]
They are \(1.01568<Z(w_+)<1.01569\) and \(-0.12004<Z(w_-)<-0.12003\). At the positive center, the normalized prime-power correction is below \(1.000001\) throughout the support, by \(\psi(x)-\vartheta(x)\le\vartheta(\sqrt x)+3x^{1/3}\) and \(|\vartheta(y)-y|\le 1.5423\cdot10^{-9} y\) for \(y\ge e^{200}\). The truncated Gaussian has mass at most one. At the negative center use \(\vartheta\le\psi\). The compact averages therefore give a positive point for \(\vartheta(x)-x\) in the first interval and a negative point in the second. Between them the function has only upward jumps and slope \(-1\) elsewhere. At a downward crossing \(y\) put \(N=\lfloor y\rfloor\). Then \(\vartheta(N)=y\), which proves selection with \(e^{22122.71824}-1<N<e^{22128}\) and the stated range of \(v\). [Platt and Trudgian, equations (4) and (9)](https://arxiv.org/pdf/1407.1914)

The numerical input is the 208,215-byte, 5,000-row LMFDB plain-text export starting at index 1, SHA-256 `306c5e211e203cd9505078a60ef2de86754defa0c4e0c90ffadecbc4b68fea20`. Its source documents an absolute error \(2^{-102}\) and a Turing completeness check. The binary reader reconstructs an indexed ordinate on a \(2^{-101}\) grid. The formatter prints \(32+\lfloor\log_{10}\gamma\rfloor\) significant digits, hence 31 places after the decimal point. We enlarge each printed decimal by \(2^{-98}\), which exceeds the stored error plus one last displayed decimal unit. [LMFDB data provenance](https://www.lmfdb.org/zeros/zeta/Source) · [Indexed binary reader, pinned source](https://github.com/LMFDB/lmfdb/blob/7120b3e5ea7dc48892e8978853309c04eb868740/lmfdb/zeros/zeta/platt_zeros.py#L75) · [Text conversion, pinned source](https://github.com/LMFDB/lmfdb/blob/7120b3e5ea7dc48892e8978853309c04eb868740/lmfdb/zeros/zeta/zetazeros.py#L96)

The fixture also verifies the low ordinates directly. It evaluates the real Hardy function \(\Re(e^{i\theta(y)}\zeta(1/2+iy))\) at both endpoints of each of the 4,948 disjoint enclosures, with \(\theta(y)=\Im\log\Gamma(1/4+iy/2)-(y/2)\log\pi\). Each product of endpoint values is strictly negative. The independent FLINT count gives \(N(5400)=4948\) with multiplicity, so each interval contains exactly one simple zero and all positive ordinates through 5400 are covered. Rows 4948 and 4949 straddle 5400. The negative ordinates enter by complex conjugation. Only the intermediate range \(5400<|\gamma|\le200000\) uses Platt's published finite critical-line verification. Save the linked export once as `zeros.txt` and run `python scripts/verify_selected_retained_prime_window.py zeros.txt` with python-flint 0.9.0. Once the input is local, the fixture runs offline. Ball replays at 128 and 192 bits passed. [Exact zero table](https://www.lmfdb.org/zeros/zeta/list?N=1&limit=5000) · [FLINT zero counting](https://flintlib.org/doc/acb_dirichlet/zeta-zeros.html) · [Verification fixture](../../../scripts/verify_selected_retained_prime_window.py)

## Mass of the actual retained pairs

For \(\xi_0=(\sqrt5-1)/2\), any integer \(j\ge1\) and its nearest integer \(m\) to \(j\xi_0\) satisfy
\[
 1\le |m^2+mj-j^2|\le \|j\xi_0\|(\sqrt5j+1/2).
\]
Thus \(\|j\xi_0\|>1/(3j)\). In any real interval of length \(H\ge1\), the points \(d\xi_0\) at the integer shifts are mutually separated by at least \(1/(3H)\), so at most \(1+3pH\) lie on an arc of length \(p\). The same bound holds for \(1\le H\le D\) whenever \(\|\xi-\xi_0\|<1/(100D^2)\), by the displayed stronger spacing constant. Take \(D=\lceil e^{50000}\rceil\) to cover both finite windows and every possible selected start above within \((33199,33208)\). This open set intersects the full-measure class in the phase-discrepancy theorem. No claim of membership of \(\xi_0\) in that class is needed.

Put \(P_t=\#\{q\text{ prime}:x<q\le e^hx\}\), and \(M=\int_{b-1}^b P_t\,dt\). Each prime with \(b-3/4<\log q\le b-1/4\) contributes \(h\) to \(M\). By the preceding explicit bound on \(\vartheta\), the difference of its values at these two endpoints in the prime variable exceeds \(e^b/4\). Each prime contributes at most \(b\) to that difference, and therefore
\[
                        M\ge h e^b/(4b).
\]
This uses a mean count even if some individual windows contain fewer primes.

Partition the circle into \(\lceil2/p\rceil\le3/p\) equal arcs. By Cauchy–Schwarz the number of ordered pairs of primes in the same arc of the prime phases \(q\xi\), including equal primes, is at least \(pP_t^2/3\). Their difference satisfies the rotation mask. Let \(H=e^{0.99b}\). On the terminal interval \([b-1,b]\), both the forbidden small shifts and the top rim range over intervals of positive shifts of length at most \(H\), since \(x^{0.99}\le H\) and \(\Delta\le H\). For each first prime the spacing bound costs at most \(2(1+3pH)\) partners for each forbidden interval, allowing both orientations. The diagonal costs one. Integration and another Cauchy–Schwarz show that the ordered prime-pair count after both cuts has integral at least
\[
             pM^2/3-(5+12pH)M\ >\ pM^2/6,
\]
since \(M>1000 H\) and \(p M>1000\). Indeed \(\log(M/H)\ge b/100-\sqrt v-\log(4b)\), and \(\log(pM)\ge b-\sqrt v-v/\log v-\log(4b)\). Both exceed \(\log1000\) throughout the stated ranges. Multiplying by the lower bound \((b-1)^2/(h^2 e^b)\) for the weight on that interval gives a mass greater than \(p e^b/100\). Counting both orientations is exactly the factor two used with positive shifts in the centered statistic.

There is also a phase-uniform version for every sufficiently late start. Without spacing, each forbidden interval costs at most \(2(H+1)\) partners per first prime. With the same \(p=e^{-v/\log v}\), one has \(pM/H\to\infty\) uniformly in the two lengths because \(b/100-\sqrt v-v/\log v-\log(4b)\to\infty\). The same positive lower bound follows for every fixed or varying \(\xi\), including along any cofinal selected sequence. This concerns the uncentered pair term.

Write \(g_n=1/\log n\), \(a_n=\mathbf1_{\mathbb P}(n)-g_n\), and \(B(n,d)=a_na_{n+d}-(\mathfrak S(d)-1)g_ng_{n+d}\), using the ordinary prime-pair singular series. The finite signed statistic is
\[
 S_{v,b}(\xi)=2\int_v^b\frac{t^2}{h^2x}\sum_{d\text{ in the mask}}\sum_{x<n\le e^hx-d} B(n,d)\,dt.
\]
For its upper bound, \(|B(n,d)|\le5\) follows from \(\mathfrak S(d)\le3(1+\log d)^2\), \(d\le U<x\) and \(n,n+d>x\). There are at most \(U+1\le3hx\) possible first integers per shift. For each \(\xi\) in the spacing range above, the number of accepted positive shifts is at most \(1+3pU\le8phx\), using \(hx\le U\le2hx\) and \(phx\ge1\) throughout. Consequently the integral of the doubled absolute coefficients on the mask is at most
\[
 240 p\int_v^b t^2 e^t\,dt < 240 b^2 p e^b < e^{b-3160}.
\]
The complete centered sum includes both one-prime marginals and the singular-series subtraction. Its absolute upper bound is exponential on these finite windows, while the pair mass proves that the retained domain actually contains ordinary prime pairs. The finite bound uses the indicated open set of phases. Arbitrarily close to zero there are also generic phases retaining every geometrically eligible shift on these finitely many windows. No uniform finite-onset density saving over all generic phases follows from their almost-sure asymptotics. Lean verification and independent human review of this finite transfer are NOT_RUN. [Coefficient bound and the moving edge](WeilCenteredPrimePairPhases.md#an-upper-band-of-actual-separations)
