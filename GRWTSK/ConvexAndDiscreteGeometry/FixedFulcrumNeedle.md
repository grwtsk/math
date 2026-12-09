# A unit needle with a fixed fulcrum

Authorship: grwtsk contributors. License: MIT, as in the repository root.

## Mathematical consumer and controlling clarification

The user's clarification is **“it applies as the fulcrum of the needle!”**.
This module implements the geometric role of the retained center. The plane is
`ℂ`, and the fulcrum `c : ℂ` remains a parameter; its numerical value need not be
computed. A separate algebraic bridge can instantiate `c` with a complex root
of the rational quintic without changing any geometric statement here.

The construction is a fixed-fulcrum model with a unit-length segment. It makes
the orientation assumption explicit: `sweep` is the union over **every oriented
unit direction** `u : ℂ` satisfying `‖u‖ = 1`. The fulcrum `c` and the relative
position `a` are both fixed throughout this union. A time-parametrized motion,
moving pivot, allowed obstacle region, and area minimization are not part of
these definitions. No Kakeya theorem is imported or asserted.

## Definitions and exact results

The point at signed displacement `t` from the fulcrum is

\[
\operatorname{point}(c,u,t)=c+tu.
\]

For `0 ≤ a ≤ 1`, the needle in direction `u` is

\[
N(c,u,a)=\{c+tu:-a\le t\le 1-a\}.
\]

Parameter zero is the fulcrum. The two parameter endpoints are separated by
one, so for `‖u‖ = 1` the needle's endpoint distance is exactly one. The two
endpoint distances from the fulcrum are `a` and `1-a` by the displacement norm
formula.

The full sweep is

\[
S(c,a)=\bigcup_{\lVert u\rVert=1}N(c,u,a).
\]

The main theorem, with both position hypotheses retained, is

\[
\boxed{S(c,a)=\overline B\!\left(c,\max\{a,1-a\}\right)}
\qquad (0\le a\le1).
\]

Consequently, a midpoint fulcrum gives the closed disk of radius `1/2`, while
either endpoint fulcrum gives the closed disk of radius one. These are equalities
of sets, including their boundary circles.

## Complete primary proof

For a point of the needle, subtracting the fulcrum gives `tu`. Multiplicativity
of the complex norm yields

\[
\lVert c+tu-c\rVert=|t|\lVert u\rVert.
\]

For a unit direction this is `|t|`. The interval inequalities imply
`-max(a,1-a) ≤ t ≤ max(a,1-a)`, so every needle point lies in the displayed
closed disk. This proves one set inclusion.

Conversely, let `z` lie in that disk, put `w=z-c`, and let `d=‖w‖`. If `w=0`,
the point is the fulcrum and is present at parameter zero. Otherwise normalize
the displacement to a unit direction `u=w/‖w‖`; Mathlib's real-vector
normalization proves both `‖u‖=1` and `d u=w`.

If `a ≤ 1-a`, then the disk radius is `1-a`, so the parameter `t=d` lies in
`[-a,1-a]` and `z=c+du` lies on the needle with direction `u`. If `1-a ≤ a`,
use direction `-u` and parameter `t=-d`. This parameter lies in the same
interval and `c+(-d)(-u)=c+du=z`. This proves the reverse inclusion. The second
case uses the fact that all oriented unit directions, including both signs,
are admitted.

The midpoint and endpoint claims follow by substituting `a=1/2`, `a=0`, and
`a=1`. The proof uses only exact vector and real-order identities. The
normalization presentation and the radial argument describe the same geometry;
they are not claimed to be independent foundational proofs.

## Declaration-level provenance

Every declaration has namespace
`GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle`.

