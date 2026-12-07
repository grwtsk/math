# `realShiftEnergy_le_derivative_energy`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilQuadraticForm.NativeH1ShiftFTC.realShiftEnergy_le_derivative_energy`](../WeilH1ShiftFTC.lean), source blob `84bc8434747ba2389923b36f233d386176b5d74d`.

R. A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied manuscript, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Proof of Theorem 3.1, the positive-displacement translation estimate.

The earlier repository theorem restricted its statement to $0<r\leq1$ in order to feed a gamma-head estimate. Its displayed proof uses only $r>0$. For any such $r$, FTC expresses the difference on $[t,t+r]$ as the integral of the derivative. Cauchy–Schwarz on this interval supplies the factor $r$. Fubini and translation invariance integrate the derivative square over the base point and then over the interval, giving a second factor $r$. The same $L^2$ assumptions ensure that the difference and derivative square are integrable.

The extended domain supplies both real component estimates of the complex full-displacement Weil tests. No maximum displacement or compact-support restriction is required here. The earlier argument and its consumer are in [the prior classical translation proof](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/WeilH1ShiftFTC.lean).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration and compilation passed. Target-module kernel replay against the existing imports passed. The transitive axiom report listed only `propext`, `Classical.choice`, and `Quot.sound`. Fresh replay of the entire dependency closure, clean dependency rebuild and independent analytic review are `NOT_RUN`.
