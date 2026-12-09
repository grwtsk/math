# Concrete Cantor probability and analytic boundary zeros: source map

Authors: grwtsk contributors.

## Exact source and consumer

The maintained source is [RadialCantorMeasure.lean](RadialCantorMeasure.lean),
namespace `GRWTSK.Radial.CantorMeasure`. It supplies the concrete probability
measure and quantitative cap estimate required by the Herglotz integral in
[RadialHerglotz.lean](RadialHerglotz.lean). The final radial-zero statements
refer to an actual measure and actual integral, with no assumed Cantor
regularity interface.

The local source is *Radial differentiation across dimensions*, edition dated
7 December 2026, Section 7.1: the Cantor-supported Herglotz construction and
the cap-mass mechanism for its radial zeros. The supplied PDF has SHA-256
`08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`.
This is a local source, not an external publication or a novelty certificate.

The exact checked Lean source has SHA-256
`8dc417cb99207dd70b8bef7d1b9d57efa7c12490bdfd62de40468ce60d400ec1`.
The imported local Herglotz source has SHA-256
`be1c8f2bf928f3813d90e58b2acf563812437f79e9d28735d5cef3e387fc6a0e`.

## Primary analytical argument

Start with the actual infinite product of independent fair Bernoulli measures
on `ℕ → Bool`. A cylinder fixing the first `n` bits has probability `2^(-n)`.
Map each bit sequence to the standard ternary real with digits zero and two,
and then map `x ∈ [0,1]` to `exp(i*x)`. The latter is injective on this short
arc. The resulting pushforward is a probability measure on the unit circle.
Its range is exactly the standard ternary Cantor set mapped into that arc.

The exact digit tail estimate says that agreeing on the first `n` digits
places the two ternary reals within `3^(-n)`. The proof of the circle estimate
uses `|exp(i*t)-1| ≤ 2|t|` for `|t|≤1`, so a complete prefix cylinder maps
inside the closed circle cap of radius `2*3^(-n)` about its encoded point.
Consequently that cap has mass at least `2^(-n)`.

Put `α = log(2)/log(3)`. The source proves `0<α<1` and
`(3^(-n))^α = 2^(-n)`. For any `0<δ≤1`, choose `n` with
`3^(-(n+1)) < δ ≤ 3^(-n)`. A cylinder fixing `n+2` digits has diameter
bound `2*3^(-(n+2)) < δ` and mass `2^(-(n+2))`. Therefore, at every point
`ξ` of the actual Cantor arc,

`μ.real (closedBall ξ δ) ≥ (1/4) * δ^α`.

This is a uniform lower estimate proved from the concrete cylinder masses.
It is not a regularity premise. It implies every neighborhood of every arc
point has positive measure; concentration on the closed arc gives the reverse
inclusion, proving exact support equality. Singletons have zero measure
because their code cylinders have mass tending to zero, and both coding maps
are injective.

The measure and lower estimate are then substituted directly into the actual
Herglotz theorems. Its real part tends to positive infinity on every radial
approach to the Cantor arc, so its negative exponential tends to zero there.
The function is analytic and bounded by one inside the disk and is nowhere
zero. On the complement of the closed arc, the same integral gives analytic
continuation. At unit-circle points outside the arc its value has modulus
one, and the radial limit equals that continued value.

## Retained hypotheses, representation, and scope

The measure is the fair Bernoulli pushforward for the standard middle-third
Cantor set. No probability measure, support set, local-mass exponent, or
lower-bound constant is left as an input to the final corollaries. The arc
parametrization is `exp(i*x)` for `x ∈ [0,1]`, so its endpoints are distinct;
there is no identification caused by wrapping a full circle.

The quantitative bound concerns the usual complex Euclidean closed balls.
The radial parameter is `δ ↓ 0`, with interior point `(1-δ)ξ`, exactly matching
the Herglotz interface. A function value assigned on the Cantor arc is not
claimed to equal its radial limit; no continuous extension across that arc
is asserted. The scalar analytic function is nonzero in the open disk even
though it has zero radial boundary limits on the Cantor arc.

