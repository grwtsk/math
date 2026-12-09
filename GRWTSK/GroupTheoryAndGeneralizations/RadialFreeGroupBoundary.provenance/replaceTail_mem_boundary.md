# GRWTSK.Radial.FreeGroupBoundary.replaceTail_mem_boundary

Local attribution: grwtsk contributors.

Source: [../RadialFreeGroupBoundary.lean](../RadialFreeGroupBoundary.lean). Exact source SHA-256: `db2cdc94345eed64eea0843ae507096cea8fd9c4b86c4fb96bd5329efba2f7ee`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.FreeGroupBoundary.replaceTail_mem_boundary`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Radial.FreeGroupBoundary.replaceTail_mem_boundary : ∀ {q : ℕ}
  {x : ℕ → GRWTSK.Radial.FreeGroupBoundary.Letter q},
  x ∈ GRWTSK.Radial.FreeGroupBoundary.boundary q →
    ∀ (N : ℕ) (b : GRWTSK.Radial.FreeGroupBoundary.Letter q),
      b ≠ GRWTSK.Radial.FreeGroupBoundary.inverseLetter (x N) →
        GRWTSK.Radial.FreeGroupBoundary.replaceTail x N b ∈ GRWTSK.Radial.FreeGroupBoundary.boundary q
```

## Individual source correspondence

- Kind: **Local consequence of the explicit finite alphabet**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 8.1, page 16, free-group reduced-word model; Section 8.2, page 17, first-letter and successor counts**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

Keep a finite prefix, attach a new letter different from the inverse of the last retained letter, and repeat it thereafter. Check separately transitions inside the prefix, at the join, and inside the constant tail.

The mathematical consumer is the concrete q-generator signed alphabet, reduced infinite words, their nonempty compact perfect totally disconnected geometry for q>=2, and exact finite branching and typed prefix cardinalities.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `db2cdc94345eed64eea0843ae507096cea8fd9c4b86c4fb96bd5329efba2f7ee`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundary`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

These declarations prove the stated symbolic model. Identification with ends of a separately defined Cayley graph, an abstract Gromov boundary, and a free-group boundary action remains a separate bridge. The perfectness theorem requires q>=2; at rank one the constant positive and negative rays give a two-point boundary instead. The actual cylinder probability law is supplied by the adjacent RadialFreeGroupBoundaryMeasure module.
