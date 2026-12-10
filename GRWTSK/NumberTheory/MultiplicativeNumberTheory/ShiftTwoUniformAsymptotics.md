# Uniform asymptotic error calculus for the shift-two reduction

By grwtsk contributors.

Source: [ShiftTwoUniformAsymptotics.lean](ShiftTwoUniformAsymptotics.lean).
Namespace: GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformAsymptotics.

## Mathematical consumer and exact scope

The consumer is the [shift-two cofactor reduction](ShiftTwoCofactorReduction.md), inspected at repository revision [85f1d5bc6da50437de75b910bd15938b3b628b79](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorReduction.md), blob 5629031fa92394f439bee5575557dba2c1e49086. That reduction retains the original divisor coefficients, radial window, arithmetic progression mask, and ordered pairs with distinct original \(n\) and distinct cofactor \(u\).

This module proves genuine statements as the real variable \(X\to+\infty\). The threshold is chosen before the dyadic block. It proves that the collision scale is negligible at every fixed real logarithmic power, that the specified rounded radial cutoff satisfies the needed growth condition, and that independently bounded errors transfer uniform target estimates between the retained energy, signed remainder, full Gram quadratic form, normalized determinant, raw determinant and original-radius energy.

It does not prove the remaining positive upper bound for the actual signed remainder. In particular, finite collision, coarse matrix and radius-restoration inequalities are explicit hypotheses of the relevant consumer theorems. They are not renamed versions of the desired target estimate.

## 1. The parameter domain and the uniform quantifiers

A Block consists of real \(M,N,D\). For a fixed common constant \(C\), Admissible means
\[
\begin{gathered}
M,N,D\ge0,\qquad X^{1/10}\le CM,\quad X^{1/10}\le CN,\\
M,N\le CX^{9/10},\qquad X\le CMN,\quad MN\le CX,\qquad D\le CX^{3/5}.
\end{gathered}
\]
The parameters may vary independently with \(X\) subject to these displayed constraints. Distinct constants in an application can be replaced by a common larger fixed constant.

Write \(q_a(X)=X^2/(\log X)^a\) for a natural \(a\). The two transparent definitions are
\[
\begin{aligned}
\operatorname{UniformBound}_C(F,w)
&:\Longleftrightarrow
\exists K\ge0\ \exists X_0\ \forall X\ge X_0\quad
\forall p\in\operatorname{Admissible}(C,X):\quad |F(X,p)|\le K w(X),\\
\operatorname{UniformSmall}_C(F,w)
&:\Longleftrightarrow
\forall\varepsilon>0\ \exists X_0\ \forall X\ge X_0\quad
\forall p\in\operatorname{Admissible}(C,X):\quad |F(X,p)|\le\varepsilon w(X).
\end{aligned}
\]
Lean expresses the threshold using eventually at the real atTop filter. These are common-threshold estimates; a separate threshold depending on each block would not establish them.

The family \(F(X,p)\) is fixed when its uniform estimate is stated. It can encode the original masks and weights as functions of \(X,p\). The definitions do not separately quantify an additional class of arbitrary masks or coefficient choices. An application to such an enlarged class must retain a common finite-bound constant for that class, or enlarge the index type explicitly. The collision envelope itself has no mask dependence.

The domain is not used vacuously: balancedBlock_eventually_admissible proves that \(M=N=\sqrt X\), with the exact source cutoff as \(D\), is admissible with \(C=1\) for every sufficiently large \(X\).

## 2. Uniform collision negligibility

The collision function is the exact scale
\[
\mathcal C(X,M,D)=X(M+D)(\log X)^7+MX(\log X)^{11}.
\]
For \(C\ge0\), \(X\ge1\), \(L=\log X\ge1\), and \(M\le CX^{9/10}\), \(D\le CX^{3/5}\), one has \(D\le CX^{9/10}\) and \(L^7\le L^{11}\). Consequently
\[
\boxed{\mathcal C(X,M,D)\le3C\,X\,X^{9/10}L^{11}.}
\]
This is a bound on the actual varying \(M,D\), not an assumption about a supremum.

