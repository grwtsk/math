# Exact shift-two cofactor ports and their affine determinant

Local authorship: grwtsk contributors.

## Literal source and mathematical consumer

This source formalizes the port and affine-form steps of the conversation's supplied reduction at the literal shift two. The maintained Lean file is `GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorPorts.lean`. All declarations below have namespace prefix `GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoCofactorPorts`.

The supplied reduction uses an original finite pair mask `I`, including every progression, parity restriction and cutoff, and actual weights

\[
b_{m,n}=\beta_V(n)w_X(mn),\qquad
a_h(d)=q_h(d)-W_h\mathbf1_{d=1}.
\]

Its fourth normalized difference is represented by a signed divisor sum and then by ports satisfying

\[
du=mn+2,\quad 1\le d\le D,\quad
d\text{ squarefree},\quad (d,u)=1,
\]

with all four natural-number labels odd on the actual odd pair mask. The intended consumer is the exact row identity

\[
Z_{m,4}=\sum_{(n,d,u)\in\mathcal P_m} b_{m,n}a_h(d)\mu(u),
\]

and, after keeping distinct `n` and distinct cofactor labels, the surviving affine pairs in the signed remainder. The module proves the arithmetic reassembly for arbitrary supplied real `b` and `a`. It does not assert that a separately defined `Z`, quintic response, or matrix has already been identified with that divisor source.

The same reassembly accepts each supplied sample coefficient

\[
\kappa_j(d)=\frac{(t_j-\log d)_+^5}{120}
-W_5(t_j)\mathbf1_{d=1}.
\]

Thus all five original coefficient states can use the same exact port set, with their coefficients left unchanged. Linearity can then be applied to their normalized differences. This source does not replace a full covariance matrix by a smaller matrix or by an unsigned geometric surrogate.

No estimate for the remaining signed distinct-fiber remainder `𝓡`, Equation (38), the integrated covariance bound D17, or twin primes is proved here. Nonzero affine determinant is a proved structural input to the unresolved arithmetic estimate, not that estimate itself.

## Exact Möbius identity and support

For all natural `d,u`, the source proves

\[
\boxed{
\mu(du)\mu(d)=\mu(d)^2\mu(u)\mathbf1_{(d,u)=1}.
}
\]

If `d,u` are coprime, this is the actual multiplicativity theorem for the Möbius function, followed by rearranging the product. If they are not coprime, `du` cannot be squarefree: squarefreeness of a natural-number product forces its factors to be coprime. Therefore `μ(du)=0`, and both sides vanish. No independent sign variables replace the arithmetic function.

Using `μ(d)²=1` on squarefree `d` and `μ(d)=0` otherwise gives the exact filtered form

\[
\mu(du)\mu(d)=
\begin{cases}
\mu(u),&d\text{ squarefree and }(d,u)=1,\\
0,&\text{otherwise}.
\end{cases}
\]

The positivity condition `d≥1` is imposed in the actual cutoff support. The complete shifted argument `mn+2` is always positive, so the cofactor used here has no zero-divisor convention issue.

For an arbitrary finite pair mask `I` and a natural cutoff `D`, the source constructs

\[
\mathcal D(I,D)=\{(m,n,d):(m,n)\in I,\ 1\le d\le D,\ d\mid mn+2\}.
\]

The analytic cutoff `R exp(2h)` is real. To apply this source to that positive cutoff, instantiate its natural `D` as `⌊R exp(2h)⌋₊`. For a natural divisor `d` and a nonnegative real cutoff, the floor comparison makes `d≤R exp(2h)` equivalent to `d≤⌊R exp(2h)⌋₊`, so the divisor support is unchanged.

It appends the unique natural cofactor `u=(mn+2)/d` after filtering for squarefree `d` and `(d,u)=1`. Since the port retains all three original labels, the append operation is injective. There is neither loss of multiplicity nor identification of distinct original pairs during this step. Exact divisibility proves `d((mn+2)/d)=mn+2` before the Möbius identity is used.

The resulting finite-sum theorem is

\[
\boxed{
\sum_{(m,n,d)\in\mathcal D(I,D)}
b_{m,n}a(d)\mu(mn+2)\mu(d)
=\sum_{(m,n,d,u)\in\mathcal P(I,D)}
b_{m,n}a(d)\mu(u).
}
\]

