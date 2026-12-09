# Relations required of a proposed sphere-circuit representation

Maintained source: [SphereCircuitRelations.lean](SphereCircuitRelations.lean).
Namespace: `GRWTSK.Topology.SphereCircuitRelations`.
Local authorship: **grwtsk contributors**. OpenAI ChatGPT assisted mathematical derivation, Lean implementation, and audit. Project direction and human manuscript authorship: **R.A. Jacob Martone**.

## Mathematical consumer and provenance

The consumer is the proposed representation of controlled circuits using four-sphere profile data. This file proves finite coordinate counts and algebraic conditions that **any supplied representation** must satisfy. Its type parameter named `Sphere` is an arbitrary type. It is not a definition of smooth four-manifolds, diffeomorphism classes, connected sum, or an exotic-sphere family.

Primary project source: *Effective Weil comparison and controlled circuit profiles*, December 8, 2026, section 4 and Appendix C; the recovered `topology/audit.md` gives the detailed local argument. In particular, the source locators are §2 (algebraic profile coordinates), §3 (readout information erased by a collision), §5 (reversible work and Theorem E's finite-order obstruction), and §4 (the separate regular smooth-family discussion).

These Lean statements formalize local project consequences. They do not import or re-prove the external geometric preprints discussed by the project, and they make no claim about those papers' independent verification status. The abstract proofs use only cardinality, function equality, iteration, and ordered-field inequalities. No geometric existence premise is hidden in a constant name.

| Source identity | Value |
|---|---|
| Coordination | [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866) |
| Initial repository revision | `fee3cf9fe6867a99118549e114f5a0938c092404` |
| Full research packet SHA-256 | `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c` |
| Original constructive checkpoint SHA-256 | `7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411` |
| Local `topology/audit.md` SHA-256 | `fc0f709522550eda43266bd7d8eb712d01e68fdac0a78c9b58ad20cdbf25b77e` |
| Lean source SHA-256 | `20279276ec4ff82da7a556f2c1754af3c3b22e39319563cae53bb9c98d2d9f30` |
| Exact environment | Lean `4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612` |

## Complete algebraic argument

### Profile coordinates and decoder fibers

The finite index type `Profile n = Fin n → Bool` has `2^n` elements. Two independent such profiles have `4^n` elements. These are coordinate cardinalities, not theorems identifying a geometric invariant with a quantum Hilbert space and not runtime lower bounds for a succinct representation.

If `decode (encode x) = observable x` for every source, then any collision `encode x = encode y` forces `observable x = observable y`. Conversely, an explicitly exhibited collision with different observable values excludes every exact decoder through that encoding. This conclusion applies to the chosen encoding. It does not rule out a richer retained interface, an approximate decoder with a proved error budget, or a direct scalar algorithm.

### Finite-order gates and strict increments

Suppose `sigma : ℕ → Sphere` is injective and a proposed transition satisfies

\[
T(\sigma_r)=\sigma_{r+1}\quad\text{for every }r.
\]

Induction gives `T^[k](sigma r)=sigma(r+k)`. If `T^[8]` were the identity on the whole represented type, applying it to `sigma 0` would identify `sigma 8` with `sigma 0`, contradicting injectivity. The generalized theorem excludes every positive period under the same hypotheses.

The `T`-gate interpretation is conditional: a faithful action representing the gate must respect its order-eight identity, and a connected-sum interpretation must independently supply the injective family and the increment law. The module proves neither of those geometric premises. Injectivity is substantive. The explicit `Unit` example satisfies both an increment law and order eight because all family labels are equal.

### Reversible monotonicity

Let `R(T(x))=x`. If a real-valued potential never increases under either `T` or `R`, then

\[
\Phi(Tx)\le\Phi(x)=\Phi(R(Tx))\le\Phi(Tx),
\]

so `Φ(Tx)=Φ(x)`. An endpoint-only invariant with these two monotonicity conditions cannot provide strictly positive descent at every reversible gate. Remaining-source information, pending refinements, and explicit credit injections can change the applicable hypotheses. This theorem does not preclude such work potentials or prove a computational lower bound.

## Individual declaration correspondence

Every name has prefix `GRWTSK.Topology.SphereCircuitRelations`.

| Declaration | Kind | Project source and exact retained hypotheses |
|---|---|---|
| `Profile` | Abbreviation | Appendix C.2 / topology §2: a Boolean finite-coordinate index type. |
| `profile_card` | Theorem | That actual type has `2^n` elements; no geometric identification is assumed. |
| `two_color_profile_card` | Theorem | The product of two supplied coordinate types has `4^n` elements. |
| `decoder_fiber_condition` | Theorem | A supplied exact decoder forces the original observable to be constant on every encoding fiber. |
| `no_decoder_of_distinguished_collision` | Theorem | One collision with different readouts excludes every exact decoder through that encoding. |
| `iterate_advances` | Theorem | A supplied increment law implies the exact iterate formula for all natural `k,r`. |
| `no_order_eight_increment` | Theorem | Appendix C / topology Theorem E: injective labels plus an increment law contradict a global period-eight relation. |
| `no_positive_period_increment` | Theorem | Local generalization of the same proof to every strictly positive period. |
| `reversible_monotone_constant` | Theorem | Topology §5: a supplied left inverse and both monotonicity hypotheses imply constancy along the forward step. |
| `constant_family_respects_cycle` | Theorem | Exact hostile example showing that the injectivity requirement cannot simply be omitted. |

## Geometric and computational obligations left explicit

The project also discusses a **regular smooth family**: a compact smooth five-manifold with compatible boundary collars, a proper nonsingular projection to an interval, and its endpoint four-manifold fibers. The argument that such fibers are diffeomorphic requires the appropriate differential-topological definitions and theorem, including its boundary hypotheses. That smooth-family/Ehresmann-style argument is **NOT_FORMALIZED** by this module. None of the algebraic iteration theorems establishes it.

There is consequently no formal theorem here asserting existence of an exotic four-sphere, a disproof of a version of the Poincaré conjecture, or a transition between nondiffeomorphic spheres. To apply the algebraic results geometrically, one must construct the geometric types and invariants and prove the declared hypotheses for them. To apply them computationally, one must additionally provide a source-faithful, gate-compatible representation, an effective update and selected-readout procedure, and complete representation and bit-cost bounds. A geometric obstruction becomes a complexity statement only through such a proved quantitative reduction.

The module does not identify the profile indices with the actual source paths in `CircuitSource`, does not verify a source parser or gate compiler, and does not bound the information retained by a general circuit. A circuit word can be kept as additional data, but its update/readout cost must then be charged. No cardinality theorem alone decides that cost.

No result assumes Weil positivity. No theorem derives a universal circuit comparison, a polynomial classical simulation bound, or `P=BQP`. The finite obstruction statements are unconditional implications between their displayed algebraic hypotheses.

## Verification scope

- Exact pinned targeted build: **PASS**, no warnings emitted for this module.
- Transitive theorem-axiom audit of all 9 named theorems: **PASS**; every dependency set is contained in `propext`, `Classical.choice`, and `Quot.sound`.
- No new custom axiom, `sorryAx`, or native-decision trust extension occurs in those proofs.
- Separate fresh transitive kernel replay: **NOT_RUN** in this module-specific record; a later aggregate result may be recorded separately.
- Internal AI-assisted semantic cross-review: **PERFORMED**, including the explicit injectivity premise, all-source finite-order relation, decoder quantifiers, and reversible monotonicity assumptions.
- Independent external verifier and independent external mathematical review: **NOT_RUN**.
- Smooth-manifold realization, geometric existence claims, parser/compiler refinement, and operational complexity bounds: **NOT_FORMALIZED** here.

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](../QuantumTheory/QuantumComputation/WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