Mathlib supplies \((\log X)^b=o(X^\delta)\) for every real \(b\) and every \(\delta>0\). With \(\delta=1/10\), the formal proof chooses the common threshold at which
\[
L^{a+11}\le\frac{\varepsilon}{3C+1}X^{1/10}.
\]
Multiplying the preceding majorant by \(L^a\), using
\[
X\,X^{9/10}X^{1/10}=X^2,\qquad
\frac{3C\varepsilon}{3C+1}\le\varepsilon,
\]
and dividing by the positive \(L^a\), gives
\[
\boxed{\forall\varepsilon>0,\quad
\text{eventually }X,\quad
\forall M,D\text{ in the displayed range},\quad
\mathcal C(X,M,D)\le\varepsilon q_a(X).}
\]
No pointwise asymptotic in a fixed block is promoted to uniformity here: all block parameters enter only after the threshold has been fixed.

The natural-exponent proof is extended formally to every real exponent \(a\), including negative ones. Put \(n=\lceil a\rceil_+\). For \(L\ge1\), \(L^a\le L^n\), so \(q_n(X)\le X^2/L^a\). The already proved estimate at \(n\) yields collision_eventually_small_real and collision_uniformSmall_real.

On admissible blocks the collision function is nonnegative. Thus the same result is a uniform little-o estimate in absolute value. It also applies to a fixed multiple of the collision function; the common multiple changes the threshold but not its independence of \(M,N,D\).

## 3. The actual ceiling and log-log cutoff

The definitions retain the source without smoothing its rounding:
\[
h(X)=\frac1{(\log X)^{32}},\qquad
B(X)=\sqrt X\,\exp((\log\log X)^2),\qquad
R(X)=\lceil B(X)\rceil_+,\qquad
D(X)=R(X)e^{2h(X)},\quad D_0(X)=\lfloor D(X)\rfloor_+.
\]
They are defined for all real \(X\), with every eventual argument restricted to positive large \(X\).

The proof uses the existing theorem \((\log t)^2=o(t)\) at \(t=\log X\). Eventually,
\[
(\log\log X)^2\le\frac1{20}\log X,
\qquad B(X)\le X^{1/2+1/20}=X^{11/20}.
\]
For \(X\ge1\), \(X^{11/20}\ge1\). The genuine ceiling inequality gives
\[
R(X)\le B(X)+1\le2X^{11/20}.
\]
Also \(h(X)\le1\) once \(\log X\ge1\), so \(e^{2h(X)}\le e^2\). Since \(X^{1/20}\to+\infty\), eventually \(2e^2\le X^{1/20}\). Hence
\[
\boxed{D(X)\le2e^2X^{11/20}\le X^{3/5}.}
\]
The natural cutoff satisfies \(0\le D_0(X)\le D(X)\), so it has the same eventual bound. These conclusions are proved, not supplied as an opaque threshold hypothesis.

The theorem source_collision_eventually_small directly substitutes this \(D(X)\) into the collision estimate. Given the original \(M\le CX^{9/10}\), it uses the common comparison constant \(C+1\) to accommodate \(D(X)\le X^{3/5}\).

For the balanced-block witness, \(\sqrt X=X^{1/2}\) lies between \(X^{1/10}\) and \(X^{9/10}\) when \(X\ge1\), and \(\sqrt X\sqrt X=X\). Together with the proved cutoff bound, these identities verify every admissibility field.

## 4. Error transfer preserves the common threshold

If \(a>b\) are natural, then
\[
\frac{q_a(X)}{q_b(X)}=\frac{(\log X)^b}{(\log X)^a}\longrightarrow0.
\]
The formal theorem uses Mathlib's limit for a quotient of distinct natural powers, composed with \(\log X\to+\infty\), and retains the positivity needed when multiplying inequalities.

