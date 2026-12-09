# Centered quintic decomposition and signed observations

Authorship: grwtsk contributors.

## Mathematical consumer and source correspondence

This module supplies the polynomial layer for retaining one unknown quintic root as a shared algebraic parameter. Its consumer is the subsequent root-field and stabilizer construction: once `r` is a root in a coefficient extension, the original quintic factors into `X - C r` and a monic quartic with coefficients in that same extension. It also supplies derived information-loss examples so that a partial signed or finite coefficient observation is not confused with a complete algebraic representation.

The controlling source is the conversation of 2026-12-09, ending in the clarification **"one unkown root"** and the instruction to formalize the conversation. This supersedes the earlier listener interpretation of the center as merely a rational shift. The formal center is an arbitrary element `r` of the coefficient ring; factorization always retains `value a r = 0` explicitly. The speaker subsequently clarified that “w” means “with” and that smoothness refers to a Kakeya result. The precise analytic estimate and its application to the centered-root construction are recorded as open in [RetainedRoot.md](RetainedRoot.md); no Kakeya hypothesis is added to these polynomial identities.

The definitions and identities are elementary consequences of polynomial arithmetic, not claims of a new quintic solution formula. General reference: J. S. Milne, [Fields and Galois Theory, version 5.10](https://www.jmilne.org/math/CourseNotes/FT.pdf), Chapter 1, polynomial division and simple field extensions. The actual Lean proofs use the pinned Mathlib polynomial API and tactics listed below; no theorem from this note is imported as an axiom.

## Exact mathematical content

For a monic quintic

\[
P(x)=x^5+a_4x^4+a_3x^3+a_2x^2+a_1x+a_0,
\]

synthetic division gives

\[
P(x)=(x-r)Q_r(x)+P(r),
\]

where

\[
\begin{aligned}
Q_r(x)={}&x^4+(a_4+r)x^3+(a_3+a_4r+r^2)x^2\\
&+(a_2+a_3r+a_4r^2+r^3)x\\
&+(a_1+a_2r+a_3r^2+a_4r^3+r^4).
\end{aligned}
\]

Every term cancels by direct expansion except `P(x)` and the constant remainder. Therefore `P(r)=0` is exactly the hypothesis used to remove that remainder. It is not inferred merely because `r` is a geometric center, a coefficient, or a chosen origin.

Expanding about the root produces a second, distinct expression:

\[
P(r+t)=t\widetilde Q_r(t)+P(r).
\]

The proof uses the full binomial expansion, including every signed term. Both quotient polynomials have leading coefficient one and exact degree four over any nontrivial commutative ring. No division by the characteristic is used in these identities.

The translation operation `p.comp (X + C r)` is inverted by the translation with `-r`. Six coefficients determine a polynomial of degree at most five. Without that degree bound, adding `X^6` is a genuine change invisible to all six observed coefficients.

For signed observations over a characteristic-zero field,

\[
E_f(r,t)=\frac{f(r+t)+f(r-t)}2,
\qquad
O_f(r,t)=\frac{f(r+t)-f(r-t)}2,
\]

we prove `E + O = f(r+t)`. The actual degree-five polynomials `t^5+t` and `t^5+t+2` have identical complete odd profiles about zero. Their unique real roots are respectively `0` and `-1`. Therefore the odd profile alone cannot determine even the predicate that zero is a root. The discrepancy is a rational constant, not a transcendental residual.

## Declaration-level provenance

All names below have prefix `GRWTSK.FieldTheoryAndPolynomials.CenteredQuintic`.

| Declaration | Exact source role and proof correspondence |
| --- | --- |
| `Coefficients` | Representation of the five nonleading coefficients of a monic quintic. |
| `polynomial` | The actual `Polynomial R` defined by that coefficient record. |
| `value` | Explicit scalar polynomial expression used in the conversation. |
| `eval_polynomial` | Evaluation homomorphism identifies the scalar expression with the actual polynomial. |
| `syntheticQuartic` | Explicit quotient from ordinary synthetic division at the retained root. |
| `synthetic_division` | Full expansion proves the quotient identity with remainder `P(r)`. |
| `factor_of_root` | The retained-root equation removes the remainder. |
| `value_factor_of_root` | Evaluation of the polynomial identity preserves the retained parameter. |
| `centeredQuartic` | Full binomial coefficients in the displacement coordinate. |
| `centered_expansion` | Direct binomial expansion with constant remainder retained. |
| `centered_factor_of_root` | The supplied root premise yields `P(r+t)=t Q(t)`. |
| `translate` | Exact polynomial substitution by `X + C r`. |
| `eval_translate` | Substitution changes evaluation from `t` to `t+r`. |
| `isRoot_translate_iff` | Root correspondence under translation; no root-existence inference. |
| `translate_translate_neg` | Composition of opposite translations is the identity. |
| `translate_injective` | Applying the inverse translation recovers the original polynomial. |
| `eq_of_coeff_eq_through_five` | Coefficient extensionality plus the stated degree bounds. |
| `eq_of_centered_coeff_eq_through_five` | Apply coefficient recovery to translated polynomials, then invert translation. |
| `coeff_add_sixth_power` | The coefficient of `X^6` vanishes in every observed slot below six. |
| `polynomial_natDegree` | The actual input polynomial has exact degree five; verified symbolically from leading coefficient one. |
| `polynomial_monic` | The actual input's leading coefficient is one. |
| `syntheticQuartic_natDegree` | The actual synthetic quotient has exact degree four. |
| `syntheticQuartic_monic` | The synthetic quotient is monic. |
| `centeredQuartic_natDegree` | The displacement quotient has exact degree four. |
| `add_sixth_power_ne` | Its sixth coefficient proves the invisible perturbation is nonzero. |
| `root_iff_center_or_quartic` | In a ring without zero divisors, product zero gives the distinguished root or a quartic root. |
| `centered_root_iff` | The same product-zero argument in displacement coordinates. |
| `selmerCoefficients` | Coefficient data for `X^5-X-1`, a derived worked example. |
| `selmer_value` | Direct identification of the scalar example. |
| `selmer_factor` | Explicit synthetic identity assuming only the retained-root equation. |
| `selmer_centered_factor` | Explicit full signed displacement identity for the same root. |
| `depressed_quintic_origin_not_root` | Fourth coefficient zero does not imply the coordinate origin is a root. |
| `selmer_composition_not_root` | Ordinary composition of two maps vanishing at `r` need not vanish at `r`; the resulting value is `-1`. |
| `evenPart` | Even observation about the specified center. |
| `oddPart` | Odd observation about the specified center. |
| `even_add_odd` | Arithmetic cancellation exactly reconstructs the original value. |
| `oddExample` | Scalar form `t^5+t` of the first witness. |
| `shiftedOddExample` | Scalar form `t^5+t+2` of the second witness. |
| `odd_examples_are_quintics` | Supplies actual polynomial objects, degree-five proofs, and equality with both scalar witnesses. |
| `odd_examples_same_observation` | The rational constant cancels pointwise in the odd observation. |
| `odd_examples_same_profile` | Function extensionality lifts the pointwise identity to the entire observation. |
| `odd_examples_different_zero_roots` | Exact evaluations at zero distinguish the root predicates. |
| `odd_examples_different_neg_one_roots` | Exact evaluations at minus one distinguish the root predicates. |
| `no_odd_profile_zero_root_decoder` | Equal observed inputs would force contradictory answers to the zero-root predicate. |
| `oddExample_strictMono` | The fifth power is strictly increasing on the real line, as is its sum with the identity. |
| `shiftedOddExample_strictMono` | Addition of a constant preserves strict increase. |
| `oddExample_real_root_iff` | Strict increase and the exact zero evaluation prove the first real root is unique. |
| `shiftedOddExample_real_root_iff` | Strict increase and the exact minus-one evaluation prove the second real root is unique. |

## Retained hypotheses and limits

- Synthetic and centered polynomial identities require a commutative coefficient ring. Exact degree uses nontriviality; monicity does not require that extra assumption. Product-zero root classification additionally uses no zero divisors.
- The selected `r` need not belong to the original field `Q`. It can be the formal root in a subsequent `AdjoinRoot` construction. The polynomial calculations work over that extension.
- Even/odd reconstruction uses a characteristic-zero field, making division by two legitimate. Real-root uniqueness is stated specifically over `R` (Lean `ℝ`).
- Coefficient recovery has an explicit degree bound. The sixth-power witness demonstrates why removing that premise would be false.
- The file does not prove that `X^5-X-1` has Galois group `S5`, construct a radical formula for its retained root over `Q`, or prove a number transcendental. Those would be different statements.
- The root witness for the composition counterexample is allowed in a general nontrivial commutative ring, avoiding an impossible rational-root hypothesis for `X^5-X-1`.
- Maps vanishing at a root and maps fixing a center are different classes. The companion composition module addresses maps fixing the common center.
- The clarified Kakeya-related smoothness reference is acknowledged, but no local-smoothing estimate or application of such an estimate is formalized here. No prime-cancellation, global quartic-reachability, or complexity bound is asserted.

## Pinned dependencies and evidence

Source baseline: `grwtsk/math` commit `f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783`.

- Lean toolchain: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Pinned API sources inspected: [polynomial evaluation and composition](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Eval/Defs.lean), [degree operations](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Polynomial/Degree/Operations.lean), [degree tactics](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Tactic/ComputeDegree.lean), and [odd-power strict monotonicity](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Ring/Basic.lean).

Mathematical review: the quotient and centered identities were expanded independently in SymPy 1.14.0; both polynomial remainders were exactly zero, both quotient degrees were four, and the signed-profile equality and all four root evaluations agreed. These are exact symbolic checks of the stated identities, not a second analytic proof, a Lean check, or an axiom audit.

Direct module elaboration with the pinned Lean 4.34.1 executable and pinned Mathlib completed with exit status 0 and no diagnostics. The checked command was `lake env lean GRWTSK/FieldTheoryAndPolynomials/CenteredQuintic.lean`. The source contains 37 theorem declarations, 10 definitions, and one coefficient structure. Its checked SHA-256 is `69c326af527b9bfd375506dce2203ba3de7568c070bee3013f4a3080518cde76`.

An initial invocation stopped at an unavailable dependency object file before checking this module. After the dependency cache was completed, executed elaboration failures exposed noncomputable polynomial definitions, residual numeric tactic goals, an addition-orientation mismatch, and declaration-modifier placement. Those failures were corrected without weakening the mathematical statements; the final invocation passed.

The source at the original publication `b339ecf243ed50a174dbe3a4495dfe329dc661b4`, after the MIT header correction and narrowed imports, passed the aggregate warning-as-error build, fresh transitive kernel replay, and complete axiom audit. Its checked SHA-256 is `c620f47534effc7fdc1ee9f0e30ebf059cfb55d11dbe972ec12ff8b5b2fa283e`. The earlier module-local digest above records the earlier successful invocation; [RetainedRoot.md](RetainedRoot.md) binds those original checked bytes and records the full evidence. The subsequent Kakeya terminology correction changes comments only in this Lean file; all noncomment Lean text is identical. Separate-agent analytic review found no mathematical error; the source attribution and license corrections were incorporated before the final build.
