# Fourier inversion supplies a Jensen center

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurGap.exists_transform_ne_zero`. [Canonical Lean source](../WeilCenteredSchurGap.lean)

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, December 5, 2026, supplied edition, PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. §4.1, p. 6, choice of a nonzero value before (4.2). Direct formalization for continuous compact complex tests, expressed in the repository’s Fourier convention.

If all centered transforms vanish, their values at 1/2−2πiw vanish for every real w. These are exactly Mathlib’s Fourier values. The zero transform is integrable, so Fourier inversion recovers the continuous test pointwise as zero. Smoothness and RH are unnecessary here. A general L² representative instead requires the almost-everywhere inversion or Plancherel statement. [Mathlib’s real Fourier convention](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Fourier/FourierTransform.lean) · [Pointwise Fourier inversion](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Fourier/Inversion.lean)

Lean source blob `2306be714630572eb3112b48a2b0957e59c9c31f`, SHA-256 `5b868ade0c3c5ddcd2dbd2f1ad5eabb5f60e9ff51628216c6cca29f5865a8254`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Source elaboration, target build and module kernel replay against existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