Suppose \(|F-G|\le K|J|\) uniformly after a common threshold, \(K\ge0\), \(w\) is eventually nonnegative, and \(J=o_{\rm unif}(w)\). To prove \(F-G=o_{\rm unif}(w)\), use the \(J\) estimate with \(\varepsilon/(K+1)\). This proves uniformSmall_of_domination. The scales \(q_b\) are eventually positive, so it gives, in particular,
\[
|F-G|\le Kq_a,\ a>b\quad\Longrightarrow\quad F-G=o_{\rm unif}(q_b).
\]
The triangle inequality then proves
\[
F-G=o_{\rm unif}(w)
\quad\Longrightarrow\quad
\bigl(F=O_{\rm unif}(w)\ \Longleftrightarrow\ G=O_{\rm unif}(w)\bigr).
\]
For example, a bound with constant \(K_F\) on \(F\) transfers with constant \(K_F+1\) by using the little-o estimate at \(\varepsilon=1\). Intersecting the two eventual sets preserves a common threshold.

Given the independently established finite collision inequality
\[
|H_{44}(X,p)-\mathcal R(X,p)|\le K_{\rm coll}\mathcal C(X,M,D),
\]
collision_difference_uniformSmall proves its uniform little-o consequence at every natural logarithmic scale. If \(H_{44}\ge0\), remainder_eventually_lower also proves
\[
\forall\varepsilon>0,\qquad
\text{eventually }X,\ \forall p\text{ admissible},\qquad
\boxed{\mathcal R(X,p)\ge-\varepsilon q_a(X).}
\]
This controls the negative part of the signed remainder. It gives no positive upper estimate.

## 5. Actual matrix and growing-row consumers

Let \(H(X,p)\) be an actual real \(5\times5\) PSD matrix after a common threshold. Assume independent, uniform coarse estimates
\[
H_{44}\le C_1X^2L^{11},\qquad
\operatorname{tr}A\le C_2X^2L^{21},\qquad C_1,C_2\ge0,
\]
where \(A\) is its leading \(4\times4\) principal block. Define exactly
\[
\lambda(X)=X^2L^{60},\qquad
\Delta(X,p)=\frac{\det(H(X,p)+\lambda(X)P_4)}{\lambda(X)^4},
\quad P_4=\operatorname{diag}(1,1,1,1,0).
\]
The imported [RegularizedGramEnergy](../../LinearAndMultilinearAlgebraMatrixTheory/RegularizedGramEnergy.md) proves the actual determinant comparison, including singular matrices. The current module additionally proves that the fixed constant \(C_2\) is eventually at most \(L^{39}\), because \(L^{39}\to+\infty\). Its explicit finite budget therefore applies:
\[
0\le\Delta-H_{44}\le15C_1C_2q_{28}(X)=o(q_{10}(X)).
\]
Thus matrix_regularization_uniformSmall derives a uniform small error from the weaker coarse estimates; it does not assume the target \(H_{44}=O(q_{10})\).

With the collision inequality above and the independently supplied radius-restoration estimate
\[
|E(X,p)-H_{44}(X,p)|\le K_{\rm rad}q_{22}(X),\qquad K_{\rm rad}\ge0,
\]
arithmetic_uniform_bound_equivalences proves
\[
\begin{aligned}
\mathcal R=O_{\rm unif}(q_{10})
&\Longleftrightarrow H_{44}=O_{\rm unif}(q_{10})\\
&\Longleftrightarrow\Delta=O_{\rm unif}(q_{10})\\
&\Longleftrightarrow\det(H+\lambda P_4)=O_{\rm unif}(\lambda^4q_{10})\\
&\Longleftrightarrow E=O_{\rm unif}(q_{10}).
\end{aligned}
\]
UniformBound uses absolute values. For the PSD energy and regularized determinant these agree with the usual nonnegative upper-bound statements.

