# One retained unknown root: formalization and evidence

Local authorship: grwtsk contributors. License: MIT.

## Source and authoritative interpretation

The source is the 2026-12-09 conversation in project `g`. The user proposed a mathematical structure with composition, decomposition, a whole-number representation, and a shared center described as a fifth term. In response to a clarification about that center, the user answered **“one unkown root”**. The subsequent instruction was **“formalize the conversation in grwtsk/math”**.

The formalization follows that clarification: retain one unknown root as an exact algebraic generator. It does not assume that the root is rational, already numerically evaluated, or obtainable by radicals. The earlier suggestion that inability to express a quintic root by radicals makes it transcendental is corrected by an explicit algebraicity theorem. A shared distinguished root is a point fixed by an automorphism; it is not the group-theoretic center.

The displayed quotient, coefficient formulas, worked quintics, signed observations, and quantitative recovery bound below are precise derived constructions motivated by the conversation. They are not presented as formulas literally supplied by the user. The speaker subsequently clarified that “w” means “with” and that smoothness refers to a Kakeya result. The earlier reading of “W smoothness” as a separate mathematical term is withdrawn. No Kakeya analytic estimate is assumed by the algebraic declarations. “Interstitium” remains an interpretive term; the formalization states exactly what an observation does and does not determine.

## Speaker correction: Kakeya-related smoothness

The next user message after publication of `b339ecf243ed50a174dbe3a4495dfe329dc661b4` was:

> the smotheness relates to the Kakeya smoothness result. the w is just short hand for with.

This is a **speaker-stated** correction of intended meaning. The abbreviated `w` stands for the ordinary word “with”; it is not a symbol naming an additional smoothness property. The smoothness reference concerns Kakeya. Earlier source comments and companion statements describing an undefined “W-smoothness” premise are revised accordingly.

The interpretation that the speaker is invoking the local-smoothing/Kakeya connection is an **AI reading** of the clarified reference. The exact intended paper, theorem, dimension, exponent range and scale dependence remain **open**.

