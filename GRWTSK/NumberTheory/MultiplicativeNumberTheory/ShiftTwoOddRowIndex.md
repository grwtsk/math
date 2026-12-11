# Exact odd-row indexing for the reduced shift-two arithmetic core

Local attribution: grwtsk contributors.

The result is a bijection between an ordered fiber of #1884 and a filtered interval of integer indices. It preserves the original port labels, cardinality, and signed weight. The definitions of the fiber, block mask and weights come from the arithmetic core at `95e277aa7e948168e0e9099e2bfc428266abef97`. The checked declarations use those same definitions.

## 1. Data fixed by the source

Write the block as $b=(M,N)$ and the ordered key as $\theta=((n_1,n_2),(d_1,d_2))$. Put $L=\log X$, $H=\mathrm{windowWidth}(X)$, $V=\lfloor X^{1/10}\rfloor$, and $D=\mathrm{divisorCutoff}(X)$ as defined in the source. Work on positive dyadic scales and positive columns. For the core require the following key conditions:

- $N\le n_i<2N$, $V<n_i$, both $n_i$ odd, and $n_1\ne n_2$.
- $1\le d_i\le D$, and both $d_i$ squarefree.
- With $g=\gcd(d_1,d_2)$, require $g\le L^{32}$ and $X^{1/20}g<2|n_1-n_2|$.

Failure of any condition makes the actual core fiber empty. Also required are odd $d_i$ and $\gcd(n_i,d_i)=1$. Indeed $d_i u_i=mn_i+2$ with $m,n_i$ odd makes both $d_i,u_i$ odd. Any common factor of $n_i,d_i$ divides 2 and divides odd $n_i$. Thus these two checks can be performed before constructing any row. They also apply to raw odd congruences without a known actual port. No condition of mutual coprimality between $d_1,d_2$ is needed.

## 2. Canonical CRT solution and its exact period

Set $\ell=\mathrm{lcm}(d_1,d_2)$ and $P=2\ell$. Let $a_i$ be the least nonnegative residue of $-2n_i^{-1}$ modulo $d_i$, with residue 0 modulo 1. The divisibility $d_i\mid mn_i+2$ is equivalent to $m\equiv a_i\pmod{d_i}$. The congruences are compatible exactly when
$$
a_1\equiv a_2\pmod g
\quad\Longleftrightarrow\quad
n_1\equiv n_2\pmod g.
$$
Necessity of the first congruence follows by reducing both modulo $g$. For the equivalence, multiply the residue congruence by $n_1n_2$, a unit modulo $g$. This gives $-2n_2\equiv-2n_1\pmod g$. Since $g$ is odd, multiplication by $-2$ is invertible. For $g=1$ both congruences hold automatically.

Here is a construction proving sufficiency. Set $s=d_1/g$, $q=d_2/g$. As $(s,q)=1$, define
$$
j=\left[\frac{a_2-a_1}{g}s^{-1}\right]_q,
\qquad c=a_1+d_1j ,
$$
where $[\,\cdot\,]_q$ is the least nonnegative residue, and $j=0$ for $q=1$. The difference in the numerator is a **signed integer**. Now $c\equiv a_1\pmod{d_1}$ and $d_1j\equiv a_2-a_1\pmod{d_2}$, so $c$ solves both congruences. The inequalities $0\le a_1<d_1$ and $0\le j<q$ give $0\le c<d_1q=\ell$. Any two solutions differ by a multiple of each $d_i$, hence of $\ell$, and adding $\ell$ preserves both congruences.

The integer $\ell$ is odd. Exactly one of $c,c+\ell$ is odd. Define
$$
r=\begin{cases}
c & c\text{ odd},\\
c+\ell & c\text{ even}.
\end{cases}
$$
Then $1\le r<P$, and the odd congruence solutions are **exactly**
$$
m_k=r+Pk \qquad(k\in\mathbb Z).
$$
Indeed the parity switches on each step of $\ell$, and $P$ preserves it. Every positive period of the raw solution set is divisible by $\ell$ and even, so its least positive period is $P$. For natural rows, $k\ge0$ and $k=(m-r)/P=\lfloor m/P\rfloor$. With $d_1=d_2=1$ the construction gives $P=2,r=1$.

## 3. Exact radial clipping and the actual bijection