The Gram consumers use a genuinely variable finite row type \(\iota(X,p)\), with a Fintype instance for each \(X,p\). Thus the original growing finite set of row labels can be supplied directly. Given real samples
\(Y(X,p):\operatorname{Matrix}(\iota(X,p))(\operatorname{Fin}5)\mathbb R\),
the actual imported Gram construction and every normalized state are retained. The exact identity from [FourthDifferenceGram](../../LinearAndMultilinearAlgebraMatrixTheory/FourthDifferenceGram.md) gives
\[
c^TKc=h^8H_{44},\qquad c=(1,-4,6,-4,1)^T.
\]
The whole coefficient matrix remains in this quadratic form.

The uniform scaling theorem allows any eventually positive factor, even one growing without bound or tending to zero. Multiplying both the family and its scale preserves the same bound constant. In this application the exact scales are
\[
h^8q_{10}=q_{266},\qquad
\lambda^4q_{10}=X^{10}L^{230}.
\]
Both identities are formalized, as are the corresponding Gram and determinant uniform-bound equivalences. The factor \(h^8\) is not discarded.

## 6. What remains arithmetic

The finite collision premise is intended to come from the literal port remainder and its ordered-pair partition. The neighboring [ShiftTwoCofactorCollisions](ShiftTwoCofactorCollisions.md) construction bounds it by
\[
(M+D)B^2(A^2S_1+A_0^2|I^+|)
+2MB^2(A^2S_2+A_0^2|I^+|).
\]
To obtain this module's logarithmic collision input, one must still supply common bounds \(B,A\ll L\), \(A_0\ll L^2\), \(|I^+|\ll X\), \(S_1\ll XL^3\) and \(S_2\ll XL^7\), or an independently proved replacement. The neighboring energy_sub_remainder_le_logarithmic_budget packages that finite substitution with explicit constant \(4C_{\rm fin}^5\) when all six bounds use the common nonnegative \(C_{\rm fin}\), the rows are odd and satisfy \(m\ge M>0\), and \(X\ge0,L\ge1\). The moment and coefficient bounds remain premises. This module neither imports nor certifies those divisor-moment estimates.

If the canonical cutoff is determined by \(X\) rather than stored in the block's \(D\) coordinate, source_collision_eventually_small can be used directly. No equality between a bookkeeping coordinate and the actual natural source cutoff is inferred.

The coarse matrix bounds and the finite radius error likewise remain explicit suppliers. The original \(\beta_V\), radial window, progression mask, coefficient centering and Möbius factors must be preserved when constructing the families \(H,\mathcal R,E\) to which these results are applied.

An elementary hostile check shows why the transfer theorems cannot prove cancellation alone. At the level of the stated matrix hypotheses, take \(H=\operatorname{diag}(0,0,0,0,X^2)\) and \(\mathcal R=E=X^2\). The collision and radius errors are zero; the coarse bounds hold with \(C_1=1,C_2=0\) for \(L\ge1\); and \(\Delta=X^2\). Yet \(X^2\) is not \(O(X^2/L^{10})\), since \(L^{10}\to+\infty\). The eventually admissible balanced block prevents this comparison from relying on an empty parameter domain. This is an analytical countermodel to deriving the target from the error premises alone, not a counterexample to the actual arithmetic remainder, and it is not an additional Lean counterexample declaration.

The missing positive upper bound for the actual signed \(\mathcal R\) is therefore still necessary. No twin-prime conclusion follows from the present module.

## 7. Declaration correspondence and primary sources

All local names below have the namespace displayed at the beginning.

