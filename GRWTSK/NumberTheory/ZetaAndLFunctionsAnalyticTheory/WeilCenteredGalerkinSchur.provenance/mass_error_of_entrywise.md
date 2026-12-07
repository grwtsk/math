# Observation error in physical mass from componentwise enclosures

Local attribution is grwtsk contributors. The declaration is `GRWTSK.NumberTheory.WeilCenteredArithmetic.GalerkinSchur.mass_error_of_entrywise` in [WeilCenteredGalerkinSchur.lean](../WeilCenteredGalerkinSchur.lean).

## Source and mathematical return

R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §6.2, equation (6.4) and its entrywise error estimate, p. 9. The supplied manuscript has SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`.

For D=J−K, expand the quadratic value and use the triangle inequality entry by entry. Its absolute real part is at most τ(Σ|cᵢ|)², bounded by kτΣ|cᵢ|² by Cauchy–Schwarz. Divide the supplied lower mass estimate (h/6)Σ|cᵢ|² ≤ c*Gc by h/6. The physical observation charge is 6kτ/h, with k=N+1 on the paper mesh. The all-ones perturbation attains the factor k on constant vectors in the coefficient metric. [Endpoint-inclusive lower mass](endpoint_hat_mass_lower_bound.md).

## Verification

The Lean source Git blob is `0212dc1e27b2405eda2fe5deffd71a18f52612cb`. Lean 4.34.1 elaboration and compilation passed. Kernel replay of this module from its imported environment passed. The transitive declaration audit returned `propext`, `Classical.choice` and `Quot.sound`. Independent mathematical review and replay of the full dependency closure from an empty environment are `NOT_RUN`.
