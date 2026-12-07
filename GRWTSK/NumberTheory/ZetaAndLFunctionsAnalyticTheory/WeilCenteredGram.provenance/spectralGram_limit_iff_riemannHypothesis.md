# Convergence of the actual Gram stages characterizes RH

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.spectralGram_limit_iff_riemannHypothesis` in [WeilCenteredGram.lean](../WeilCenteredGram.lean).

## Source and mathematical return

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, 5 December 2026, §11, (11.1)–(11.4), pp. 17–18. The supplied edition has SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. [Native centered arithmetic criterion](../WeilCenteredCriterion.lean).

Under Mathlib RH every nontrivial zero equals its conjugate reflection. The exact centered arithmetic zero sum becomes an absolutely convergent sum of mρ |F(ρ)|². Strict height windows exhaust every finite subset, so the Euclidean Gram values converge for each fixed admitted test. Conversely each finite Gram value is nonnegative. The nonnegative half-line is closed, hence convergence to the actual Hermitian diagonal on every test makes that diagonal nonnegative. The criterion for this test space implies the original RH.

The forward inference needs the prescribed arithmetic limit for every test. A single positive matrix or convergence to a different positive value supplies no such claim. The reverse inference uses RH itself and gives no independent proof of global positivity.

## Verification

The exact source Git blob is `0ac5a81de12a071fff2cb5a59394ecd770870c4c`. Lean v4.34.1 elaboration and compilation passed. Kernel replay of the module from its imports passed. The declaration's transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full import closure from an empty environment are `NOT_RUN`. No novelty claim is made.