`I`, `b`, and `a` are arbitrary in this theorem. Consequently the original progression mask, radial window and arithmetic factor `βV` can be supplied intact. Restricting `I` to one row gives the row identity. No window is sampled, differentiated, discarded or replaced in this file.

For `D≥1`, each original pair has an actual `d=1` port and its cofactor is exactly `mn+2`. This retains the entire centering coefficient placed at divisor one. In particular a term supported at `d=1` is not lost when squarefreeness or coprimality is imposed.

## Active support must precede unweighted counting

The original mask can contain pairs whose supplied weight is zero. The formal definition

\[
I^+=\{(m,n)\in I:b_{m,n}\ne0\}
\]

and theorem `weighted_pair_sum_active` prove, for every supplied real `F`,

\[
\sum_{(m,n)\in I}b_{m,n}F(m,n)
=\sum_{(m,n)\in I^+}b_{m,n}F(m,n).
\]

This is an exact support reduction. The following additional conclusions require the actual window-support property: unweighted sums over represented products `mn≤X`, and the inequality `m|n₁−n₂|≤H_X` for two nonzero window factors in one row. They do not follow from mere membership in an original mask that may also contain zero-weight pairs outside the radial interval. The present module supplies the exact pruning identity, not the analytic divisor-moment or radial-interval bounds.

## Coprimality and oddness of actual ports

If `m` is odd, then `gcd(m,2)=1`. Since adding a multiple of `m` leaves coprimality unchanged,

\[
(m,mn+2)=1.
\]

Every divisor of `mn+2`, including `u`, is therefore coprime to `m`. This proves the actual needed identity `(m,u)=1`; no squarefreeness premise is required. Interchanging the original factors gives `(n,d)=1` when `n` is odd.

If both `m,n` are odd, `mn+2` is odd. The relation `du=mn+2` then forces both `d` and `u` to be odd. Thus an odd original pair mask produces exactly the odd arithmetic labels required for the matrix construction. The code retains the distinction between these automatically proved cross-coprimalities and the separate retained condition `(d,u)=1` needed by the Möbius sign transfer.

## Integral determinant-one matrix and the actual solution orbit

For odd integer labels satisfying `du=mn+2`, define

\[
\gamma(m,n,d,u)=
\begin{pmatrix}
m&(m-d)/2\\
u&(u-n)/2
\end{pmatrix}.
\]

Odd differences are divisible by two, so both halves are exact integers even when the differences are negative. The source uses integer division only after establishing that divisibility. Direct expansion gives

\[
\boxed{\det\gamma
=\frac{m(u-n)-u(m-d)}2
=\frac{du-mn}2=1.}
\]

`natural_portMatrix_det_one` casts actual natural ports to this integer theorem. The matrix therefore lies in `SL₂(ℤ)` in the usual mathematical sense; the formal object in this module is the integer matrix together with its proved determinant equation, rather than a separate bundled group element.

The source also defines

\[
U_t=\begin{pmatrix}1&t\\0&1\end{pmatrix}
\]

and proves its determinant is one and the exact action

\[
\boxed{
\gamma(m,n+2ut,d+2mt,u)=\gamma(m,n,d,u)U_{-t}.
}
\]

Equivalently, right multiplication by `U_t` sends `d` to `d−2mt` and `n` to `n−2ut`, as in the supplied reduction.

For completeness, the source classifies **all odd integral solutions with the same coprime first column**. Suppose

\[
du=mn+2,\qquad d'u=mn'+2,\qquad (m,u)=1,
\]

and `m,d,d′` are odd. Subtraction gives

\[
u(d'-d)=m(n'-n).
\]

Coprimality implies `m|(d′−d)`. Write `d′−d=mk`. Because `d′−d` is even and `m` is odd, `k` is even: `k=2t`. The original equations then give `n′−n=2ut`, after cancellation of the nonzero odd integer `m`. Therefore

\[
(d',n')=(d+2mt,n+2ut)
\]

for an integer `t`, and the displayed unipotent action applies.

This classification concerns the underlying integer solution orbit. The actual fiber remains its subset satisfying positivity, `d≤D`, the original pair mask, squarefreeness, coprimality and nonzero weights. No claim is made that every integer `t` is admissible.

The formal `same_cofactor_unique_of_row_gt_cutoff` proves the useful large-row consequence: if two actual natural solutions share `(m,u)`, both divisors satisfy `d,d′≤D`, and `m>D`, then `d=d′` and `n=n′`. Indeed the possible nonzero divisor differences have magnitude at least `2m`, while two natural numbers bounded by `D<m` have a smaller difference. The more general quantitative fiber-count bound `1+D/(2m)` is not separately formalized in this file; its arithmetic-progression input is the proved orbit theorem.

