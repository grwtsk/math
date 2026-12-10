# Literal shift-two cofactor remainder and finite collision budget

Local authorship: grwtsk contributors.

## Source identity and mathematical consumer

Maintained source: `GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorCollisions.lean`.
Every declaration listed below has the namespace prefix
`GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorCollisions`.

This local continuation formalizes the ordered-pair expansion and finite collision estimates for the exact shift-two remainder supplied in the conversation. Its consumer is the fourth-difference row energy

\[
H_{44}=M\sum_m Z_{m,4}^2,
\qquad
Z_{m,4}=\sum_{(n,d,u)\in\mathcal P_m}b_{m,n}a_h(d)\mu(u),
\]

with the original finite pair mask, original real weights, and literal distinct-`n`, distinct-cofactor remainder. In the supplied reduction,

\[
b_{m,n}=\beta_V(n)w_X(mn),\qquad
a_h(d)=q_h(d)-W_h\mathbf1_{d=1}.
\]

The source accepts arbitrary real `b` and `a`, so this substitution retains the window, truncated arithmetic coefficient, centering, and their signs. The exact identity back to the original divisor source is proved inside the module. Connecting a separately defined quintic difference to this supplied `a_h` remains the responsibility of its defining kernel theorem.

The immediate local source dependency is [ShiftTwoCofactorPorts.lean at math revision 85f1d5bc6da50437de75b910bd15938b3b628b79](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorPorts.lean). That exact source has Git blob `874ecd8273f20de9d22e3301e2ad30e0218db19a` and SHA-256 `24fd606ac5c4e6766d1b9cadd4887f49cae8d0a4fb0d4fb5e60dd0ba471f7b77`. The requested historical continuation begins at [math revision f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783](https://github.com/grwtsk/math/commit/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783); the mathematical objects imported by this file are the later exact arithmetic ports at the pinned published revision. This record attributes no paper theorem or analytic cancellation result to the historical commit.

This is a local consequence of the proved ports, finite square expansion, and finite Cauchy–Schwarz. It is not a paper-to-Lean adaptation. Upstream finite-sum and Möbius facts are from the Mathlib contributors at [Mathlib revision d13f23b723b8a846827a245b89c10fc7d3f11612](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612), in particular `sq_sum_le_card_mul_sum_sq` in `Mathlib/Algebra/Order/Chebyshev.lean`, finite fiber reassembly, and the actual arithmetic-function Möbius bound. The direct import `Mathlib.Tactic` supplies proof elaboration tactics; no arithmetic cancellation hypothesis is hidden in that import.

## Exact source objects

Let `I` be any finite set of natural-number pairs, and let the natural divisor cutoff be `D`. Use the actual port set from the pinned dependency:

\[
P=\{(m,n,d,u):(m,n)\in I,\ 1\le d\le D,\ du=mn+2,
\ d\text{ squarefree},\ (d,u)=1\}.
\]

The formal construction appends the unique cofactor to an admissible divisor label. Consequently distinct original labels are never identified during construction. Set

\[
c_p=b_{m_p,n_p}a(d_p),\qquad
f_p=c_p\mu(u_p).
\]

`signedPortWeight` uses the actual integer-valued `ArithmeticFunction.moebius`, cast into the reals. The signs in `b` and `a` are also retained. A positive coefficient majorant is introduced only in bounds where absolute values are displayed.

The proved row identity is

\[
\sum_{p\in P:m_p=m}f_p
=\sum_{\substack{(m,n)\in I\\1\le d\le D,\ d\mid mn+2}}
b_{m,n}a(d)\mu(mn+2)\mu(d).
\]

It follows from the exact pinned Möbius reassembly with the additional row indicator placed in the original pair weight. There is no replacement of the progression indicator, radial window, or coefficient function. If the analytic cutoff is a nonnegative real `R exp(2h)`, use `D=⌊R exp(2h)⌋₊`, as in the ports companion; this gives exactly the same natural-divisor cutoff.

## Literal remainder and exact partition

Define the following **ordered-pair** sums:

\[
\begin{aligned}
E&=M\sum_m\left(\sum_{p\in P:m_p=m}f_p\right)^2,\\
D_{\rm cof}&=M\sum_{\substack{p,q\in P\\m_p=m_q,\ u_p=u_q}}f_pf_q,\\
D_n&=M\sum_{\substack{p,q\in P\\m_p=m_q,\ n_p=n_q,\ u_p\ne u_q}}f_pf_q,\\
\mathcal R&=M\sum_{\substack{p,q\in P\\m_p=m_q,\ n_p\ne n_q,\ u_p\ne u_q}}f_pf_q.
\end{aligned}
\]

The Lean definition of `signedRemainder` is the last filtered ordered-pair sum. It is independently defined before any decomposition theorem. Its definition is not an energy-minus-error abbreviation.

Expanding each row square includes every ordered pair exactly once. For an equal-row pair, first ask whether the cofactor labels are equal. If they are unequal, ask whether the `n` labels are equal. These three cases are disjoint and exhaustive. The result is the exact identity

\[
\boxed{E=D_{\rm cof}+D_n+\mathcal R.}
\]

For `M≥0`, the actual energy `E` is nonnegative because it is a sum of real squares. The same-cofactor contribution has the additional exact representation

\[
\boxed{
D_{\rm cof}=M\sum_{(m,u)}\mu(u)^2
\left(\sum_{p\in P:(m_p,u_p)=(m,u)}c_p\right)^2\ge0.
}
\]

The nonnegative collision is thus itself an arithmetic fiber energy, with the full signed coefficient sum inside each square. No positivity is asserted for the remaining same-`n` contribution.

## Finite coefficient and cardinality bounds

Suppose every actual cofactor fiber has cardinality at most the real number `K`:

\[
\#\{p\in P:(m_p,u_p)=(m,u)\}\le K.
\]

Finite Cauchy–Schwarz on each fiber, together with `|μ(u)|≤1`, gives

\[
D_{\rm cof}\le MK\sum_{p\in P}c_p^2.
\]

For the same-`n` contribution, first take absolute values, use the actual bound `|μ(u)|≤1`, and enlarge its filtered pair set to all pairs with the same original `(m,n)`. This proves

\[
|D_n|\le
M\sum_{(m,n)\in I}b_{m,n}^2
\left(\sum_{p\in P:(m_p,n_p)=(m,n)}|a(d_p)|\right)^2.
\]

Call the right side `sameNAbsoluteBudget`. Combining these inequalities with the exact partition yields

\[
|E-\mathcal R|\le D_{\rm cof}+\mathrm{sameNAbsoluteBudget},
\qquad
\mathcal R\ge-MK\sum_{p\in P}c_p^2-\mathrm{sameNAbsoluteBudget}.
\]

These claims are valid for arbitrary real `b,a` under the displayed size premises; they assume no randomness, independence, equidistribution, or cancellation.

## Actual finite divisor moments and the exceptional divisor one

Define

\[
\tau_+(m,n)=\#\{d\in\mathbb N:d\mid mn+2\},\quad
S_1(I)=\sum_{(m,n)\in I}\tau_+(m,n),\quad
S_2(I)=\sum_{(m,n)\in I}\tau_+(m,n)^2.
\]

The natural argument `mn+2` is always at least two. Thus the divisor set is finite and contains one. On a fixed original pair, the map from an actual port to its divisor label is injective: equality of the divisor and the original pair forces equality of the cofactor by the exact equation and positivity of the divisor. Its image is contained in the full divisor set of `mn+2`.

Suppose `B,A,A₀≥0` and

\[
|b_{m,n}|\le B\quad((m,n)\in I),\qquad
|a(1)|\le A_0,\qquad
|a(d)|\le A\quad(1<d\le D).
\]

The injection into the true divisor set proves

\[
\sum_{p:(m_p,n_p)=(m,n)}a(d_p)^2
\le A^2\tau_+(m,n)+A_0^2,
\]

and

\[
\sum_{p:(m_p,n_p)=(m,n)}|a(d_p)|
\le A\tau_+(m,n)+A_0.
\]

These estimates deliberately allow the stronger exceptional size at `d=1`; they remain valid when `D=0` and the port set is empty. Exact regrouping of the coefficient energy and `(x+y)^2≤2(x²+y²)` then give

\[
\sum_{p\in P}c_p^2
\le B^2\left(A^2S_1(I)+A_0^2|I|\right),
\]

\[
\mathrm{sameNAbsoluteBudget}
\le2MB^2\left(A^2S_2(I)+A_0^2|I|\right).
\]

Consequently define the exact finite budget

\[
\mathcal B=
MKB^2\left(A^2S_1(I)+A_0^2|I|\right)
+2MB^2\left(A^2S_2(I)+A_0^2|I|\right).
\]

The main formal conclusions are

\[
\boxed{|E-\mathcal R|\le\mathcal B,\qquad \mathcal R\ge-\mathcal B.}
\]

All parameter dependence is explicit. `S₁,S₂` are actual finite sums of actual divisor counts, rather than supplied numerical placeholders or asymptotic assumptions disguised as definitions. This file does not prove the analytic estimates for these moments as the support grows.

## Uniform arithmetic capacity and large-row specialization

The additional capacity theorems discharge `K` for the actual arithmetic fibers. Fix a cofactor key `(m,u)` with `m` odd. The shift-two identity proves `(m,u)=1`. Two ports in this fiber satisfy

\[
d u\equiv d'u\pmod m,
\]

and cancellation of the coprime factor gives `d≡d′ (mod m)`. If the natural quotients `d/m` and `d′/m` also agree, equality of quotient and remainder gives `d=d′`; then positivity of `m` and the two port equations give `n=n′`. Thus the actual port map `p↦d_p/m` is injective into

\[
\{0,1,\ldots,\lfloor D/m\rfloor\}.
\]

The formally proved capacity is therefore

\[
\boxed{\#P_{m,u}\le\lfloor D/m\rfloor+1.}
\]

The proof uses Mathlib's `Nat.ModEq.cancel_right_of_coprime`, `Nat.modEq_iff_eq_of_div_eq`, and finite injective cardinality comparison. It counts actual ports, including their original masks, rather than all formal integer orbit parameters. For this capacity theorem only oddness of the row is needed; oddness of `n` is not assumed.

If the actual support satisfies `m≥M>0`, natural division is bounded by real division and `D/m≤D/M`. Hence every cofactor fiber has `K=1+D/M`. The resulting explicit bound, with no separate fiber-cardinality premise, is

\[
\boxed{
|E-\mathcal R|\le
(M+D)B^2\left(A^2S_1(I)+A_0^2|I|\right)
+2MB^2\left(A^2S_2(I)+A_0^2|I|\right).
}
\]

The corresponding negative-remainder bound is also formalized. These conclusions cover the balanced range as well as larger rows, without relying on the sharper factor-two orbit spacing. The exact first- and second-moment sums and coefficient-size premises remain visible.

If every original pair is odd and every actual original row satisfies `m>D`, the same-cofactor fiber has cardinality at most one. The pinned orbit theorem shows that two such odd ports with the same `(m,u)` have

\[
d'-d=2mt,\qquad n'-n=2ut
\]

for an integer `t`. Since both divisors lie between one and `D<m`, a nonzero `t` is impossible. Thus all four port labels coincide. The module formally proves the fiber is subsingleton and specializes the finite budget to `K=1`.

The condition is explicitly on every original row `m`, not merely on the external real multiplier `M`. A dyadic application must discharge it from its actual support. The sharper capacity `1+D/(2m)` is not needed or claimed; the proved `1+D/m` gives the required growth order.

## Direct logarithmic-budget consumer

The source also proves the numerical finite implication needed by the uniform asymptotic module. Let `X≥0`, `L≥1`, `C≥0`, and `M>0`. In addition to the actual odd-row support `m≥M`, suppose

\[
|b|\le CL,\quad |a(1)|\le CL^2,\quad |a(d)|\le CL\ (1<d\le D),
\]

and supply the actual moment bounds

\[
S_1(I)\le CXL^3,\qquad S_2(I)\le CXL^7,\qquad |I|\le CX.
\]

Then the formal theorem `energy_sub_remainder_le_logarithmic_budget` gives

\[
\boxed{
|E-\mathcal R|\le
4C^5\bigl[X(M+D)L^7+MXL^{11}\bigr].
}
\]

Here is the numerical argument. For the first inner bracket of the explicit collision budget,

\[
(CL)^2S_1+(CL^2)^2|I|
\le C^3X(L^5+L^4)\le2C^3XL^5.
\]

For the second bracket, the same computation gives `C³X(L⁹+L⁴)≤2C³XL⁹`. Multiplying by the respective exterior factors `(M+D)(CL)²` and `2M(CL)²` gives coefficients `2C⁵` and `4C⁵`; the displayed common factor `4C⁵` follows by nonnegativity. The comparisons use `L≥1`, not an unrecorded asymptotic threshold.

The parameter `L` is abstract in the finite theorem and can be set to `log X` when `log X≥1` is established. For a uniform asymptotic application, one constant `C` must be chosen before the growing support and dyadic parameters are quantified. The finite theorem is universal in these quantities, so it introduces no support-dependent constants. The stated moment inequalities remain premises; this numerical consumer does not assert their analytic proof.

## Active support, asymptotic transfer, and remaining arithmetic obligation

Every exact identity above holds for any finite original mask. For unweighted divisor-moment estimates using the represented product bound `mn≤X`, first choose the active mask

\[
I^+=\{(m,n)\in I:b_{m,n}\ne0\}
\]

and invoke the pinned exact support-pruning identity. The actual window-support theorem must then establish `mn≤X` on this active set. Zero-weight pairs outside the window do not satisfy that counting hypothesis merely because they belong to the raw mask.

An asymptotic consumer must still supply the relevant uniform bounds for `S₁(I⁺),S₂(I⁺),|I⁺|`, the coefficient bounds including divisor one, and the actual odd-row lower support `m≥M>0`. The latter discharges the cofactor-capacity premise using the proved arithmetic theorem above. Its exact finite error and nonnegative energy control the negative part of the literal `𝓡` once those obligations are discharged. A small **upper** bound for the distinct-`n`, distinct-cofactor signed remainder is a separate arithmetic obligation. No version of Equation (38), the full determinant target, D17, or the twin-prime conjecture is proved by these finite collision estimates alone.

## Declaration correspondence

All names in this table carry the namespace prefix given above. Definitions are included where their literal content matters to the source comparison.

| Mathematical role | Exact local declarations |
| --- | --- |
| Finite fiber definitions and exact reassembly | `fiberSum`, `groupedEnergy`, `sum_fiberSum_eq`, `groupedEnergy_eq_pairs` |
| Nonnegative energy, Cauchy–Schwarz, absolute pair enlargement | `groupedEnergy_nonneg`, `groupedEnergy_le_card_bound`, `abs_pair_sum_le_groupedEnergy` |
| Actual port coordinates and actual arithmetic weights | `row`, `nLabel`, `pairKey`, `cofactorKey`, `portCoefficient`, `signedPortWeight` |
| Literal row energy and three independently defined ordered-pair terms | `rowSum`, `rowEnergy`, `cofactorCollision`, `sameNCollision`, `signedRemainder`, `sameNAbsoluteBudget` |
| Actual support and original divisor source | `port_pair_mem`, `port_row_mem`, `rowEnergy_eq_sum_sq`, `rowEnergy_nonneg`, `rowSum_eq_divisor_source` |
| Exact three-way ordered-pair partition | `exact_energy_decomposition` |
| Actual cofactor fiber energy and retained Möbius phase | `cofactorCollision_eq_groupedEnergy`, `cofactorCollision_nonneg`, `cofactorMass`, `cofactor_fiber_phase`, `cofactorCollision_eq_mu_sq_mass` |
| Same-pair absolute coefficient mass and regrouping | `pairAbsoluteMass`, `pair_fiber_abs_coefficient`, `sameNAbsoluteBudget_eq`, `coefficient_energy_by_pair` |
| Actual Möbius majorants | `signedPortWeight_abs_le`, `signedPortWeight_sq_le` |
| Collision bounds and lower remainder bound before moment estimates | `cofactorCollision_le_card_budget`, `sameNCollision_abs_le`, `energy_sub_remainder_abs_le`, `signedRemainder_lower_bound` |
| Actual divisor counts and actual moment definitions | `shiftedDivisorCount`, `shiftedDivisorMoment1`, `shiftedDivisorMoment2`, `shiftedDivisorCount_nonneg` |
| Injection of true port fibers into the complete divisor set | `pair_divisor_injective`, `port_divisor_mem`, `pair_divisor_sum_le` |
| Exceptional divisor-one coefficient estimates | `pair_squared_coeff_le`, `pairAbsoluteMass_le` |
| Finite first- and second-moment budget estimates | `coefficient_energy_le_moment`, `sameNAbsoluteBudget_le_moment` |
| Main finite collision budget and one-sided signed result | `finiteCollisionBudget`, `energy_sub_remainder_le_finite_budget`, `signedRemainder_lower_finite_budget` |
| Actual large-row fiber-cardinality specialization | `cofactorFiber_card_le_one_of_large_rows`, `energy_sub_remainder_le_large_row_budget` |
| Quotient injection and actual capacity for all odd rows | `cofactorFiber_div_injective`, `cofactorFiber_card_le_div_add_one`, `cofactorFiber_card_le_real_capacity` |
| Finite collision and negative-remainder bound with no independent capacity supplier | `energy_sub_remainder_le_row_capacity_budget`, `signedRemainder_lower_row_capacity_budget` |
| Explicit `M+D` collision budget | `finiteCollisionBudget_row_capacity_eq`, `energy_sub_remainder_le_explicit_budget` |
| Actual finite moment suppliers to the uniform logarithmic budget | `energy_sub_remainder_le_logarithmic_budget` |

## Analytic review, alternative check, and verification scope

The primary analytic argument is the complete finite derivation above. It uses no analytic prime-distribution theorem. A separate review by another agent checked the literal remainder predicate, return to the original divisor source, exact three-way partition, the actual Möbius phase, the divisor injection, the exceptional `d=1` budgets, the quotient-injection capacity, and the final logarithmic consumer. The final source and companion were both reviewed with no mathematical defect identified. That review found no circular upper-cancellation premise. It is an additional agent review of the same derivation, not human peer review or an independently discovered proof.

A direct hostile check illustrates the scope. Set `I={(1,1),(1,3)}`, `D=1`, `b=1`, `a(1)=1`, and `M>0`. The actual ports have cofactors `3,5`, with `μ(3)=μ(5)=−1`. Hence `E=4M`, `Dcof=2M`, `Dn=0`, and the literal ordered-pair remainder is `𝓡=2M`. In particular an equal-row signed remainder need not be nonpositive or zero. This finite example is an analytic hand check, not a newly executed Lean example or evidence for asymptotic cancellation.

Evidence for the exact source SHA-256 `d39f74b9062d0c08f5776d4af3248590ce8979a07345cceb2b73649232d39d94`, containing 44 public theorems and 20 definitions:

| Check | Actual disposition |
| --- | --- |
| Exact published dependency bytes | PASS: copied from the pinned Git blob above; source digest matches |
| Strict local elaboration/typechecking | PASS: Lean `4.34.1`, flag `-DwarningAsError=true`, exit code `0`, elapsed `4.531165440999757` seconds |
| Compiled object digest | SHA-256 `71bd912b997ddc28b0ea9b44a4a63fa448849d232912a611c7555f5e651af1f2` |
| Separate mathematical review of the finite derivation | PASS: another agent reviewed the final source and companion, including the actual capacity and logarithmic consumer; no mathematical defect identified |
| Fresh separate-process kernel replay of this new source | PASS in the completed aggregate check below |
| Transitive axiom audit of this new source | PASS in the completed aggregate check below |
| Full dependency source rebuild | `NOT_RUN`; pinned existing dependency caches were used |
| Independent kernel implementation | `NOT_RUN` |
| Uniform asymptotic divisor-moment suppliers | Not proved in this module |
| Upper signed cancellation for the exact remainder | Not proved in this module |

The private compilation rebuilt this module and its exact local port dependency into private output paths. It did not change root dependency pins, root imports, or shared compiled outputs. The proof source contains no `sorry`, `admit`, `native_decide`, or newly declared axiom. Operational command transcripts and receipts are kept outside maintained mathematical source. Subsequent aggregate replay or audit may strengthen the formal evidence only when attached to these exact source bytes.

## Completed aggregate verification at the frozen sources

This module participated in the five-module continuation checked as `RadialArithmeticAsymptoticsCheck`. Every new Lean source was frozen before the aggregate check; its digest is recorded above. Strict compilation of all five new modules and the aggregate passed with Lean 4.34.1 and warnings promoted to errors.

The transitive axiom audit reported all 146 expected public theorems, with none missing and no axioms beyond `propext`, `Classical.choice`, and `Quot.sound`. The private asymptotic helper is reached through the public theorems that use it.

Fresh replay with `leanchecker --fresh --verbose RadialArithmeticAsymptoticsCheck` passed, exit code 0, in 524.7025059919979 seconds. The bound import closure contains 4,846 modules and 19,348 recorded compiled objects, totaling 3,957,027,616 bytes. Source and compiled-input hashes were unchanged before and after the check. The checker binary SHA-256 is `ccef1bfe9bfeecea65137d94a69033c1a89f360711f50fa3178e7ba3e696fcbe`; its output SHA-256 is `668bc5a3f599a2200c86b59bca4389bf4387e7d8d96f34d1a86889e40bf15cfa`. The axiom-audit output SHA-256 is `dd79d1d9319a16cb7948ef4f6632c8791b0af711014fe0dce9e7f98bb6f28a44`.

This is a fresh process using the same Lean kernel, not a distinct kernel implementation. The pinned upstream compilation cache was reused; a complete rebuild of upstream sources, repository-wide verification, independent external human review, and verification by a different kernel implementation remain NOT_RUN. Unrelated repository candidates are outside this check. The historical incomplete full-closure replay of the requested commit is not relabeled by this successful, separately scoped continuation.

The completed checks establish the displayed formal statements with their exact hypotheses. They do not discharge the stated elementary source suppliers automatically, complete unformalized analytical source identifications, or prove the remaining positive upper bound for the arithmetic remainder.
