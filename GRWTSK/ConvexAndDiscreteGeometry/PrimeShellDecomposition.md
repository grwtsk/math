# Canonical prime shells and exact polar codes

Local source attribution: grwtsk contributors. License: MIT.

Maintained source: [PrimeShellDecomposition.lean](PrimeShellDecomposition.lean).
Namespace: `GRWTSK.ConvexAndDiscreteGeometry.PrimeShellDecomposition`.

## Source interpretation, purpose, and consumer

The speaker asked to decompose both individual loops and the family of loops into distinct types, so that polynomials could be represented through the decomposition. The earlier [prime-root loop construction](../NumberTheory/PrimeRootLoops.md) supplies circles of radii `sqrt p` around a common fulcrum. Those particular radii do not cover all complex points. For example, a point at distance one from the fulcrum is on none of the circles whose squared radius is prime.

This module supplies the missing family construction. Each positive radius receives one canonical prime label, but the actual radius is retained inside that label's fiber. Thus every positive-radius circle is included, the existing prime-root circles remain exact boundary circles, and no two prime fibers overlap. Exact polar normalization then represents every complex point, including the fulcrum in a separate constructor.

The direction type is a parameter `Direction` equipped with an actual equivalence `Direction ≃ Circle`. This allows [TypedCircleDecomposition.lean](TypedCircleDecomposition.lean) to supply its two open arc types and its two boundary points without introducing a dependency cycle. The polynomial consumer can transport finite multisets of these complete root codes along `rootEquiv`, retaining a separate leading coefficient and the zero polynomial. This module establishes the geometric equivalence needed by that consumer; it does not itself define polynomial factorization.

Selecting the least prime at least the squared radius is an explicit mathematical design choice. The user did not specify that particular labeling convention. Its purpose is to make the family decomposition canonical and disjoint while preserving the earlier prime-root radii.

The source has 38 named declarations: 13 definitions or abbreviations and 25 theorems. All are local constructions or consequences of the pinned upstream results listed below. No new prime distribution, polar coordinate, or Kakeya theorem is claimed.

## Pinned sources and dependencies

- Repository baseline: `grwtsk/math` commit `15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`, complete root tree `71e68ff42203dc6c24e5d54fee9d68e1d7643394`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- [Natural prime infinitude](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Nat/Prime/Infinite.lean): `Nat.exists_infinite_primes` states that every natural lower bound is below some prime.
- [Natural minimization](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Nat/Find.lean): `Nat.find`, `Nat.find_spec`, and `Nat.find_min'` select the least natural witness and prove its defining predicate and minimality.
- [Archimedean ordered structures](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Archimedean/Defs.lean) provide `exists_nat_gt`, used to bound a real square by a natural number.
- [Real square roots](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Real/Sqrt.lean): `Real.sq_sqrt` and `Real.sqrt_pos` identify the positive prime boundary radius.
- [Complex unit circle](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Complex/Circle.lean): `Circle`, `Circle.norm_coe`, `Circle.coe_ne_zero`, and `Circle.ext` give the exact direction type and its norm properties.
- [Normalization in real normed spaces](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Module/Normalize.lean): `NormedSpace.normalize`, `norm_normalize`, `norm_smul_normalize`, `normalize_smul_of_pos`, and `normalize_eq_self_of_norm_eq_one` prove the polar inverse laws.
- [Equivalences involving sigma types](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Equiv/Sum.lean): `Equiv.sigmaFiberEquiv` identifies the total space of all fibers of a function with its domain.
- [Product equivalences](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Equiv/Prod.lean): `Equiv.sigmaProdDistrib` and `Equiv.prodCongr` transport a separate direction through the family decomposition.
- [Option equivalences](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Logic/Equiv/Option.lean): `Equiv.optionCongr` and `Equiv.optionSubtypeNe` add the distinguished fulcrum to the noncentral points.

These are source and declaration references, not assertions that the imported Apache-licensed sources have been relicensed. The new local source has the contributor byline and MIT license shown above.

## Complete mathematical argument

### A1. A least prime label exists and is unique

For a real number `r`, choose a natural `n>r²`, using the Archimedean property. Prime infinitude gives a prime `p≥n`, so `r²≤p`. Consequently the set

\[
\{p\in\mathbb N:p\text{ is prime and }r^2\le p\}
\]

is nonempty. Let `P(r)` be its least member. The definition by `Nat.find` supplies both primality and the inequality `r²≤P(r)`. If `q` is another prime with `r²≤q`, minimality gives `P(r)≤q`.

