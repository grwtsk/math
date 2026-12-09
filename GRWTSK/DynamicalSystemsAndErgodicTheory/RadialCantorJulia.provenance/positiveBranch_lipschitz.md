# GRWTSK.Radial.CantorJulia.positiveBranch_lipschitz

Local attribution: grwtsk contributors.

Source: [../RadialCantorJulia.lean](../RadialCantorJulia.lean). Exact source SHA-256: `3322828fabc6b4887d0a9da463f1880e7e008494783ad507cbf461668f51d5d3`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.CantorJulia.positiveBranch_lipschitz`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
GRWTSK.Radial.CantorJulia.positiveBranch_lipschitz : ∀ (x y : ℝ),
  x ∈ Set.Icc (-GRWTSK.Radial.CantorJulia.beta) GRWTSK.Radial.CantorJulia.beta →
    y ∈ Set.Icc (-GRWTSK.Radial.CantorJulia.beta) GRWTSK.Radial.CantorJulia.beta →
      |GRWTSK.Radial.CantorJulia.positiveBranch x - GRWTSK.Radial.CantorJulia.positiveBranch y| ≤
        1 / (2 * GRWTSK.Radial.CantorJulia.alpha) * |x - y|
```

## Individual source correspondence

- Kind: **Direct formalization**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 10.1, page 21, endpoint/inverse-branch formulas and equation (10.3)**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

Factor the difference of two branch squares. Their sum is at least 2 alpha; divide the absolute difference of the input points by this positive lower bound.

The mathematical consumer is for the fixed map z squared minus three, exact inverse branches and contractions, classification of every bounded complex orbit by real interval survival, divergence of every other orbit, and identification of the actual escape-basin frontier with the nonempty compact bounded set.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `3322828fabc6b4887d0a9da463f1880e7e008494783ad507cbf461668f51d5d3`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorJulia`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

Perfectness and total disconnectedness are supplied separately by the adjacent RadialCantorTopology module; they are not inferred from this file name or from compactness and empty complex interior alone. An explicit homeomorphism with binary Cantor space and a symbolic shift conjugacy remain unproved. The abstract Julia set defined by normal families is not introduced; the proved basin-frontier and boundedness sets are exact concrete objects.
