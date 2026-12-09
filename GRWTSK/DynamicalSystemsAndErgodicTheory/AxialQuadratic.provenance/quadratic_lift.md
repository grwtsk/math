# GRWTSK.Radial.Axial.quadratic_lift

Local attribution: grwtsk contributors.

Source: [../AxialQuadratic.lean](../AxialQuadratic.lean). Exact source SHA-256: `c8617be372599b4367bd48a45dcee99fb460c8268e440ea0b372e9aa94164b03`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.Axial.quadratic_lift`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Radial.Axial.quadratic_lift : ∀ {H : Type u_1} {K : Type u_2} [inst : NormedAddCommGroup H]
  [inst_1 : InnerProductSpace ℝ H] [inst_2 : NormedAddCommGroup K] [inst_3 : InnerProductSpace ℝ K] (J : H →ₗᵢ[ℝ] K)
  (X : GRWTSK.Radial.Axial.State H),
  GRWTSK.Radial.Axial.quadratic (GRWTSK.Radial.Axial.lift J X) =
    GRWTSK.Radial.Axial.lift J (GRWTSK.Radial.Axial.quadratic X)
```

The implicit ambient variables are arbitrary real inner-product spaces `H` and `K`, each with its normed additive-group structure. The `energy_nonneg` theorem omits the inner-product instance, as indicated in the maintained source.

## Individual source correspondence

- Kind: **Direct formalization**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 4.4, page 10, equation (4.11)**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

A linear isometry preserves norms and real scalar multiplication. Applying it before or after the quadratic state map therefore gives the same two components.

The mathematical consumer is the exact axial quadratic recurrence, squared-radius orbit reconstruction, its axis sensitivity, linear-isometric naturality, and equivalence with ordinary complex critical-orbit boundedness.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `c8617be372599b4367bd48a45dcee99fb460c8268e440ea0b372e9aa94164b03`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.AxialQuadratic`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

This module does not assert differentiability of a fractal boundary or an infinite-iteration limit. All-order orbit calculus is supplied separately by the project orbit-jet modules. The scalar profile keeps the vector factor b; deleting that factor would lose transverse directional information.
