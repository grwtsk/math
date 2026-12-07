# From a one-sided ramp and its signed mean to absolute mass

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.RampAveraging.integral_abs_le_of_domination`. [Canonical Lean source](../WeilCenteredRampAveraging.lean)

On any measurable space let \(\mu\le\nu\), with \(\nu\) a probability, and let \(C\) be real and \(\nu\)-integrable. Assume \(C\le U\) almost everywhere for \(\nu\), \(U\ge0\), and \(\int C\,d\nu\ge-L\). Then \(\int|C|\,d\mu\le2U+L\). To prove this, the two inequalities \(C\le 2U-C\) and \(-C\le 2U-C\) give \(|C|\le2U-C\). The integral of \(2U\) is exactly \(2U\), and the lower bound on the mean controls the other term. Measure domination applies to the nonnegative integrand \(|C|\).

A pointwise upper bound alone allows \(C=-N\) everywhere and gives no absolute control independent of \(N\). A lower signed mean alone allows cancellation between large positive and negative values. Both hypotheses are required by this route. The comparison measure need not itself be a probability.

This is a local measure-theoretic deduction by grwtsk contributors. Its mathematical consumer is the conversion of one-sided signed-ramp data to local absolute-integral control for the terminal prime readings. The lower mean, the upper bound and the covering measure retain their individual arithmetic obligations. An upper estimate on a positive part in the source ramp does not itself provide the lower mean. [Arithmetic ramp transfer](../WeilCenteredOrdinaryPrimeRampTransfer.md) · [Terminal prime samples and comparison with the source ramp](../WeilCenteredSparseFrequencyProbes.md#the-outstanding-arithmetic-estimate)

Lean source blob `1fde65724c5a6fb431618ab923fe8265dd86bc85`, SHA-256 `285a825f9ea67f9d3bd9e9e7b8b52c47f87eb905fcbd5b74a743ff6f58d68387`. Target build and fresh module kernel replay against existing imports passed under Lean v4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the whole dependency closure and independent human review are `NOT_RUN`.
