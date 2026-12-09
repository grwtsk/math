# Weil simulation contract: individual theorem provenance

Authors: **grwtsk contributors**. OpenAI ChatGPT assisted mathematical derivation,
Lean implementation, and audit. The mathematical consumer is the full research
chain from the specified complete Weil form to the original scalar enclosure.

Local module: `GRWTSK.QuantumTheory.QuantumComputation.WeilSimulationContract`.
All declarations below have namespace prefix
`GRWTSK.QuantumComputation.WeilSimulationContract`.

## Sources and precise scope

The project source is *Effective Weil comparison and controlled circuit
profiles*, 8 December 2026, section 7 and Appendix A. Its recovered packet has
SHA-256 `bcf4bfd836b304527b7384fa20b5d8b618a9c43b63939cd9913a0a626d5fee8c`.
The original checkpoint has SHA-256
`7da80faa7710d51416d9ec9b9141fb26a0e3e6b73517edeea68b3bee88688411`.
These are local consequences and interfaces, not a formalization attributed to
an independent published complexity theorem. Novelty is not asserted.

The imports identify the exact complete Weil object, the finite work inequalities,
and the original source scalar. Their adjacent provenance records identify the
respective primary sources, normalization, assumptions, and limitations.

## Declaration correspondence and analytical argument

| Declaration | Result and exact hypotheses |
|---|---|
| `weil_selected_refinements` | For every analytic input `A`, assuming `HWeil A`, every sequence of actual admissible tests, every finite length `n`, and positive comparison constant `B`, the bound `n ≤ 8192 initialBound B²` follows from the stated initial upper bound and all stated local quadratic/correlation/selection inequalities. |
| `weil_polynomial_potential_cost` | Under `HWeil A`, the actual energies `A.value (tests t)` and explicitly supplied injection, rate, work, and complete-cost bounds yield `total ≤ base^(a+r+c)`. Every local cost and budget estimate remains a premise. |
| `centered_probability_contains` | For every real `p` and rational center, a full error radius at most `1/32` produces an exact rational interval of width at most `1/16`. No Weil premise. |
| `whole_residual_scalar_interval` | For every original source, rational center, residual, and new defect, the exact probability decomposition and the shared absolute error budget produce an interval for the original scalar of width at most `2^h/16`. No Weil premise. |
| `promised_decision_of_conversion` | Assuming `HWeil A` and the explicitly supplied auxiliary `DeclaredWeilIntervalCondition A N`, one obtains a semantic procedure whose rational comparison decides the supplied promised family. This proves no runtime bound on an actual machine. |

`centeredProbabilityInterval` and `centeredScalarInterval` are executable
rational constructions. The latter multiplies both endpoints by the original
source's `2^h`; it never substitutes a reduced gate word's Hadamard count.

`DeclaredWeilIntervalCondition` is an **auxiliary semantic definition**. Its
certificate size is the actual bit-list length, but arbitrary function fields
and assigned costs do not describe a machine execution. Indeed, semantic
interval suppliers can be paired with zero cost fields even if their evaluation
has no efficient implementation. Thus this weaker condition may hold
unconditionally. It is not a faithful formal statement of the central unresolved
algorithmic claim. The separate machine-level contract requires actual bounded
machine executions; source and rational serialization also need refinement.

For the first work theorem, each selected step reduces the energy by at least
`1/(8192 B²)`. Finite telescoping gives a total payment at most the initial
energy because `HWeil A` makes the terminal energy nonnegative. Dividing by
the positive decrement gives the displayed count. This identifies the exact
use of the hypothesis: it supplies the terminal nonnegativity, while the
initial budget, atom normalization, local identity, correlation estimate, and
effective selector are separate source-specific requirements.

For the second work theorem, the same nonnegativity discards the terminal
potential. The lower rate `base^(-r)` and budget `base^a` bound total charged
work by `base^(a+r)`. Multiplication by the supplied per-operation bound gives
the exponent `a+r+c`. The theorem counts only what `htotal` actually covers;
it does not permit cost-free failed searches or zero-work control iterations.

The scalar theorem first uses the triangle inequality on the complete current
residual and the explicitly new defect. It then multiplies the rational
probability interval by the positive original `2^h`. This transports one shared
error budget; it does not add the same old defect again at successive prefixes.

## Counterexamples and missing bridges

The companion echo example disproves diagonal-only retirement for an arbitrary
allowed suffix. The full path comparison retains exponential dimension, and
a one-dimensional coordinate equal to the unknown answer hides evaluation
work. Neither a positive form nor small quotient dimension constructs a usable
selector. The mathematical argument must also supply a source-specific
representation, complete error bounds, and real operation-count bounds.

No theorem here constructs a polynomial selector, proves all-source coverage,
formalizes the classes P or BQP as bit-machine language classes, supplies a
faithful geometric gate realization, or proves `H_Weil → P=BQP`.

## Verification

Exact Lean version: `4.34.1`. Mathlib revision:
`d13f23b723b8a846827a245b89c10fc7d3f11612`.
Lean source SHA-256:
`b76b5dfda29d2bdb03465fe4daa818d46639428cbb07c64072759f9d05b516ce`.

- Targeted `lake build`: **PASS** for the final exact source and aggregate.
- Per-theorem transitive axiom audit: **PASS** for all five named theorems in
  the complete 216-theorem audit; only `propext`, `Classical.choice`, and
  `Quot.sound` occur.
- Fresh transitive kernel replay: **NOT_RUN** at initial authoring; see the
  aggregate verification record for the eventual exact result.
- Internal AI-assisted semantic cross-review: **PASS** for the energy and scalar
  arguments; the declared-cost weakness was identified and documented above.
- Independent external mathematical review: **NOT_RUN**.
- Uniform conversion and operational bit-cost refinement: **NOT_PROVED**.

Operational execution logs are not maintained mathematical source. The
coordinating issue is [grwtsk/math#1866](https://github.com/grwtsk/math/issues/1866).

## Combined verification scope

The final aggregate build and the complete audit of all 216 named theorems
**passed** at the exact source set recorded in
[the aggregate verification record](WeilCircuitFormalization.md). The broader
empty-environment replay was started and had **not completed** at publication
preparation; it is not counted as a successful fresh replay. Per-module
`NOT_RUN` entries above describe the earlier individual scope, not a claim that
the combined run was never attempted. No independent external review is implied.
