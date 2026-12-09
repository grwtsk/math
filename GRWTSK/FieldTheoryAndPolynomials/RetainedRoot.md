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

The remaining mathematical connection is to specify a representation of the centered-root construction in the chosen analytic setting, check the actual hypotheses of that estimate, and prove the desired recovery consequence. Local smoothing and directional tube estimates alone do not impose an algebraic degree-four boundary. The retained-root formalization has not supplied that analytic-to-algebraic connection.

This follow-up changes explanatory comments and provenance only. All Lean text outside comments is preserved exactly; no definition, theorem statement, hypothesis, proof term, import or dependency pin changes. The original build, fresh-replay and axiom-audit evidence below remains attached to the exact original checked source revision. It is not relabelled as a new execution after the wording correction.

## Repository entry point and consumers

Import `GRWTSK.FieldTheoryAndPolynomials.RetainedRoot` to obtain the development. This subject-level entry point is intentionally separate from the repository's root import file.

| Module | Mathematical consumer and supplied result |
| --- | --- |
| [RetainedRootField](RetainedRootField.lean) | Exact representation and arithmetic for the one-root quotient algebra, including algebraicity and lossless integer/natural encoding. |
| [RetainedRootReduction](RetainedRootReduction.lean) | Connects the constructed quotient root to the actual quartic factorizations, deriving the root equation instead of assuming it. |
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

The formalization proves exact algebraic representation and decomposition after retaining a root. It does not prove that all quintics are solvable by radicals over `ℚ`, that degree beyond four implies transcendence, that an unknown object must occupy a new mathematical space, or that arbitrary structures admit finite integer encodings. The Kakeya-related smoothness reference is acknowledged in the correction above; its application to this construction remains to be specified. It proves no Riemann-hypothesis, twin-prime, signed-prime-cancellation, or complexity-class result. Those claims have no proof supplied by this development.