Use ordinary integer floors, including for negative lower endpoints. Write the integer row clip as $[A,B)$, where
$$
\begin{aligned}
 A&=\max\left(M,V+1,\left\lfloor\frac{X-H}{n_1}\right\rfloor+1,
                         \left\lfloor\frac{X-H}{n_2}\right\rfloor+1\right),\\
 B&=\min\left(2M,\left\lfloor\frac{X}{n_1}\right\rfloor+1,
                       \left\lfloor\frac{X}{n_2}\right\rfloor+1\right).
\end{aligned}
$$
Both factors must satisfy $X-H<mn_i\le X$. These strict lower and weak upper inequalities give exactly the floors displayed. This argument works even if $H>X$. Define
$$
k_0=\left\lceil\frac{A-r}{P}\right\rceil,\qquad
k_1=\left\lceil\frac{B-r}{P}\right\rceil,\qquad
K=\max(0,k_1-k_0).
$$
Since $A,B\ge1$ and $r<P$, the two endpoints are nonnegative. Solving $A\le r+Pk<B$ over integers gives $k_0\le k<k_1$. Thus $K$ is the exact unfiltered capacity, also when the window is empty. Equivalently the number of natural indices below a row endpoint $t\ge0$ is zero for $t\le r$ and $1+\lfloor(t-1-r)/P\rfloor$ otherwise. This is the convention used in the Lean candidate.

For each such index put
$$
u_i(k)=\frac{m_kn_i+2}{d_i}=b_i+\alpha_i k,\qquad
 b_i=\frac{rn_i+2}{d_i},\qquad \alpha_i=\frac{2\ell n_i}{d_i}.
$$
All coefficients are integers. Retain the set
$$
J_\theta=\{k_0\le k<k_1:
  \gcd(d_1,u_1(k))=\gcd(d_2,u_2(k))=1,\quad u_1(k)\ne u_2(k)\}.
$$
If the key fails a preliminary test or the CRT compatibility check, define $J_\theta=\varnothing$.

**Theorem.** The map
$$
k\longmapsto p(k)=
\bigl((((m_k,n_1),d_1),u_1(k)),\ (((m_k,n_2),d_2),u_2(k))\bigr)
$$
is a bijection from $J_\theta$ to $\mathrm{crtFiber}(X,b,\theta)$.

*Proof.* For a retained index, the endpoints and parity put both original pairs in the block mask. The divisor cut, divisibility, squarefreeness, and the two gcd tests put the reconstructed labels in the original `ports` image, whose last component is the unique quotient. They have the same row, distinct columns, and distinct cofactors, as required by `genuinePairs`. The two key inequalities place the pair in `corePairs`, and its ordered key is $\theta$. Conversely take a literal fiber member. Its two port equations force the raw CRT congruences, its common row is odd, and both mask memberships force $A\le m<B$. Euclidean division gives the unique $k=\lfloor m/P\rfloor$ in the displayed interval. Its quotients are forced to equal the original cofactors. Port admissibility and genuineness give exactly the remaining tests. These two constructions are inverse. ∎

In particular,
$$
\#\mathrm{crtFiber}=|J_\theta|,\qquad
\mathrm{crtFiberValue}(X,b,\theta)=\sum_{k\in J_\theta}\mathrm{pairWeight}(X,p(k)).
$$
The source weight on each port is $\mathrm{sourceWeight}(X,V,(m,n))\,\mathrm{divisorCoefficient}(X,d)\,\mu(u)$. Membership includes rows whose weight is zero. Squarefreeness applies to $d_i$ in the port definition. Imposing squarefreeness of $u_i$ as an additional membership test would change fiber cardinalities and the published short/long partition.

## 4. Capacities, singleton tests, and the residual sieve

The exact capacity $K$ bounds $|J_\theta|$. For $w=\max(0,B-A)$ it gives $|J_\theta|\le\lceil w/P\rceil$. Thus $w\le P$ suffices for at most one row. More exactly $K\le1$ decides whether the raw class has at most one candidate even when $w>P$. For a nonempty raw interval one may take its first row $f=r+Pk_0$; the capacity is $0$ if $f\ge B$ and $1+\lfloor(B-1-f)/P\rfloor$ otherwise. The exact actual singleton test is $|J_\theta|=1$. If $K=1$, it suffices to test the unique candidate. Multiple raw candidates may also yield a singleton.

