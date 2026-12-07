# Finite bounds for the positive short-interval prime-count deficit

grwtsk contributors

Take \(v\ge8\), \(h=e^{-\sqrt v}\), and either \(b=3v/2\) or \(b=v+\log v\). Put \(L=b-v\), \(x=e^t\), and
\[
 Q_h(t)=\frac{t}{h\sqrt x}
 \left(\int_x^{e^hx}\frac{du}{\log u}-[\pi(e^hx)-\pi(x)]\right),
 \qquad P_h(v,b)=\int_v^b (Q_h(t))_+\,dt.
\]
For example, \(P_h(29,43.5)<3022\) and \(P_h(40,40+\log40)<1961\). Both estimates hold for the ordinary, unweighted count on the whole stated window. They use verified finite bounds on the prime counting functions. [Cofinal criterion and normalization](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts)

## A bound from the Chebyshev function

Suppose \(b+h\le19\log10\). Then
\[
 \frac{P_h(v,b)}{L}
 \le 0.95\left(\frac1h+\frac1L\right)
       +1.95\,\frac{e^{h/2}-1}{h}+\frac{1.95 e^{h/2}}{v}.                 \tag{1}
\]
Büthe's Theorem 2, (1.6)–(1.7), gives \(0.05<f(t)\le1.95\) for \(f(t)=e^{-t/2}(e^t-\vartheta(e^t))\) on this range, since \(e^v>1423\). Partial summation of \(d(u-\vartheta(u))/\log u\) on \((e^t,e^{t+h}]\) gives the exact identity
\[
 Q_h(t)=\frac{c(t)f(t+h)-f(t)}h+
       \frac{t}{h}\int_0^h\frac{e^{s/2} f(t+s)}{(t+s)^2}\,ds,\qquad
 c(t)=e^{h/2}\frac{t}{t+h}.
\]
The ordinary prime at the left endpoint is excluded and a prime at the right endpoint is included. We have \(1\le c(t)\le e^{h/2}\) for \(t\ge2\). The second term is at most \(1.95e^{h/2}/v\). [Büthe, *An analytic method for bounding* \(\psi(x)\), Theorem 2](https://arxiv.org/pdf/1511.02032#page=2)

For any measurable \(m\le f\le M\) on \([v,b+h]\), write \(\Delta f(t)=f(t+h)-f(t)\). Then
\[
 \int_v^b(\Delta f(t))_+dt
 =\frac12\int_v^b(|\Delta f(t)|+\Delta f(t))dt
 \le \tfrac12(M-m)(L+h).                                                 \tag{2}
\]
Indeed the signed integral is the difference between the integrals on \([b,b+h]\) and \([v,v+h]\). Applying (2) to Büthe's bounds and adding \((c(t)-1)f(t+h)/h\) as an upper allowance proves (1). This halves the leading \(1.90/h\) from bounding each increment separately. For \(L\) an even multiple of \(h\), an abstract \(f\) alternating between \(m\) and \(M\) on successive intervals of length \(h\) attains positive increment mass \((M-m)L/2\). Improving that leading coefficient further requires information about the actual changes of the prime discrepancy.

For the two windows in the introduction, (1) gives upper bounds of \(3021.043\) and \(1960.588\) on the integrals, respectively. In particular \(\log(1+P_h)/v<0.2764\) and \(<0.1896\). These are evaluations of (1), with its range condition checked at \(b+h\).

## Longer intervals from the prime counting function

Johnston gives \(|\pi(x)-\operatorname{li}(x)|\le a\sqrt{x}\log x\) on the ranges below, using the verification of RH through height \(3\cdot10^{12}\). For \(b+h\le\log X_{\max}\), set \(M=a(b+h)^2\). Then \(g(t)=te^{-t/2}(\operatorname{li}(e^t)-\pi(e^t))\) lies in \([-M,M]\) on \([v,b+h]\), and \(hQ_h(t)=c(t)g(t+h)-g(t)\). Equation (2) gives
\[
                       \frac{P_h(v,b)}L\le M\left(\frac{e^{h/2}}h+\frac1L\right). \tag{3}
\]
The logarithmic-integral convention adds a constant to both endpoints of the deficit and cancels there. The bounds used for \(g\) take Johnston's \(\operatorname{li}\) convention. Johnston also states that his theorems cover ordinary endpoint counts. [Johnston, Theorems 3.2 and 4.1, including Table 2](https://arxiv.org/pdf/2109.02249)

| \(a\) | \(X_{\max}\) | Valid starts \(v\) for \(b=3v/2\) | Valid starts \(v\) for \(b=v+\log v\) |
|---:|---:|---:|---:|
| \(1/(8\pi)\) | \(1.101\cdot10^{26}\) | \(8\le v\le39.97\) | \(8\le v\le55.93\) |
| \(1\) | \(2.165\cdot10^{30}\) | \(8\le v\le46.56\) | \(8\le v\le65.66\) |
| \(10^7\) | \(7.375\cdot10^{44}\) | \(8\le v\le68.87\) | \(8\le v\le98.71\) |

The last two columns round the allowable endpoints down. In each case \(b(v)+e^{-\sqrt v}\) increases for \(v\ge8\), so a check at the printed endpoint suffices. The upper coefficient increases in the extended ranges.

## Which cutoffs occur

The finite estimates treat all real starts in their ranges. The uncorrected large-prime reading \(D_N\) uses the extra condition \(0\le\vartheta(N)-N<1\) and the start \(v=\tfrac32\log N+(B+\tfrac12)\log\log N\), with fixed \(B>0\). Büthe's strict bound \(\vartheta(N)<N\) through \(10^{19}\) implies
\[
 v>\tfrac32(19\log10)+(B+\tfrac12)\log(19\log10)>67.5129 .
\]
Thus neither example, none of the starts in (1), and none in the first two rows of the table come from a selected \(N\). In the last row the same lower cutoff still applies. For \(B\ge1\) it excludes the whole power-window column, and for \(B\ge9\) it excludes both columns. For smaller \(B\), the cited finite sign bound supplies no selected integer beyond \(10^{19}\) in the remaining range. The finite estimates concern \(Q_h\) directly. The ordinary limit along unbounded starts and the additional arithmetic upper bound required there remain as in the cofinal criterion. [Definition and existence of the selected cutoffs](WeilCenteredRampLargePrimeBand.md) · [Return from the unweighted count](WeilCenteredRampPrimeDeficit.md#a-criterion-using-ordinary-prime-counts)

The bounds are analytical consequences of the cited finite verifications. The numerical evaluations in (1) and the table's endpoint conditions were checked with 160-bit ball arithmetic. Lean verification and independent human review of these deductions are `NOT_RUN`.
