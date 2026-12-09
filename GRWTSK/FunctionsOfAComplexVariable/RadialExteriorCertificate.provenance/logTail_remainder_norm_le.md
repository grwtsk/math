# GRWTSK.Radial.ExteriorCertificate.logTail_remainder_norm_le

Local attribution: grwtsk contributors.

Source: [../RadialExteriorCertificate.lean](../RadialExteriorCertificate.lean). Exact source SHA-256: `bdd9d7a7f8b4df4fd92a45283f7ca8512ec4c298e9c4ab66f4f4e9132bd2d822`.

## Full elaborated declaration type

The following type is copied verbatim from the successful combined
`#check @GRWTSK.Radial.ExteriorCertificate.logTail_remainder_norm_le`
audit at the Lean source SHA-256 recorded here. It exposes inherited section
parameters, typeclass instances, and hypotheses. This documentation correction
does not rerun or strengthen the verification results recorded below.

```lean
@GRWTSK.Radial.ExteriorCertificate.logTail_remainder_norm_le : ∀ {N : ℕ} {c : ℂ} {η : ℝ},
  η < 1 →
    (∀ (k : ℕ), ‖c / GRWTSK.Radial.Axial.complexOrbit c (N + k) ^ 2‖ ≤ η) →
      ∀ (m : ℕ),
        ‖GRWTSK.Radial.ExteriorCertificate.logTail N c -
              ∑ k ∈ Finset.range m, GRWTSK.Radial.ExteriorCertificate.logTailTerm N k c‖ ≤
          GRWTSK.Radial.ExteriorCertificate.tailBound (N + m) η
```

## Individual source correspondence

- Kind: **Local consequence**.
- Private source: *Radial differentiation across dimensions: Mandelbrot lifts and four boundary theories*, edition 7 December 2026.
- Exact locator: **Section 6.3, page 13, logarithmic tail and Theorem 6.1, equation (6.4)**.
- Original PDF SHA-256: `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. There is no public report URL or public-copy assertion.
- Pinned dependency: mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` with Lean `leanprover/lean4:v4.34.1`.

## Analytical argument and consumer

Use the exact finite-sum remainder identity and apply the same geometric bound at index N+m, retaining the original uniform ratio bound.

The mathematical consumer is absolute convergence and an exact norm bound for the actual principal-log orbit tail, an exact finite remainder identity, and every-order complex derivative bounds derived from a uniform finite escape test on a closed parameter disk.

The exact hypotheses in the statement are retained. Representation choices, the complete module scope, exact pinned upstream paths/digests/authors, and remaining bridges are recorded in [README.md](README.md). Those shared inputs are dependencies, not independent proof evidence.

## Totalized expressions and classical domain

The pointwise ratio-only lemmas `logTailTerm_norm_le`, `logTail_summable`,
`logTail_norm_le`, `logTail_sub_partialSum`, and `logTail_remainder_norm_le`
use Lean's totalized division. Their ratio premise does not by itself exclude
`complexOrbit c (N + k) = 0`: for example, `c = 0`, `N = 0`, and `η = 0`
satisfy the premise because the totalized quotients are zero. These are valid
statements about the defined expressions. Interpreting them as the classical
orbit-logarithm tail additionally requires every denominator iterate to be
nonzero. The uniform closed-disk theorems supply this condition from `R ≥ 2`
and the persistent orbit lower bound; `logTailTerm_differentiableAt` also retains
its explicit nonzero-iterate hypothesis. Thus the final holomorphy and Cauchy
bounds do not rely on a value assigned to division by zero.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `bdd9d7a7f8b4df4fd92a45283f7ca8512ec4c298e9c4ab66f4f4e9132bd2d822`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- This declaration's combined `#check @` and transitive `#print axioms` audit: **PASS**. Exact observed axioms: `propext, Classical.choice, Quot.sound`.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionsOfAComplexVariable.RadialExteriorCertificate`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.

## Unresolved scope

This proves the concrete logarithmic series and its derivatives. Identification with a normalized Green function or a Böttcher coordinate, and the associated telescoping/branch normalization, are not proved or asserted here. A pointwise escape test cannot replace the uniform disk hypotheses. The radius must be positive, and no uniform boundary derivative bound is inferred as the disk radius shrinks.
