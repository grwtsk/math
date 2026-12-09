# Prime-square-root continued fractions on complete fulcrum loops

Local source attribution: grwtsk contributors. License: MIT.

Maintained source: [PrimeRootLoops.lean](PrimeRootLoops.lean).
Namespace: `GRWTSK.NumberTheory.PrimeRootLoops`.

## Source interpretation and consumer

The speaker requested:

> now use the roots of primes to make complete loops such that their continued fractions flip the sign at vanishing point

Asked whether this referred to approximation errors changing sign around the square root, or a projective denominator passing through zero, the speaker answered:

> Both are meant to be connected

The construction below implements that connection. Interpreting “roots of primes” as positive real square roots is the stated mathematical reading used here. Choosing a stereographic coordinate and a radius equal to that root is a derived model; it is not a claim that the speaker specified a unique parameterization.

The consumer is the retained-root fulcrum construction already published in [RetainedRootFulcrum.lean](../FieldTheoryAndPolynomials/RetainedRootFulcrum.lean). The same complex point may serve as the center of every new loop. The actual continued-fraction error supplies its signed local coordinate, and the actual polynomial is evaluated at the resulting geometric sample in L34.

This source imports three new suppliers:

- [PrimeRootContinuedFraction.lean](PrimeRootContinuedFraction.lean), with [arithmetic provenance](PrimeRootContinuedFraction.md): actual Mathlib continued fractions, alternating nonzero errors, their zero limit, and reciprocal norm divergence.
- [StereographicCircle.lean](../ConvexAndDiscreteGeometry/StereographicCircle.lean), with [geometric provenance](../ConvexAndDiscreteGeometry/StereographicCircle.md): the exact signed circle chart and a complete continuous traversal.
- [SignedErrorInterpolation.lean](../ConvexAndDiscreteGeometry/SignedErrorInterpolation.lean), with [interpolation provenance](../ConvexAndDiscreteGeometry/SignedErrorInterpolation.md): the unique interior zero between opposite signed samples and reciprocal signs on its two punctured sides.

The four modules contain 114 named declarations, including 99 theorems. This bridge contains 39 of those declarations, including 33 theorems. The declarations below are local consequences and constructions using pinned Mathlib and existing repository theorems; they are not presented as newly discovered continued-fraction or stereographic-projection theorems.

## Pinned sources

- Repository baseline: `grwtsk/math` commit `b3eb8da6e72a3af4e91d2df693715a1d094c6084`, complete root tree `2052ee53a3bc22c2148280ba42c8ca9d1a1d2017`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Primary upstream declarations are individually identified in the three supplier companions. Their proofs use Mathlib's actual `GenContFract.of`, `convs`, `sub_convs_eq`, `of_convergence`, `Nat.Prime.irrational_sqrt`, and `tendsto_norm_inv_nhdsNE_zero_atTop`.
- The full-circle supplier uses the pinned [complex circle exponential](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Complex/Circle.lean), its continuity, surjectivity and period, together with `Function.Periodic.image_Icc`.
- The retained-root application uses `RetainedRootFulcrum.directional_factorization` at the baseline above. That source constructs an actual complex realization of the original quotient generator and proves its root equation.
- Ben Lynn's [continued-fraction convergence notes](https://crypto.stanford.edu/pbc/notes/contfrac/converge.html), section “Bounds,” give the classical exact-error argument used for mathematical comparison. This is a contextual primary exposition; the formal dependency is the pinned Mathlib source identified by declaration in the arithmetic companion.

## Complete mathematical argument

### A1. Actual arithmetic samples and their signed errors

Fix a prime `p`, and let `α=√p>0`. Let `r_n=P_n/Q_n` be the actual nth regular continued-fraction convergent of `α`, indexed from `n=0`. Define

\[
e_n=r_n-\alpha.
\]

The root is irrational, the continued fraction does not terminate, and each convergent is rational. Hence `e_n≠0` for every finite `n`. The usual complete-quotient identity gives

\[
e_n=\frac{(-1)^{n+1}}{D_n},\qquad D_n>0.
\]

The arithmetic supplier derives that identity from Mathlib's actual stream states and continuants, proving the denominator's positivity. It does not assume a freely chosen approximation sequence. It follows that

