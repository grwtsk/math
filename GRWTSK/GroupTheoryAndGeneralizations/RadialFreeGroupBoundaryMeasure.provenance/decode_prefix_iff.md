# GRWTSK.Radial.FreeGroupBoundaryMeasure.decode_prefix_iff

Local attribution: grwtsk contributors.

Source: [../RadialFreeGroupBoundaryMeasure.lean](../RadialFreeGroupBoundaryMeasure.lean). Exact source SHA-256: `c8112b7e873a8ef0a8e83a1568b70906f1686bd3f2d705f89884bf56dc801fc0`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.FreeGroupBoundaryMeasure.decode_prefix_iff`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Radial.FreeGroupBoundaryMeasure.decode_prefix_iff : ∀ {q : ℕ}
  (u : GRWTSK.Radial.FreeGroupBoundaryMeasure.Input q) (x : ℕ → GRWTSK.Radial.FreeGroupBoundary.Letter q)
  (hx : x ∈ GRWTSK.Radial.FreeGroupBoundary.boundary q) (n : ℕ),
  GRWTSK.Radial.FreeGroupBoundaryMeasure.decode u ∈ PiNat.cylinder x (n + 1) ↔
    u.1 = x 0 ∧ u.2 ∈ PiNat.cylinder (GRWTSK.Radial.FreeGroupBoundaryMeasure.encodeSteps x hx) n
```

## Individual source correspondence

- Kind: **Local construction realizing the report probability law**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 8.2, page 17, natural non-backtracking probability law and cylinder-mass formula**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

Agreement of decoded words through n+1 coordinates determines the initial letter and, through the inverse successor equivalences, the first n input choices. Conversely these data reconstruct every coordinate of that prefix by induction.

The mathematical consumer is an actual probability measure concentrated on the explicit reduced-word boundary, with exact mass 1/[2q*(2q-1)^n] for every reduced prefix cylinder of length n+1.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `c8112b7e873a8ef0a8e83a1568b70906f1686bd3f2d705f89884bf56dc801fc0`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GroupTheoryAndGeneralizations.RadialFreeGroupBoundaryMeasure`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

The cylinder formula is proved for reduced cylinders, using the actual decoder and product measure. The output is the conventional symbolic non-backtracking law, not an asserted identification with a measure on a separately defined Gromov boundary or Cayley-graph end space. This module does not prove action invariance, Hausdorff dimension, or an abstract uniqueness theorem for all alternate constructions. The cylinder law itself does not mention the chosen finite enumeration.
