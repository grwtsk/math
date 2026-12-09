# The closed dyadic stack

Local source attribution: grwtsk contributors.

## Maintained statement and consumer

Source: [FourIntegerKakeyaStack.lean](FourIntegerKakeyaStack.lean).
Namespace: `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack`.
The input regions and their exact area bound are proved in
[FourIntegerKakeya.lean](FourIntegerKakeya.lean).

For every sequence `labels : Nat -> Label`, define

\[
h_j=2^{-j},\qquad
S=\overline{\bigcup_{j\ge0}
 K_{\mathrm{labels}(j)}\times[h_{j+1},h_j]}.
\]

The source proves that `S` is compact and that its three-dimensional product
Lebesgue measure is at most `25*pi/4`. It then constructs an explicit surjective
enumeration of all four-tuples and specializes the result to a canonical stack
containing every input ellipse in a specified slab.

## Declaration correspondence

| Fully qualified declaration | Exact conclusion |
| --- | --- |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.stack_subset_head_union_tail` | The closure of the full union lies in the first `N` closed slabs together with the common radius-four cylinder of height `2^(-N)`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.isCompact_stack` | The closed stack is compact for every label sequence. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.volume_stack_le_head_and_tail` | Its volume is at most `25*pi/4 + 16*pi*2^(-N)` for every `N`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.volume_stack_le` | Letting the tail height tend to zero gives volume at most `25*pi/4`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.enumerate_labelCode` | Three nested natural-number pairings encode each tuple and the matching unpairings recover it exactly. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.enumerate_surjective` | Every four-tuple occurs in the concrete enumeration. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.label_slab_subset_canonical_stack` | The slab indexed by the exact code of a tuple contains its ellipse and lies in the canonical stack. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.isCompact_canonical_stack` | The canonical stack is compact. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.volume_canonical_stack_le` | The canonical stack has volume at most `25*pi/4`. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.branch_disks_volume_le` | At level `n`, a union of at most `2^n` disks of radius `r0*rho^n` has area at most `pi*r0^2*(2*rho^2)^n`, with both radius factors nonnegative. |
| `GRWTSK.ConvexAndDiscreteGeometry.FourIntegerKakeyaStack.branch_area_majorant_tendsto_zero` | That area majorant tends to zero under the explicit additional hypothesis `2*rho^2 < 1`. |

Other declarations establish the dyadic identities, the individual slab
compactness, and the finite-head and shrinking-tail volume estimates.

## Complete analytical argument

Write `A=25*pi/4` for the individual ellipse area bound and `B=16*pi` for the
common radius-four disk area. Each slab has volume at most

\[
A(h_j-h_{j+1})=Ah_{j+1}.
\]

The first `N` slabs therefore have total union volume at most

\[
A\sum_{j<N}h_{j+1}=A(1-h_N)\le A.
\]

All remaining slabs lie in the common cylinder
`closedBall(0,4) x [0,h_N]`, of volume `B*h_N`. The finite initial union and
this cylinder are closed. Their union contains the unclosed full stack, so it
also contains its closure. Consequently, for every `N`,

\[
|S|\le A+Bh_N.
\]

The powers of `1/2` tend to zero. Continuity of `ENNReal.ofReal` and the closed
order relation give `|S| <= A`. Compactness follows separately because `S` is
a closed subset of the compact common cylinder of height one.

This argument does not assume that closure preserves measure. It does not need
disjointness of slab boundaries, nor injectivity or surjectivity of the input
sequence. Hence it remains valid when an ellipse appears multiple times.

For coverage of all labels the chosen explicit enumeration uses three nested
applications of `Nat.unpair`. A tuple `(a,b,c,d)` has witness index

\[
\operatorname{pair}(a,\operatorname{pair}(b,\operatorname{pair}(c,d))).
\]

Mathlib's inverse identities recover all four coordinates. This ordering is by
nested pairing, replacing the total-degree-then-lexicographic ordering used in
the earlier analytical explanation. The general stack bound holds for either
ordering and is independent of that choice.

The separate branch-disk estimate uses finite-union subadditivity and the disk
area formula. If a level has at most `2^n` covering disks, each of radius
`r0*rho^n`, then its union area is at most

\[
2^n\pi(r_0\rho^n)^2=\pi r_0^2(2\rho^2)^n.
\]

The formal theorem retains the cardinality bound and both nonnegative radius
factors as hypotheses. A second theorem proves convergence of the majorant to
zero only when `2*rho^2 < 1`. These declarations supply a usable conditional
geometric estimate, with no assertion that arbitrary quadratic inverse branches
possess such a covering or contraction rate.

## Source identity and comparison

This finite-head/shrinking-tail argument is a local analytical proof for the
explicit construction. It is not an application of a deep Kakeya estimate or
Mandelbrot universality. Mathlib contributors' source at
`d13f23b723b8a846827a245b89c10fc7d3f11612` supplies the product-measure identity,
finite-union subadditivity, convergence of powers below one, and
[`Nat.unpair_pair`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Nat/Pairing.lean).
The local geometric dependency is exactly the companion source, with its
individual area and common compact enclosure hypotheses already proved.

An alternative analytical route would identify any points added by closure
outside the finite slabs as lying in the height-zero plane, and then use that
plane's zero volume. That route is not used in the formal proof, and its
formalization is `NOT_RUN`. The finite-head proof avoids this extra topological
identification. Independent external analytic review is `NOT_RUN`.

Finite stack volume does not supply the cardinality or contraction hypotheses
of the branch-disk estimate, or decide the arithmetic remainder discussed
elsewhere in the project. The consumers proved here are a compact geometric
stack with a genuine uniform volume upper bound and a separate, explicitly
conditional estimate for a finite family of branch-covering disks.

## Exact-source evidence

Source SHA-256:
`cec439c57b063bf9f1b851dece0242b27e65f368dc1f2941e56bf5a23ed593b8`.

The source was elaborated and compiled successfully with Lean
`leanprover/lean4:v4.34.1` and the Mathlib revision above, after compiling the
exact geometric dependency. The final process exited zero with no compiler
messages. A separate `#print axioms` audit of every theorem in this source
completed successfully and reported only `propext`, `Classical.choice`, and
`Quot.sound`. No `sorry`, custom axiom, or native-decision trust extension is used.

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