\[
e_ne_{n+1}<0,\qquad e_n\longrightarrow0,
\qquad |e_n^{-1}|\longrightarrow+\infty.
\]

The original continued-fraction denominators `Q_n` are positive. The denominator vanishing in the new reciprocal coordinate is `e_n`, not `Q_n`. The reciprocal has no single signed infinite limit: its signs alternate while its magnitude diverges.

### A2. A circle chart retaining the error sign

For every real error `e`, set

\[
U(e)=\frac{1-e^2}{1+e^2}
 +i\frac{2e}{1+e^2}.
\]

Its actual denominator is strictly positive. The elementary identity

\[
(1-e^2)^2+(2e)^2=(1+e^2)^2
\]

proves `|U(e)|=1`. Also `U(0)=1`, the imaginary part has exactly the sign of `e`, and `U(-e)=conj(U(e))`. Opposite signs alone do not imply conjugate points: consecutive continued-fraction errors generally have different magnitudes.

Every unit point `z≠-1` has inverse parameter `e=Im(z)/(1+Re(z))`. Substitution and the unit-norm equation prove that `U(e)=z`. Thus the finite chart covers precisely the unit circle with the point `-1` omitted. The finite chart is continuous at `e=0`; no division by zero occurs in `U` itself.

### A3. Complete loops with the prime recorded by squared radius

For a fixed complex fulcrum `c`, define

\[
\Gamma_{p,c}(\theta)=c+\alpha e^{i\theta},
\qquad
Z_{p,c}(e)=c+\alpha U(e).
\]

The source uses `FixedFulcrumNeedle.point` for both definitions, so the center is the same geometric fulcrum as before. The radial parameter is now `√p`; this is a scaled radial marker and does not claim membership in the earlier unit-length segment.

Continuity and `2π`-periodicity follow from the circle exponential. Surjectivity onto the unit circle, together with periodicity, gives the exact one-turn result

\[
\Gamma_{p,c}([0,2\pi])
=\{z\in\mathbb C:|z-c|=\sqrt p\}.
\]

For completeness, a point `z` on the right normalizes to `(z-c)/√p`, which has unit norm because `√p>0`. The unit-circle theorem supplies an angle in `[0,2π]`, and rescaling recovers `z`. The endpoints agree exactly, and the opposite chart point is included at angle `π`.

Every point on this circle satisfies `|z-c|²=p`. If one point belonged to circles with indices `p` and `q`, its squared distance would give `p=q`. Thus distinct indices produce disjoint circles about the same fulcrum. This argument actually holds for arbitrary natural-number indices; primality is needed for the arithmetic nonvanishing and alternation results.

### A4. The same zero becomes a projective-chart pole

The zero-error point is

\[
V_{p,c}=c+\alpha.
\]

For `z=Z_{p,c}(e)`, the relative coordinates are `x=α Re U(e)` and `y=α Im U(e)`. Consequently, when `e≠0`,

\[
\boxed{\frac{\alpha+\operatorname{Re}(z-c)}
{\operatorname{Im}(z-c)}=\frac1e.}
\]

Indeed, the common positive scale `α` cancels, and `(1+Re U(e))/Im U(e)=1/e`. In the finite error chart, the denominator vanishes exactly when `e=0`; then `z=V_{p,c}` and the numerator is `2α>0`.

In homogeneous notation, the corresponding pair is

\[
[\alpha+\operatorname{Re}(Z_{p,c}(e)-c):
  \operatorname{Im}(Z_{p,c}(e)-c)]
=[1:e].
\]

Thus zero error is the point `[1:0]` of the reciprocal projective chart. The code formalizes the exact complex-coordinate identities and continuous circle; it does not add a separate topological quotient model of the real projective line.

The displayed ratio is a chart formula on the finite stereographic overlap `e≠0`. At the opposite circle point `c-α`, its raw numerator and denominator would both be zero, so this ratio is not presented as a globally valid formula on the entire loop. That point is supplied by the complete angular traversal and belongs to the complementary chart.

### A5. Embed the actual continued-fraction sequence