For source context, Guth, Wang and Zhang’s [2020 cone square-function paper](https://annals.math.princeton.edu/2020/192-2/p06) establishes a local-smoothing result for waves in two spatial dimensions. The [scope note for local smoothing in the Euclidean wave equation](https://github.com/openai/math/blob/231fff3d84657fd4e36282e32c099d048bbe6b68/lean/docs/079.md), at upstream revision `231fff3d84657fd4e36282e32c099d048bbe6b68`, reports both half-wave local-smoothing and Kakeya maximal/dimension statements. These are relevant primary references, not a confirmed selection of the theorem intended by the speaker. Their proofs are not imported or independently verified by this terminology correction.

The subsequent fulcrum clarification below supplies a concrete geometric representation of the retained root, and its directional polynomial identity is now formalized. Applying a particular local-smoothing estimate still requires its exact hypotheses and a proved recovery consequence. Local smoothing and directional tube estimates alone do not impose an algebraic degree-four boundary.

The terminology correction at `671d78fc90f4e9d82d83b35ccd0385c385a245e3` changed explanatory comments and provenance only. All Lean text outside comments was preserved exactly. Its source-bound history is retained below. The later fulcrum development adds the mathematical declarations described in the next section and has its own verification record.

## The retained root as the needle's fulcrum

The next speaker clarification after the terminology correction was:

> it applies as the fulcrum of the needle!

Together with the earlier “one unkown root” clarification, this supplies the geometric role implemented here: the retained root is the common fixed pivot of the needle. The following parameterization is a derived mathematical model of that role. It keeps the fulcrum position and orientation range explicit, rather than assuming a midpoint or a particular time-dependent motion.

### Actual realization of the same algebraic root

For the original monic rational quintic `P`, the fundamental theorem of algebra supplies an actual complex root. The universal property of the quotient then constructs

\[
\phi:\mathbb Q[X]/(P)\longrightarrow\mathbb C,
\qquad r=\phi([X]).
\]

The source proves `P(r)=0` by transporting the defining quotient relation through this algebra homomorphism. The selected realization obtains its root from a proved existence theorem and accepts no unproved root equation from the caller. When `P` is irreducible, the realization is injective, so the same encoded root field is faithfully represented in the complex plane.

This selection is mathematical, via classical choice, and supplies no numerical formula. No smooth or continuous branch of selected roots as the coefficients vary is asserted.

### Needle and exact full-direction sweep

For `0≤b≤1`, fixed fulcrum `r`, and unit complex direction `u`, define

\[
N_{r,b}(u)=\{r+tu:-b\le t\le1-b\},\qquad |u|=1.
\]

The endpoints have distance one. The parameter `t=0` is the fulcrum and belongs to every needle. The parameter `b` records where the pivot lies on the unit segment; it remains fixed as the direction varies.

Taking every **oriented** unit direction gives the exact set equality

\[
\boxed{\bigcup_{|u|=1}N_{r,b}(u)
=\overline B(r,\max\{b,1-b\})}.
\]

For the forward inclusion, the distance from the fulcrum is `|t|`, bounded by the longer side of the needle. For the reverse inclusion, normalize any nonzero displacement from the center and choose its direction, or the opposite direction, according to which side is longer. The center itself occurs at parameter zero. These two arguments account for every point, including the boundary.

A midpoint pivot (`b=1/2`) therefore sweeps the closed disk of radius `1/2`; an endpoint pivot (`b=0` or `b=1`) sweeps the closed unit disk. Restricting the allowed orientations, moving the fulcrum, or permitting `b` outside `[0,1]` changes the problem. For instance, an external pivot at `b=2` leaves a central hole, so the stated interval hypotheses cannot be dropped.

### The polynomial along the actual needle

The centered quartic from the original algebraic development now evaluates along this geometric parameterization:

\[
\boxed{P(r+tu)=(tu)\widetilde Q_r(tu)}.
\]

The original rational polynomial, the quotient root, the complex realization, and the geometric point function are explicitly connected in Lean. The identity is valid for every complex `u` and real `t`. For a unit direction, `u≠0`, giving

\[
P(r+tu)=0
\iff t=0\ \text{or}\ \widetilde Q_r(tu)=0.
\]

Thus the retained root is the common fulcrum, while the quartic determines any additional root encountered along a particular needle. The interval defining a finite needle restricts which points are visited; the formalization does not assume that all other roots lie inside its swept disk.

### Relationship to Kakeya and smoothness

Kakeya geometry concerns unit segments pointing in every direction; their positions may vary with direction. See the definition in the introduction to Wang and Zahl's [volume-estimate paper](https://arxiv.org/html/2502.17655v1). The common-fulcrum construction fixes a specific placement rule, `r-bu`, for the starting endpoint. This restriction makes its union an exactly described disk. The new proof uses this elementary geometry, not a local-smoothing or general Kakeya estimate.

The fulcrum interpretation therefore provides a concrete geometric connection to the algebraic construction. The particular smoothness estimate intended by the speaker and any further norm or recovery consequence remain to be specified. Euclidean rotation around the fulcrum is not identified with a Galois automorphism. Arbitrary unit directions and needle points may lie outside the image of the countable root field, so the full geometric disk is not claimed to have the earlier whole-number encoding.

The maintained additions are [FixedFulcrumNeedle.lean](../ConvexAndDiscreteGeometry/FixedFulcrumNeedle.lean) with [geometric provenance](../ConvexAndDiscreteGeometry/FixedFulcrumNeedle.md), and [RetainedRootFulcrum.lean](RetainedRootFulcrum.lean) with [algebraic provenance](RetainedRootFulcrum.md). They add **38 explicitly named declarations, including 30 theorems**. The previous development and this extension together contain 182 explicitly named declarations, including 135 theorems, excluding reused repository dependencies and the declaration-free import entry point.

### Fulcrum verification evidence

The two new mathematical sources were checked on 2026-12-09 against repository baseline `671d78fc90f4e9d82d83b35ccd0385c385a245e3`, Lean `leanprover/lean4:v4.34.1`, and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. The exact new source scope is:

| Source | Named declarations | Theorems | SHA-256 |
| --- | ---: | ---: | --- |
| `FixedFulcrumNeedle.lean` | 16 | 13 | `def031b8a92cac7355ff56c65b88e1d51da274ca874ad6fb1312dbc9a91d2d9e` |
| `RetainedRootFulcrum.lean` | 22 | 17 | `3a9adb617d8364d98f4395229e85d14ad545de6b7c6960e4d848177dfeecfd38` |

| Check | Actual result and scope |
| --- | --- |
| Combined elaboration with warnings as errors | **PASS**, exit 0: `lake build --wfail GRWTSK.FieldTheoryAndPolynomials.RetainedRoot`; 3001 build jobs completed. This includes the new import and both new modules. |
| Fresh kernel replay | **PASS**, exit 0: `lake env leanchecker --fresh -v GRWTSK.FieldTheoryAndPolynomials.RetainedRootFulcrum`. The replay covers every constant in that module's import closure, including `FixedFulcrumNeedle`. |
| Transitive axiom audit | **PASS**, exit 0: all 38 new named declarations were queried using `Lean.collectAxioms`, with exact-name coverage checked. Dependencies were limited to `propext`, `Classical.choice`, and `Quot.sound`; no `sorryAx` or additional axiom appeared. The audit ran with `lean --trust=0 -E warning`. |
| Analytic comparison | **PERFORMED** for both modules and their companions, including separate-agent review of the frozen source hashes. The aggregate explanation was also reviewed separately. No mathematical correction was required; provenance wording was tightened. |
| Independent external kernel implementation or external peer review | **NOT_RUN**. The replay is Lean's own kernel check, and the separate-agent review is internal AI-assisted analysis. |

The source hashes above were unchanged after these checks. No new axiom, `sorry`, or replacement premise for an unfinished proof was introduced. This evidence covers the stated extension and its checked dependencies; it does not certify every file in the repository or a Kakeya local-smoothing theorem.

Reproduction log digests, retained as source-bound evidence while runtime logs remain outside the mathematical source tree:

- Combined build: `2ce8c4fcbe44639427ef78cd496adfb9aab274fc51f1d2125089d2450393aafa`.
- Fresh kernel replay: `0489f95acade99cf123fb257b674b2ae5adb4e42ec97e94b6373d43688596648`.
- Axiom audit: `60a2bb33a8f250b6b41d5bdb5b064bda026e6f74b9e5b641f29e73625d36ceda`.
- Audit program: `12db02b1d79a4d7f601a19f36f10fe2e13ebd34cad9936052acfc2f778ff6e2b`.

## Repository entry point and consumers

Import `GRWTSK.FieldTheoryAndPolynomials.RetainedRoot` to obtain the development. This subject-level entry point is intentionally separate from the repository's root import file.

| Module | Mathematical consumer and supplied result |
| --- | --- |
| [RetainedRootField](RetainedRootField.lean) | Exact representation and arithmetic for the one-root quotient algebra, including algebraicity and lossless integer/natural encoding. |
| [RetainedRootReduction](RetainedRootReduction.lean) | Connects the constructed quotient root to the actual quartic factorizations, deriving the root equation instead of assuming it. |
| [RetainedRootFulcrum](RetainedRootFulcrum.lean) | Realizes the quotient root as an actual complex fulcrum and proves the directional quartic identity. |
| [FixedFulcrumNeedle](../ConvexAndDiscreteGeometry/FixedFulcrumNeedle.lean) | Constructs unit needles with a common pivot and proves their exact full-direction disk sweep. |
| [CenteredQuintic](CenteredQuintic.lean) | Generic synthetic division, displacement expansion, degree-four quotients, exact coefficient recovery, and explicit lossy observations. |
| [RetainedRootStabilizer](RetainedRootStabilizer.lean) | Constructs the actual field automorphism action and its faithful representation on four remaining roots. |
| [CenteredComposition](CenteredComposition.lean) | Composition of maps fixing a retained center and exact centered power identities. |
| [ObservationFiberError](../MathematicalLogicAndFoundations/GeneralLogic/ObservationFiberError.lean) | Necessary quantitative recovery bounds, extending the repository's existing exact observation-fiber factorization theorem. |

Each module has an adjacent Markdown companion containing a declaration-level source correspondence, a complete ordinary mathematical argument, retained hypotheses, source pins, and evidence scope. The aggregate entry point introduces no new declaration or axiom.

## Primary mathematical argument

### 1. Construct and retain the root exactly

Let `P ∈ ℚ[X]` be monic of degree five. Set

\[
A=\mathbb Q[X]/(P),\qquad r=[X].
\]

The quotient relation proves `P(r)=0`. When `P` is irreducible, `A` is a field. This construction does not first need a radical expression, a decimal expansion, or a chosen embedding into the complex numbers. Because a nonzero rational polynomial annihilates the generator, it is algebraic, and therefore not transcendental over `ℚ`.

Polynomial division supplies a unique representative of degree below five for every element of `A`. The powers `1,r,r²,r³,r⁴` therefore form a basis. The source constructs that basis, its coordinate and reconstruction maps, and both round-trip identities. It also identifies the coordinates of a polynomial class with the coefficients of the Euclidean remainder modulo `P`.

Each rational coordinate has a canonical integer numerator and positive natural denominator. Writing and reading these five pairs preserves the element exactly; packing the finite vector into a natural number also has a proved decoding round trip and is injective. The defining polynomial remains part of the decoding context. This proves a whole-number representation for this specified algebraic structure, rather than assuming that every mathematical structure has such a representation.

Exact addition and multiplication are rational polynomial operations followed by remainder reduction. A supplied polynomial Bezout identity gives a checked inverse certificate. No denominator-growth, bit-complexity, root-isolation, or executable numerical algorithm bound is asserted.

### 2. Obtain the quartic over the retained-root algebra

For the monic quintic

\[
P(x)=x^5+a_4x^4+a_3x^3+a_2x^2+a_1x+a_0,
\]

synthetic division gives an explicit polynomial identity

\[
P(X)=(X-r)Q_r(X)+P(r).
\]

The generic theorem retains the remainder at an arbitrary chosen center. In `RetainedRootReduction`, the rational coefficient record is actually mapped into `A`, the quotient's defining relation proves `P(r)=0`, and the factorization is specialized without adding a root-equation premise. Thus

\[
P(X)=(X-r)Q_r(X),\qquad P(r+t)=t\widetilde Q_r(t).
\]

The quartic coefficients contain the retained root. This does not return a rational radical expression for the root. It changes the coefficient algebra. The quotient polynomials have exact degree four over a nontrivial coefficient ring; irreducibility supplies field status where requested.

For the derived worked example `P(x)=x⁵-x-1`, the checked identities are

\[
P(x)=(x-r)(x^4+rx^3+r^2x^2+r^3x+r^4-1)
\]

and

\[
P(r+t)=t(t^4+5rt^3+10r^2t^2+10r^3t+5r^4-1),
\]

with `r⁵-r-1=0` explicitly required by the generic worked-example theorems. This development does not prove that this particular polynomial has full `S5` Galois group.

### 3. Identify the actual stabilizer and preserve the original obstruction

Let `p ∈ F[X]` be separable of degree five, let `L` be its splitting field, and let `r` be one of its actual roots. An `F`-automorphism fixes every element of `F(r)` exactly when it fixes `r`. This gives an actual group equivalence with the point stabilizer. Its action on the five roots is faithful because the roots generate the splitting field. An automorphism fixing the selected root therefore acts faithfully on the other four:

\[
\operatorname{Aut}_{F(r)}(L)
\cong\operatorname{Stab}_{\operatorname{Aut}_F(L)}(r)
\hookrightarrow S_4.
\]

The source constructs the homomorphism and proves injectivity. The group has at most 24 elements and is solvable. These conclusions require separability and degree five; they do not require an assumed full original permutation group.

If every permutation of the five roots occurs in the original action, restriction and extension by the identity prove that the retained-root group is exactly `S4`, while the original Galois group is `S5` and remains nonsolvable. With irreducibility, the pinned Abel–Ruffini necessary-direction theorem then excludes every root from radical closure over the original field, in any ambient extension. The full-action and irreducibility hypotheses remain explicit. They are not replaced by a bare degree-five assumption.

This section is proved over a general field `F`; specializing to `ℚ` gives the user's setting. The module proves group solvability after adjoining the root. It does not construct radical formulas for the remaining four roots.

### 4. Compose maps that preserve the retained root

Maps fixing an element form a submonoid under composition. In a commutative ring, the explicit family

\[
F_A(x)=r+(x-r)A(x-r)
\]

satisfies

\[
F_A\circ F_B=F_C,\qquad C(t)=B(t)A(tB(t)).
\]

Nothing is truncated in this identity. For centered powers `H_n(x)=r+(x-r)^n`, composition gives `H_m ∘ H_n=H_{nm}`, including `H_5 ∘ H_5=H_{25}`. These are function identities, not formal degree equalities for arbitrary finite-field functions.

The shared-zero property is distinct: if `P(r)=0` for `P(x)=x⁵-x-1`, then `P(P(r))=-1`. The source checks that this is nonzero in a nontrivial ring. Thus the correct closure property is preservation of a fixed point, rather than mere vanishing at that point.

### 5. Locate the exact information lost by an observation

Translation of a polynomial is invertible. Six coefficients determine a polynomial under an explicit degree-at-most-five bound. If that bound is dropped, the nonzero perturbation `X⁶` is invisible in those six coefficient slots.

The full even and odd observations about a center reconstruct the original value. Keeping only the odd observation can lose information: the actual quintics `t⁵+t` and `t⁵+t+2` have the same entire odd profile but different unique real roots, zero and minus one. This loss already occurs with rational coefficients; no transcendental residual is needed.

More generally, equal observations force equal decoder outputs. If two targets differ by `Δ`, the triangle inequality forces at least one decoding error to be at least `Δ/2`. The source proves that bound, its uniform-error obstruction, and its zero-error equivalence with the repository's exact factorization-through-fibers theorem on the actual observed range.

## Evidence and source pins

- Repository baseline: `f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783`.
- Lean: `leanprover/lean4:v4.34.1`, official release commit `5045d0056413266e57c625dcd7c365b10e377c52`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Coordination and publication record: [grwtsk/math#1870](https://github.com/grwtsk/math/issues/1870).
- Scope: the new subject-level import closure and the reused observation-fiber dependency. This is not a repository-wide build or verification of unrelated theorems.

Verification date: **2026-12-09**. Translation status: **ELABORATED_AND_KERNEL_REPLAYED_SOURCE**. The development adds **144 explicitly named declarations, including 105 theorems**, across six mathematical modules, plus one aggregate import module. The reused compatibility-edited dependency has nine declarations, including eight theorems.

| Check | Actual result and scope |
| --- | --- |
| Warning-as-error build | **PASS**, exit 0: `lake build --wfail GRWTSK.FieldTheoryAndPolynomials.RetainedRoot`; 2,097 build jobs in the selected import closure. Dependencies already supplied by the pinned cache were reused as appropriate; this count is not a count of new theorems. |
| Fresh kernel replay | **PASS**, exit 0: `lake env leanchecker --fresh -v GRWTSK.FieldTheoryAndPolynomials.RetainedRoot`. This replays both imported and newly defined constants into a fresh Lean environment. |
| Trust-zero axiom audit | **PASS**, exit 0: a temporary audit imported the aggregate and ran `Lean.collectAxioms` for every explicitly named new declaration plus every declaration in the updated dependency, under `lean --trust=0 -E warning`. All **153** expected reports appeared in order. |
| Axiom boundary | Each audited declaration used no axioms or a subset of `propext`, `Classical.choice`, and `Quot.sound`. No `sorryAx`, additional local axiom, or proof placeholder was found. The audit raised an error for any unexpected axiom. |
| Analytic comparison | **PERFORMED** for the six mathematical modules, including separate-agent reviews of their mathematical statements and proofs. The quotient-to-factorization connection was checked separately. |
| Independent external kernel implementation or external peer review | **NOT_RUN**. Lean's own replay tool and internal AI-assisted analysis are not those external checks. |

The fresh replay is the pinned Lean kernel's check, not an independent kernel implementation. Its checked import closure is exactly the selected aggregate, not every file in `grwtsk/math`. Existing historical source-only annotations in reused files are preserved; the results here record the present exact source scope and do not retroactively qualify unrelated historical work.

### Original checked source identities at `b339ecf243ed50a174dbe3a4495dfe329dc661b4`

| Source | Named declarations | Theorems | SHA-256 |
| --- | ---: | ---: | --- |
| `RetainedRootField.lean` | 38 | 27 | `82a0c203832b80c3b1513f2bd17900d55fa6bd12229bd9e28ce09f13c0b41ec2` |
| `RetainedRootReduction.lean` | 12 | 9 | `00c94eec1edf187f0bed212dc21f962747cb7cf15b07c5e343a93dead327bdc3` |
| `RetainedRootStabilizer.lean` | 23 | 15 | `aa41153e4cf566fc3cac515ffa34d0567396c527155e80354e12556a9cf7a97f` |
| `CenteredQuintic.lean` | 48 | 37 | `c620f47534effc7fdc1ee9f0e30ebf059cfb55d11dbe972ec12ff8b5b2fa283e` |
| `CenteredComposition.lean` | 15 | 11 | `d811b7a7039f44158918b1bf665204c87c253f39e629dace1a477e4982252db0` |
| `ObservationFiberError.lean` | 8 | 6 | `34441f76cec01e4475d095a4b45777fac08803c8d9458a7a8024a8676b2412c6` |
| `FactorizationFiberCompleteness.lean` | 9 | 8 | `5312a494f070704709de17d5978b7bfd97062c30004ae5220348bc0afa7f7330` |

Aggregate entry-point SHA-256: `90551c6f5d890871dbe733317d6194b647a4cc0408c6d9018a7a6d84238be971`.

The final local copies of baseline files were reconciled byte-for-byte with the original pinned files, except for the single documented rewrite-name edit. Their rebuilt Lean object files were byte-identical to the objects consumed by the audit and fresh replay. No dependency pin was changed.

Temporary build/replay logs and generated audit programs are operational working files and are not committed to this mathematical source tree. Their digests bind the observed evidence:

- `aggregate-build-publication.log`: `9eb2654f553828fec5570c44febd206e31a1c7ff8ffbf71bbbed1c9e32608ac0`.
- `fresh-kernel-replay.log`: `e41ea614bd76b4a5a2719e0e40a76b4aba385b8602b9f28454f39c800c457794`.
- `aggregate-axiom-audit.log`: `502ed3394d938916b4556119a1c41e2270217042b716378651d0ef7245291978`.
- `RetainedRootAxiomAudit.lean`: `23cb6992e30051ce845c40b683babe648e8da08f932b92180c6a7322f740997e`.


## Source return and distinct review

The full ordinary mathematical arguments above and in the companions are the primary analytic account. The Lean statements retain the corresponding hypotheses, construct the represented objects, and prove the required identities. The new declarations are derived assemblies and specializations of standard algebra and the cited pinned Mathlib results. No theorem is labelled a new solution of an open problem.

A separate agent reviewed the quotient/encoding and actual Galois-action modules against their analytic arguments. Another reviewed the polynomial, composition, and observation results. These reviews found no missing mathematical assumption. The latter review identified a prose overclaim about function degrees, a license mismatch, imprecise source attribution for derived examples, and the initially absent connecting specialization. These were corrected before publication. This is independent analysis within the same AI-assisted session, not external peer review or an independent implementation of Lean's kernel.

The existing `FactorizationFiberCompleteness.lean` receives one deprecation-only rewrite-name update, documented in `ObservationFiberError.md`. Its mathematical statements are unchanged. Toolchain pins, the root import file, and unrelated repository files are preserved.

## Explicit boundaries

The formalization proves exact algebraic representation and decomposition after retaining a root. It does not prove that all quintics are solvable by radicals over `ℚ`, that degree beyond four implies transcendence, that an unknown object must occupy a new mathematical space, or that arbitrary structures admit finite integer encodings. The Kakeya-related reference now has the explicit fixed-fulcrum geometry and polynomial connection above; application of a particular local-smoothing estimate remains to be specified. It proves no Riemann-hypothesis, twin-prime, signed-prime-cancellation, or complexity-class result. Those claims have no proof supplied by this development.
