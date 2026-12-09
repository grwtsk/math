# GRWTSK.Radial.BoundaryDynamics.newton_geometric_bound

Local attribution: grwtsk contributors.

Source: [../RadialBoundaryDynamics.lean](../RadialBoundaryDynamics.lean). Exact source SHA-256: `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.BoundaryDynamics.newton_geometric_bound`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
GRWTSK.Radial.BoundaryDynamics.newton_geometric_bound : ∀ (w : ℂ),
  ‖w‖ ≤ 1 / 4 →
    ∀ (n : ℕ),
      ‖GRWTSK.Radial.BoundaryDynamics.newtonOrbit (1 + w) n - 1‖ ≤ (14 / 27) ^ n * ‖w‖ ∧
        ‖GRWTSK.Radial.BoundaryDynamics.newtonOrbit (1 + w) n - 1‖ ≤ 1 / 4
```

## Individual source correspondence

- Kind: **Direct formalization**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 10.3, pages 22–23, equation (10.8) and trapping proof; Section 12.3, page 27**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

Inductively apply the local contraction. The geometric bound also proves the one-quarter disk is invariant, so the next contraction step is legitimate.

The mathematical consumer is exact classification of the parameters i and 12i/13, an explicit quadratic escape criterion, and a quantitative Newton trapping/convergence certificate near every cube root of unity.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `08a834ea1fb67e89806e478bc2cf3212a904db6f470bbc10511d3b0720ec1c60`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialBoundaryDynamics`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

The Newton theorems certify convergence of the stated starting points. They do not identify the common boundary of the three full basins, prove a rational-map Julia theorem, or certify points merely because a finite raster assigns them a color. The quadratic escape criterion is sufficient; finite nonescape is not used as a membership proof.
