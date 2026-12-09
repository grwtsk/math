# Quadratic escape and bounded-enclosure equivalence

Local source attribution: grwtsk contributors.

## Source, statements, and consumer

Maintained source: [QuadraticEscape.lean](QuadraticEscape.lean).
Namespace: `GRWTSK.DynamicalSystemsAndErgodicTheory.QuadraticEscape`.
Base source revision: `b3eb8da6e72a3af4e91d2df693715a1d094c6084`.
Dependencies: Lean `v4.34.1`; Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`.

The consumer is the exact passage between the arithmetic finite certificate,
the full infinite quadratic orbit, and the bounded Kakeya enclosure. For
`orbit κ z n`, the starting point `z` is explicit, the zeroth iterate is `z`,
and each successor is the square of the preceding iterate plus `κ`.
`Bounded κ z` means that a single real constant bounds all of these norms.

The following declaration names are qualified by the namespace above.

| Declaration | Exact conclusion |
| --- | --- |
| `orbit_add` | Splitting an iteration index restarts from the intervening state. |
| `norm_square_sub_le` | The reverse triangle estimate `norm(z)^2 - norm(κ) <= norm(z^2+κ)`. |
| `not_bounded_of_escape` | An orbit starting with `norm(z)>2` and `norm(z)>=norm(κ)` is unbounded. |
| `bounded_tail` | Every tail of a bounded orbit is bounded. |
| `bounded_iff_no_escape` | For an arbitrary seed, boundedness is equivalent to every norm being at most `max 2 (norm κ)`. |
| `bounded_parameter_le_two` | A bounded critical orbit forces `norm κ <= 2`. |
| `critical_bounded_iff` | The orbit of zero is bounded exactly when every iterate has norm at most two. |
| `bounded_sequence_translate_iff` | Translating all states of a sequence preserves boundedness. |
| `critical_bounded_iff_in_enclosure` | Any bounded enclosure containing the radius-two disk tests the translated critical orbit exactly. |
| `mem_mandelbrot_iff` | The radius-two criterion for the explicitly defined Mandelbrot set. |
| `continuous_critical_orbit` | Each finite critical iterate is continuous as a function of the parameter. |
| `isClosed_mandelbrot` | The Mandelbrot parameter set is closed. |

## Complete analytical argument

Write `r = norm z` and assume `r>2` and `norm κ<=r`. Set
`δ=r(r-2)>0`. Induction proves

\[
 |F_\kappa^{\circ n}(z)|\ge r+n\delta.
\]

Indeed, if the current norm is `s>=r`, the reverse triangle inequality gives
`norm(Fκ(u))>=s²-norm κ`. Moreover

\[
 s^2-s-(r^2-r)=(s-r)(s+r-1)\ge0,
\]

so the next norm is at least `s+δ`. A natural number larger than
`(R-r)/δ` contradicts any proposed uniform bound `R`. This proves escape for
an entire infinite orbit and supplies the arbitrary-seed criterion by applying
the argument to a tail whose norm exceeds both two and the parameter norm.

For the critical seed zero, the first iterate is `κ`. If `norm κ>2`, that
first iterate already satisfies the escape hypotheses. Thus a bounded critical
orbit has `norm κ<=2`. Any later iterate with norm greater than two also
satisfies the escape hypotheses. The converse follows by taking the bound two.

The enclosure theorem retains both hypotheses explicitly: a set `K` contains
the closed radius-two disk centered at `η`, and there is a uniform bound on
`norm(v-η)` for `v` in `K`. A bounded critical orbit lies in the inner disk.
Conversely, containment of every translated state in `K` bounds the entire
orbit. This argument does not infer that `K`, or even the radius-two disk, is
forward invariant for every starting point.

Translation invariance follows from the triangle inequality in both
directions. Finally, the critical iterates are continuous by induction, and
the Mandelbrot set is the intersection of their closed radius-two sublevel
sets. These results use elementary estimates and topology. No Fatou theorem,
universality theorem, or unresolved dynamical premise is imported.

## Source correspondence and hostile checks

These are local direct proofs of the explicitly stated elementary facts, not
an adaptation of a particular paper. No priority or novelty claim is made.
The scalar escape induction is analytically distinct from the compact
enclosure argument. A second agent reviewed the actual source statements and
the induction and found no omitted hypothesis; this is a source review, not an
independent proof implementation or external mathematical review.

The generic-seed theorem deliberately retains `norm κ` in its radius. It
would be false to give the radius-two critical criterion to all starting
points and parameters. Likewise, `F_0(2)=4` shows why the proof cannot assume
that the radius-two disk is forward invariant.

The return to the original four-coefficient polynomial is proved separately
by affine conjugacy in [FourIntegerQuadratic.lean](FourIntegerQuadratic.lean).
This file does not prove an arithmetic cancellation estimate or transfer a
topological property to the earlier twin-prime problem.

## Exact-source evidence

Source SHA-256: `f3a25d75da4fb3e37f60a63a5277d703af671b7b877d654d24f3374dedc479e9`.

Final scoped elaboration and compilation: **PASS**, exit zero with no diagnostics for these exact source bytes.
Transitive axiom inspection: **PASS**. The aggregate audit covered all 140 public theorems across the nine new modules and reported only `propext`, `Classical.choice`, and `Quot.sound`.
Fresh kernel replay: **PASS**, separate process using Lean `4.34.1` and `leanchecker --fresh` on `GRWTSK.DynamicalSystemsAndErgodicTheory.GaussianQuadraticOrbit` and all its imported constants.

The checks use the exact source and dependency revisions identified above.
Fresh replay uses the same Lean kernel in a separate process; it is not an
independent kernel implementation. The pre-existing dependency cache has not
been rebuilt from source as part of this task. Repository-wide compilation,
repository-wide mathematical review, and an external independent review are
`NOT_RUN`. Operational command logs are not maintained in this mathematical
source file.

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
