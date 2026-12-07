# Harmonic bound for ranks including every tie

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampSparseCount.tie_rank_harmonic_bound`. [Canonical Lean source](../WeilCenteredRampSparseCount.lean)

Let \(d(0)\ge\cdots\ge d(n-1)\) and \(r(j)=\#\{k:d(k)\ge d(j)\}\). The initial segment through \(j\) has \(j+1\) elements, all counted by \(r(j)\). Hence \(r(j)\ge j+1\), including repeated values of \(d\). For a subset \(D\), reciprocal order and nonnegativity give
\[
 \sum_{j\in D}\frac1{r(j)}\le\sum_{j\in D}\frac1{j+1}
 \le \sum_{j=0}^{n-1}\frac1{j+1}.
\]
This includes the empty enumeration. Strictly decreasing values and the full set \(D\) attain equality. If every value is equal, all ranks are \(n\), so for \(n>0\) the left side is \(|D|/n\). Counting only strictly larger displacements would give rank zero at a maximal value.

This finite combinatorial deduction is by grwtsk contributors. In the intermediate-band proof \(D\) contains the discarded zero occurrences in one ordinate shell. Equal displacements can be enumerated in any order, and multiplicity contributes one index per occurrence. The reciprocal sum controls the sum of squared-amplitude allowances in that shell. The spectral and density estimates supporting the full integral bound remain analytical inputs. [Discarded zero occurrences and shell rank](../WeilCenteredRampIntermediateBand.md#removing-zeros-with-a-small-integrated-error)

Lean source blob `79c730de997f20ed9c576c41eadbafb958b8ebec`, SHA-256 `86fd98fa5e09f4f2a15b0be1012209f9934522d3773368e11832ebe4173b8c1c`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent human review are `NOT_RUN`.