## Affine pair: explicit integrality and exact determinant

The generic undivided theorem begins with integer data and **explicit** equations

\[
d_i\alpha_i=n_i\ell,\qquad d_i b_i=n_i m_0+2
\quad(i=1,2).
\]

No division, CRT existence, parity, or coefficient bound is hidden in these premises. Expanding the cross product gives

\[
\begin{aligned}
d_1d_2(\alpha_1b_2-\alpha_2b_1)
&=(d_1\alpha_1)(d_2b_2)-(d_2\alpha_2)(d_1b_1)\\
&=(n_1\ell)(n_2m_0+2)-(n_2\ell)(n_1m_0+2)\\
&=2\ell(n_1-n_2).
\end{aligned}
\]

If `ℓg=d₁d₂` and `ℓ≠0`, cancellation of the nonzero period proves

\[
\boxed{g(\alpha_1b_2-\alpha_2b_1)=2(n_1-n_2).}
\]

For two **actual base-row ports**

\[
d_1u_1=m_0n_1+2,\qquad d_2u_2=m_0n_2+2,
\]

the source sets

\[
g=\gcd(d_1,d_2),\quad \ell=\operatorname{lcm}(d_1,d_2),
\quad \alpha_i=n_i(\ell/d_i),\quad b_i=u_i.
\]

Each divisor is nonzero, because its product equals a natural number at least two. Thus the actual lcm is nonzero. The lcm divisibility theorems prove `d_iα_i=n_iℓ`; the actual port equations prove the intercept equations. The natural gcd/lcm product theorem gives `ℓg=d₁d₂`.

Accordingly `cofactor_pair_affine_det_eq_div` proves the exact requested formula

\[
\boxed{
\alpha_1b_2-\alpha_2b_1
=\frac{2(n_1-n_2)}{\gcd(d_1,d_2)}.
}
\]

The quotient in the formal conclusion is integer division with an already proved exact numerator identity. It does not discard a remainder. The representation `n_i(ℓ/d_i)` equals `n_iℓ/d_i` because `d_i|ℓ`; similarly `b_i=u_i=(n_i m₀+2)/d_i` by the base-row port equation.

The accompanying `affine_cofactor_relation` proves that, for every integer `k`,

\[
d_i(\alpha_i k+b_i)=(m_0+\ell k)n_i+2.
\]

This is an integer algebraic identity. When it is used to parameterize a Möbius sum, the actual progression, parity, positivity, row range, radial window and cofactor exclusions must still restrict `k`. The source does not evaluate the natural-number Möbius function on an unverified negative integer argument.

The base-row equations are supplied inputs. A theorem producing a compatible common CRT residue from other assumptions is **not** proved here. In particular the code does not silently assume a CRT residue exists whenever arbitrary labels are supplied.

### Nondegeneracy and the divisor four

If `n₁≠n₂`, the normalized determinant identity immediately gives

\[
\alpha_1b_2-\alpha_2b_1\ne0.
\]

If `n₁,n₂,g` are odd, then `n₁−n₂` is even, so the right-hand side `2(n₁−n₂)` is divisible by four. Also `g` is coprime to four. Hence four divides the determinant itself. In the concrete port theorem, odd `d₁` makes its divisor `gcd(d₁,d₂)` odd. Combining nonzero determinant with divisibility gives

\[
\boxed{4\le|\alpha_1b_2-\alpha_2b_1|.}
\]

No upper bound involving the radial width is asserted without the active support conditions described above.

## Hostile check and the unresolved return to cancellation

A nonzero determinant, even one of minimal allowed magnitude, does not force cancellation in a single finite affine fiber. For example, take

\[
m_0=3,\quad n_1=3,\quad n_2=5,\quad d_1=d_2=1,
\quad u_1=11,\quad u_2=17.
\]

Both port equations hold. The affine forms are `3k+11` and `5k+17`; their determinant is `−4`. At the singleton parameter set `{0}`, the Möbius phase product is `μ(11)μ(17)=1`, because 11 and 17 are prime. Thus the singleton phase sum has magnitude one despite nonproportional forms and all the stated port algebra. This is an elementary analytic benchmark, not an additional Lean declaration, and it does not refute an asymptotic aggregate estimate in the large dyadic ranges.