It follows that every prime `q<P(r)` satisfies `q<r²`: otherwise `r²≤q` would contradict minimality. Conversely, if a prime `p` satisfies `r²≤p` and every smaller prime is strictly below `r²`, minimality first gives `P(r)≤p`. If `P(r)<p`, the lower-bound hypothesis applied to the prime `P(r)` would contradict `r²≤P(r)`. Hence `P(r)=p`.

Thus the exact canonical criterion is

\[
P(r)=p\quad\Longleftrightarrow\quad
r^2\le p\quad\text{and}\quad
\forall q<p\text{ prime},\ q<r^2,
\]

with the assumption that `p` is prime explicit. Although the minimization is defined for every real `r`, the geometric codes restrict to strictly positive radii, so each noncentral point has a unique radius and direction.

### A2. The prime fibers partition the entire family of circles

Define

\[
\mathcal R=\{r\in\mathbb R:r>0\},\qquad
\mathcal R_p=\{r\in\mathcal R:P(r)=p\}.
\]

The total family type is the dependent sum

\[
\mathcal L=\coprod_{p\text{ prime}}\mathcal R_p.
\]

Decoding a family element `(p,r)` returns its stored radius `r`. Encoding a positive radius returns `(P(r),r)`, with its defining equality as a proof. Both composites are identities. This is exactly the fiber equivalence `loopEquiv`.

Every positive radius has one prime label. If one radius belonged to fibers labeled `p` and `q`, its two defining equalities would give `p=q`; distinct fibers are therefore disjoint. The bound criterion in A1 gives the geometric interpretation of these fibers. For example, the first fibers contain radii in `(0,√2]`, `(√2,√3]`, and `(√3,√5]`, respectively. Boundary membership is assigned to the lower prime of the two adjacent annuli, because the upper bound is inclusive and all lower prime bounds are strict.

This decomposition retains one real radius per loop. A prime label alone is insufficient to recover a circle between the original prime-root circles.

### A3. The previous prime-root circles are preserved exactly

Let `p` be prime. Its positive real square root satisfies `(√p)²=p`, so the prime `p` itself is an admissible bound. Minimality gives `P(√p)≤p`. The defining upper bound for `P(√p)` gives `p≤P(√p)`. Hence

\[
P(\sqrt p)=p.
\]

The value `primeBoundary p` is the element `√p` in its own fiber, with strict positivity proved from prime positivity. Every prime fiber is therefore nonempty. Substituting this radius in the point decoder yields

\[
c+\sqrt p\,u,
\]

the same geometric placement as the earlier prime-root loop. When `u` is supplied by the previous stereographic chart or circle exponential, the existing arithmetic samples and complete circles retain their exact positions. This module adds no new assertion about continued-fraction signs or convergence; those results remain in their earlier suppliers.

### A4. Polar data recover every noncentral point

Fix any complex point `c`. For `r>0` and `u∈Circle`, define

\[
\Phi_c(r,u)=c+ru.
\]

Because `|u|=1`, the displacement has norm `r`. In particular the point is not `c`. Conversely, for `z≠c`, set

\[
r=|z-c|>0,\qquad
u=\operatorname{normalize}(z-c)
 =|z-c|^{-1}(z-c).
\]

The normalization theorem proves `|u|=1`, and `r u=z-c`. Thus decoding this pair recovers `z`.

Starting from `(r,u)`, the decoded point has displacement `ru` and norm `r`. Normalization by a positive scalar leaves the normalized direction unchanged, and a unit vector normalizes to itself. Hence encoding the decoded point recovers both `r` and `u`. This proves the actual equivalence

\[
\mathcal R\times Circle\ \simeq\ \mathbb C\setminus\{c\}.
\]

The same argument with a fixed radius gives `circleEquiv c r`, an exact equivalence between `Circle` and `{z:|z-c|=r}`. Its decoder is the displayed affine placement. The strict positivity of the radius is essential: at radius zero every direction would give the same point.

### A5. Decomposition inside each loop composes with the family decomposition

Suppose `D` is any type with a specified equivalence `e:D≃Circle`. Define

\[
\mathcal F_D=\coprod_{p\text{ prime}}(\mathcal R_p\times D).
\]

The product/sigma equivalence first identifies this type with `ℒ×D`. Applying `loopEquiv` and `e` gives an equivalence `ℱ_D≃ℛ×Circle`. Composing with the polar equivalence gives `ℱ_D≃ℂ\{c}`.

