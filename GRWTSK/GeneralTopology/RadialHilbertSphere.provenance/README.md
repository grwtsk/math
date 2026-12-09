# RadialHilbertSphere: individual provenance

Authors: grwtsk contributors.

The 18 individual records in this directory refer to
[RadialHilbertSphere.lean](../RadialHilbertSphere.lean), exact SHA-256 `58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.
The authored analytical comparison, source correspondence and scope are in
[../RadialHilbertSphere.md](../RadialHilbertSphere.md). Each record retains its own declaration,
exact statement, report locator, source identity and evidence scope.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `58d979c9f480d1bf352bb758dd9cbb43bace03272012a9430e1fe5b771ab79ba`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 18 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.GeneralTopology.RadialHilbertSphere`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
