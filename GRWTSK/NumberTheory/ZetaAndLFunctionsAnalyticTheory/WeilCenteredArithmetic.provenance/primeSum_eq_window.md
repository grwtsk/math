# `primeSum_eq_window`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.primeSum_eq_window`](../WeilCenteredArithmetic.lean), source blob `782aa630edf7ea15abc4d37f554dd626bdb47023`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`, pp. 3–5, (1.3), (2.1) and (2.2).

Suppose the topological support of $f$ lies in $[-A,A]$. At each integer $n\ge2$ outside the active finite range, $\log n\ge2A$. Both factors in the autocorrelation can then be nonzero only where the original interval and its translate meet. At exact equality this intersection can contain an endpoint, which has zero Lebesgue measure. All outside terms therefore vanish. The weights at zero and one also vanish. The series consequently equals the finite sum with the original weights $\Lambda(n)/\sqrt n$ at every retained integer.

The paper indexes prime powers directly. The native finite set may also contain integers of zero weight, and its strict endpoint test gives the same answer by the endpoint calculation. Retaining only primes would lose, for example, the contribution at four. The support inclusion is the only hypothesis of this identity of totalized definitions. [`activePrimePowers`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilLowSchurEnclosure.lean#L52) and [`correlation_eq_zero_of_cutoff`](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilSourcePrimeCorrelation.lean#L101).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom report listed `propext`, `Classical.choice`, `Quot.sound`. Clean dependency rebuild, fresh replay of the entire import closure and independent analytic review are `NOT_RUN`.