Finally define

\[
\boxed{\mathcal C_D=Option(\mathcal F_D)\ \simeq\ \mathbb C.}
\]

The decoder sends `none` to `c`, and sends `some(p,r,d)` to `c+r e(d)`. The `Option` equivalence with a distinguished point ensures that `none` is the only code for `c`. The composed equivalence proves both round trips for every input, rather than merely proving that some code exists.

The complete retained information is visible in the decoder and its invariants:

\[
|\operatorname{decode}(p,r,d)-c|=r,
\qquad
P(|\operatorname{decode}(p,r,d)-c|)=p.
\]

The supplied direction equivalence recovers `d` from the normalized displacement. Thus the two levels of typing are compatible: the family type selects a circle, and the direction type selects an exact point in that circle.

## Declaration-level correspondence

Every declaration below is in the namespace stated above.

| ID | Declaration | Complete argument and exact source correspondence |
| --- | --- | --- |
| F1 | `PositiveRadius` | A2/A4; subtype of positive real numbers, preserving the real radius. |
| F2 | `exists_prime_bound` | A1; `exists_nat_gt`, `Nat.exists_infinite_primes`, transitivity, and natural-to-real casts. No radius positivity is required. |
| F3 | `leastPrime` | A1; `Nat.find` applied to F2. |
| F4 | `leastPrime_prime` | A1; first component of `Nat.find_spec`. |
| F5 | `sq_le_leastPrime` | A1; second component of `Nat.find_spec`. |
| F6 | `leastPrime_le` | A1; `Nat.find_min'` from the explicit prime and square-bound hypotheses. |
| F7 | `smaller_prime_lt_sq` | A1; otherwise F6 contradicts the strict inequality between prime labels. |
| F8 | `leastPrime_eq_iff` | A1; F5/F7 in one direction; F6 and F4/F5 exclude a strictly smaller label in the converse. The candidate label is assumed prime. |
| F9 | `leastPrime_sqrt` | A3; `Real.sq_sqrt`, F5, F6, and antisymmetry after exact casts. |
| F10 | `primeIndex` | A2; packages F3 with its primality proof F4 as `Nat.Primes`. |
| F11 | `ShellRadius` | A2; the fiber of F10, retaining a positive radius and its equality to the chosen label. |
| F12 | `LoopCode` | A2; the dependent sum of all prime fibers. |
| F13 | `loopEquiv` | A2; `Equiv.sigmaFiberEquiv primeIndex`, including both inverse laws. |
| F14 | `loopEquiv_apply` | A2; definitional evaluation of the actual equivalence F13. |
| F15 | `unique_shell` | A2; witness `primeIndex r`; two equalities to the same value imply label equality. |
| F16 | `shell_disjoint` | A2; `Set.disjoint_left`, then two fiber equalities contradict distinct labels. |
| F17 | `shell_iff_bounds` | A1/A2; `Nat.Primes.coe_nat_inj` and F8. |
| F18 | `primeBoundary` | A3; the positive square root and `Subtype.ext` applied to F9. |
| F19 | `primeBoundary_radius` | A3; definitional equality of the radius stored by F18. |
| F20 | `shell_nonempty` | A3; F18 supplies an element of every fiber. |
| F21 | `polarEquiv` | A4; positive radius and `Circle.coe_ne_zero` exclude the center; `norm_pos_iff`, `norm_normalize`, `norm_smul`, and `Circle.norm_coe` recover radius; `normalize_smul_of_pos` and `normalize_eq_self_of_norm_eq_one` recover direction; `norm_smul_normalize` recovers the original point. |
| F22 | `polarEquiv_apply` | A4; the definitional affine formula for F21. |
| F23 | `polarEquiv_norm` | A4; F22, cancellation of the center, norm of scalar multiplication, unit direction, and positive radius. |
| F24 | `FamilyPointCode` | A5; a dependent prime/radius family with a separate direction type. |
| F25 | `familyPointEquiv` | A5; inverse `Equiv.sigmaProdDistrib` followed by `loopEquiv.prodCongr e`. |
| F26 | `familyPointEquiv_apply` | A5; definitional computation of F25. |
| F27 | `RootCode` | A5; `Option` adds one separate center constructor. |
| F28 | `rootEquiv` | A5; compose F25 and F21; apply `Equiv.optionCongr`; finish with `Equiv.optionSubtypeNe c`. The direction equivalence and fixed center are explicit parameters. |
| F29 | `rootEquiv_none` | A5; definitional evaluation sends the center constructor to `c`. |
| F30 | `rootEquiv_some` | A5; definitional evaluation gives the actual affine point from the stored radius and decoded direction. |
| F31 | `decode_encode` | A5; `Equiv.apply_symm_apply` for the constructed F28, for every complex point. |
| F32 | `encode_decode` | A5; `Equiv.symm_apply_apply` for the constructed F28, for every typed code. |
| F33 | `rootEquiv_eq_center_iff` | A5; F29 and injectivity of F28. |
| F34 | `rootEquiv_norm` | A4/A5; F30, center cancellation, norm of real scalar multiplication, and unit direction. |
| F35 | `rootEquiv_label` | A2/A5; F34 and the stored fiber equality, projected to the underlying natural label. |
| F36 | `rootEquiv_primeBoundary` | A3/A5; F30, F19, and `Complex.real_smul` give the previous prime-root circle formula. |
| F37 | `circleEquiv` | A4; fixed-radius restriction of the same explicit polar construction. Normalization has unit norm because the specified radius is positive; both inverse laws use the exact prescribed norm and the normalization identities. |
| F38 | `circleEquiv_apply` | A4; definitional affine formula for F37. |

