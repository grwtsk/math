# Exact four-integer parameter fibers

Local source attribution: grwtsk contributors.

## Maintained statement and consumer

Source: [FourIntegerQuadraticFibers.lean](FourIntegerQuadraticFibers.lean).
Namespace:
`GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadraticFibers`.

The input is a label $q=(a,b,c,d)\in\mathbb N_0^4$. The original polynomial and
its centered parameter are

\[
f_q(z)=z^2+(a+ib)z+(c+id),\qquad
\kappa_q=\frac A4+i\frac E2,
\]
\[
A=4c+2a-a^2+b^2,\qquad E=2d+b-ab.
\]

Every subtraction in these formulas is in the integers. The previous orbit
classification supplies the following twelve bounded-critical parameter pairs:

\[
P=\{(-8,0),(-7,0),(-6,0),(-4,0),(-3,0),(-2,0),(0,0),(1,0),
       (0,-2),(0,2),(1,-1),(1,1)\}.
\]

This continuation makes the inverse fibers and their coefficient growth
explicit. A consumer can enumerate exactly the labels in one parameter fiber
by two free natural coordinates, with precise congruence and positivity tests.
The proved height bounds constrain those free coordinates when the critical
orbit is bounded. They do not identify them with arithmetic summation indices.

## Formal declaration correspondence

All declarations in this table belong to the namespace displayed above.

| Declaration | Conclusion |
| --- | --- |
| `fiber_iff_reconstruction` | Exact equations $4c=A+a^2-2a-b^2$, $2d=E+b(a-1)$. |
| `fiber_exists_iff` | A pair $a,b\in\mathbb N_0$ extends to the fiber exactly when the two reconstruction numerators are nonnegative and divisible by four and two. |
| `eq_of_same_first_coordinates` | In a fixed fiber, equal $a,b$ force equality of the full label. |
| `centered_equations` | With $m=a-1$, the identities $m^2-b^2=4c+1-A$ and $mb=2d-E$. |
| `fiber_radial_identity` | $(m^2+b^2)^2=(4c+1-A)^2+4(2d-E)^2$. |
| `candidate_bounds` | The coupled inequalities $A\le1$, $E\ge-2$, $1-A-E\le9$ for all twelve pairs. |
| `candidate_fiber_nonempty` | Each of the twelve ports has a natural-coefficient preimage. |
| `candidate_squared_height_bounds` | If $c,d\le H$ in one of these fibers, then $(a-1)^2\le6H+9$, $b^2\le2H+2$. |
| `critical_squared_height_bounds` | The same bounds, with boundedness of the entire critical orbit as the hypothesis. |
| `zero_parameter_family` | $(2s+2,0,s(s+1),0)$ lies in the zero parameter fiber. |
| `zero_parameter_family_critical_bounded` | Every label in that family has bounded critical orbit. |
| `zero_parameter_two_coordinate_family` | For $0\le t\le s$, the label $(2s+2,2t,s(s+1)-t^2,(2s+1)t)$ lies in the zero parameter fiber. |

The finite-cardinality corollary and factor-coordinate parametrization below
are supplied with complete elementary proofs here. They are not Lean
declarations in the adjacent source.

## Complete fiber proof

Solving the two invariant equations gives

\[
\boxed{c=\frac{A+a^2-2a-b^2}{4},\qquad
       d=\frac{E+b(a-1)}2.}
\]

Consequently a pair $a,b\in\mathbb N_0$ extends to a natural label in the
fiber exactly when

\[
\begin{aligned}
A+a^2-2a-b^2&\ge0,& A+a^2-2a-b^2&\equiv0\pmod4,\\
E+b(a-1)&\ge0,& E+b(a-1)&\equiv0\pmod2.
\end{aligned}
\]

The quotients then give the unique extension. This is the content of
`fiber_exists_iff`, including both directions and all nonnegativity conditions.
No choice of a square root and no numerical orbit approximation is involved.

Every bounded-critical port is realized. The following witnesses are checked
by direct integer substitution in `candidate_fiber_nonempty`:

| $(A,E)$ | $(a,b,c,d)$ |
| --- | --- |
| $(-8,0)$ | $(4,0,0,0)$ |
| $(-7,0)$ | $(5,0,2,0)$ |
| $(-6,0)$ | $(5,1,2,2)$ |
| $(-4,0)$ | $(4,0,1,0)$ |
| $(-3,0)$ | $(3,0,0,0)$ |
| $(-2,0)$ | $(3,1,0,1)$ |
| $(0,0)$ | $(0,0,0,0)$ |
| $(1,0)$ | $(1,0,0,0)$ |
| $(0,-2)$ | $(4,2,1,2)$ |
| $(0,2)$ | $(0,0,0,1)$ |
| $(1,-1)$ | $(2,1,0,0)$ |
| $(1,1)$ | $(0,1,0,0)$ |

### Centered factor coordinates

Put $m=a-1\in\mathbb Z$. Rearranging gives

\[
m^2-b^2=4c+1-A,\qquad mb=2d-E.
\]

Squaring the first and adding four times the square of the second proves the
radial identity. In complex notation it is simply the squared modulus of

\[
(m+ib)^2=(4c+1-A)+2i(2d-E).
\]

For $A\le1$ and $c\ge0$, the first identity implies $b\le|m|$. If
$a\ge1$, then $m\ge0$. Set $u=m-b$, $v=m+b$. These are natural
integers, $v\ge u$, of the same parity, and