Put $n_* = \max(n_1,n_2)$. Two distinct actual rows differ by at least $P$, and both products with $n_*$ lie in $(X-H,X]$. Therefore $H\le P n_*$ gives at most one row, **including equality**. More generally $s\ge1$ actual rows imply $(s-1)P n_*<H$ and $(s-1)P\le w-1$. At a singleton the signed value is its pair weight, which can have either sign or be zero.

There is also an exact periodic description of the gcd tests. Since both $d_i$ are squarefree, $\ell$ is squarefree. For every $p\mid d_i$, the coefficient $\alpha_i=2n_i(\ell/d_i)$ is invertible modulo $p$. Thus this prime excludes exactly one residue $-b_i\alpha_i^{-1}\pmod p$ from the index for that side. Let $e_p$ count the distinct excluded residues from both sides, merging coincidences at shared primes. CRT across primes shows that exactly $\prod_{p\mid\ell}(p-e_p)$ indices in each full cycle of $\ell$ consecutive indices pass both gcd tests. This formula includes the empty product when $\ell=1$. Check $u_1\ne u_2$ separately. Equality implies $m(n_1d_2-n_2d_1)=2(d_1-d_2)$. If the coefficient vanishes, distinct columns force distinct divisors, making equality impossible. Otherwise at most one row solves this equation. Incomplete cycles require their actual residues.

## 5. Logarithmic inventory and the aggregate implication

For $X\ge4$, let $s=\lfloor\log_2 X\rfloor$. Suppose $H\le X/2$. A member of a nonempty block gives $X/2\le X-H<mn\le X$ and $MN\le mn<4MN$, hence
$$
X/8<MN\le X .
$$
Writing $M=2^i,N=2^j$, this is exactly $i+j\in\{s-2,s-1,s\}$ as a necessary product-band condition. At fixed $i$ there are at most three $j$. Across all ordered pairs of nonnegative exponents, each diagonal $i+j=t$ has $t+1$ pairs. Consequently
$$
\#\mathrm{blocks}(X)\le(s-1)+s+(s+1)=3s\le\frac{3\log X}{\log 2}.
$$
The strict bound at $X/8$ matters when $X$ is a power of two. The actual width $H=8X\log L/L$ satisfies $H\le X/2$ whenever $L\ge128$, since $16\log128<128$ and $t-16\log t$ increases for $t>16$.

Assume the **published** UniformCoreDispersion with its witnesses $\varepsilon>0,C>0,X_0$. For $X\ge X_0$ and $L\ge128$ each $\sqrt{\max(R_b^{\rm core},0)}\le\sqrt C\,X/L^{2+\varepsilon/2}$. With the source normalization this yields
$$
0\le\gamma(X)=\frac{L}{X}\sum_b\sqrt{\max(R_b^{\rm core},0)}
\le\frac{3\sqrt C}{\log 2}\, L^{-\varepsilon/2}.
$$
Thus $\gamma\to0$. The source's strict-margin proposition also requires a positive threshold. Here this follows unconditionally from its literal products. For the singular constant the factors at primes $p\ge3$ are $1-1/(p-1)^2$, and the product over **all** integers $3\le n\le Y$ telescopes to $Y/[2(Y-1)]$. Omitting composite factors increases the product. The prime product therefore converges to at least $1/2$, and the prefactor 2 gives $\mathrm{singularConstant}\ge1$. For the squarefree density all factors belong to $(0,1]$ and the factor at 2 equals $1/2$. The product converges, for example by $\sum_{p}1/[p(p-1)]\le\sum_{n\ge2}1/[n(n-1)]<\infty$. These monotone finite products agree with the indexed infinite products since nonprime factors equal one. Hence $\mathrm{squarefreeDensity}\le1/2$. With outer density $2/\pi$ and the factor $1/e$ in the source, $T=\mathrm{aggregateThreshold}\ge\pi/(4e)$.

Take $\eta=\pi/(8e)$. For every natural $B_0$ choose any natural $X\ge\max(B_0,X_0)$ with
$$
\log X\ge\max\left(128,
\left(\frac{24e\sqrt C}{\pi\log2}\right)^{2/\varepsilon}\right).
$$
Then $\gamma(X)\le\eta\le T-\eta$, exactly the quantifiers in AggregateCoreDispersion. This proves the implication with explicit constants. It leaves the uniform hypothesis as an analytic obligation.

