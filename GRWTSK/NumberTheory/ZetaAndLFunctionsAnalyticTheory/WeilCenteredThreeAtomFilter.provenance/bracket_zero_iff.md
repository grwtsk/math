# Zeros of a single three-atom bracket

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.ThreeAtomFilter.bracket_zero_iff`. [Canonical Lean source](../WeilCenteredThreeAtomFilter.lean)

For real \(0<c<1\), \(c+\cosh(x+iy)=0\) exactly when \(x=0\) and \(\cos y=-c\). The imaginary part is \(\sinh x\sin y\). If \(x\ne0\), then \(\sin y=0\) and the real part of \(\cosh(x+iy)\) equals \(\pm\cosh x\), which has magnitude at least one. At \(x=0\) the desired cosine equation is also sufficient. The upper bound on \(c\) matters. For \(c>1\), the points \(\pm\operatorname{arcosh}(c)+i\pi\) satisfy the bracket equation outside the imaginary axis. Translation and positive rescaling give the two-line zero set of the sparse probe filter.

This is an original local derivation by grwtsk contributors, in the section “Isolating a quartet without a separation assumption on all zeros” of *Detecting the sparse Schur deficit with slowly growing frequency cutoffs*. The source uses Ingham’s density bound separately to sum the support radii of the infinite convolution. This declaration concerns one factor or its choice of step. [Analytical source](../WeilCenteredSparseFrequencyProbes.md#isolating-a-quartet-without-a-separation-assumption-on-all-zeros)

Lean source blob `96fa435f44920f5eb1735409328d15dc1c0e9764`, SHA-256 `8117923012d94f8f09a23d088af8b40a0a3d361ff4ed96b8445bf6930563be8c`. At Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`, the target build and fresh module kernel replay against existing imports passed. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of all imports, a Lean proof of the full sparse detection theorem and independent external review are `NOT_RUN`.
