# `CompactH1.shift_bound`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.CompactH1.shift_bound`](../WeilCenteredSobolevTransfer.lean), source blob `43908a8cb118245eb08859a05e710c52acca5e31`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The translation bound in the proof of Theorem 3.1.

For each base point $x$ and positive lag $r$, the representative's increment equals the integral of $g(x+u)$ for $0<u\leq r$. The triangle inequality followed by Cauchy–Schwarz against the constant one gives an upper bound $r\int_0^r |g(x+u)|^2du$ for its squared modulus. Translation invariance preserves the total squared derivative integral on each lag fiber. The lag interval has finite measure, so the double integrand is integrable. Fubini followed by the interval volume contributes another factor $r$, giving the quadratic displacement bound on the whole positive axis.

This proof uses the actual $L^2$ derivative and accommodates jumps in its pointwise values. The corresponding classical $C^1$ result is proved separately by projecting onto real and imaginary parts in [the classical transfer module](../WeilTransferRemainder.lean). Both proofs rely on Lebesgue translation invariance and the exact derivative. A derivative-independent quadratic bound would fail uniformly under high-frequency modulation.

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
