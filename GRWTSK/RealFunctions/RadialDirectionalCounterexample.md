# Radial directional counterexample: source and theorem correspondence

Authors: grwtsk contributors.

## Source identity

The maintained source is
[RadialDirectionalCounterexample.lean](RadialDirectionalCounterexample.lean),
namespace `GRWTSK.RealFunctions.RadialDirectionalCounterexample`.
It directly formalizes Appendix A of the local report *Radial differentiation
across dimensions*, edition dated 7 December 2026. The supplied PDF has SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
The Lean source checked on 9 December 2026 has SHA-256
`3026c8efc88258260cf5dc3d3151b03fc12239ec12e2e5bfc14ddea67990a463`.

The mathematical consumer is the completeness requirement for radial
calculus: checking every fixed ray cannot replace a Fréchet derivative and its
uniform first-order remainder. The source proves a particular counterexample;
it does not merely assume that an unspecified counterexample exists.

## Complete analytical argument and comparison

Define `f(x,y)=x³y/(x⁴+y²)`. Lean's field division gives value zero at the
origin, agreeing with the report's piecewise definition. The inequality
`2|x³y| ≤ |x|(x⁴+y²)` follows by expanding the nonnegative quantity
`|x|(x²-|y|)²`. Division when the denominator is positive, and a separate
zero-denominator case, give `|f(x,y)| ≤ |x|/2`. A squeeze argument proves
continuity at zero.

Along a ray `(ta,tb)`, cancellation of `t²` gives
`f(ta,tb)=t²a³b/(t²a⁴+b²)`, with the case `t=0` handled separately.
For `b≠0`, the denominator is nonzero at zero and the quotient rule gives
derivative zero. For `b=0`, the function on the ray is identically zero.
On the parabola, cancellation gives `f(t,t²)=t/2`, hence derivative `1/2`.

If a Fréchet derivative `L` existed, composition with the horizontal axis
would give `L(1,0)=0`. Composition with the parabola, which also has derivative
`(1,0)` at zero, would give `L(1,0)=1/2`. Uniqueness of derivatives contradicts
these identities. Thus there is no Fréchet derivative at all.

The report uses a nonvanishing remainder ratio along the parabola. The Lean
argument uses the chain rule for the same path, avoiding any silent choice of
Euclidean versus maximum product norm. These are compatible analytical routes
for the same example, not independent research proofs. The domain uses Lean's
standard product norm; differentiability has the intended finite-dimensional
meaning. No infinite-dimensional assumptions are imported.

## Individual theorem correspondence

Every declaration below has the prefix
`GRWTSK.RealFunctions.RadialDirectionalCounterexample.`.

| Declaration | Exact Appendix A statement and proof method |
|---|---|
| `counterexample_origin` | The total division expression agrees with the stipulated value `f(0,0)=0`. |
| `counterexample_horizontal` | `f(t,0)=0` for every real `t`. |
| `abs_counterexample_le` | The displayed uniform bound `|f(x,y)| ≤ |x|/2`, proved by a nonnegative square. |
| `continuousAt_origin` | Continuity at the origin obtained from that bound by squeezing the norm. |
| `counterexample_ray_normalized` | The exact ray expression, including `t=0` and zero directions. |
| `hasDerivAt_every_ray` | A genuine two-sided `HasDerivAt` result with derivative zero for every real direction `(a,b)`. |
| `counterexample_parabola` | Exact curved-path expression `f(t,t²)=t/2`, including the origin. |
| `hasDerivAt_parabola` | The actual derivative of that curved-path restriction is `1/2`. |
| `not_hasFDerivAt_origin` | For every continuous linear map `L`, `HasFDerivAt f L 0` is false. |
| `not_differentiableAt_origin` | The function is not Fréchet differentiable at the origin. |

## Upstream methods

Dependency revision: Mathlib
`d13f23b723b8a846827a245b89c10fc7d3f11612`, Lean `4.34.1`.
The proof uses Mathlib contributors' standard derivative rules and algebraic
tactics; it does not adapt an upstream theorem already asserting this example.

- [Deriv/Pow.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/Deriv/Pow.lean): derivatives of the ray and parabola powers.
- [Deriv/Inv.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/Deriv/Inv.lean): `HasDerivAt.div` and `HasDerivAt.div_const`.
- [Deriv/Comp.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/Deriv/Comp.lean): `HasFDerivAt.comp_hasDerivAt` and its explicit-base-point variant.
- [Deriv/Prod.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Calculus/Deriv/Prod.lean): the derivatives of the two curves as product-valued maps.

The local source is MIT licensed; imported Mathlib sources retain their own
authors and Apache 2.0 license. Independent analytic review and a prior-art
novelty assessment are `NOT_RUN`; no novelty claim is made for this standard
kind of differentiability counterexample.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3026c8efc88258260cf5dc3d3151b03fc12239ec12e2e5bfc14ddea67990a463`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 10 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.RealFunctions.RadialDirectionalCounterexample`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
