# `shiftEnergy_le_derivative_energy`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilQuadraticForm.TransferRemainder.shiftEnergy_le_derivative_energy`](../WeilTransferRemainder.lean), source blob `fab1f47861bba7d83b1f4fd413619037e20df3cc`.

R. A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied manuscript, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Proof of Theorem 3.1, the translation estimate preceding the tail sum.

Apply the real integral translation inequality separately to the two real components of $f$ and of its classical derivative. They have finite squared integrals by continuity and compact support. Translation preserves Lebesgue measure, so the squared differences also are integrable. The real and imaginary coordinate maps are continuous real-linear maps. They commute with real differentiation, and their squared coordinates add to the squared complex norm. Adding the two component inequalities therefore gives the claim with the same constant one.

This is a classical compact $C^1$ specialization of the paper's weak $H^1$ assertion. It provides the input displacement bound for every positive slice rate and every smooth RH criterion test. The proof returns the derivative energy of the input itself. The norm of the input alone gives no uniform relative quadratic shift estimate in this class, as modulation to increasing frequencies shows. The real FTC and Fubini calculation comes from [the prior classical translation proof](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/WeilH1ShiftFTC.lean).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration and compilation passed. Target-module kernel replay against the existing imports passed. The transitive axiom report listed only `propext`, `Classical.choice`, and `Quot.sound`. Fresh replay of the entire dependency closure, clean dependency rebuild and independent analytic review are `NOT_RUN`.
