# `nearH1ShiftBound_of_classical_derivative`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilQuadraticForm.NativeH1ShiftFTC.nearH1ShiftBound_of_classical_derivative`](../WeilH1ShiftFTC.lean), source blob `84bc8434747ba2389923b36f233d386176b5d74d`.

R. A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied manuscript, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The earlier repository declaration, now a restriction of the real translation estimate used in the proof of Theorem 3.1.

The original interface takes actual real $C^1$ data with the function and its derivative in $L^2$. Its conclusion ranges over $(0,1]$. For each such $r$, project the positivity of $r$ from interval membership and apply the general real translation inequality under the very same hypotheses. The original real and paired character gamma-energy estimates continue to consume this declaration. The restriction follows directly from the larger domain, and both proofs use the same FTC, interval Cauchy–Schwarz and Fubini premises. See [the prior classical translation proof](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/WeilH1ShiftFTC.lean).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration and compilation passed. Target-module kernel replay against the existing imports passed. The transitive axiom report listed only `propext`, `Classical.choice`, and `Quot.sound`. Fresh replay of the entire dependency closure, clean dependency rebuild and independent analytic review are `NOT_RUN`.