Define `z_n=Z_{p,c}(e_n)`. Every `z_n` lies on the complete circle by A3. Continuity in A2 and `e_n→0` give `z_n→V_{p,c}`. No finite sample equals `V_{p,c}`, by the injective finite chart and `e_n≠0`.

The sign of `Im(z_n-c)` is the sign of `e_n`, because `α>0`. Consecutive samples therefore lie on opposite sides of the horizontal diameter. Their reciprocal geometric coordinates are exactly `e_n⁻¹`, so their magnitudes diverge while the planar points converge.

“Complete loop” is the full continuous circle from A3, with the discrete arithmetic samples embedded in it. No return to an earlier rational convergent or periodic traversal by those samples is asserted here. All primes share the same projective zero parameter `[1:0]`, while its planar image `V_{p,c}=c+√p` depends on the prime.

### A6. An actual continuous crossing between consecutive samples

For the opposite signed endpoints `a=e_n` and `b=e_{n+1}`, explicitly add the affine interpolation

\[
E_n(t)=(1-t)a+tb,
\qquad
\tau_n=\frac{a}{a-b}.
\]

Since `ab<0`, the difference `a-b` is nonzero and `0<τ_n<1`. The exact factorization

\[
E_n(t)=(a-b)(\tau_n-t)
\]

proves that `E_n(t)=0` exactly at `t=τ_n`. The interpolated circle path is

\[
H_n(t)=Z_{p,c}(E_n(t)).
\]

It is continuous, starts at `z_n`, ends at `z_{n+1}`, and reaches `V_{p,c}` exactly at `τ_n`. Its geometric reciprocal denominator vanishes at that same unique parameter. For `s<τ_n<t`, the two nonzero errors have negative product; their reciprocals also have negative product. By A4 this is precisely the sign reversal of the actual geometric reciprocal coordinates on the two sides of the pole.

The crossing parameter is a real parameter depending on the exact root. This continuous interpolation is an additional construction, not an assertion that a finite continued-fraction convergent equals the irrational root. No real value is assigned to the reciprocal coordinate at the pole.

### A7. Return to the original quintic fulcrum

Let `P` be the original monic rational quintic, and let `c` be the actual complex realization of its retained quotient root. The earlier development proves

\[
P(c+w)=w\widetilde Q_c(w),\qquad\deg\widetilde Q_c=4.
\]

Substitute `w=√p U(e_n)`. L34 proves the exact identity for the original polynomial at the actual arithmetic/geometric sample:

\[
P(z_n)=\sqrt p\,U(e_n)\,
\widetilde Q_c\bigl(\sqrt p\,U(e_n)\bigr).
\]

The root, polynomial, coefficient transport, direction and radial parameter are the previously constructed objects. No new root equation is assumed. These particular prime-radius circles are not asserted to contain every other quintic root, and the construction supplies no additional Kakeya or local-smoothing estimate.

## Declaration-level correspondence

All entries are in `GRWTSK.NumberTheory.PrimeRootLoops`.