## 6. What this gives for Equation (38)

For a short/long threshold $t\in\mathbb N$, actual cardinals still define the split. If $K\le t$, the key is certainly short. Every long key must have $K>t$, $tP\le w-1$, and $tP n_*<H$. Moreover $m|n_1-n_2|<H$ at each surviving row by subtracting its two products in the same window. These are support restrictions available before any cancellation estimate.

A singleton contributes its full signed pair weight. A bound on a short-sector total therefore needs either sufficient total absolute mass or a signed estimate across keys and rows. Reversing the ordered pair preserves the product of its two weights and gives the same sign. On long fibers the exact object is a sum of $\mu(b_1+\alpha_1 k)\mu(b_2+\alpha_2 k)$ times the original radial and divisor coefficients on the retained indices. With the odd-row step the affine determinant is $\alpha_1b_2-\alpha_2b_1=4(n_1-n_2)/g$, by substituting the displayed $\alpha_i,b_i$ and $\ell=d_1d_2/g$. The source's determinant for the $\ell$-step is $2(n_1-n_2)/g$; its core cutoff is unchanged. Local gcd exclusions and this nonzero determinant give no signed correlation bound by themselves. Growing coefficients and clipped lengths remain in any uniform estimate.

Equation (38) bounds the full remainder in each block by $O(X^2/L^{10})$. The uniform-to-aggregate implication above needs the exponent $4+\varepsilon$ on the core. The published quantifier $\exists\varepsilon>0$ supplies no exponent 10 in general. For example, summing per-block absolute estimates of order $X^2/L^{10}$ for the short, long, and two exceptional sectors would be sufficient by the source's exact partitions. Other approaches may exploit cancellation between sectors. The finite identities here prove neither the needed signed bounds nor a twin-prime theorem.

## 7. Reproduction and verification status

At $X=1024$, $M=64,N=4$, take $(n_1,n_2)=(5,7)$ and $(d_1,d_2)=(3,5)$. Here $V=2$, $D\ge32$ by the radius definition, and $6<\log1024<7$ implies $8\log\log1024>\log1024$, so $H>X$. Thus the radial inequalities preserve the positive row interval $[64,128)$. Both core thresholds hold since $g=1$ and $X^{1/20}=\sqrt2<4$. One obtains $a_1=2\pmod3$, $a_2=4\pmod5$, $c=14$, $r=29$, $P=30$ and $[k_0,k_1)=[2,4)$.

| $k$ | $m$ | $u_1$ | $u_2$ | $(\gcd(d_1,u_1),\gcd(d_2,u_2))$ | Actual fiber |
|---:|---:|---:|---:|---|---|
| 2 | 89 | 149 | 125 | $(1,5)$ | Excluded |
| 3 | 119 | 199 | 167 | $(1,1)$ | Included |

From the repository root, run `python3 verification/shift_two_odd_rows.py` with Python 3.10 or later. It compares the independent forward scan and CRT enumeration at 142,805 combinations, including incompatible keys, even inputs, empty windows, rational widths, modulus one, and repeated divisors. It checks 1,225 full periods and 509 inventories, and reports the example above. These checks use exact integer and rational arithmetic; the proof above justifies the equivalent integer window used for the literal example. The generic scan isolates the row-dependent tests and assumes any desired key-only block/core cuts have already been applied. The finite verification fixture is [shift_two_odd_rows.py](../../../verification/shift_two_odd_rows.py).

### Lean statements and reproduction

All theorem names below have the prefix `GRWTSK.NumberTheory.MultiplicativeNumberTheory`. [Odd-row indexing](ShiftTwoOddRowIndex.lean) · [Dyadic inventory](ShiftTwoBlockInventory.lean) · [Shared arithmetic core](ShiftTwoArithmeticCore.lean)