The consumer must still prove cancellation after summing the actual coefficients and windows over the surviving coupled family. In particular it must retain `b`, `a`, coprimality with `d_i`, the distinct-cofactor condition, the real interval mask, and growing affine coefficients. None of those signed estimates follows from the determinant-one representation or from the fact that the affine determinant is nonzero. The source preserves the arithmetic interface on which such an estimate would have to operate.

## Declaration correspondence

| Declaration | Exact role and primary argument |
| --- | --- |
| `moebius_mul_mul_eq_indicator` | Multiplicativity on coprime factors; nonsquarefree product otherwise. |
| `moebius_mul_mul_eq_filtered` | Replace the square of the actual Möbius value by the squarefree indicator. |
| `port_moebius_identity` | Substitute the literal port equation into that filtered identity. |
| `port_coprime_m_u` | Odd `m` is coprime to 2, hence to `mn+2` and its divisor `u`. |
| `port_coprime_n_d` | The same argument for `n` and its opposing divisor `d`. |
| `port_factors_odd` | The product `du=mn+2` is odd when the original pair is odd. |
| `DivisorLabel` | Original pair plus divisor, with all labels retained. |
| `PortLabel` | Append the unique natural cofactor. |
| `activePairMask` | Exact original pair mask restricted to nonzero supplied weight. |
| `weighted_pair_sum_active` | Zero-weight deletion identity for any additional real integrand. |
| `divisorLabels` | Actual positive divisor cutoff intersected with the original finite mask. |
| `cofactor` | Natural quotient of the positive shifted argument by its divisor. |
| `admissibleLabels` | Exact squarefree and coprimality conditions of the surviving Möbius term. |
| `ports` | Injective append operation on those admissible labels. |
| `divisorLabel_relation` | Cancel exact natural divisibility before using the quotient. |
| `mem_ports_properties` | Recover the original mask, positive cutoff, relation, squarefreeness and coprimality. |
| `mem_ports_odd` | Transfer an odd original mask to all four actual port labels. |
| `sum_ports_eq` | Finite reindexing by an injective map, retaining arbitrary supplied port weights. |
| `signed_port_reassembly` | Exact actual Möbius identity and finite reindexing with unchanged `I,b,a`. |
| `cofactor_one` | The divisor-one cofactor is the full shifted argument. |
| `one_port_mem` | The divisor-one centering port is present when `D≥1`. |
| `portMatrix` | Integer matrix with exact half-differences on odd inputs. |
| `portMatrix_det_one` | Exact halves and the literal shift-two equation give determinant one. |
| `natural_portMatrix_det_one` | Cast the actual natural ports to the integer matrix theorem. |
| `upperUnipotent` | Explicit upper unipotent matrix. |
| `upperUnipotent_det` | Direct determinant computation. |
| `portMatrix_unipotent_action` | Compute right multiplication, retaining the correct sign of the orbit parameter. |
| `same_cofactor_odd_orbit` | Coprime cancellation and parity classify all same-column odd integral solutions. |
| `same_cofactor_unique_of_row_gt_cutoff` | The orbit spacing prevents two bounded positive divisors when `m>D`. |
| `affineDet` | Full slope/intercept cross product, with no omitted matrix entry. |
| `affine_det_undivided` | Explicit integrality equations and polynomial expansion. |
| `affine_det_gcd_identity` | Cancel a supplied nonzero common period after its product relation is proved. |
| `affine_det_eq_div` | Exact integer division from the proved numerator identity. |
| `affine_det_ne_zero` | Distinct original `n` labels imply a nonzero determinant. |
| `four_dvd_affine_det` | Odd difference parity and coprimality of odd `g` with four. |
| `cofactorSlope` | Actual natural lcm quotient cast to the integers. |
| `cofactorSlope_mul` | Exact slope divisibility, without integer truncation. |
| `affine_cofactor_relation` | Substitute the affine cofactor along the actual arithmetic progression. |
| `cofactor_pair_affine_det` | Specialize to actual natural base ports and their actual gcd/lcm. |
| `cofactor_pair_affine_det_eq_div` | The concrete requested determinant formula with exact integer division. |
| `cofactor_pair_affine_det_ne_zero` | Concrete nondegeneracy for distinct original `n` labels. |
| `cofactor_pair_affine_det_four_dvd` | Concrete divisibility by four on the odd port family. |
| `cofactor_pair_affine_det_abs_ge_four` | Combine that divisibility with the concrete nonzero result. |

