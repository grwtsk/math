# `hermitianForm`

grwtsk contributors

[`GRWTSK.NumberTheory.WeilCenteredArithmetic.hermitianForm`](../WeilCenteredHermitian.lean), source blob `3f9d77c7ae2d24cc30ddd84f2aed821dc7feb20e`.

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, supplied edition, SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. Sections 1 and 3.1, (1.2) and (3.3).

Write $r(s)=1-\bar s$ and let $F_f$ denote the centered transform. The summand for a zero $s$ of multiplicity $m$ is

$$
\frac m2\left(\overline{F_f(r(s))}F_g(s)+\overline{F_f(s)}F_g(r(s))\right).
$$

It is conjugate-linear in $f$ and linear in $g$. Swapping the two tests conjugates its value. The transforms are complex-linear by integrability of the weighted compactly supported functions. The diagonal of this summand is the real part of the original reflected product multiplied by $m$. The native source theorem sums the unmodified diagonal to a real arithmetic value, so averaging that sum with its conjugate preserves the value. Polarizing absolutely summable diagonals gives absolute summability for each pair. Termwise additivity and scalar homogeneity now pass to the unordered sum.

This fills the Hermitian form in [the atlas interface](https://github.com/grwtsk/math/blob/88bcaeb6550c831968b7f3822825157d7e29ddea/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/NonrealZerosOfZetaSAndLSChiRiemannAndOtherHypotheses/WeilCriterion.lean). Suzuki's displayed product is linear in the first argument, while the atlas fixes conjugate-linearity in the first. On an off-line reflected pair, replacing the two reflected arguments by one would impose a positive square without the necessary critical-line equality. The source used for the normalization and comparison is [Suzuki, *On the Hilbert space derived from the Weil distribution*, (1.1)–(1.2) and (3.3)](https://www.cambridge.org/core/journals/canadian-journal-of-mathematics/article/on-the-hilbert-space-derived-from-the-weil-distribution/FD33EBD117A6B448053450DD8D62ADB6).

Lean v4.34.1 with Mathlib at `d13f23b723b8a846827a245b89c10fc7d3f11612`. Targeted elaboration, compilation and kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh dependency-closure replay, clean dependency rebuild and independent analytic review are `NOT_RUN`.