An upper mass bound, exact Hausdorff dimension, and a separate proof of zero
arc-length measure are not included. Neither is needed for the proved
lower-mass/radial-zero implication. Nonatomicity is established directly by
the singleton statements, not inferred from an unproved dimension claim.

## Individual declaration correspondence

All declarations in this table have prefix `GRWTSK.Radial.CantorMeasure.`.
The definitions `CantorCode`, `ternaryPoint`, `circleArc`, `circlePoint`,
`cantorArc`, `prefixCylinder`, `cantorExponent`, `fairCoin`, `bernoulliCodes`,
and `cantorMeasure` expose the actual coding, maps, probability measure, and
quantitative parameters.

| Declaration | Source method and exact role |
|---|---|
| `ternaryPoint_mem_cantorSet` | Standard zero-two ternary coding, pinned Mathlib `ofDigits_bool_to_fin_three_mem_cantorSet`. |
| `ternaryPoint_mem_unitInterval` | Standard Cantor coding lies in `[0,1]`, retaining both endpoint bounds. |
| `continuous_ternaryPoint` | Pinned Mathlib `Real.continuous_ofDigits` composed with digit conversion. |
| `injective_ternaryPoint` | Pinned Mathlib `cantorSetEquivNatToBool`; uniqueness of zero-two ternary codes. |
| `continuous_circleArc` | Continuity of the actual map `x ↦ exp(i*x)`. |
| `norm_circleArc` | Its image lies on the unit circle. |
| `circleArc_dist_le` | Local factor-two distance bound from `Complex.norm_exp_sub_one_le`. |
| `circleArc_injOn` | Actual injectivity on `[0,1]`, using the exponential's principal imaginary strip. |
| `continuous_circlePoint` | Composition of the two actual coding maps. |
| `injective_circlePoint` | Both maps are injective on the relevant domain. |
| `isEmbedding_circlePoint` | Compact-to-Hausdorff embedding of Cantor code space into the circle. |
| `norm_circlePoint` | Every coded point is on the unit circle. |
| `cantorArc_eq_image` | Identifies the range with the image of Mathlib's standard ternary `cantorSet`. |
| `isCompact_cantorArc` | Compact image of the actual standard Cantor set. |
| `isClosed_cantorArc` | Hausdorff compactness supplies the closed support carrier. |
| `norm_eq_one_of_mem_cantorArc` | Unit-circle identity for every point in the support carrier. |
| `circlePoint_dist_le_of_mem_prefix` | Pinned `Real.abs_ofDigits_sub_ofDigits_le` plus the proved circle distance bound. |
| `cantorExponent_pos` | Exact `log(2)/log(3)` is positive. |
| `cantorExponent_lt_one` | Exact exponent is strictly below one. |
| `ternary_rpow_cantorExponent` | Exact real-power identity `(1/3)^α=1/2`. |
| `ternary_pow_rpow_cantorExponent` | The same identity at every integer cylinder scale. |
| `isProbabilityMeasure_fairCoin` | Actual fair Bernoulli measure, pinned Mathlib probability instance. |
| `fairCoin_singleton` | Each of the two atoms has mass exactly `1/2`. |
| `isProbabilityMeasure_bernoulliCodes` | Actual infinite product is a probability measure. |
| `bernoulliCodes_prefixCylinder` | Pinned `Measure.infinitePi_pi`; exact mass `2^(-n)` in extended nonnegative reals. |
| `bernoulliCodes_real_prefixCylinder` | Exact cylinder mass in real-valued measure notation. |
| `bernoulliCodes_singleton` | Singleton mass is zero by its bounds at all prefix scales. |
| `isProbabilityMeasure_cantorMeasure` | Explicit circle pushforward is a probability measure; measurability follows from the proved continuity. |
| `cantorMeasure_singleton` | Circle pushforward has zero singleton masses, using injectivity and the code singleton result. |
| `cantorMeasure_ae_mem_arc` | Full concentration on the actual coded Cantor arc. |
| `cantorMeasure_ae_norm` | The unit-circle support hypothesis of the Herglotz integral is discharged. |
| `cantorMeasure_cylinder_mass_lower` | A complete prefix cylinder maps into a cap of radius `2*3^(-n)`. |
| `cantorMeasure_mass_lower` | Uniform concrete estimate `(1/4)*δ^α ≤ μ.real(B̄(ξ,δ))` for all support points and `0<δ≤1`. |
| `support_cantorMeasure` | Exact equality of Mathlib measure support with the standard Cantor arc. |
| `cantorMeasure_eventually_mass_lower` | The uniform estimate in the exact `𝓝[>] 0` form consumed by the radial integral theorem. |
| `herglotzIntegral_real_tendsto_atTop` | Report Section 7.1, actual Herglotz radial divergence, with all measure hypotheses proved concretely. |
| `singularExponential_radial_zero` | Report Section 7.1, zero radial limit at every point of the actual Cantor support. |
| `singularExponential_analyticOnNhd` | Actual holomorphy throughout the open unit disk, via the proved integral differentiation theorem. |
| `singularExponential_ne_zero` | The concrete exponential never vanishes. |
| `singularExponential_norm_le_one` | The actual interior function is bounded by one. |
| `singularExponential_analyticOnNhd_compl_arc` | Actual analytic continuation through the entire complement of the closed Cantor arc. |
| `singularExponential_norm_eq_one_off_arc` | On the unit circle outside the support, the continued value has modulus one. |
| `singularExponential_radial_limit_off_arc` | Radial limits outside the arc equal the actual continued values. |

