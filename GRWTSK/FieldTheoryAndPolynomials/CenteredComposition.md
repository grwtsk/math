# Composition preserving a retained center

Local authorship: grwtsk contributors.

## Source, consumer, and scope

The source is the conversation of 2026-12-09: the user proposed a structure with decomposition and composition, a shared center, and a whole-number representation, then clarified that the center is **“one unkown root”**. This module gives a precise composition operation after that root is retained as a parameter. The displayed formulas are derived mathematical constructions; the conversation did not supply a formal definition of composition. The speaker subsequently clarified that “w” means “with” and that smoothness refers to a Kakeya result. That intended analytic connection is recorded in [RetainedRoot.md](RetainedRoot.md).

The consumer is the symbolic root-field construction in `RetainedRootField.lean`. The results work in any commutative ring, so they can be instantiated in the retained-root field without assigning the root a numerical value. The source is MIT licensed, with collective attribution to grwtsk contributors.

## Primary analytic argument

For any set and chosen element `c`, the identity map fixes `c`. If `f(c)=c` and `g(c)=c`, then `(f ∘ g)(c)=f(c)=c`. These maps therefore form a submonoid of all endomaps. This does not claim every map is invertible or that the maps form a group.

Over a commutative ring, define

\[
F_A(x)=c+(x-c)A(x-c).
\]

Substitution gives `F_A(c)=c`, and translation gives `F_A(c+t)=c+tA(t)`. A second substitution gives the exact composition law

\[
F_A\circ F_B=F_C,
\qquad C(t)=B(t)A(tB(t)).
\]

Indeed, `F_B(x)-c=(x-c)B(x-c)`; inserting this displacement in `F_A` and using associativity proves the formula. It does not remove terms or truncate the composed expression.

For `H_n(x)=c+(x-c)^n`, the power law gives `H_m ∘ H_n=H_{nm}`. Positive exponents fix `c`; exponent zero is explicitly excluded from that fixed-point theorem. In particular, composing the fifth-power map with itself produces the 25th-power map. These are identities of functions over a commutative ring. This module does **not** assert polynomial `natDegree` equalities or infer degrees of functions on a finite field from their displayed expressions.

Having a common zero is a different condition. For `P(x)=x^5-x-1` and an actual root `r`, one has `P(P(r))=P(0)=-1`. In a nontrivial ring this is nonzero. Thus the class of maps vanishing at a specified root is not closed under ordinary composition, even though the fixed-point class above is.

## Declaration correspondence

All names have prefix `GRWTSK.FieldTheoryAndPolynomials.CenteredComposition`.

| Declaration | Source role and proof |
| --- | --- |
| `fixingMaps` | Realizes the shared-center composition requirement as a submonoid; identity and composition preserve the center. |
| `mem_fixingMaps_iff` | Membership is the actual fixed-point equation, by definition. |
| `centered` | Explicit derived family `c+(x-c)A(x-c)`. |
| `centered_fixes` | Substitute the center and cancel zero factors. |
| `centered_mem_fixingMaps` | Connect the explicit family to the constructed submonoid. |
| `centered_translate` | Cancel the coordinate shift. |
| `centered_one` | The constant-one coefficient gives the identity map. |
| `centered_comp` | Substitute the inner map, cancel the center, and apply ring identities. |
| `powerMap` | Defines the exact centered monomial functions. |
| `powerMap_fixes` | Uses a strictly positive exponent. |
| `powerMap_comp` | Cancels the center and applies the power multiplication law. |
| `fifth_power_comp` | The preceding theorem at exponents five and five. |
| `selmerFive` | Defines the concrete quintic function. |
| `selmerFive_comp_at_root` | The root hypothesis reduces the composition to evaluation at zero. |
| `selmerFive_comp_not_zero` | Uses nontriviality to distinguish minus one from zero. |

## Pinned dependencies

- Baseline: `grwtsk/math` commit `f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Mathlib contributors, [endomaps and composition](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Group/End.lean) and [submonoids](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Group/Submonoid/Defs.lean).
- Mathlib contributors, [ring normalization](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Tactic/Ring.lean). The elementary analytic calculations above explain the identities verified by this tactic.

## Verification

Direct elaboration of the module succeeded on 2026-12-09 with exit status zero and no diagnostics. The independent analytic review identified and corrected an overly broad prose description of degree; no theorem statement was changed. The aggregate build, exact source hashes, transitive axiom audit, and fresh kernel replay are recorded in [RetainedRoot.md](RetainedRoot.md).

No numerical root computation, complexity bound, group-center claim, transcendence assertion, or Kakeya analytic premise is introduced. The clarification changes the recorded interpretation, while the composition definitions and proofs are unchanged.

Aggregate verification at the original publication `b339ecf243ed50a174dbe3a4495dfe329dc661b4`: **PASS** for warning-as-error build, fresh imported-environment kernel replay, and the complete named-declaration axiom audit. Exact checked source hashes, commands and evidence boundaries are recorded in [RetainedRoot.md](RetainedRoot.md). The subsequent Kakeya terminology correction changes only explanatory comments in this Lean file.
