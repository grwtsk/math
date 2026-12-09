# Quantitative recovery limits on observation fibers

Local authorship: grwtsk contributors.

## Source and consumer

The conversation of 2026-12-09 asks what can remain inaccessible when a structure is represented by restricted observations or operations. The word “interstitium” motivates the question but is not treated as an already defined mathematical object. This module supplies a precise derived statement about incomplete observations. It does not equate information loss, radical inexpressibility, transcendence, or undecidability.

Its consumer is the signed-observation example in `CenteredQuintic.lean`: complete even and odd data reconstruct the value, while the odd part alone can lose a rational constant and alter the root. The exact factorization criterion already exists in `FactorizationFiberCompleteness.lean`; this module reuses it and adds a quantitative real-valued error bound.

## Primary analytic argument

Let `observe : X → Y` be an observation, `target : X → ℝ` the desired readout, and `estimate : Y → ℝ` any proposed decoder. If `observe(x)=observe(y)`, the decoder must output the same number `a` for both source points. The real triangle inequality gives

\[
|target(x)-target(y)|
\le |a-target(x)|+|a-target(y)|
\le 2\max\{|a-target(x)|,|a-target(y)|\}.
\]

Consequently at least one error is at least half the target separation. A uniform error bound `ε` forces variation at most `2ε` on every observation fiber. Conversely, a single collision with target gap greater than `2ε` disproves that uniform accuracy for every estimator using only those observations.

When the variation on every fiber is zero, the target is constant on each fiber. The repository's existing factorization theorem then supplies a decoder on the actual observed range. Restricting to this range handles empty source types without inventing a value in an unobserved codomain. Conversely, every such decoder is constant on fibers. This is a mathematical existence statement; no computable or efficient decoder follows from it.

As a finite witness, take two source points with constant observation and target values zero and two. Any single estimate has maximum error at least one. The estimate one attains one by elementary arithmetic, although this module only needs and formalizes the lower bound.

## Declaration correspondence

All names have prefix `GRWTSK.MathematicalLogicAndFoundations.GeneralLogic.ObservationFiberError`.

| Declaration | Source role and proof |
| --- | --- |
| `FiberBound` | Explicit bound on variation of the actual target on each observation fiber. |
| `UniformError` | Explicit pointwise error property for a supplied estimator, without assuming its existence. |
| `separation_le_error_sum` | Triangle inequality with the common decoded observation as the intermediate value. |
| `half_separation_le_max_error` | Bound each summand by their maximum and divide by two. |
| `fiberBound_of_uniformError` | Add the two uniform pointwise bounds. |
| `no_uniform_error_of_gap` | A strict gap contradicts the derived fiber bound for every estimator. |
| `fiberBound_zero_iff_recovery` | Absolute difference zero is equality; reuse the existing exact observed-range factorization criterion. |
| `constant_observation_error_at_least_one` | Specialize the half-gap theorem to two target values separated by two. |

The exact factorization theorem is imported from
`GRWTSK.FoundationsLogicAndTypeTheory.MathematicalLogic.InformationLoss`,
its established namespace in the existing repository source. No duplicate decoder axiom is introduced.

## Pinned sources and compatibility change

- Baseline: `grwtsk/math` commit `f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Existing [FactorizationFiberCompleteness.lean](https://github.com/grwtsk/math/blob/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783/GRWTSK/MathematicalLogicAndFoundations/GeneralLogic/FactorizationFiberCompleteness.lean), especially `factorsThrough_observedProfile_iff`.
- Mathlib contributors, [real number foundations](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Basic/Real/Basic.lean) and [linear arithmetic proof reconstruction](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Tactic/Linarith.lean).

The reused `FactorizationFiberCompleteness.lean` receives one compatibility edit: `rw [dif_pos hx]` becomes `rw [dite_eq_left hx]`, because the former theorem name is deprecated in the pinned toolchain. The theorem statements and all other contents of that existing file are preserved. `FactorizationFiber.lean` is reused unchanged.

## Verification and limits

Direct elaboration initially passed with a deprecated real import warning. That import was replaced by `Mathlib.Basic.Real.Basic` before the aggregate warning-as-error build. Exact final hashes, the complete audit and fresh replay are recorded in [RetainedRoot.md](../../FieldTheoryAndPolynomials/RetainedRoot.md).

The bounds are necessary conditions for recovery from the selected observation. They do not claim an actual observation collision without the stated equality premise, prove a converse approximation theorem, or address random estimators, computational complexity, smoothness, prime cancellation, or transcendental numbers.

Final aggregate verification: **PASS** for warning-as-error build, fresh imported-environment kernel replay, and the complete named-declaration axiom audit. Separate-agent analytic review found no missing premise or mathematical error. See [RetainedRoot.md](../../FieldTheoryAndPolynomials/RetainedRoot.md) for exact source identities and evidence scope.