## Pinned upstream sources

All upstream imports use mathlib4 revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`, with Lean 4.34.1.
The listed upstream constructions are imported, not claimed as new local
formalizations of their original proofs.

- Artur Szafarczyk, Suraj Krishna M S, Jean-Baptiste Stiegler, Isabelle Dubois,
  Tomáš Jakl, Lorenzo Zanichelli, Alina Yan, Emilie Uthaiwat, Jana Göken, and
  Filippo A. E. Nuccio, `cantorSet`, its zero-two coding, compactness, and
  `cantorSetHomeomorphNatToBool`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Instances/CantorSet.lean>.
- Vasilii Nesterov, `Real.abs_ofDigits_sub_ofDigits_le` and
  `Real.continuous_ofDigits`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Real/OfDigits.lean>.
- Etienne Marion and David Ledvinka, `ProbabilityTheory.bernoulliMeasure`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/Distributions/Bernoulli.lean>.
- Etienne Marion, `Measure.infinitePi` and `Measure.infinitePi_pi`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Probability/ProductMeasure.lean>.
- Jon Bannon and Jireh Loreaux, `Measure.support`,
  `Measure.mem_support_iff_forall`, and `Measure.support_subset_of_isClosed`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/MeasureTheory/Measure/Support.lean>.
- Chris Hughes, Abhimanyu Pallavi Sudhir, Jean Lo, Calle Sönne, and Benjamin
  Davidson, `Complex.exp_inj_of_neg_pi_lt_of_le_pi`:
  <https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Complex/Log.lean>.

## Comparison and exact verification

The primary argument is the cylinder mass and diameter calculation above.
An alternative analytic route would use self-similar-measure estimates or
distribution-function scaling; that route is not formalized here. The code
does not treat two formal scripts as independent proofs. Independent human
review and an exact-statement novelty assessment are `NOT_RUN`.

The exponent restriction is essential to this Herglotz lower-bound argument:
`δ^α/δ` diverges when `α<1`. An arbitrary measure supported on the Cantor
set need not obey this uniform cap estimate, so support alone is not used
as a substitute. The code proves the estimate for the explicit fair
Bernoulli pushforward before invoking the radial theorem.

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `8dc417cb99207dd70b8bef7d1b9d57efa7c12490bdfd62de40468ce60d400ec1`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 43 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.FunctionsOfAComplexVariable.RadialCantorMeasure`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
