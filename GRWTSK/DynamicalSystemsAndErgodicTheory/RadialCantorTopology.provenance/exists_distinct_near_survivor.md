# GRWTSK.Radial.CantorTopology.exists_distinct_near_survivor

Local attribution: grwtsk contributors.

Source: [../RadialCantorTopology.lean](../RadialCantorTopology.lean). Exact source SHA-256: `e42aa5ab71fcced9a2293db12b383cb2974ea66ad8eb33853b0c2b757280f895`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.CantorTopology.exists_distinct_near_survivor`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
GRWTSK.Radial.CantorTopology.exists_distinct_near_survivor : ∀ (n : ℕ) (x : ℝ),
  GRWTSK.Radial.CantorTopology.RealSurvivor x →
    ∃ y,
      GRWTSK.Radial.CantorTopology.RealSurvivor y ∧
        y ≠ x ∧ |y - x| ≤ 2 * GRWTSK.Radial.CantorJulia.beta * GRWTSK.Radial.CantorTopology.contraction ^ n
```

## Individual source correspondence

- Kind: **Local consequence completing the contraction argument**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 10.1, page 21, inverse-branch contraction paragraph, equation (10.3), and Theorem 10.1**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

At depth zero choose one of the two surviving endpoints different from x; its distance is at most 2 beta. Inductively find a distinct survivor near q(x), pull it back through the branch having the sign of x, use the right inverse to preserve distinctness, and multiply the distance bound by the strict contraction factor. This yields distance at most 2 beta times contraction to the nth power.

The mathematical consumer is proof that the actual bounded set, already identified with the escape-basin frontier for z squared minus three, is nonempty, compact, perfect and totally disconnected.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `e42aa5ab71fcced9a2293db12b383cb2974ea66ad8eb33853b0c2b757280f895`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorTopology`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

The final theorems assert the four displayed concrete Cantor properties. An explicit homeomorphism to binary sequence space and a conjugacy with the shift map are not constructed. The proof uses the actual escape-basin and bounded-set definitions from RadialCantorJulia, and does not invoke an unproved abstract rational-dynamics or normal-family Julia theorem. No general Newton full-basin boundary claim is transferred from this quadratic example.
