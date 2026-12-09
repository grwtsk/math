# Four-integer quadratics, Kakeya enclosures, and the exact six-step criterion

Local source attribution: grwtsk contributors.

## Source and exact result

Maintained source: [FourIntegerQuadratic.lean](FourIntegerQuadratic.lean).
Namespace: `GRWTSK.DynamicalSystemsAndErgodicTheory.FourIntegerQuadratic`.
Coordinating issue: [#1871](https://github.com/grwtsk/math/issues/1871).
Base revision: `b3eb8da6e72a3af4e91d2df693715a1d094c6084`.

For an ordered quadruple `q=(a,b,c,d)` of natural numbers, define

\[
 B=a+ib,\quad C=c+id,\quad f_q(z)=z^2+Bz+C,\qquad
 \kappa=C+\frac B2-\frac{B^2}{4}.
\]

The unique critical point is `-B/2`. Define the centered critical recurrence
`w₀=0`, `wₙ₊₁=wₙ²+κ`. The formalization proves all the following equivalences:

\[
\begin{aligned}
 &\text{the critical orbit of }f_q\text{ is bounded}\\
 &\quad\Longleftrightarrow\kappa\in\mathcal M\\
 &\quad\Longleftrightarrow\forall n,\ |w_n|\le2\\
 &\quad\Longleftrightarrow\forall n,\ \eta_q+w_n\in K_q\\
 &\quad\Longleftrightarrow\kappa\in\mathcal P\\
 &\quad\Longleftrightarrow\forall n\le6,\ |w_n|\le2,
\end{aligned}
\]

where the explicit twelve parameters are

\[
\mathcal P=\left\{-2,-\frac74,-\frac32,-1,-\frac34,-\frac12,0,
\frac14,\ i,-i,\frac14+\frac i2,\frac14-\frac i2\right\}.
\]

In Lean, membership in this list is represented exactly by the integer
predicate `FourIntegerQuadraticArithmetic.candidate A E`, with

\[
 A=4c+2a-a^2+b^2,\qquad E=2d+b-ab,\qquad
 \kappa=\frac A4+\frac E2i.
\]

Subtractions in these expressions occur in `Int`, even though the inputs are
natural numbers. The candidate predicate is

\[
 E=0,\ A\in\{-8,-7,-6,-4,-3,-2,0,1\},
 \quad\text{or}\quad(A,E)\in\{(0,\pm2),(1,\pm1)\}.
\]

The geometric sets `K_q`, center `η_q`, actual-set injectivity, compactness,
unit-segment property, and volume bounds are defined and proved in the adjacent
geometry modules. This file supplies the explicit dynamical bridge to them.

## Declaration correspondence

Names in this table carry the namespace above as prefix.

| Declaration | Mathematical role |
| --- | --- |
| `derivative`, `derivative_zero_iff` | Identify the actual unique complex critical point. |
| `translation_conjugacy` | Translate the complete four-coefficient polynomial to `w²+κ`. |
| `orbit_conjugacy` | Prove the translation identity at every iterate, for any seed. |
| `bounded_original_iff` | Transport boundedness for any original starting point. |
| `critical_bounded_iff` | Specialize to the critical seed. |
| `critical_bounded_iff_mandelbrot` | Membership in the explicitly defined Mandelbrot set. |
| `critical_bounded_iff_in_region` | Exact containment criterion for the translated orbit in its encoded ellipse. |
| `critical_bounded_implies_candidate` | Necessity of the twelve-parameter arithmetic list. |
| `candidate_implies_critical_bounded` | Sufficiency, including the two parabolic boundary cases. |
| `critical_bounded_iff_candidate` | Complete classification with no unproved bounded-case premise. |
| `critical_bounded_iff_six_steps` | Exact six-step norm test for this coefficient family. |
| `critical_bounded_iff_rational_six_steps` | The same finite test expressed with rational arithmetic only. |
| `zero_bounded_iff_no_escape` | A separate exact test for the original starting point zero. |

## Complete analytical assembly

The polynomial identity

\[
 f_q(z)+B/2=(z+B/2)^2+\kappa
\]

implies by induction that every original orbit translates to the centered
orbit with starting point `z+B/2`. The critical point translates to zero.
The triangle inequality preserves boundedness under this fixed translation.
The ellipse-coordinate map is `place q z = η_q+(z+B/2)`, so its critical
orbit is exactly `η_q+wₙ`.

The generic escape proof shows that a bounded centered critical orbit has
every norm at most two. The geometric module proves

\[
\overline B(\eta_q,2)\subseteq K_q\subseteq
\overline B(\eta_q,5/2).
\]

These two proved inclusions establish the orbit/enclosure equivalence. The
directions of the unit segments are not used as a substitute for the orbit
identity; they establish the separate Kakeya property of the same set.

For the classification, the arithmetic residue restriction and radius-two
condition leave exactly 49 lattice parameters. Exact rational recurrence
certificates show that the 37 non-candidates leave the radius-two disk by
iterate six. The general escape theorem turns those finite witnesses into
infinite-orbit unboundedness.

The remaining twelve parameters have infinite-time boundedness proofs. The
eight real parameters use invariant real intervals. The two parameters `±i`
have explicit finite orbits. For the boundary pair `1/4±i/2`, the upper case
translates to `G(u)=u²+iu`, starting at `u=-i/2`. The triangular region

\[
 P=\{u:-1/2\le\Im u\le0,\quad \Im u/4\le\Re u\le0\}
\]

contains this seed and is invariant under `G⁴`. The certificate module
proves the four defining inequalities using exact rational polynomial
identities with nonnegative coefficients in a Bernstein representation.
Induction controls every fourth iterate; elementary norm inequalities control
the three intervening iterates. Complex conjugation gives the lower boundary
case. This is an infinite-orbit argument with a checked finite algebraic
certificate, rather than an extrapolation from six observed iterates.

Combining the necessity and sufficiency proves the finite criterion. Finite
simulation alone would not supply its sufficiency direction.

## Sources, comparisons, and scope

This is a local formalization of the explicit construction requested in the
project conversation. It is not a claim of a new general result on the
Mandelbrot set or Kakeya conjecture, and does not invoke universality as an
oracle. The necessary conjugacy is written and proved directly. Local source
dependencies and primary mathematical comparisons are recorded individually
in the companion files for the arithmetic, geometric, escape, elementary,
and boundary modules. No prior-art novelty assessment is claimed.

The original point zero and the critical point are different seeds. For
example, `z²+5z` fixes the original zero but has escaping critical parameter
`κ=-15/4`; `z²+4z+2` has bounded critical parameter `κ=0`, while the original
zero follows `0,2,14,...`. Accordingly, `zero_bounded_iff_no_escape` retains
the translated seed `B/2` and the generic radius `max(2,|κ|)`. It is not the
six-step critical criterion.

The separate [GaussianQuadraticOrbit.lean](GaussianQuadraticOrbit.lean) proves
a finite Boolean decision for this original seed. With `R=a+b+c+d+2` and
`N=(2R+1)^2`, every orbit has escaped or repeated a Gaussian-integer state
within indices `0,...,N`. Its `zeroBoundedDecision_correct` theorem identifies
the integer-only Boolean result exactly with `BoundedOriginal q 0`.

The geometric stack bound and the conditional branch-cover bound are separate
theorems. A finite stack volume does not imply contraction of inverse branches,
an arithmetic sign estimate, the determinant remainder estimate discussed
earlier in the project, or the twin-prime conjecture. No such conclusion is
contained in this module.

The formal common planar enclosure has area bound `16*pi`; the earlier
rounded-square value `11+25*pi/4` is an analytical refinement not formalized
here. The individual ellipse bound and the closed-stack bound are both exactly
`25*pi/4`. The explicit stack enumeration uses nested natural-number pairing;
the stack theorem itself is uniform over every enumeration.

## Exact-source evidence

Source SHA-256: `b35ee49a25803c8053b4b04fb59a0a1a779e03862e4ee12550a07e31275a0d71`.
Lean: `v4.34.1`; Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.

Final elaboration/compilation: **PASS**, exit zero with no diagnostics for these exact source bytes.
Transitive axiom inspection: **PASS**. The aggregate audit covered all 140 public theorems across the nine new modules and reported only `propext`, `Classical.choice`, and `Quot.sound`.
Fresh kernel replay: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.

The checks are scoped to the identified sources and their import closure.
They do not constitute a repository-wide build or an independently implemented
proof-kernel check. The existing dependency cache was not rebuilt from source.
A separate agent reviewed the exact conjugacy, critical seed, candidate
assembly, and finite-to-infinite implications and found no missing hypothesis.
External human review and a repository-wide mathematical review remain
`NOT_RUN`. No `sorry`, custom axiom, or native-decision trust extension is used.

## Aggregate publication verification

The nine-module source set was checked together before publication. The
aggregate axiom probe reported all 140 public theorems, with only the three
standard axioms listed above. Fresh replay of the final `GaussianQuadraticOrbit`
module and its complete imported constant environment exited zero after
555.886 seconds. The local Lean source and compiled-object hashes were
unchanged before and after both checks. The replay uses the same Lean kernel
in a separate process, not a different proof-kernel implementation.

This result is scoped to the identified sources and their import closure.
The existing dependency cache was not rebuilt from source. Repository-wide
builds and external human review are not claimed. Publication identity and
exact source hashes are recorded in [issue #1871](https://github.com/grwtsk/math/issues/1871).
