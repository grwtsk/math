# Support of the entire nodal trial family

Local attribution is grwtsk contributors. Canonical declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.hatSynthesis_supported` in [WeilCenteredHatHierarchy.lean](../WeilCenteredHatHierarchy.lean).

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied 5 December 2026 edition, §4, equation (4.1) and the zero-extension convention, p. 7. PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The dyadic schedule is a local specialization. [Original normalized tent](../../../RealFunctions/TentWeight.lean), [signed transfer truncation](../WeilCenteredTransfer.lean), [all-window matrix consumer](../WeilCenteredWindowCriteria.lean).

The finite coefficient indices are the nodes strictly inside [−A,A]. The first tent begins at or to the right of −A. The last tent ends no later than A because i + 2 ≤ 2A · 2ⁿ for every index i. Outside the window every tent term vanishes, including tents with nonzero coefficients. Closure preserves this inclusion because the window is closed.

Allowing an additional tent centered at an endpoint would generally extend the physical support one mesh step beyond the window. The result uses the interior indices, zero extension, and the original mesh radius. It applies to every complex coefficient combination.

Evidence for source Git blob `d1ed8eb88e23d92de0dddec05ebbbd11f096960f` uses Lean v4.34.1. Elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit returned `propext`, `Classical.choice`, and `Quot.sound`. Independent mathematical review and import-transitive kernel replay from an empty environment are `NOT_RUN`. No novelty is claimed.
