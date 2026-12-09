# Four-integer Kakeya ellipses

Local source attribution: grwtsk contributors.

## Maintained statement and consumer

Source: [FourIntegerKakeya.lean](FourIntegerKakeya.lean).
Namespace: `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya`.

For an ordered tuple `q : Label` of four natural numbers `(a,b,c,d)`, put

\[
\eta_q=\frac a{a+1}+i\frac b{b+1},\qquad
r_q=2+\frac1{c+2},\qquad s_q=2+\frac1{d+2},
\]

and define the actual planar subset

\[
K_q=\left\{z\in\mathbb C:
 \left(\frac{\Re z-\Re\eta_q}{r_q}\right)^2+
 \left(\frac{\Im z-\Im\eta_q}{s_q}\right)^2\le1\right\}.
\]

The formal consumer is an exact geometric enclosure for a translated quadratic
critical orbit, and the dyadic stack developed in
[FourIntegerKakeyaStack.lean](FourIntegerKakeyaStack.lean). The encoding is
injective as subsets of the fixed coordinate plane, rather than merely an
injective assignment of names to a common set.

## Declaration correspondence

All declarations below are fully qualified by the namespace displayed above.

| Declaration | Exact mathematical conclusion |
| --- | --- |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.closedBall_subset_ellipse` | A concentric disk of positive radius `R` lies in an ellipse when both semiaxes are at least `R`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.ellipse_subset_closedBall` | Positive semiaxes at most `R` place the ellipse in the radius-`R` disk. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.parameters_eq_of_ellipse_eq` | Equal ellipses with positive semiaxes have equal centers and equal ordered semiaxes. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.region_injective` | `K_q = K_q'` implies equality of all four input natural numbers. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.inner_disk_subset` | The radius-two disk centered at `eta_q` lies in `K_q`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.subset_outer_disk` | `K_q` lies in the concentric disk of radius `5/2`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.isCompact_region` | Each `K_q` is compact. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.centered_unit_needle_subset` | In each unit complex direction, the full centered unit segment lies in `K_q`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.volume_region_le` | Two-dimensional Lebesgue measure of `K_q` is at most `25*pi/4`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.isCompact_closure_union` | The closure of the union over all four-tuples is compact. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeya.volume_closure_union_le` | That entire closed planar family has Lebesgue area at most `16*pi`. |

The remaining declarations prove the coordinate estimates, the four extrema,
injectivity of the scalar coordinate maps, and the common radius-four enclosure
used by these conclusions. No geometric hypothesis is omitted from the generic
ellipse results: in particular, recovery of semiaxes requires their positivity.

## Complete analytical argument

The center coordinates belong to `[0,1)`, while both semiaxes belong to
`(2,5/2]`. If a displacement has Euclidean norm at most `R`, and both axes are at
least `R>0`, dividing the two squared coordinates by the larger squared axes
cannot increase their sum above one. Reversing the comparison proves the outer
disk inclusion. The defining inequality is closed by continuity; the outer disk
is compact, so the ellipse is compact.

Each horizontal coordinate belongs to
`[Re eta-r, Re eta+r]`; both endpoints occur in the set. The analogous vertical
interval has endpoints `Im eta-s` and `Im eta+s`, which also occur. Equality of
sets therefore gives equality of both endpoint pairs. Taking their average and
half-difference recovers the center and axes. Cross multiplication proves that
`n/(n+1)` and `2+1/(n+2)` are each injective on natural numbers. These facts give
the actual-set injectivity theorem.

The existing fixed-fulcrum theorem identifies the full centered unit-needle
sweep with the radius-`1/2` disk. This lies in the radius-two disk and hence in
every `K_q`. The outer radius-`5/2` disk gives the exact uniform area upper bound
`pi*(5/2)^2 = 25*pi/4` by monotonicity of Lebesgue measure.

For a common ambient region, the formalization uses
`norm eta <= 3/2`, followed by the triangle inequality. Hence all ellipses lie
in the disk centered at zero with radius four. Closing their union stays in
that closed disk, giving compactness and area at most `16*pi`.

## Source identity and changes of representation

This is a locally derived elementary construction from the user's specified
four-real-coefficient interpretation. It does not adapt or claim a new proof of
any Kakeya conjecture. The geometric requirement used is precisely the
direction-containing unit-segment property.

The local fixed-fulcrum dependency is
[`FixedFulcrumNeedle.sweep_midpoint`](https://github.com/grwtsk/math/blob/b3eb8da6e72a3af4e91d2df693715a1d094c6084/GRWTSK/ConvexAndDiscreteGeometry/FixedFulcrumNeedle.lean),
at the inspected source revision
`b3eb8da6e72a3af4e91d2df693715a1d094c6084`.
Upstream dependencies are Mathlib contributors' source at
`d13f23b723b8a846827a245b89c10fc7d3f11612`, particularly
[`Complex.volume_closedBall`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Lebesgue/VolumeOfBalls.lean)
and the complex norm identity. This imports existing Mathlib theorems; it is
not a paper-to-Lean adaptation of those proofs.

The earlier analytical discussion used the sharper common rounded-square
enclosure `[0,1]^2 + closedBall(0,5/2)`, of area `11+25*pi/4`. The present source
formally proves the convenient common bound `16*pi` instead. The exact
individual bound `25*pi/4` is unchanged, and supplies the sharp stack bound.
No claim that the rounded-square area formula has been formalized is made.

## Comparison, counterexamples, and limits

Recovering extrema is an analytic check independent of the normalized-square
comparison used for the disk inclusions. Both are elementary local arguments;
independent external analytic review is `NOT_RUN`.

These sets contain a radius-two disk, so their areas cannot tend to zero. The
construction proves distinctness and a uniform enclosure, not a measure-zero
Kakeya construction, uniform positive separation between labels, or a bound on
the number of inverse branches of a quadratic. The geometric encoding alone
does not prove boundedness of any orbit, a signed arithmetic cancellation
estimate, or a twin-prime statement. Those consumers require their own proved
bridges. No novelty claim is made.

## Exact-source evidence

Source SHA-256:
`c532addd1e8b04f4fb2ab66f445257321268d34561a925cca5e4b862f70fe1b8`.

The source was elaborated and compiled successfully with Lean
`leanprover/lean4:v4.34.1` and the Mathlib revision above. The final process exited
zero with no compiler messages. A separate `#print axioms` audit of every theorem
in this source completed successfully and reported only `propext`,
`Classical.choice`, and `Quot.sound`; no `sorryAx` or additional axiom was
reported. No `sorry`, custom axiom, or native-decision trust extension is used.

Fresh kernel replay: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.
Repository-wide build and repository-wide axiom audit: `NOT_RUN`.
Operational commands and logs remain outside the mathematical source tree.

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