| Declarations | Mathematical role |
| --- | --- |
| Block; Admissible; logScale; UniformBound; UniformSmall; collision | Explicit parameter domain, target scale, common-threshold quantifiers and collision expression. |
| eventually_large_log; logScale_pos; eventually_log_pow_le | Actual positivity thresholds and the log-versus-power supplier. |
| collision_nonneg; collision_majorant; collision_eventually_small; collision_uniformSmall | Nonnegative collision budget, common majorant and uniform natural-log-power negligibility. |
| collision_eventually_small_real; collision_uniformSmall_real | Extension to every fixed real logarithmic exponent. |
| UniformSmall.uniformBound; uniformSmall_of_domination; uniformBound_iff_of_uniformSmall_sub | Uniform small-error calculus and the bidirectional Big-O transfer. |
| uniformBound_congr; uniformBound_scale_congr; uniformBound_mul_iff; uniformBound_div_iff | Eventual equality and exact positive scaling, with common constants. |
| logScale_eventually_small; logScale_uniformSmall; uniformSmall_of_logScale_bound | Separation of logarithmic scales and finite-budget conversion. |
| collision_difference_uniformSmall; remainder_eventually_lower | Consequences of an independent finite collision inequality; only the negative remainder part is bounded. |
| radialMesh; radiusBase; sourceRadius; sourceCutoff; sourceNatCutoff | Literal mesh, log-log expression, natural ceiling, real widened cutoff and natural floor. |
| radiusBase_nonneg; sourceCutoff_nonneg; radialMesh_pos; radialMesh_le_one | Positivity and the elementary mesh upper bound. |
| radiusBase_eventually_le; sourceCutoff_eventually_le; sourceNatCutoff_eventually_le; source_collision_eventually_small | Proved growth of the actual rounded source and its direct collision substitution. |
| regularizer; normalizedDet; regularizer_pos; trace_threshold_eventually | The actual determinant normalization and the proved eventual trace threshold. |
| matrix_regularization_uniformSmall; normalizedDet_uniformBound_iff; arithmetic_uniform_bound_equivalences | Actual PSD matrix error and the complete conditional uniform transfer. |
| mesh_scaled_target; determinant_scaled_target | Exact target exponents 266 and \(X^{10}L^{230}\). |
| gram_quadratic_uniformBound_iff; gram_quadratic_logarithmic_iff | Full Gram identities with dependent, growing finite row supports. |
| balancedBlock; balancedBlock_eventually_admissible | A concrete eventual witness that the parameter domain is nonempty. |

The one private helper, complementary_powers, proves \(X X^{9/10}X^{1/10}=X^2\) for \(X>0\).

Primary Mathlib infrastructure is pinned to revision d13f23b723b8a846827a245b89c10fc7d3f11612:

- Mathlib contributors, [power asymptotics](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Pow/Asymptotics.lean), blob 66fb2601c9d7d572f3950b54fbf9616034ffff6e: isLittleO_log_rpow_rpow_atTop and tendsto_rpow_atTop. These supply genuine limits used to choose uniform thresholds.
- Mathlib contributors, [logarithm](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Log/Basic.lean), blob 0ed3c957d0d1f37094a8da10e42e6d2c2807e7be: Real.isLittleO_pow_log_id_atTop, Real.tendsto_log_atTop and positivity.
- Mathlib contributors, [specific asymptotics](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Asymptotics/SpecificAsymptotics.lean), blob 35691fb6b0cfc497a73e0fc1594d745b32029b7c: tendsto_pow_div_pow_atTop_zero.
- Mathlib contributors, [natural floor and ceiling](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Floor/Semiring.lean), blob 871c8ed11d3cd4edd89b375ef073edbab566229a: Nat.le_ceil, Nat.ceil_lt_add_one and Nat.floor_le.
- Mathlib contributors, [power growth on ordered filters](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Order/Filter/AtTopBot/Ring.lean), blob f1671161924faf7062e3fa6d420d8d0dbde186d3: the positive natural-power limit used for the trace threshold.
- grwtsk contributors, [RegularizedGramEnergy.lean](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/LinearAndMultilinearAlgebraMatrixTheory/RegularizedGramEnergy.lean), blob b5558002025950f36c605df3666e0d627e427bf1: the exact finite PSD determinant comparison and logarithmic_error_budget.
- grwtsk contributors, [FourthDifferenceGram.lean](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/LinearAndMultilinearAlgebraMatrixTheory/FourthDifferenceGram.lean), blob 3e94584e25fc32726c0796dc2c1ee5d623135466: fourth_energy_identity_mul and the actual Gram definitions.

