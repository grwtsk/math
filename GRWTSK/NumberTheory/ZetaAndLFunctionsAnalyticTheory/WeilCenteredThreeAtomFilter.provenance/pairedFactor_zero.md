# Normalization of the paired atom filter

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.ThreeAtomFilter.pairedFactor_zero`. [Canonical Lean source](../WeilCenteredThreeAtomFilter.lean)

For \(c>0\) and any real \(d,h\), evaluation at zero gives one. Evenness of hyperbolic cosine makes the two numerator brackets equal to \(c+\cosh(hd)\), and the latter is strictly positive since \(\cosh(hd)\ge1\). This is the unit-mass identity used to convolve probability filters without accumulating scalar factors. Keeping a bare product of the two unnormalized brackets would have mass \((c+\cosh(hd))^2\).

This is an original local derivation by grwtsk contributors, in the section “Isolating a quartet without a separation assumption on all zeros” of *Detecting the sparse Schur deficit with slowly growing frequency cutoffs*. The source uses Ingham’s density bound separately to sum the support radii of the infinite convolution. This declaration concerns one factor or its choice of step. [Analytical source](../WeilCenteredSparseFrequencyProbes.md#isolating-a-quartet-without-a-separation-assumption-on-all-zeros)

Lean source blob `96fa435f44920f5eb1735409328d15dc1c0e9764`, SHA-256 `8117923012d94f8f09a23d088af8b40a0a3d361ff4ed96b8445bf6930563be8c`. At Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, the target build and fresh module kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of all imports, a Lean proof of the full sparse detection theorem and independent external review are `NOT_RUN`.
