# Binary conjugacy for the quadratic escape frontier

Continuation of [#1869](https://github.com/grwtsk/math/issues/1869), Section 10.1.
Source: [RadialCantorConjugacy.lean](RadialCantorConjugacy.lean).
Namespace: `GRWTSK.Radial.CantorConjugacy`.

## Statement

Let J be the actual frontier of the basin of infinity for z ↦ z² − 3.
Let Binary = ℕ → Bool with its product topology and let shift(s)(n) = s(n+1).
There is a homeomorphism e : J ≃ₜ Binary with e(f(z)) = shift(e(z)),
where f is the restriction of the actual quadratic map to J.

The coding is the sign of the real part of each iterate. False is the
negative branch and true is the positive branch. The existing classification
ensures every bounded orbit is real and remains in [-beta,beta]; each
iterate has absolute value at least alpha > 1/2.

## Source correspondence

| Obligation | Lean declarations |
|---|---|
| Sign coding is well-defined; shift identity | realItinerary_succ, realOrbit_sign_gap, realOrbit_ne_zero, itinerary_shift |
| Both inverse branches preserve the survivor set and invert the forward map | bitBranch_first, bitBranch_step, bitBranch_survivor |
| Every finite binary prefix has an explicit realization | prefixApprox, prefixApprox_spec, exists_real_prefix |
| Uniform geometric diameter of a prefix class | real_prefix_bound |
| Complete itineraries distinguish points | realItinerary_injective_on_survivors, itinerary_injective |
| Domain is the original complex frontier, map is the actual quadratic map | frontier_survivor, frontier_real_eq, frontierPoint, frontierMap, frontierMap_val |
| Continuity and realization of every infinite binary word | continuous_itinerary, isCompact_frontier, itinerary_surjective |
| Homeomorphism and forward/inverse conjugacy | itineraryHomeomorph, itineraryHomeomorph_apply, binary_conjugacy, binary_conjugacy_inverse |
| Certified inverse reconstruction error | inverse_prefix_bound |

The finite decoder is defined by x₀(s) = beta and
xₙ₊₁(s) = g_{s(0)}(xₙ(shift(s))), where
g_false(y) = −√(y+3) and g_true(y) = √(y+3).
With q = 1/(2 alpha) < 1, its error relative to the inverse coding is
at most 2 beta qⁿ. This is a bound in the real metric, not a complexity
bound in any bit model.

Surjectivity is proved via compactness of the actual frontier and closedness
of the itinerary image in the Hausdorff product space. Every cylinder has
an explicitly realized point in this image, so no binary sequence is omitted.
No abstract Julia-set identification or classification of all Cantor spaces
is required.

## Verification

- Baseline: #1869, published at f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783.
- Baseline toolchain stated in that issue: Lean 4.34.1, Mathlib
  d13f23b723b8a846827a245b89c10fc7d3f11612.
- New module: **UNVERIFIED SOURCE CANDIDATE**. The available gateway does not
  expose this repository for local execution. No Lean build, kernel replay,
  or transitive axiom audit is claimed for this extension.
- Source intends no added axioms, proof holes, or changes to dependencies.
  No prior optional entry point or provenance record is altered.

Suggested acceptance commands in the pinned checkout:

```sh
lake build GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorConjugacy
lake env leanchecker --verbose GRWTSK.DynamicalSystemsAndErgodicTheory.RadialCantorConjugacy
```

For axiom inspection, import the module and execute:

```lean
#print axioms GRWTSK.Radial.CantorConjugacy.binary_conjugacy
#print axioms GRWTSK.Radial.CantorConjugacy.inverse_prefix_bound
#print axioms GRWTSK.Radial.CantorConjugacy.binary_conjugacy_inverse
```

Do not mark the issue's remaining binary-conjugacy obligation as kernel
verified until these checks actually pass. The other open obligations of
#1869 remain unchanged.