\[
a=1+\frac{u+v}{2},\quad b=\frac{v-u}{2},\quad
c=\frac{uv+A-1}{4},\quad d=\frac{v^2-u^2+4E}{8}.
\]

Conversely these formulas give every fiber label with $a\ge1$, exactly when

\[
\begin{gathered}
u,v\in\mathbb N_0,\quad v\ge u,\quad u\equiv v\pmod2,\\
uv\ge1-A,\quad uv\equiv1-A\pmod4,\\
v^2-u^2\ge-4E,\quad v^2-u^2\equiv-4E\pmod8.
\end{gathered}
\]

These conditions explicitly retain integrality, the ordering of the two free
coordinates, and nonnegativity of both recovered coefficients.

## Quantitative height proof

Assume $(A,E)\in P$ and $c,d\le H$. First suppose $a\ge1$. Since
$0\le b\le m$, one has $b^2\le mb=2d-E\le2H+2$. Hence

\[
m^2=4c+1-A+b^2\le4c+2d+1-A-E\le6H+9.
\]

The last inequality uses the coupled bound $1-A-E\le9$, checked on the
twelve pairs. Bounding $A$ and $E$ separately would give a weaker constant.
If $a=0$, then $m=-1$; the first identity gives $b^2\le1$, which proves
both displayed bounds directly. Thus for every bounded-critical label,

\[
\boxed{a\le1+\sqrt{6H+9},\qquad b\le\sqrt{2H+2}.}
\]

Only $c,d\le H$ were needed; bounds on the original $a,b$ were not
assumed. The formal theorem proves the equivalent squared integer inequalities
and consumes the published complete critical-orbit classification.

## Counting labels: a complete analytical corollary

Let $N(H)$ be the number of bounded-critical labels with all four
coordinates at most $H\in\mathbb N_0$. Define

\[
M=\lfloor\sqrt{6H+9}\rfloor,\qquad
B=\lfloor\sqrt{2H+2}\rfloor.
\]

For $a\ge1$, the two free coordinates $m=a-1,b$ lie in
$[0,M]\times[0,B]$. Each of the twelve pairs and each such $(m,b)$
determine at most one label. The case $a=0$ has exactly three possible
bounded-critical labels: $(0,0,0,0)$, $(0,0,0,1)$, and $(0,1,0,0)$.
Indeed $A=4c+b^2\le1$ forces $c=0,b\le1$, after which the list $P$
determines $d$. It follows that

\[
\boxed{N(H)\le12(M+1)(B+1)+3=O(H).}
\]

The additive three is a safe overcount at $H=0$. An elementary bound valid
for all $H\ge0$ is $N(H)\le123(H+1)$: use
$M+1\le4\sqrt{H+1}$, $B+1\le(\sqrt2+1)\sqrt{H+1}<2.5\sqrt{H+1}$.

The linear order cannot be improved. For $H\ge4$, put
$r=\lfloor\sqrt H/2\rfloor$. For every $0\le t\le s\le r$, the label

\[
q_{s,t}=(2s+2,\;2t,\;s(s+1)-t^2,\;(2s+1)t)
\]

has parameter zero by `zero_parameter_two_coordinate_family`. Its coordinates
are nonnegative and at most $H$, because

\[
\begin{aligned}
2s+2&\le\sqrt H+2\le H,&2t&\le\sqrt H\le H,\\
s(s+1)-t^2&\le H/4+\sqrt H/2\le H,&
(2s+1)t&\le H/2+\sqrt H/2\le H.
\end{aligned}
\]

Different $(s,t)$ give different first two coordinates. There are
$(r+1)(r+2)/2>H/8$ such labels, since $r+1>\sqrt H/2$. Therefore

\[
\boxed{N(H)=\Theta(H).}
\]

This is a statement about the number of labels in this particular natural
coefficient box. It is not a bound on a general quadratic's inverse branches,
a bound for an arithmetic progression, or an algorithmic complexity lower
bound. The counting inequalities above are proved here; no formal finite-set
cardinality theorem is claimed for the adjacent Lean source.

## Source identity, provenance, and limitations

This is a locally derived elementary continuation of the construction at
commit `27416f7ada9b6d887f2a47255fc674250dde48de` in `grwtsk/math`. The imported
definitions and bounded-orbit classification are the maintained sources
[FourIntegerQuadraticArithmetic](https://github.com/grwtsk/math/blob/27416f7ada9b6d887f2a47255fc674250dde48de/GRWTSK/DynamicalSystemsAndErgodicTheory/FourIntegerQuadraticArithmetic.lean)
and [FourIntegerQuadratic](https://github.com/grwtsk/math/blob/27416f7ada9b6d887f2a47255fc674250dde48de/GRWTSK/DynamicalSystemsAndErgodicTheory/FourIntegerQuadratic.lean).
No external theorem is restated as a new result, and no novelty claim is made.

The key distinction for a future arithmetic consumer is exact: retaining
$A,E,a,b$ recovers all four natural coefficients, while retaining $A,E$
alone generally does not. Neither the finite list of parameters nor the
linear height-box count assigns the Möbius signs of an arithmetic target.
Any connection to a signed determinant remainder must provide its actual
index map, congruence preservation, weights, and error estimate.

## Verification scope

The adjacent Lean module was compiled with Lean
`leanprover/lean4:v4.34.1`, Mathlib revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, and the published `GRWTSK`
dependency closure. The strict compiler check (`-DwarningAsError=true`)
exited zero with no diagnostics. Its exact source SHA-256 is
`a98b5f1d51e5af3a786c3070264b8d6941710d7d99de716558d52ca6a84095ab`.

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
