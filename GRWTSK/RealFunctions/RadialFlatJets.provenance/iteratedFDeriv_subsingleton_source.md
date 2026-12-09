# GRWTSK.RealFunctions.RadialFlatJets.iteratedFDeriv_subsingleton_source

Authors: grwtsk contributors.

## Full elaborated declaration type

Canonical source: [../RadialFlatJets.lean](../RadialFlatJets.lean). Source SHA-256: `ec21ac915359c5751faa97fb11b5be7bb08efa83fb04b56ab395de48b479d0e1`.

The following type is copied verbatim from the successful combined
`#check @GRWTSK.RealFunctions.RadialFlatJets.iteratedFDeriv_subsingleton_source`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.RealFunctions.RadialFlatJets.iteratedFDeriv_subsingleton_source : ∀ {E : Type u_1} {F : Type u_2}
  [inst : NormedAddCommGroup E] [inst_1 : NormedSpace ℝ E] [Subsingleton E] [inst_3 : NormedAddCommGroup F]
  [inst_4 : NormedSpace ℝ F] (f : E → F) (x : E) (n : ℕ), iteratedFDeriv ℝ (n + 1) f x = 0
```

All ambient implicit instances remain as stated in the linked source. A
probability instance is a proved property of the actual measure, not an
assumed replacement for constructing that measure.

## Exact source correspondence

Local manuscript: *Radial differentiation across dimensions*, 7 December 2026,
Sections 3.1 and 3.5, pages 6 and 8. PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. This is a private local edition;
no public report URL or publication claim is asserted.

**Individual method:** Section 3.1 zero-dimensional seed: every positive-order multilinear derivative has a zero input coordinate and is therefore the zero map.

The complete primary analytical argument, changes in representation,
upstream authors, pinned theorem sources and digests, mathematical consumer,
counterchecks and unresolved scope are in
[../RadialFlatJets.md](../RadialFlatJets.md). Its individually named declaration row is
part of this record. Imported foundational results are acknowledged as
adaptations, not independently reproved paper theorems.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `ec21ac915359c5751faa97fb11b5be7bb08efa83fb04b56ab395de48b479d0e1`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.RealFunctions.RadialFlatJets`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
