# Flat jets and the zero-dimensional seed: correspondence

Authors: grwtsk contributors.

## Exact sources and consumer

Source: [RadialFlatJets.lean](RadialFlatJets.lean), namespace `GRWTSK.RealFunctions.RadialFlatJets`.
Exact SHA-256: `ec21ac915359c5751faa97fb11b5be7bb08efa83fb04b56ab395de48b479d0e1`. Local manuscript: *Radial differentiation across
dimensions*, edition 7 December 2026, Sections 3.1 and 3.5, pages 6 and 8;
PDF SHA-256 `08344d22f00573597c62e8a17b1973a131faca8d3bf3d0c32a6e5d75117d0129`. No public manuscript URL is asserted.
The mathematical consumer is the precise scope of complete radial derivatives:
all orders at one point do not reconstruct a merely smooth observable, and
the intrinsic zero-dimensional source has only zero positive-order directions.

The smooth flat profile is the existing Mathlib function `expNegInvGlue`,
authored by Sébastien Gouëzel and Yury Kudryashov in
[SmoothTransition.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/SmoothTransition.lean),
source SHA-256 `0feea244614398679aac0efdf3c67e72c1d246f103d48ae1dbb8d40d0e75ccfa`. This is an explicit adaptation and local consequence
of those upstream theorems, not a new formalization of their analytical proof.
The dependency is Lean 4.34.1 and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.

## Primary argument and comparison

The function equals exp(-1/x) for x>0 and zero for x≤0. If its n-th derivative
has the form p_n(1/x)f(x), the actual derivative formula gives
p_(n+1)=X²(p_n-p_n'). Start with p_0=1 and induct through the actual iterated
derivative operator. Since f(0)=0, every derivative at zero is zero. The
one-dimensional multilinear derivative formula proves the entire Fréchet
jet is zero as well. Nevertheless f(epsilon/2)>0 for every positive epsilon.
The zero function therefore has exactly the same complete jet but different
nearby values. The inherited nonanalyticity theorem records the needed
distinction between smooth and analytic reconstruction.

At a subsingleton source, each function is exactly its constant value at zero,
so all regularity orders hold. In any positive-order multilinear map one
can select a coordinate, and its direction must be zero; multilinearity
annihilates the evaluation. This treats dimension zero intrinsically, without
inventing a sphere or a nonzero radial direction there.

The report's counterexample is the exact Mathlib flat profile. No assertion
about analytic reconstruction outside a convergence domain is added. This is
a hostile check on the interpretation of a complete jet, independent in
purpose from the rational all-rays/no-Fréchet-derivative example.

## Individual correspondence

Every declaration below has prefix `GRWTSK.RealFunctions.RadialFlatJets.`.

| Declaration | Exact source and proof method |
|---|---|
| `flatProfile_contDiff` | Section 3.5: the actual exp(-1/x) profile, extended by zero, is smooth to every finite or infinite smooth order; direct adaptation of expNegInvGlue.contDiff. |
| `iteratedDeriv_flatProfile` | Section 3.5: prove the exact polynomial recurrence for every actual iterated derivative using expNegInvGlue.hasDerivAt_polynomial_eval_inv_mul. |
| `iteratedDeriv_flatProfile_zero` | Section 3.5: evaluation at zero annihilates every polynomial multiple of the flat profile. |
| `iteratedFDeriv_flatProfile_zero` | Section 3.5: convert the actual one-dimensional derivatives into all components of the multilinear Fréchet jet. |
| `flatProfile_pos` | Section 3.5: the actual positive-side exponential is strictly positive. |
| `flatProfile_nonzero_arbitrarily_near` | Section 3.5: choose x=epsilon/2 to witness nonzero values arbitrarily near the zero jet. |
| `flatProfile_not_analyticAt_zero` | Section 3.5: direct adaptation of expNegInvGlue.not_analyticAt_zero. |
| `complete_jets_do_not_reconstruct_smooth_functions` | Section 3.5: the flat profile and the zero function have identical complete jets at zero but disagree arbitrarily nearby. |
| `contDiff_subsingleton_source` | Section 3.1 zero-dimensional seed: every function on a subsingleton normed space is constant and thus smooth at every regularity order. |
| `iteratedFDeriv_subsingleton_source` | Section 3.1 zero-dimensional seed: every positive-order multilinear derivative has a zero input coordinate and is therefore the zero map. |

## Current source-bound verification

Lean 4.34.1; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
Exact maintained Lean source SHA-256: `ec21ac915359c5751faa97fb11b5be7bb08efa83fb04b56ab395de48b479d0e1`.

- Source elaboration and the combined optional-entry-point build: **PASS**.
- Combined `#check @` and transitive `#print axioms` audit: **PASS** for all 10 declarations. The individual records preserve each exact axiom list; 0 of these declarations are axiom-free.
- Module-local kernel replay: **PASS**, exit code `0`, using `lake env leanchecker --verbose GRWTSK.RealFunctions.RadialFlatJets`. This replays the module's declarations against imported dependency environments; it does not freshly replay those dependencies.
- Fresh replay of the complete import closure: **INCOMPLETE**. The full-closure attempt was interrupted with exit code `130` before a verdict. The earlier parallel probe and the successful sequential replacement mode are distinguished in the [aggregate verification account](../FunctionalAnalysis/RadialDifferentiation.md) and [issue #1869](https://github.com/grwtsk/math/issues/1869).
- Whole-repository build, independent human mathematical review, independent analytic proof review, and exact-statement novelty assessment: **NOT_RUN**.

No `sorryAx` or custom assumed theorem occurs in the reported axiom dependencies.
Module-local replay uses the same Lean kernel and is not an independent verifier
or independent mathematical acceptance. Operational logs remain outside the
maintained mathematical repository.
