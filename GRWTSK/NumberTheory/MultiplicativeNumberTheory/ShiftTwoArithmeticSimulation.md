# Finite audit of the shifted Möbius arithmetic source

Authors: grwtsk contributors

## Status and scope

This directory contains a runnable finite simulation of the arithmetic source
used in Equation (38), together with independently evaluated finite interval
enclosures. It does **not** establish the uniform asymptotic bound

\[
|\mathcal R(X;M,N)|\ll X^2/(\log X)^{10}.
\]

The simulation retains the actual Möbius signs, truncated Mangoldt weights,
binomial/exponential radial window, odd-divisor centering, finite ports,
cofactor labels, and explicit progression masks. No random-sign replacement,
unweighted surrogate, or fitted cancellation constant is used.

The source definitions are pinned to commit
`da153571426c6e32a82964da26bcdc0a5cf515c6` in `grwtsk/math`:

- `GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoRadialSource.lean`
- `GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorCollisions.lean`
- `GRWTSK/FunctionalAnalysis/QuinticRadialKernel.lean`

This arithmetic source is independent of the new quantum compiler commit
`bc32977584864b4fe12d752b08459fd77169331d`. The port packet is suitable for
checking any proposed compiler-to-arithmetic mapping. It is not itself a
translation of arbitrary real weights into an H/T/CNOT circuit.

## Reproduce

The run used Python 3.12, NumPy 2.3.5 and mpmath 1.3.0. From this directory:

```bash
python radial_arithmetic_simulator.py
```

The default command evaluates 24 blocks at six integer scales, writes the full
port inventories for two small blocks, and independently evaluates the small
blocks by interval arithmetic at 70 and 100 decimal digits. On the available
runtime it completed in approximately four seconds. The exact runtime and
source-file hash are recorded in `results/manifest.json`.

For a smaller independent run:

```bash
python radial_arithmetic_simulator.py --xs 1024 --interval-digits 70 100 --out alternate_results
```

The outputs are:

- `results/arithmetic_sweep.json`: all parameters, explicit masks, port counts,
  signed values, collision terms, total variation, target scales, and numerical
  reconstruction diagnostics;
- `results/summary.csv`: a compact table of the same block statistics;
- `results/ports_X1024_balanced.json`: stable port identifiers, actual
  coefficient factors, exact integer labels, and the pair inclusion rule;
- `results/ports_X1024_balanced_fixed_AP.json`: a progression example with an
  empty distinct-column pair family;
- `results/interval_audit.json`: independent interval enclosures, exact binary
  interval endpoints, reconstruction checks, and binary64 error enclosures;
- `results/manifest.json`: reproducibility metadata and output hashes.

## Precise finite specialization

For integer \(X\), write \(L=\log X\), and use exactly

\[
h=L^{-32},\quad
R=\left\lceil\sqrt X\exp((\log L)^2)\right\rceil,\quad
D_0=\lfloor R e^{2h}\rfloor,\quad
k=\lfloor L\rfloor+1,\quad
H_X=8X\log L/L.
\]

For these experiments the truncation threshold is explicitly chosen to be
\(V=\lfloor X^{1/10}\rfloor\). It is not optimized after looking at the signs.
The integer floors of rational powers are determined by exact integer power
comparisons, which handle perfect powers without a floating point boundary
ambiguity. The radius, divisor cutoff and logarithmic floor are checked using
interval endpoints.

The two block shapes are:

\[
M_{\rm bal}=\lfloor\sqrt{X/2}\rfloor,\qquad
M_{\rm large}=\lfloor X^{7/10}\rfloor,\qquad
N=\lfloor X/(2M)\rfloor.
\]

The original pair set for each finite experiment is explicitly

\[
M\le m<2M,\quad N\le n<2N,\quad m,n\text{ odd}.
\]

Each block is evaluated both with this mask and with the additional, fixed
restrictions \(m\equiv1\pmod3\), \(n\equiv1\pmod5\). These are specified
examples of the source's supplied admissible set \(\mathcal I\); this finite
audit does not quantify over every admissible set or every progression. The
radial support is then imposed exactly as in the source.

The actual coefficient is

\[
b_{m,n}=\beta_V(n)w_X(mn),\qquad
\beta_V(n)=\sum_{c\mid n,\ c>V}\Lambda(c),
\]

\[
w_X(t)=e^{-t/X}\frac{\binom{t}{k}}{\binom{X}{k}}
\mathbf1_{X-H_X<t\le X}.
\]

The prime-power multiplicities defining \(\beta_V\) are exact integers.
Both binomial coefficients are calculated exactly before evaluating their
ratio. Divisor factorizations, \(\mu\), \(\varphi\), squarefreeness,
coprimality, and progression membership are computed with integer arithmetic.

## Stable quintic kernel

At these scales \(h\) is between approximately \(10^{-27}\) and \(10^{-37}\).
Subtracting five raw quintic values and dividing by \(h^4\) would be
numerically meaningless. The implementation uses the proved piecewise
formula

\[
Q_h(x)=x\ (x\ge2h),\qquad Q_h(x)=0\ (x\le-2h),
\]