| ID | Declaration | Argument, exact dependencies and retained scope |
| --- | --- | --- |
| L1 | `radius_nonneg` | A3; `Real.sqrt_nonneg`; arbitrary natural index. |
| L2 | `radius_pos` | A1/A3; prime positivity and `Real.sqrt_pos`; prime hypothesis explicit. |
| L3 | `radius_sq` | A3; `Real.sq_sqrt` for the nonnegative natural cast. |
| L4 | `loop` | A3; old fulcrum point function with the continuous unit-circle loop and radius `√p`. |
| L5 | `position` | A2/A3; the same point function with the finite signed error chart. |
| L6 | `vanishingPoint` | A4; explicitly `c+√p`. |
| L7 | `sample` | A5; actual arithmetic `signedError` substituted into L5. |
| L8 | `position_sub` | A3; `FixedFulcrumNeedle.point_sub_fulcrum`, exact center cancellation. |
| L9 | `position_sub_im` | A4/A5; L8 and multiplication by a real complex scalar. |
| L10 | `position_sub_re` | A4; L8 and the corresponding real-coordinate identity. |
| L11 | `position_norm` | A3; complex norm multiplicativity, unit chart direction, nonnegative radius. |
| L12 | `loop_norm` | A3; old needle displacement norm and unit-circle exponential norm. |
| L13 | `position_zero` | A4; `StereographicCircle.direction_zero`. |
| L14 | `position_eq_vanishing_iff` | A4; positive prime radius permits cancellation; `direction_eq_one_iff`. |
| L15 | `continuous_position` | A2/A5; continuity of the finite chart and affine complex placement. |
| L16 | `continuous_loop` | A3; continuity of the full unit-circle loop and placement. |
| L17 | `loop_periodic` | A3; the supplier's exact `2π` period. |
| L18 | `loop_zero` | A3/A4; the unit-circle starting point is one. |
| L19 | `loop_two_pi` | A3; periodicity identifies the end with the start. |
| L20 | `loop_image_Icc` | A3; forward norm identity and reverse normalization; prime radius nonzero. |
| L21 | `loop_ranges_disjoint` | A3; shared point implies shared radius, squared-radius recovery and cast injectivity; requires distinct natural indices. |
| L22 | `sample_mem_loop` | A5; exact one-period image and L11. |
| L23 | `sample_tendsto_vanishingPoint` | A5; actual arithmetic error convergence composed with L15. Primality not required for this limit alone. |
| L24 | `sample_ne_vanishingPoint` | A5; L14 and actual prime-root finite error nonvanishing. |
| L25 | `sample_im_alternates` | A5; strict error alternation, exact imaginary-coordinate sign, positive radius square. |
| L26 | `position_reciprocal_chart` | A4; real scale cancellation and the supplier's exact reciprocal identity; `e≠0` retained. |
| L27 | `crossingParameter` | A6; actual adjacent errors substituted into the generic exact crossing parameter. |
| L28 | `crossingPath` | A6; explicitly added affine-error interpolation composed with L5. |
| L29 | `crossingParameter_mem_Ioo` | A6; actual opposite error signs and generic interior-zero theorem. |
| L30 | `continuous_crossingPath` | A6; composition of L15 with the generic affine continuity theorem. |
| L31 | `crossingPath_zero` | A6; generic affine starting endpoint. |
| L32 | `crossingPath_one` | A6; generic affine ending endpoint. |
| L33 | `crossingPath_eq_vanishing_iff` | A6; L14 and unique affine zero from opposite error signs. |
| L34 | `retained_root_factorization` | A7; exact specialization of `RetainedRootFulcrum.directional_factorization`; original polynomial and realized root preserved. |
| L35 | `position_denominator_zero_iff` | A4; L9, positive prime radius and exact imaginary-zero criterion. |
| L36 | `sample_reciprocal_chart` | A5; L26 with finite nonvanishing supplied by actual prime-root arithmetic. |
| L37 | `sample_reciprocal_norm_tendsto_atTop` | A5; L36 and the actual reciprocal-error norm limit. |
| L38 | `crossingPath_denominator_zero_iff` | A6; L35 and unique affine zero. |
| L39 | `crossingPath_reciprocal_alternates` | A6; strict side conditions prove nonzero errors, L26 transfers the generic reciprocal sign reversal to the actual geometric ratio. |

## Mathematical comparison and scope

The exact algebraic unit-circle identity and its explicit inverse supply a direct check independent of the trigonometric traversal argument. The normalization proof of full coverage preserves all directions and both chart points. The affine factorization supplies the crossing and sign claims without a numerical approximation or an unproved intermediate-value premise.

The following distinctions are part of the theorem scope:

- Actual prime-root continued fractions versus freely chosen approximation sequences.
- Discrete nonzero errors approaching zero versus a separately defined continuous interpolation attaining zero.
- Positive ordinary continued-fraction denominators versus the vanishing signed-error denominator of a new chart.
- Complete continuous circles versus the nonperiodic sequence of rational convergent samples.
- Exact negation and conjugation versus merely opposite signs and unequal magnitudes.
- The zero-error point `c+√p` versus the omitted finite-chart point `c-√p`.
- A common fulcrum `c` and projective parameter `[1:0]` versus prime-dependent planar vanishing points.
- Scaled prime-radius markers versus the earlier unit-length needle.
- Algebraic/directional identities versus an unproved local-smoothing estimate or an identification of rotations with Galois automorphisms.

