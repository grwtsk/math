# The exact weighted radial source and its uniform collision error

Authors: grwtsk contributors.

## Identity and mathematical disposition

Maintained source: [ShiftTwoRadialSource.lean](ShiftTwoRadialSource.lean). Namespace: `GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoRadialSource`.

Exact source SHA-256: `6f05df13e63b229a0c63c9d5b7af110746678d975b68e46d9a5a7a13c9539ea9`. Git blob: `a2f3b97c82d0fe33285afff96059adc09219e058`.

This is the source-specific integration for [issue #1876](https://github.com/grwtsk/math/issues/1876). It uses the exact kernel, actual cofactor collisions, and uniform asymptotic calculus developed in this continuation of [commit f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783](https://github.com/grwtsk/math/commit/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783). The source formulas come from the user-supplied reduction, recorded in [ShiftTwoCofactorReduction.md at revision 85f1d5bc6da50437de75b910bd15938b3b628b79](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorReduction.md), Git blob `5629031fa92394f439bee5575557dba2c1e49086`.

The module defines the actual arithmetic coefficients and literal remainder. It proves finite source identities and derives a genuine uniform collision-error estimate from explicit elementary coefficient and divisor-moment bounds. It does **not** prove the positive upper bound for that remainder. In particular, no theorem or axiom in this file asserts the requested cancellation merely because the source can be represented in a radial or topological space.

## 1. The actual weights, cutoff, and center

Let X be real, V a natural number, and I any finite set of natural pairs carrying the original progression restrictions. Set

$$
L=\log X,\quad k_X=\lfloor L\rfloor_++1,\quad H_X=8X\log L/L.
$$

For the intended large-X domain, the nonnegative natural floor agrees with the ordinary floor in k_X. V is an actual natural truncation parameter; a real threshold would require its floor specialization rather than an unannounced type conversion.

The formal definitions are exactly

$$
\beta_V(n)=\sum_{\substack{d\mid n\\V<d}}\Lambda(d),
\qquad
w_X(t)=\mathbf1_{X-H_X<t\le X}\,e^{-t/X}
\frac{\binom{t}{k_X}}{\binom{X}{k_X}},
\qquad
b_{m,n}=\beta_V(n)w_X(mn).
$$

The numerator uses `Nat.choose`, since t = mn is natural. The denominator uses the genuine real binomial `Ring.choose X k_X`, whose Mathlib definition is the descending Pochhammer evaluation divided by the factorial. It is not replaced by a binomial at floor(X). The theorem `Ring.choose_natCast` proves the exact equivalence with the real-binomial numerator, and `radialWindow_eq_real_binomial` records that correspondence. The definitions use Lean's total division for all X; the arithmetic asymptotic interpretation is in the large positive domain where the denominator is nonzero.

The von Mangoldt values are the actual `ArithmeticFunction.vonMangoldt`. Their nonnegativity proves beta_nonneg. Enlarging its divisor subset to all divisors and applying the exact identity sum_(d|n) Lambda(d) = log(n) proves beta_le_log. Neither theorem assumes a prime-number asymptotic.

Define the active mask

$$
I^+=\{(m,n)\in I:b_{m,n}\ne0\}.
$$

Deleting only zero coefficients is the exact identity already proved in ShiftTwoCofactorPorts. For a nonzero source coefficient, the radial window cannot vanish, so `sourceMask_support` proves membership in the original I and the actual clipped inequalities X − H_X < mn ≤ X. This is the correct support to use before unweighted pair counting.

The radius and mesh are imported from their explicit source definitions:

$$
h=L^{-32},\quad
R=\left\lceil\sqrt X\,e^{(\log L)^2}\right\rceil_+,\quad
D=Re^{2h},\quad D_0=\lfloor D\rfloor_+.
$$

With the actual quintic response from [QuinticRadialKernel](../../FunctionalAnalysis/QuinticRadialKernel.md), define

$$
q_h(d)=Q_h(\log R-\log d),\qquad
W_h=\sum_{\substack{1\le d\le D_0\\d\text{ odd}}}
\frac{\mu(d)}{\varphi(d)}q_h(d),\qquad
a_h(d)=q_h(d)-W_h\mathbf1_{d=1}.
$$

The formal sum uses the actual integer Möbius function cast into the reals and the natural totient. It includes every positive odd divisor label through D_0. The theorem kernelCoefficient_error instantiates the sharp mesh-dependent estimate at exactly log(R) − log(d).

For D_0 ≥ 1, divisor_centering_identity proves

$$
\sum_{\substack{1\le d\le D_0\\d\mid v}}\mu(d)a_h(d)
=\sum_{\substack{1\le d\le D_0\\d\mid v}}\mu(d)q_h(d)-W_h.
$$

The reason is exact: divisor one occurs once, divides every v, and has Möbius value one. No assumption about v being squarefree is needed for this identity. The centering term is therefore kept inside the same actual divisor-factorization construction.

## 2. Literal remainder and source reconstruction

Use the actual ports P(I^+,D_0) from the maintained arithmetic source. For a port p = (m,n,d,u), its equation is du = mn + 2, with d squarefree and (d,u) = 1. Define

$$
f_p=b_{m,n}a_h(d)\mu(u),
\qquad
E_P=M\sum_m\left(\sum_{p\in P_m}f_p\right)^2,
$$

$$
\mathcal R=M\sum_{\substack{p,q\in P\\m_p=m_q,\ n_p\ne n_q,\ u_p\ne u_q}} f_pf_q.
$$

`sourceRemainder` instantiates the pre-existing literal ordered-pair definition with the just-defined source mask, cutoff, and both complete coefficients. It is not an arbitrary real-valued family assigned the name R, nor is it defined by subtracting an error from E_P.

The source_row_divisor_identity proves for each row m

$$
\sum_{p\in P_m}b_{m,n_p}a_h(d_p)\mu(u_p)
=\sum_{\substack{(m,n)\in I^+\\1\le d\le D_0,\ d\mid mn+2}}
b_{m,n}a_h(d)\mu(mn+2)\mu(d).
$$

It is an application of the independently proved factorization identity, with every source function now instantiated. The exceptional divisor-one result above reconstructs the original centered divisor source. All arbitrary original restrictions remain in I, and subsequently in the exact port set. Converting these ports to their CRT affine parameterization is an exact representation change; this module does not replace the coupled conditions with independent residue classes.

The exact pair partition gives

$$
E_P=D_{\rm cof}+D_n+\mathcal R,
$$

with the same collision terms as [ShiftTwoCofactorCollisions](ShiftTwoCofactorCollisions.md). The source energy is nonnegative for M ≥ 0 because it is an actual sum of squares.

The analytical reduction identifies E_P with the normalized fourth-difference energy H_44. This file proves the source weights, scalar kernel, centering, and port reassembly pieces just described. It does not claim a newly complete Lean proof of the entire F_5-to-five-samples-to-Gram identification, nor the extension of a cutoff divisor sum to an unrestricted notation. Those remaining source-identification steps are explicit analytical identities in the cited reduction, not hidden new axioms here.

## 3. What the elementary source supplier contains

`SourceBounds(C,X,M,V,I)` exposes precisely these conditions, with all sums taken on the actual active mask:

$$
\begin{gathered}
M>0,\quad m\text{ odd},\quad M\le m\quad((m,n)\in I^+),\\
|b_{m,n}|\le CL,\quad |a_h(1)|\le CL^2,\quad
|a_h(d)|\le CL\quad(1<d\le D_0),\\
S_1(I^+)\le CXL^3,\quad S_2(I^+)\le CXL^7,\quad |I^+|\le CX,
\end{gathered}
$$

where S_1 and S_2 are the actual sums of tau(mn+2) and tau(mn+2)^2. The record contains neither a small remainder, a small energy, nor a collision-error hypothesis. Cofactor capacity is already proved from the actual odd-row port equations in the collision module.

The stated elementary analytic suppliers follow in the intended dyadic family from 0 ≤ beta_V(n) ≤ log n, 0 ≤ w_X ≤ 1, the coefficient bound for q_h and the reciprocal-totient sum, and the divisor-moment estimates detailed in the earlier reduction. For example, the active support gives

$$
S_1\le\sum_{t\le X}\tau(t)\tau(t+2),\qquad
S_2\le\sum_{t\le X}\tau(t)\tau(t+2)^2.
$$

Cauchy–Schwarz and Hölder, together with the second and third divisor moments, give the displayed logarithmic powers. The original mask can only decrease these positive counting sums. This module retains those coefficient and moment bounds as explicit premises; it does not claim their full Lean proof merely because they have elementary analytical proofs.

Under SourceBounds, X ≥ 0, L ≥ 1, and C ≥ 0, the actual finite collision theorem gives

$$
\boxed{
|E_P-\mathcal R|\le4C^5\left[X(M+D_0)L^7+MXL^{11}\right].
}
$$

The exponent C^5 comes from two coefficient squares and one actual moment/count bound. Each moment/count bracket is bounded by twice its larger logarithmic term; the same-n budget already has a factor two from the square inequality, giving the final factor four. These constants are proved algebraically; they are not substituted from the desired signed estimate.

The natural floor inequality D_0 ≤ D and monotonicity in the cutoff enlarge this to exactly the real source cutoff D = Re^(2h). No relation with the independent bookkeeping Block.D is needed or assumed in this argument.

## 4. Genuine uniform asymptotics for this source

Fix a block constant C_b ≥ 0 and an elementary source constant C_s ≥ 0. Allow I(X,p) and V(X,p) to vary with X and the admissible block p. Assume SourceBounds(C_s,X,p.M,V(X,p),I(X,p)) holds eventually with a common threshold for all such p.

The imported actual-cutoff theorem proves, for each natural a and epsilon > 0,

$$
\text{eventually }X,\quad\forall p\text{ admissible}:\qquad
X(p.M+D(X))L^7+p.MXL^{11}
\le\varepsilon X^2/L^a.
$$

Its threshold is chosen before p. The imported asymptotic module proves the exact real-cutoff growth D(X) ≤ X^(3/5), including the ceiling and radial widening. The natural-floor comparison used here is proved separately. Combining this with the finite source bound at epsilon/(4C_s^5+1) proves

$$
\boxed{E_P-\mathcal R=o_{\rm unif}(X^2/L^a).}
$$

This is the theorem source_difference_uniformSmall. It derives the source collision error from SourceBounds, rather than accepting the collision conclusion as a premise. The estimate holds for the actual varying masks and truncations encoded by the fixed family I,V. Uniformity over an additional freely varying class of masks would require the same source bounds with a common constant for that class.

The triangle inequality proves the exact logical consequence at the target scale:

$$
\mathcal R=O_{\rm unif}(X^2/L^{10})
\quad\Longleftrightarrow\quad
E_P=O_{\rm unif}(X^2/L^{10}).
$$

The nonnegative source energy also gives, for every a and epsilon > 0,

$$
\text{eventually }X,\quad\forall p\text{ admissible}:\qquad
\mathcal R(X,p)\ge-\varepsilon X^2/L^a.
$$

This is a lower bound on the signed remainder. It does not prove its positive upper bound. The two older conditional interfaces at the end of the module are retained for applications with an independently established collision inequality; their assumption refers to the exact p.D that appears in that inequality. They are not used to silently replace the actual source cutoff with an unrelated parameter.

## 5. Individual declaration correspondence

Every name in this table has the namespace prefix stated at the top. Definitions and theorems are local consequences of the displayed source formulas and the pinned repository reduction. There is no separate attributed paper theorem or claim of new prior-art novelty. Mathlib's upstream definitions and finite identities are pinned at [revision d13f23b723b8a846827a245b89c10fc7d3f11612](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612), particularly ArithmeticFunction/VonMangoldt.lean and RingTheory/Binomial.lean.

| Declaration | Exact source correspondence and consumer |
|---|---|
| `beta` | Original divisor sum over d > V with actual von Mangoldt values. |
| `beta_nonneg` | Termwise positivity of that exact sum. |
| `beta_le_log` | Divisor-sum enlargement and the exact von Mangoldt identity. |
| `windowDegree` | Natural floor of log X plus one; agrees with the source in the large-X domain. |
| `windowWidth` | Exact 8X log(log X)/log X width. |
| `radialWindow` | Exact clipped exponential/binomial window, real X denominator. |
| `radialWindow_eq_real_binomial` | Exact natural/real binomial correspondence for the numerator. |
| `radialWindow_support` | A nonzero actual window implies both clipping inequalities. |
| `sourceWeight` | Original beta_V(n) times w_X(mn). |
| `sourceMask` | Original mask with only zero source coefficients deleted. |
| `sourceMask_support` | Original membership and actual radial support on the active mask. |
| `divisorCutoff` | Natural floor of the actual widened radius. |
| `kernelCoefficient` | The proved Q_h evaluated at log(R)−log(d). |
| `centering` | Actual odd μ/φ coefficient sum through the divisor cutoff. |
| `divisorCoefficient` | Exact exceptional divisor-one placement of the center. |
| `divisorCoefficient_one` | The full centered coefficient at one. |
| `divisorCoefficient_of_ne_one` | The exact kernel coefficient at every other divisor. |
| `divisor_centering_identity` | One copy of W_h is reconstructed in each divisor sum; requires D_0 ≥ 1. |
| `kernelCoefficient_error` | The sharp scalar error instantiated at the actual radius; requires X > 1. |
| `sourceEnergy` | Actual source row-square energy E_P. |
| `sourceRemainder` | Literal distinct-n, distinct-cofactor ordered-pair sum with all source functions fixed. |
| `sourceEnergy_nonneg` | Actual square positivity for M ≥ 0. |
| `source_row_divisor_identity` | Exact source-specific return to μ(mn+2)μ(d) in every row. |
| `source_exact_decomposition` | Literal source energy splits into the two collisions and R. |
| `source_collision_bound` | Source-specific finite budget with explicit arbitrary coefficient/fiber bounds. |
| `SourceBounds` | Only the displayed elementary support, coefficient, moment and cardinality suppliers. |
| `source_collision_from_bounds` | Actual logarithmic finite collision budget derived from SourceBounds. |
| `source_collision_le_real_cutoff` | Proved natural-floor comparison and cutoff monotonicity. |
| `source_cutoff_collision_uniformSmall` | Common-threshold little-o for the actual cutoff, independent of bookkeeping p.D. |
| `source_difference_uniformSmall` | Actual source collision error derived uniformly from SourceBounds, with no assumed error conclusion. |
| `source_uniform_equivalence_from_bounds` | Target-scale equivalence of actual R and E_P under the elementary suppliers. |
| `source_lower_from_bounds` | Uniform lower bound for actual R from positivity and proved error control. |
| `source_uniform_equivalence` | Conditional interface using an independently supplied collision estimate at exactly p.D. |
| `source_uniform_lower` | Corresponding conditional one-sided lower bound. |

## 6. Verification and unresolved mathematical work

Strict compilation of the exact source passed with Lean 4.34.1 and warnings treated as errors. The module contains 21 public theorems, twelve definitions and the SourceBounds structure. A preliminary integration draft had a tactic-goal-order mismatch; it was corrected before the exact-source successful check. There are no admitted proofs or new arithmetic axioms.

A separate agent reviewed the complete final Lean source and its cutoff, quantifier, and source-identification boundaries. This is tool-assisted review, not independent external human review. The finite collision proof has a direct analytical check through the three-way ordered-pair partition and finite Cauchy–Schwarz; it shares the same arithmetic source and is not claimed as an independent proof of cancellation.

The aggregate transitive axiom audit passed for all 146 public theorems in the five new modules, including every theorem in this file. Its only reported axioms were propext, Classical.choice, and Quot.sound. The fresh same-kernel replay passed at the completed aggregate scope below. Independent external human review and repository-wide build: NOT_RUN. Historical checks at the requested commit do not verify this continuation.

The unresolved target is the positive uniform upper bound for the literal sourceRemainder. The weighted-trace approximation from the requested commit does not supply it: approximation error, source transport, nonzero affine determinant, and signed arithmetic cancellation are distinct claims. Equation (38) and the twin-prime conclusion are not declared proved by these files.

## Completed aggregate verification at the frozen sources

This module participated in the five-module continuation checked as `RadialArithmeticAsymptoticsCheck`. Every new Lean source was frozen before the aggregate check; its digest is recorded above. Strict compilation of all five new modules and the aggregate passed with Lean 4.34.1 and warnings promoted to errors.

The transitive axiom audit reported all 146 expected public theorems, with none missing and no axioms beyond `propext`, `Classical.choice`, and `Quot.sound`. The private asymptotic helper is reached through the public theorems that use it.

Fresh replay with `leanchecker --fresh --verbose RadialArithmeticAsymptoticsCheck` passed, exit code 0, in 524.7025059919979 seconds. The bound import closure contains 4,846 modules and 19,348 recorded compiled objects, totaling 3,957,027,616 bytes. Source and compiled-input hashes were unchanged before and after the check. The checker binary SHA-256 is `ccef1bfe9bfeecea65137d94a69033c1a89f360711f50fa3178e7ba3e696fcbe`; its output SHA-256 is `668bc5a3f599a2200c86b59bca4389bf4387e7d8d96f34d1a86889e40bf15cfa`. The axiom-audit output SHA-256 is `dd79d1d9319a16cb7948ef4f6632c8791b0af711014fe0dce9e7f98bb6f28a44`.

This is a fresh process using the same Lean kernel, not a distinct kernel implementation. The pinned upstream compilation cache was reused; a complete rebuild of upstream sources, repository-wide verification, independent external human review, and verification by a different kernel implementation remain NOT_RUN. Unrelated repository candidates are outside this check. The historical incomplete full-closure replay of the requested commit is not relabeled by this successful, separately scoped continuation.

The completed checks establish the displayed formal statements with their exact hypotheses. They do not discharge the stated elementary source suppliers automatically, complete unformalized analytical source identifications, or prove the remaining positive upper bound for the arithmetic remainder.