and, for \(u=|x|/h\le2\),

\[
Q_h(x)=x_++hE(u).
\]

For \(1\le u\le2\), \(120E(u)=(2-u)^5\). For \(0\le u\le1\), the
positive Bernstein form is

\[
120E(u)=28(1-u)^5+80u(1-u)^4+80u^2(1-u)^3
+40u^3(1-u)^2+10u^4(1-u)+u^5.
\]

In particular, \(Q_h(0)=7h/30\), which is retained even though it is tiny.
The interval implementation separately certifies that every divisor other
than \(d=R\) lies outside the transition zone; it raises an error instead of
guessing a branch if this cannot be decided. It uses the exact central value
for \(d=R\).

Set

\[
q_h(d)=Q_h(\log R-\log d),\quad
W_h=\sum_{d\le D_0,\ d\text{ odd}}\frac{\mu(d)}{\varphi(d)}q_h(d),
\quad a_h(d)=q_h(d)-W_h\mathbf1_{d=1}.
\]

The center includes **all** odd divisors through \(D_0\), not merely divisors
encountered in the active source pairs.

## Ports, collision removal, and total variation

For each active original pair, the finite port inventory is exactly

\[
p=(m,n,d,u),\quad du=mn+2,\quad 1\le d\le D_0,
\quad d\text{ squarefree},\quad(d,u)=1.
\]

The packet retains ports with \(\mu(u)=0\); their signed contribution is
exactly zero. The coefficients are

\[
c_p=b_{m,n}a_h(d),\qquad f_p=c_p\mu(u).
\]

The source reconstruction is independently checked against

\[
Z_{m,4}=\sum_n b_{m,n}\mu(mn+2)
\left(\sum_{d\mid mn+2,\ d\le D_0}\mu(d)q_h(d)-W_h\right).
\]

The energies are

\[
H_{44}=M\sum_m\left(\sum_{p\in\mathcal P_m}f_p\right)^2,
\qquad
D_{\rm cof}=M\sum_{m,u}\left(\sum_{p\in\mathcal P_{m,u}}f_p\right)^2,
\]

\[
D_n=M\left(\sum_{m,n}\left(\sum_{p:n_p=n}f_p\right)^2
-\sum_p f_p^2\right).
\]

The exact ordered pair remainder is

\[
\mathcal R=M\sum_{m}\sum_{\substack{p,q\in\mathcal P_m\\n_p\ne n_q,\ u_p\ne u_q}}f_pf_q
=H_{44}-D_{\rm cof}-D_n.
\]

The signed same-column term \(D_n\) can be negative; it is not replaced by an
absolute bound in these computations. Efficient aggregation evaluates the
right hand side. The small case separately enumerates the literal retained
ordered pairs and verifies the identity. For each such pair it checks the
CRT compatibility and the exact affine determinant

\[
\alpha_1b_2-\alpha_2b_1=2(n_1-n_2)/(d_1,d_2)\ne0.
\]

The true retained total variation and the larger all-pair absolute energy are
reported separately:

\[
T=M\sum_{\substack{m,p,q\\n_p\ne n_q,\ u_p\ne u_q}}|f_pf_q|,
\qquad
B=M\sum_m\left(\sum_{p\in\mathcal P_m}|f_p|\right)^2,
\qquad |\mathcal R|\le T\le B.
\]

The inclusion-exclusion formula for \(T\) is the same row/cofactor/column
formula with \(f_p\) replaced by \(|f_p|\). The intersection of an equal-column
class and equal-cofactor class is a single port because \(d=(mn+2)/u\).
The small case also computes \(T\) by literal pair enumeration.

## Selected results

The values below are rounded exploratory values; the JSON files retain more
digits and the finite interval certificates for the smallest scale.

| \(X\) | Block \((M,N)\) | \(H_{44}\) | Signed \(\mathcal R\) | \(T\) | \(\mathcal R/T\) |
|---:|---:|---:|---:|---:|---:|
| 1,024 | (22,23) | 9,579.79486 | 4,812.49607 | 98,291.6706 | 0.0489614 |
| 4,096 | (45,45) | 241,086.553 | 156,219.810 | 4,656,788.29 | 0.0335467 |
| 16,384 | (90,91) | 3,678,124.80 | 2,767,206.21 | 142,327,278 | 0.0194426 |
| 65,536 | (181,181) | 42,019,638.7 | 33,932,494.6 | 3,038,205,295 | 0.0111686 |
| 262,144 | (362,362) | 767,863,665 | 664,359,415 | 76,400,090,201 | 0.00869579 |
| 1,048,576 | (724,724) | 13,193,907,315 | 11,964,766,304 | 1,885,717,462,709 | 0.00634494 |
| 1,048,576 | (16,384,32) | 6,983,761,669 | 2,028,708,774 | 356,742,203,121 | 0.00568676 |

For the smallest balanced block the interval calculation gives

\[
\mathcal R=4812.496074809059782986263958700803054587791\ldots,
\]

\[
H_{44}=9579.794857400256727032748669126906092885367\ldots,
\]