No continued-fraction period theorem, periodic orbit of convergents, finite exact recovery of the irrational root, or coverage of the entire plane by the discrete prime-radius circles is assumed or claimed.

## Verification evidence

Checks were performed on 2026-12-09 against the pinned toolchain and dependency revision above. The final mathematical source bytes are:

| Source | Named declarations | Theorems | SHA-256 |
| --- | ---: | ---: | --- |
| `PrimeRootContinuedFraction.lean` | 26 | 21 | `91336f7b893b6970ffc52b8c4da5a2219f4f2c43fdbf8f2cf1970bc14cc84abe` |
| `StereographicCircle.lean` | 30 | 28 | `2158c3eb9d05dd6705118f4d7786deb8a60a2b3bc2cb2dc35e021748d2262061` |
| `SignedErrorInterpolation.lean` | 19 | 17 | `9ffb77603da10cbcb8d170971602b02fcac0bda2161850b79330db9231f658c5` |
| `PrimeRootLoops.lean` | 39 | 33 | `a9c1d73c080d5e4a326fe719983442d014de8ad24ac9b2223c72445df6495b17` |

| Check | Actual result and scope |
| --- | --- |
| Combined build with warnings treated as errors | **PASS**, exit 0: `lake build --wfail GRWTSK.NumberTheory.PrimeRootLoops`; 2998 build jobs completed. |
| Fresh kernel replay | **PASS**, exit 0: `lake env leanchecker --fresh -v GRWTSK.NumberTheory.PrimeRootLoops`. This replays the complete import closure, including all four new mathematical modules and their imported dependencies, into a fresh Lean environment. |
| Transitive axiom audit | **PASS**, exit 0: all 114 new named declarations were checked using `Lean.collectAxioms` under `lean --trust=0 -E warning`, with exact-name coverage confirmed. Dependencies were limited to `propext`, `Classical.choice`, and `Quot.sound`; no `sorryAx` or additional axiom appeared. |
| Ordinary mathematical comparison | **PERFORMED** for each module, with the complete arguments and declaration mappings in the companions. |
| Separate-agent analytic review | **PERFORMED** for all four sources and their companions. No theorem-level correction or missing hypothesis was identified. Prose was tightened to distinguish opposite signs from exact negation and to avoid presenting unproved convergent nonperiodicity as a checked declaration. This is internal AI-assisted review. |
| Independent external kernel implementation or external peer review | **NOT_RUN**. Lean's own replay tool and internal review are not those external checks. |

The initial bridge drafts exposed proof-expression issues in explicit theorem arguments, function eta expansion, and the ordering of a scalar-factor rewrite. Those drafts failed elaboration; the expressions were corrected without weakening statements or adding hypotheses. The final source above passed the recorded build, replay and audit. No mathematical source changed after those successful checks.

The authoring baseline was `b3eb8da6e72a3af4e91d2df693715a1d094c6084`. During the work, `main` advanced through `0dbf7da141191b6285944963d3dcc1a067e3db20` (one unrelated radial-itinerary source) and `27416f7ada9b6d887f2a47255fc674250dde48de` (18 unrelated four-integer quadratic and Kakeya source/provenance additions). Both exact diffs and the current complete root tree were inspected. The new target paths, reused dependencies, repository instructions and build pins were unaffected. Publication is based on the reconciled complete tree; its commit and read-back record belong in the coordinating issue.

Source-bound evidence digests, with operational logs and generated audit programs retained outside the maintained mathematics source tree:

- Combined build log: `054bf7573209850dbe543839e3b08a38eefbedaf6f6551f7b1622b2cc4c35f69`.
- Fresh kernel replay log: `44234e131922d4722027031939a14a648aa5c1f34d21904b1dbeea6296027bf1`.
- Transitive axiom audit log: `27d851e4ad943367f6cc28f4ca08c498d08996c4c74aab3928f7dadf12bcf00f`.
- Audit program: `91dd6564907c2c7f88f1bac388400d12484f144b8be9e12172e182cf15a3c471`.

This evidence covers the stated source and its checked import closure. It does not certify every source file in the repository or supply a theorem omitted from the declaration correspondence.
