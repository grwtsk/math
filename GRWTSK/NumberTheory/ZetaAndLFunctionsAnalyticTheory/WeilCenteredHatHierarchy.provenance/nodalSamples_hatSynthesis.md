# Recovery of dyadic hat coefficients

Local attribution is grwtsk contributors. Canonical declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.nodalSamples_hatSynthesis` in [WeilCenteredHatHierarchy.lean](../WeilCenteredHatHierarchy.lean).

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied 5 December 2026 edition, §4, equations (4.1)–(4.4), pp. 7–8. PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The dyadic schedule is a local specialization. [Original normalized tent](../../../RealFunctions/TentWeight.lean), [signed transfer truncation](../WeilCenteredTransfer.lean), [all-window matrix consumer](../WeilCenteredWindowCriteria.lean).

The local declaration specializes the uniform mesh to integer support radius A and spacing h = 2⁻ⁿ. At its own center a triangular tent takes value one. Distinct integer mesh indices are separated by at least h, where the other tent already vanishes. The dot product of the nodal hat values with the finite coefficient vector is therefore the original coefficient. This also covers an empty interior index set.

Sampling an arbitrary function at these nodes does not recover that function between the nodes. This identity recovers only the coefficients of the declared linear interpolant. It fixes the coordinates used in the finite arithmetic matrix.

Evidence for source Git blob `d1ed8eb88e23d92de0dddec05ebbbd11f096960f` uses Lean v4.34.1. Elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit returned `propext`, `Classical.choice`, and `Quot.sound`. Independent mathematical review and import-transitive kernel replay from an empty environment are `NOT_RUN`. No novelty is claimed.