\[
T=98291.67057621824673811141293953016326159786\ldots,
\quad B=166098.1637026716814415508853014909475456424\ldots.
\]

There are 196 ports, including 172 with nonzero signed weight; 3,848 ordered
retained pairs, including 2,944 potentially nonzero pairs; and 1,788 unordered
CRT pair fibers. Of these CRT fibers, 1,736 have only one observed row. Every
compatibility and nonzero affine determinant is checked using integers.
Singleton fibers demonstrate why internal cancellation on every individual
fiber cannot be assumed.

The 100-digit literal interval for \(\mathcal R\) has width below
\(1.9\times10^{-94}\) before human-readable decimal padding. The binary64
\(\mathcal R\) error in this block is approximately \(8.75\times10^{-15}\),
and the \(H_{44}\) error is approximately \(6.68\times10^{-14}\). Repeating
the interval calculation at 70 and 100 digits gives overlapping enclosures.
The interval results depend on the correctness of mpmath's directed interval
arithmetic; they are not Lean proof terms. Exact binary endpoints are included
so that decimal presentation does not obscure the enclosure. The displayed
`width` is the width before the extra outward decimal-text padding.

The fixed progression cases are not all positive. For example,
\(X=4096,M=N=45\) with the specified additional progressions gives
\(\mathcal R\approx-48.3087700\). Some smallest progression blocks have no
distinct-column pair at all. Their exact remainder is zero by the inventory,
even though binary64 subtraction of collision totals can leave tiny roundoff.

## What a quantum estimate would need to certify

For \(T>0\), the exact finite weighted sign probability is

\[
p_+=\frac{1+\mathcal R/T}{2}.
\]

This identity describes the measurement probability obtained if the actual
retained pairs can be prepared with probabilities \(M|f_pf_q|/T\) and the
actual full pair sign. It does not construct that state preparation or compile
the transcendental coefficients into a permitted gate set. In particular, the
sign is \(\operatorname{sgn}(c_pc_q)\mu(u_p)\mu(u_q)\), not just the product
of Möbius signs when the real coefficients can be negative.

If a compiler or estimator returns \(\widehat p_+\) with absolute probability
error at most \(\varepsilon\), then the raw arithmetic error is at most
\(2T\varepsilon\). To obtain the concrete unit target
\(q=X^2/L^{10}\), the requisite certificate is

\[
2T\bigl(|\widehat p_+-\tfrac12|+\varepsilon\bigr)\le q.
\]

For a direct signed expectation estimate of \(\mathcal R/T\), the factor two
is absent. The output therefore reports both `target_over_T` and
`probability_error_budget_for_unit_target=target/(2T)`. A probability promise
of \(1/32\) becomes a raw error of \(T/16\); a signed-expectation promise of
\(1/32\) becomes \(T/32\). These two normalizations must not be mixed.

At \(X=1024\), the actual weighted probability is approximately
\(0.524480691225394\), while the unit-target probability error budget alone
is approximately \(2.0835\times10^{-8}\). At \(X=1,048,576\) in the balanced
block, it is approximately \(1.1121\times10^{-12}\). Computing the weighted
probability accurately preserves its observed value; it does not force that
value to equal one half or prove any uniform logarithmic saving.

## Why these finite data do not close the asymptotic obligation

All tested scales precede the eventual thin-window geometry:

| \(X\) | Actual \(R\) | \(R/X\) | \(H_X/X\) |
|---:|---:|---:|---:|
| 1,024 | 1,359 | 1.32714844 | 2.23452938 |
| 4,096 | 5,691 | 1.38940430 | 2.03746408 |
| 16,384 | 22,393 | 1.36676025 | 1.87347917 |
| 65,536 | 83,649 | 1.27638245 | 1.73561681 |
| 262,144 | 298,997 | 1.14058304 | 1.61829272 |
| 1,048,576 | 1,029,174 | 0.98149681 | 1.51726469 |

The lower radial-window endpoint is negative throughout. Its actual
binomial/exponential decay is retained, but these runs do not sample a thin
terminal interval. In the first five scales the divisor radius even exceeds
every shifted source value in the block. These are exact evaluations of the
given formulas in a finite, preasymptotic regime.

Consequently, large finite ratios \(|\mathcal R|/(X^2/L^{10})\) neither prove
nor disprove an asymptotic big-O statement with an unspecified constant and
threshold. A uniform theorem must still supply one constant and one threshold
covering the growing coefficient family, all required masks, and the aggregate
CRT fibers. This directory supplies reproducible arithmetic inputs, verified
finite identities, and the actual normalization budget for assessing such a
theorem or compiler certificate. It supplies no missing uniform cancellation
estimate.


## Related maintained source

The exact compiler replay and ideal coherent readout are described in [QuantumCompilerSimulation.md](../../ComputerScience/AlgorithmsInComputerScience/QuantumReconstruction/QuantumCompilerSimulation.md). The proved normalization and weighted near-symmetry implications are recorded in [ShiftTwoPhaseCertificates.md](ShiftTwoPhaseCertificates.md). No numerical result file is required to execute the maintained source.