## Scope and limits

The family equivalence covers all positive real radii, and the root equivalence covers all complex points, relative to any chosen complex fulcrum. It does not assume that the fulcrum is algebraic or is a root of a polynomial. A later consumer can instantiate it with the already constructed retained root.

The prime label is a label for a geometric annulus, not a claim that every represented point belongs to a quadratic extension generated by `√p`. Values between the prime boundaries are represented by their actual real radii. The direction code likewise retains its full real information. There is therefore no asserted finite whole-number encoding of all complex numbers or of all complex-coefficient polynomials.

The equivalences use real numbers and classical choices, and the source is marked `noncomputable`. Exact mathematical reconstruction is established; an effective numerical decision procedure for arbitrary real inputs is not supplied. The typed partition is also not a dynamical bifurcation theorem, a solution of the general quintic by radicals, a transcendence criterion, or a new Kakeya/local-smoothing estimate.

The source constructs `Equiv` values. It does not declare a `Homeomorph` or attach a topology to the combinatorial direction code. The earlier continuous circle traversal remains the supplier for continuous loops. The fixed-radius affine formula here identifies the same circle exactly as a set of points.

## Actual validation

The complete 38-declaration source was elaborated with the pinned Lean 4.34.1 and pinned Mathlib above using:

```text
lake env lean GRWTSK/ConvexAndDiscreteGeometry/PrimeShellDecomposition.lean
```

The command exited successfully with no errors or warnings. The broad `Mathlib.Tactic` import was removed; the explicit tactic import is `Mathlib.Tactic.Abel`.

The module's Lake build also completed successfully, producing its importable object file:

```text
lake build GRWTSK.ConvexAndDiscreteGeometry.PrimeShellDecomposition
Build completed successfully (1962 jobs).
```

Source SHA256: `acb1c68466487da3017ac6c861c126c850bd74905fa547db88f2f28f31a82aa4`.

- Integrated warning-as-error build: **PASS**, 3002 jobs, for
  `GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`.
- Fresh kernel replay: **PASS**, exit 0, for the entire imported closure of that
  consumer, using `lake env leanchecker --fresh -v
  GRWTSK.FieldTheoryAndPolynomials.PrimeLoopPolynomial`. This module's exact
  frozen source is included in the replayed closure.
- Transitive axiom audit: **PASS**, exact coverage of all 147 named declarations
  across the four new modules. Dependencies are confined to `propext`,
  `Classical.choice`, and `Quot.sound`; no `sorryAx` or additional axiom occurs.
- Separate-agent analytic/source review: **PASS**, with complete ordinary proofs,
  actual hypotheses, endpoint cases, multiplicities, coverage, and scope compared.
- External peer review and independent external kernel implementation:
  **NOT_PERFORMED**.

The integrated source has 147 declarations, including 98 theorems. These checks
have separate meanings: a successful build is not used as a substitute for fresh
replay, transitive axiom inspection, or analytic review. Publication and exact
remote readback are recorded in [issue #1873](https://github.com/grwtsk/math/issues/1873).
Operational audit programs and logs are not maintained mathematical source.