These are local consequences for the supplied arithmetic consumer using existing primary theorems. Compilation does not establish novelty, and this is not a formalization of a new multiplicative-correlation theorem.

## 8. Exact-source evidence

- Lean source: 40 theorem declarations, comprising 39 public theorems and one private helper; 12 definitions and two structures.
- Source SHA-256: 901f1abc540e46b261d00839e77b9a08e6499f8e94167da39efef95154d0541a.
- Source Git blob: f31aaa989666eaaa7ab18730e03ac1ba314df4f8.
- Direct elaboration/typechecking with Lean 4.34.1 and warnings promoted to errors: PASS, exit zero, no diagnostics.
- Both imported repository modules were recompiled unchanged in the isolated build and passed the same strict check.
- Separate-agent mathematical review of this exact Lean source and companion: PASS. The review checked the common-threshold quantifiers, actual ceiling/floor, dependent row sets, logarithmic exponents, nonvacuity witness and remaining finite hypotheses. It shares the inspected sources and upstream dependencies; no independent human review or distinct proof verifier is claimed.
- Fresh separate-process replay using the same Lean kernel: PASS in the completed aggregate check below.
- Transitive named-declaration axiom audit: PASS in the completed aggregate check below.
- No sorry, custom axiom, native decision extension, changed upstream definition or assumed positive signed-remainder bound is introduced.

The pinned upstream cache was reused; repository-wide verification and a rebuild of the full upstream dependency tree are not claimed. Publication and any subsequent aggregate verification must be recorded separately at their exact source identities.

## Completed aggregate verification at the frozen sources

This module participated in the five-module continuation checked as `RadialArithmeticAsymptoticsCheck`. Every new Lean source was frozen before the aggregate check; its digest is recorded above. Strict compilation of all five new modules and the aggregate passed with Lean 4.34.1 and warnings promoted to errors.

The transitive axiom audit reported all 146 expected public theorems, with none missing and no axioms beyond `propext`, `Classical.choice`, and `Quot.sound`. The private asymptotic helper is reached through the public theorems that use it.

Fresh replay with `leanchecker --fresh --verbose RadialArithmeticAsymptoticsCheck` passed, exit code 0, in 524.7025059919979 seconds. The bound import closure contains 4,846 modules and 19,348 recorded compiled objects, totaling 3,957,027,616 bytes. Source and compiled-input hashes were unchanged before and after the check. The checker binary SHA-256 is `ccef1bfe9bfeecea65137d94a69033c1a89f360711f50fa3178e7ba3e696fcbe`; its output SHA-256 is `668bc5a3f599a2200c86b59bca4389bf4387e7d8d96f34d1a86889e40bf15cfa`. The axiom-audit output SHA-256 is `dd79d1d9319a16cb7948ef4f6632c8791b0af711014fe0dce9e7f98bb6f28a44`.

This is a fresh process using the same Lean kernel, not a distinct kernel implementation. The pinned upstream compilation cache was reused; a complete rebuild of upstream sources, repository-wide verification, independent external human review, and verification by a different kernel implementation remain NOT_RUN. Unrelated repository candidates are outside this check. The historical incomplete full-closure replay of the requested commit is not relabeled by this successful, separately scoped continuation.

The completed checks establish the displayed formal statements with their exact hypotheses. They do not discharge the stated elementary source suppliers automatically, complete unformalized analytical source identifications, or prove the remaining positive upper bound for the arithmetic remainder.