| Declaration | Source and proof correspondence | Exact hypotheses |
| --- | --- | --- |
| `point` | Derived plane model of the user's fulcrum clarification. | Arbitrary `c,u : ℂ` and `t : ℝ`. |
| `needle` | Affine image of the parameter interval `[-a,1-a]`. | Arbitrary parameters; unit length is asserted only later under `‖u‖=1`. |
| `sweep` | Union over all oriented unit directions. | `c` and `a` fixed; every direction has norm one. |
| `point_zero` | Substitute displacement zero. | No extra hypothesis. |
| `point_neg_direction_neg_parameter` | The two sign reversals cancel. | No extra hypothesis. |
| `point_sub_fulcrum` | Cancel the common translation. | No extra hypothesis. |
| `norm_point_sub_fulcrum` | Complex norm multiplicativity and the norm of a real scalar. | No extra hypothesis. |
| `norm_point_sub_fulcrum_unit` | Specialize the displacement norm to a unit direction. | `‖u‖=1`. |
| `fulcrum_mem_needle` | Zero lies in the parameter interval. | `0≤a` and `a≤1`. |
| `fulcrum_mem_sweep` | Use the unit direction `u=1` and the preceding membership. | `0≤a` and `a≤1`. |
| `dist_point_point` | Subtract translated points, then take the norm. | No extra hypothesis. |
| `endpoint_dist_eq_one` | The difference of endpoint parameters is `-1`. | `‖u‖=1`; no restriction on `a` is needed for this distance. |
| `sweep_eq_closedBall` | The two set inclusions proved in the radial argument above. | `0≤a` and `a≤1`; all oriented unit directions occur by definition. |
| `sweep_midpoint` | Substitute `a=1/2` into the main theorem. | No extra hypothesis on `c`. |
| `sweep_zero` | Substitute `a=0` into the main theorem. | No extra hypothesis on `c`. |
| `sweep_one` | Substitute `a=1` into the main theorem. | No extra hypothesis on `c`. |

## Scope controls

The fulcrum-position hypotheses are substantive. For example, at `a=2` the
parameter interval is `[-2,-1]`, so every point of every unit-direction needle
has distance at least one from `c`; the fulcrum is absent. The main theorem
therefore must not be extended to arbitrary real `a` with the same disk
conclusion.

The orientation quantifier is also substantive. Restricting the allowed unit
directions changes the union, especially for an endpoint pivot. The current
theorem concerns the explicitly defined full-direction union and makes no
claim for a restricted orientation set.

An algebraic root can supply the value of `c`, but this translation-invariant
geometric identity does not identify a complex rotation with a Galois action.
It does not prove transcendence or a radical formula. It gives the exact
fixed-fulcrum geometry needed for a separate retained-root application.

## Pinned sources and verification

- Repository baseline: `grwtsk/math` commit
  `671d78fc90f4e9d82d83b35ccd0385c385a245e3`.
- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib revision: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Primary APIs inspected:
  [complex norm identities](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Norm.lean),
  [complex normed-space structure](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Basic.lean),
  and [vector normalization](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Module/Normalize.lean).

Local checks were performed on 2026-12-09. The source has 16 named declarations,
including 13 theorems. Its SHA-256 is
`def031b8a92cac7355ff56c65b88e1d51da274ca874ad6fb1312dbc9a91d2d9e`.

- Direct elaboration: **PASS** on the first mathematical implementation. One
  style warning about an unnecessary tactic sequencing operator was corrected.
- Warning-clean module build: **PASS**, exit code 0, with
  `lake build --wfail GRWTSK.ConvexAndDiscreteGeometry.FixedFulcrumNeedle`;
  the build completed successfully with 1898 jobs and produced the module
  object file for its algebraic consumer.
- Exact-source checking at trust level zero: **PASS**, exit code 0, with
  `lake env lean --trust=0 ../tmp/FixedFulcrumNeedleAxiomAudit.lean`.
- Transitive axiom audit: **PASS** for all 16 named declarations. The replay
  file began with the exact final source followed by all 16 `#print axioms`
  commands. All expected names appeared in order; reported dependencies were
  empty or drawn only from `propext`, `Classical.choice`, and `Quot.sound`.
  No `sorryAx` appeared.
- Separate-agent analytic review: **PERFORMED** on the exact source and its companion; no mathematical correction was required. This is internal AI-assisted review, not external peer review.
- Combined integration build: **PASS**, exit code 0, for `GRWTSK.FieldTheoryAndPolynomials.RetainedRoot` (3001 jobs).
- Fresh kernel replay of the algebraic consumer and all its imports: **PASS**, exit code 0, using `lake env leanchecker --fresh -v GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum`. This includes the exact geometry source above.
- Combined axiom audit: **PASS**, exit code 0, for these 16 and the consumer's 22 named declarations. Only `propext`, `Classical.choice`, and `Quot.sound` occurred. See [the aggregate source and log evidence](../FieldTheoryAndPolynomials/RetainedRoot.md#fulcrum-verification-evidence).

The replay log SHA-256 is
`d7223a4a9ee316119ab80f9a8777365e00ad69652ee9901794e4597ffdb59970`.
These checks establish local Lean verification for the stated source and
dependencies. The fresh replay is Lean's own kernel check. Independent external
kernel verification and external peer review were not performed.
