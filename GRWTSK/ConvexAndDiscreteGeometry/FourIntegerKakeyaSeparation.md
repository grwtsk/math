# Quantitative separation of four-integer Kakeya ellipses

Local source attribution: grwtsk contributors.

## Maintained statement and consumer

Source: [FourIntegerKakeyaSeparation.lean](FourIntegerKakeyaSeparation.lean).
Namespace:
`GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaSeparation`.

For $q=(a,b,c,d)\in\mathbb N_0^4$, retain the published actual ellipse

\[
K_q=\left\{z:\left(\frac{\Re z-\alpha(a)}{\beta(c)}\right)^2+
                    \left(\frac{\Im z-\alpha(b)}{\beta(d)}\right)^2\le1\right\},
\quad \alpha(n)=\frac n{n+1},\quad\beta(n)=2+\frac1{n+2}.
\]

Write $d_H$ for Euclidean Hausdorff distance between nonempty compact planar
sets. The exact finite-height result is

\[
\boxed{\min_{\substack{q\ne q'\\\|q\|_\infty,\|q'\|_\infty\le H}}
  d_H(K_q,K_{q'})=\frac1{(H+1)(H+2)}\quad(H\ge1).}
\]

The finite-height inverse also satisfies

\[
\boxed{\|q-q'\|_\infty\le(H+2)^2d_H(K_q,K_{q'}).}
\]

The consumer is quantitative recovery of a finite coefficient label from its
geometric representation. Compactness and exact injectivity do not supply
height-independent precision. These theorems expose the required precision.

## Formal declaration correspondence

All declarations below belong to the namespace displayed above.

| Declaration | Conclusion |
| --- | --- |
| `parameter_differences_le_hausdorff` | For any two positive axis-aligned ellipses, each center or semiaxis coordinate difference is at most their actual Hausdorff distance. |
| `coordinate_differences_le_hausdorff` | The preceding bound for the four encoded coordinates of `region`. |
| `centerCoord_sub`, `axisCoord_sub` | The exact rational difference formulas for the scalar encodings. |
| `centerCoord_separation`, `axisCoord_separation` | Distinct scalar labels of height at most $H$ have encoded difference at least $1/((H+1)(H+2))$. |
| `region_separation` | The same lower bound for any distinct actual regions in the height box. |
| `hausdorff_same_center_second_axis` | Varying only one semiaxis has Hausdorff cost exactly its change. |
| `sharp_neighbor_separation` | The labels $(0,0,h,0)$, $(0,0,h+1,0)$ attain the lower bound at height $h+1$. |
| `minimum_separation` | The universal lower bound and existence of an attaining pair for every $H\ge1$. |
| `centerCoord_inverse_bound`, `axisCoord_inverse_bound` | Each scalar index has inverse condition bound $(H+2)^2$. |
| `region_inverse_bound` | All four index differences are at most $(H+2)^2d_H$. |
| `eq_of_hausdorff_lt_separation` | Below the exact separation threshold, two finite-height labels are equal. |

`WithinHeight` retains all four natural-coordinate bounds. The formal minimum
statement supplies the attaining labels explicitly, avoiding a convention for
the minimum of an empty family. No distinct pair exists in the height-zero box.

## Complete actual-set proof

Consider an ellipse with center $(x,y)$ and positive semiaxes $r,s$. Its
four extreme coordinate values are

\[
x+r,\quad x-r,\quad y+s,\quad y-s.
\]

For nonempty compact sets at Hausdorff distance $D$, a point of either set
has a nearest point of the other at distance at most $D$. The real and
imaginary coordinate maps are $1$-Lipschitz. Consequently the maximum or
minimum of either coordinate changes by at most $D$. Taking half-sums and
half-differences of the respective extrema gives

\[
\boxed{\max(|x-x'|,|y-y'|,|r-r'|,|s-s'|)\le D.}
\]

This argument is formalized for the actual subsets, using compact attainment
of distance and the previously proved extremal points. It does not replace
Hausdorff distance with a metric on names of sets. Nonemptiness and boundedness
are explicitly supplied, so the real-valued Hausdorff distance's fallback value
on sets at infinite extended distance never enters the proof.

The scalar maps have exact differences

\[
|\alpha(m)-\alpha(n)|=\frac{|m-n|}{(m+1)(n+1)},\qquad
|\beta(m)-\beta(n)|=\frac{|m-n|}{(m+2)(n+2)}.
\]

If $m,n\le H$ are distinct integers, $|m-n|\ge1$. For the center map,
the denominator is at most $(H+1)^2\le(H+1)(H+2)$. For the axis map, one
of the distinct indices is at most $H-1$, so its denominator is at most
$(H+1)(H+2)$. Distinct labels differ in at least one coordinate. Combining
these facts with the actual-set inequality proves the claimed lower bound.

### Sharpness

Changing one axis of a fixed-center ellipse from $r$ to $r'$, with the
other axis unchanged, has Hausdorff distance exactly $|r-r'|$. The extreme
horizontal point proves the lower bound. For the upper bound, map a point
$(x+ru,y+sv)$, $u^2+v^2\le1$, to $(x+r'u,y+sv)$. The displacement
is $|r-r'||u|\le|r-r'|$; the reverse map gives the other directed bound.

At height $H\ge1$, choose

\[
q=(0,0,H-1,0),\qquad q'=(0,0,H,0).
\]

The centers and vertical axes agree, while

\[
|\beta(H-1)-\beta(H)|=\frac1{(H+1)(H+2)}.
\]

This attains the lower bound. Therefore a fixed positive separation scale for
all labels is impossible, and the quadratic precision cost is unavoidable.

### Inverse bound

Multiplying each exact scalar difference formula by its denominator recovers
the corresponding index difference. Every denominator is at most $(H+2)^2$,
and every encoded difference is at most $d_H$. This proves the stated
inverse inequality for each of the four original natural coefficients.

## Further analytical consequences and their exact scope

The following consequences have complete proofs here but are not separate
Lean declarations in the adjacent file.

### Error-tolerant decoding

Let $\widetilde K$ be a nonempty compact observation. At most one label of
height at most $H$ can satisfy $d_H(\widetilde K,K_q)\le\varepsilon$ if

\[
2\varepsilon<\frac1{(H+1)(H+2)}.
\]

Otherwise the Hausdorff triangle inequality would contradict the separation
theorem. The strict threshold is sharp: the ellipse whose differing axis is
the average of the two neighboring axes above is exactly half the separation
from each. Both labels can therefore explain that observation at equality.

### The quadratic precision loss persists among bounded-critical labels

For $s\ge2$, put $H=s(s+1)$. Both labels

\[
q_s=(2s+2,0,H-1,0),\qquad q'_s=(2s+2,0,H,0)
\]

have height at most $H$. Their centered parameters are respectively $-1$
and $0$, both in the proved bounded-critical list. They differ only in the
horizontal axis, and their Hausdorff distance is exactly
$1/((H+1)(H+2))$. Restricting to the union of the twelve bounded-critical
fibers therefore does not improve the worst-case order of separation.

### Improved separation inside one fixed parameter fiber

The companion [FourIntegerQuadraticFibers.md](../DynamicalSystemsAndErgodicTheory/FourIntegerQuadraticFibers.md)
proves that $a,b$ determine $c,d$ within one fixed pair $(A,E)$, and that
bounded-critical labels of height at most $H$ obey

\[
|a-1|,b\le M_*,\qquad M_*=\sqrt{6H+9}.
\]

Thus two distinct labels in that same fiber differ in $a$ or $b$. Their
center coordinates alone give

\[
\boxed{d_H(K_q,K_{q'})\ge(M_*+2)^{-2}.}
\]

This is of order $H^{-1}$, improving the inter-fiber scale $H^{-2}$.
Indeed, every center-coordinate denominator is at most $(M_*+2)^2$, and
the differing natural index changes by at least one.

For a bound on recovering the full label, write $m=a-1,m'=a'-1$. The exact
fiber equations imply

\[
c-c'=\frac{(m-m')(m+m')-(b-b')(b+b')}{4},\qquad
d-d'=\frac{mb-m'b'}2.
\]

Since $|m|,|m'|,b,b'\le M_*$,

\[
|c-c'|,|d-d'|\le\frac{M_*}{2}(|a-a'|+|b-b'|).
\]

The center-coordinate inverse bound now yields

\[
\boxed{\|q-q'\|_\infty\le M_*(M_*+2)^2d_H(K_q,K_{q'}),}
\]

an $O(H^{3/2})$ reconstruction constant inside one fixed fiber. The fiber
must be the same for both labels; mere membership in the union of twelve
fibers does not suffice.

### A signed-readout error budget

Suppose a finite signed sum has actually been represented as

\[
R=\sum_{q\in F}a_qW(K_q),\qquad
\widetilde R=\sum_{q\in F}a_qW(\widetilde K_q),
\]

where $W$ is $L$-Lipschitz for Hausdorff distance and
$d_H(K_q,\widetilde K_q)\le\varepsilon_q$. The triangle inequality gives
the rigorous transfer bound

\[
\boxed{|R-\widetilde R|\le L\sum_{q\in F}|a_q|\varepsilon_q.}
\]

It preserves the original signs in the represented sum, while correctly
charging absolute weights for perturbation error. For uniform error
$\varepsilon$, this is $L\varepsilon\sum|a_q|$. The statement requires an
actual readout $W$, its proved Lipschitz constant, and the actual arithmetic
weights; none are supplied by compactness alone.

For $H\ge1$, realizing arbitrary prescribed values in $[-1,1]$ on the full
height-$H$ family may require

\[
L\ge 2(H+1)(H+2).
\]

Assign values $+1,-1$ to a pair attaining the minimum separation to obtain
this necessary bound. Conversely this constant suffices for any prescribed
values on a finite encoded family $F$, because all distinct regions are at
least the minimum separation apart. When $F$ is nonempty, a direct extension
to all nonempty compact sets is

\[
W(K)=\min_{q\in F}\{w_q+L\,d_H(K,K_q)\}.
\]

The separation inequality proves $W(K_q)=w_q$; taking the minimum of the
nonempty finite family of common-$L$ Lipschitz functions proves that the
extension has the same Lipschitz constant. If $F$ is empty, define $W(K)=0$
for every nonempty compact set $K$; interpolation is then vacuous and the
extension is $0$-Lipschitz.

This is an explicit readout construction with its precision cost exposed.
It proves neither cancellation nor any claim that actual Möbius signs realize
the worst-case assignment. The arithmetic remainder $\mathcal R$ in
Equation (38) requires its actual index map, sign-preserving representation,
and arithmetic correlation bound. A worst-case geometric readout example
does not disprove cancellation for that specified arithmetic remainder.

## Source identity, provenance, and verification

This is a locally derived continuation of
[FourIntegerKakeya.lean](https://github.com/grwtsk/math/blob/27416f7ada9b6d887f2a47255fc674250dde48de/GRWTSK/ConvexAndDiscreteGeometry/FourIntegerKakeya.lean)
at commit `27416f7ada9b6d887f2a47255fc674250dde48de`. The reused statements are
its compactness, extremal-point, coordinate-bound, and scalar-encoding
definitions. The ambient metric and nearest-point infrastructure is from
[Mathlib's HausdorffDistance source](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/MetricSpace/HausdorffDistance.lean).
This imports existing Mathlib theorems and makes no novelty claim.

The adjacent Lean module was compiled with Lean
`leanprover/lean4:v4.34.1`, Mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, and the published `GRWTSK`
dependency closure. The strict compiler check (`-DwarningAsError=true`)
exited zero with no diagnostics. Its exact source SHA-256 is
`e1acb2f24e18a7fec49919f6659c0d9bf03c8e0e7e5e81559dccb9a117b400af`.

The completed first-five continuation bundle contains
`FourIntegerQuadraticFibers`, `FourIntegerKakeyaSeparation`,
`QuadraticShiftedMobiusFiber`, `ShiftedMobiusRadialDecomposition`, and
`TwinPrimePowerEstimate`. All five strict source checks passed. A transitive
axiom audit covered all 86 public theorems in the bundle, with no missing
theorem and no unexpected axiom. Only `propext`, `Quot.sound`, and
`Classical.choice` were reported. The audit stdout SHA-256 is
`9c0be226465f93cfc44718ecc681a6c3bdb7b74c53ef5d702437f8cf5c813f3e`.

The subsequent command
`leanchecker --fresh --verbose ArithmeticContinuationCheck` passed with exit
code zero in 558.860673449 seconds. Its stdout SHA-256 is
`2ad730eb05e5e11660b708b01fe0bf50d8fe886bb1df3bb660288e3183198557`.
The recorded import closure comprises 5,097 modules and 20,328 objects,
totaling 4,150,812,432 bytes; the hashed inputs were unchanged before and
after checking.

This fresh replay uses the same Lean kernel implementation. It is a fresh
replay of imported proof objects, not verification by an independently
implemented kernel or a source rebuild of the imported cache. Source rebuild
of that cache: `NOT_RUN`. External human mathematical review: `NOT_RUN`.
Repository-wide build and repository-wide axiom audit: `NOT_RUN`.
The formal checks cover the Lean declarations; the additional analytical
corollaries above retain their explicitly stated scope. No `sorry`, custom
axiom, or native decision extension was introduced.