| Module | Theorems | Conclusion |
|---|---|---|
| `ShiftTwoOddRowIndex` | `column_compatibility`, `odd_class`, `raw_class` | The compatible divisibility equations and oddness impose one class modulo twice the lcm. |
| `ShiftTwoOddRowIndex` | `clip_iff`, `canonical_clipped_fiber`, `quotient_at_index` | Intersecting both strict lower and inclusive upper radial windows with the row cuts gives an exact half-open interval. Reconstructing a pair from a retained index gives the original fiber and division of its row by the period recovers the index. |
| `ShiftTwoOddRowIndex` | `exact_card_and_capacity`, `signed_index_sum` | The retained index count equals the actual cardinality, and the reindexed sum uses the original signed pair weight. |
| `ShiftTwoOddRowIndex` | `actual_odd_period`, `singleton_of_odd_radial_width` | Any two actual rows agree modulo the doubled period. A width at most that period times the larger column gives cardinality at most one, including equality. |
| `ShiftTwoBlockInventory` | `blockBand`, `blocks_card_le`, `blocks_card_le_three_log2` | Under $H\le X/2$ the strict product band gives at most three column scales per row. If $X\ge1$, the actual column cut forces $n\ge2$ and excludes row scale $2^{\lfloor\log_2 X\rfloor}$, giving the bound $3\lfloor\log_2 X\rfloor$. |
| `ShiftTwoBlockInventory` | `gamma_uniform_three_log2` | Given a nonnegative normalization, $q\ge0$ and a blockwise bound $R_b^{\rm core}\le q^2$, multiply the sharp count by the normalization and $q$ to bound $\gamma(X)$. |

The diagonal count in section 5 gives a second derivation of the inventory constant. The Lean proof instead injects each block into its row scale and its column exponent modulo three. Two columns in one row with different exponents in the same residue class would differ by a factor of at least eight, contradicting the strict product band.

Lean 4.34.1 (compiler commit `5045d0056413266e57c625dcd7c365b10e377c52`) elaborated both result modules and their eight repository prerequisites against Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. All three revised Lean files compiled without diagnostics. Fresh `leanchecker` processes replayed each revised module against its imports. Lean’s `#print axioms` covered every public theorem in the two result modules (24 indexing, 5 inventory). The union was `propext`, `Classical.choice` and `Quot.sound`.

A second replay started with an empty Lean kernel environment. It selected all 56 theorem constants under the two result namespaces, including generated declarations, and traversed their types, proof terms, definitions, and inductive dependencies. The resulting closure comprised 18,006 declarations. The replay rejected unsafe or partial declarations and admitted only the three axioms listed above. Every selected theorem was present in the rebuilt environment. The repository fixture performs this check with `lake env lean --run verification/shift_two_odd_rows_kernel.lean` after the module build. [Kernel replay fixture](../../../verification/shift_two_odd_rows_kernel.lean)

From a checkout with the pinned dependencies, the module replays are reproducible with the following commands.

```sh
ns=GRWTSK.NumberTheory.MultiplicativeNumberTheory
lake build "$ns.ShiftTwoOddRowIndex" "$ns.ShiftTwoBlockInventory"
for m in ShiftTwoArithmeticCore ShiftTwoOddRowIndex ShiftTwoBlockInventory; do
  lake env leanchecker -v "$ns.$m" || exit 1
done
```

For the same transitive axiom check, generate one `#print axioms` command per public theorem.

```sh
dir=GRWTSK/NumberTheory/MultiplicativeNumberTheory
ns=GRWTSK.NumberTheory.MultiplicativeNumberTheory
{
  for m in ShiftTwoOddRowIndex ShiftTwoBlockInventory; do
    echo "import $ns.$m"
  done
  for m in ShiftTwoOddRowIndex ShiftTwoBlockInventory; do
    awk -v mod="$ns.$m" '/^theorem / { print "#print axioms " mod "." $2 }' "$dir/$m.lean"
  done
} | lake env lean --stdin
```

The Euler-product estimates and the limiting implication in section 5 are analytic arguments in this note. The signed dispersion estimate required by Equation (38) remains open. Independent mathematical review of this extension is `NOT_RUN`.

[Issue #1884 and publication record](https://github.com/grwtsk/math/issues/1884#issuecomment-7581201340) · [Arithmetic core](https://github.com/grwtsk/math/blob/95e277aa7e948168e0e9099e2bfc428266abef97/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoArithmeticCore.lean) · [Cofactor ports](https://github.com/grwtsk/math/blob/95e277aa7e948168e0e9099e2bfc428266abef97/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorPorts.lean) · [Radial window and coefficients](https://github.com/grwtsk/math/blob/95e277aa7e948168e0e9099e2bfc428266abef97/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoRadialSource.lean)