## Upstream sources, pins and comparison

- Inspected repository baseline: `15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`; refreshed publication base: `7cbe136591a0d703f260800a0816bcefba852fd2`. The subject paths and applicable instructions were checked at the refreshed tree, and imported dependencies were unchanged.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Mathlib contributors, [Möbius function](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/ArithmeticFunction/Moebius.lean): `isMultiplicative_moebius`, `moebius_eq_zero_of_not_squarefree`, and `moebius_sq_eq_one_of_squarefree`.
- Mathlib contributors, [natural squarefree arithmetic](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Nat/Squarefree.lean): `Nat.coprime_of_squarefree_mul`.
- Mathlib contributors, [gcd and coprimality](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Nat/GCD/Basic.lean), together with Lean's natural gcd/lcm product and divisibility theorems.
- Mathlib contributors, [coprime cancellation and integer casts](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/RingTheory/Coprime/Lemmas.lean) and [coprime products](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/RingTheory/Coprime/Basic.lean): `Nat.Coprime.isCoprime`, `IsCoprime.dvd_of_dvd_mul_left`, and `IsCoprime.pow_left`.
- Mathlib contributors, [ring parity](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Ring/Parity.lean) and [integer parity](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Ring/Int/Parity.lean): odd products, even differences, and exact divisibility by two.
- Mathlib contributors, [matrix determinants](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/Determinant/Basic.lean): `Matrix.det_fin_two` and the usual integer matrix definitions.
- Mathlib contributors, [finite sum reindexing](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/BigOperators/Group/Finset/Basic.lean): `Finset.sum_image` and `Finset.sum_filter`.

These are local derivations for the supplied arithmetic consumer using standard upstream theorems. No new research-paper theorem is attributed, no novelty is inferred from compilation, and no contemporary Möbius-correlation theorem is imported as if it already supplied growing-coefficient uniformity.

## Exact-source evidence

- Lean source SHA-256: `24fd606ac5c4e6766d1b9cadd4887f49cae8d0a4fb0d4fb5e60dd0ba471f7b77`.
- Direct Lean elaboration/typechecking with `-DwarningAsError=true`: **PASS**, 4.125 seconds.
- Produced `.olean` SHA-256: `bb92af9430d621dad017f9c167bc2855f67c91b85508777d99e49719df074d4a`.
- Fresh imported-environment replay: **PASS**, exit 0, for `leanchecker --fresh --verbose CofactorEquation38Check`, in 497.070919303 seconds.
- Transitive named-declaration axiom audit: **PASS** for all 51 public theorems in the three-module integration batch, including the 32 public theorems in this source. Only `propext`, `Classical.choice` and `Quot.sound` were reported; no theorem was missing and no additional axiom was reported.
- Separate-agent mathematical review: **PASS** for exact sign transfer, retained masks and centering, matrix/orbit action, gcd/lcm specialization and the nonzero multiple-of-four determinant. The primary proof and singleton hostile check above are authored analytical arguments; the separate review is not an independently derived second proof.
- No `sorry`, `admit`, new axioms, `native_decide`, altered upstream definitions, or assumed signed-remainder estimate occurs in the source.

The integration batch comprised this source, `FourthDifferenceGram` and `RegularizedGramEnergy`, each of which also passed strict compilation at its exact frozen bytes. Its actual import closure contained 4,822 modules, 19,276 object files and 3,938,232,464 bytes. Recorded source and imported-object hashes were unchanged across the fresh replay. The audit log SHA-256 is `abb436dc29d0e4395a44e73a1d83309273fed066830d712559429be8af741991`; the fresh-replay log SHA-256 is `22b3c73b071aab9ee2b1087d30e230cc0e8f5fd258c4ebbc4696dfd5c9a224ba`.

Direct compilation and replay reused the pinned upstream cache. A source rebuild of that cache, external human review and repository-wide build/audit are **NOT_RUN**. The fresh process uses the same Lean kernel, not an independent checker implementation. Source publication, direct elaboration, fresh kernel replay, axiom audit and mathematical review remain distinct evidence categories. Operational command records, logs and compiled objects are not maintained mathematical source. Publication and readback are recorded in [grwtsk/math issue #1874](https://github.com/grwtsk/math/issues/1874).
