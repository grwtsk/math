# Signed radial decomposition with uniform total approximation error

Local authorship: grwtsk contributors.

## Source, consumer, and evidence scope

This module continues the conversation's request for a radial decomposition that retains the actual shifted Möbius weight, the required arithmetic progression, both truncated Mangoldt factors, and the radial window. Its mathematical consumer is the approximation step before a claimed signed cancellation estimate: it separates a rigorously controlled sampling error from the signed fiber sum that still needs arithmetic analysis.

The canonical source is `GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftedMobiusRadialDecomposition.lean`. All public declarations below have namespace prefix `GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftedMobiusRadialDecomposition`.

The generic finite-sum and covariance statements are local consequences of finite regrouping, the triangle inequality, the real floor inequalities, and Cauchy–Schwarz. They are not attributed to a new research paper, a new proof of a classical inequality, or a previously proved arithmetic cancellation theorem. The concrete arithmetic specialization uses Mathlib's actual von Mangoldt and Möbius functions.

The source does **not** claim Equation (38), D17, a uniform arithmetic determinant estimate, a shifted Möbius cancellation estimate, or the twin-prime conjecture. The subsequently supplied reduction identifies Equation (38) precisely as

\[
H_{44}=h^{-8}c^{\mathsf T}Kc\ll X^2/(\log X)^{10},
\qquad c=(1,-4,6,-4,1),\quad h=(\log X)^{-32}.
\]

Its remaining signed estimate concerns the distinct-`n`, distinct-cofactor remainder

\[
\mathcal R=M\sum_m
\sum_{\substack{(n_i,d_i,u_i)\in\mathcal P_m\ (i=1,2)\\n_1\ne n_2,\ u_1\ne u_2}}
b_{m,n_1}b_{m,n_2}a_h(d_1)a_h(d_2)\mu(u_1)\mu(u_2),
\qquad |\mathcal R|\ll X^2/(\log X)^{10}.
\]

Here the actual ports retain `dᵢuᵢ=mnᵢ+2` and the original arithmetic restrictions; their exact source construction is developed in [ShiftTwoCofactorPorts.md](ShiftTwoCofactorPorts.md). This module's finite grid samples an arbitrary supplied window `W(ρ(n))`. Its mesh `δ` and its approximation error are independent of the quintic radius parameter, the four normalized radius differences with step `h`, and the radius-restoration errors in that reduction. No theorem here identifies the grid error with those errors or supplies cancellation of `𝓡`. The finite covariance bound below retains its actual centered-energy right-hand side and does not establish the numbered D17 estimate.

## Exact arithmetic objects

For natural cutoffs `R,m`, the module defines

\[
\Lambda_R(m)=\sum_{1\le d\le R}\mathbf 1_{d\mid m}\,\mu(d)
\log\frac{R}{d},\qquad
T(R)=\sum_{1\le d\le R}\log\frac{R}{d}.
\]

Here `μ` is `ArithmeticFunction.moebius : ArithmeticFunction ℤ`; its values are cast to the reals. `Λ` is `ArithmeticFunction.vonMangoldt : ArithmeticFunction ℝ`. The cutoff `R=0` is an empty sum. At the argument `m=0`, the displayed divisor-predicate convention includes every positive `d≤R`, because every positive integer divides zero. This is an explicit extension of the formula, not an assertion that all literature conventions agree at zero. An application whose truncation is defined only for positive arguments must establish `ℓ₁(n),ℓ₂(n)≥1` on its support. A definition based on `Nat.divisors 0=∅` must not be substituted at zero without a comparison theorem.

The support and weight are

\[
\begin{aligned}
\mathcal A(X;q,b)&=\{n\in\mathbb N:1\le n\le X,\quad n\bmod q=b\bmod q\},\\
a(n)&=\Lambda(n)\mu(n+2)
\Lambda_{R_1}(\ell_1(n))\Lambda_{R_2}(\ell_2(n)).
\end{aligned}
\]

The natural-valued argument maps `ℓ₁,ℓ₂ : ℕ → ℕ` are arbitrary. In particular, coefficients that grow with `X` may occur anywhere in them; the error bound is uniform in these maps. They are generic argument maps for this module's truncated factors; no identification with the surviving CRT affine pair in the supplied reduction is asserted. Integer forms that can be negative require their own domain restriction or a separately justified conversion; natural-number truncated subtraction must not silently replace an integer form.

The progression definition also has a meaningful formal `q=0` case, where the remainder condition is `n=b`. Ordinary arithmetic-progression applications take `q≥1`. No estimate drops the endpoint term when `q` grows.

## Primary analytic argument: preserve signed masses, approximate the window

Let `s` be any finite support, `a : s → ℝ` its actual signed weight, `ρ` any real radial coordinate, and `W : ℝ → ℝ` a real window. For a mesh `δ>0`, define

\[
\pi_\delta(n)=\left\lfloor\frac{\rho(n)}\delta\right\rfloor,
\qquad r_j=\delta j,
\qquad C_j=\{n\in s:\pi_\delta(n)=j\},
\qquad m_j=\sum_{n\in C_j}a(n).
\]

Only the finite image `πδ(s)` is summed. Thus this construction never requires an infinite sum over empty radial cells. The real floor inequalities imply `0≤ρ(n)−rπδ(n)<δ`, also for negative radial coordinates.

Finite regrouping gives the exact identity

\[
\boxed{
\sum_{n\in s}a(n)W(\rho(n))
=\sum_{j\in\pi_\delta(s)}m_jW(r_j)+E_\delta,
\quad
E_\delta=\sum_{n\in s}a(n)
\bigl(W(\rho(n))-W(r_{\pi_\delta(n)})\bigr).
}
\]

No arithmetic factor is replaced by its value at a cell center. In particular `μ(n+2)` is never asserted to be continuous or slowly varying. If `|W(x)−W(y)|≤L|x−y|`, `L≥0`, the triangle inequality gives the single total bound

\[
|E_\delta|\le L\delta\sum_{n\in s}|a(n)|.
\]

This sums each point once and introduces no multiplier equal to the number of cells. It does not depend on a heuristic cancellation between decomposition errors.

For the specified arithmetic weight, `|μ(m)|≤1`, the nonnegativity of `log(R/d)` on `1≤d≤R`, and the triangle inequality give

\[
|\Lambda_R(m)|\le T(R)\le R\log R.
\]

The second inequality follows from `R/d≤R` and the monotonicity of the real logarithm on positive numbers. The zero cutoff is an empty sum; the formula `R log R` uses Mathlib's real logarithm convention at zero. The sharper estimate `T(R)≤R−1` for `R≥1` is not needed or claimed by this Lean source.

On `1≤n≤X`, `0≤Λ(n)≤log X`. On a fixed residue class, the map `n↦⌊n/q⌋` is injective: the common residue and common quotient reconstruct `n`. Its range lies in `{0,…,⌊X/q⌋}`, giving

\[
\#\mathcal A(X;q,b)\le\left\lfloor\frac Xq\right\rfloor+1.
\]

For `X≥1`, it follows that

\[
\begin{aligned}
V&=\sum_{n\in\mathcal A(X;q,b)}|a(n)|\\
&\le B(X,q,R_1,R_2)
:=\left(\left\lfloor\frac Xq\right\rfloor+1\right)
\log X\,T(R_1)T(R_2),
\end{aligned}
\]

and hence the principal uniform approximation bound is

\[
\boxed{|E_\delta|\le L\delta\,
\left(\left\lfloor\frac Xq\right\rfloor+1\right)
\log X\,T(R_1)T(R_2).}
\]

For every tolerance `ε>0`, the concrete mesh

\[
\delta=\frac{\varepsilon}{1+LB(X,q,R_1,R_2)}>0
\]

works for **all** natural-valued argument maps `ℓ₁,ℓ₂`, all radius maps, and all windows with the stated common constant `L`. Indeed `LδB=εLB/(1+LB)≤ε`. This is the uniform quantifier order in `uniform_grid_accuracy`: the mesh is chosen before the argument maps and the window.

If a parameter such as `n₁` or `n₂` also occurs in the window, its effect on the Lipschitz constant remains part of `L`. For example, the rescaled real window `W₀((r−R)/h)` has a bound involving `1/|h|` when its derivative is bounded. The theorem does not discard that growth. The current source treats real windows; a complex oscillatory window requires the norm-valued version or separate real and imaginary bounds.

## What the transfer does and does not settle

Let `Pδ=Σ_j m_jW(r_j)` denote the retained signed fiber sum. The formal `signed_transfer_bound` proves

\[
|P_\delta|\le A,\quad |E_\delta|\le\varepsilon
\quad\Longrightarrow\quad
\left|\sum_{n\in s}a(n)W(\rho(n))\right|\le A+\varepsilon.
\]

The first premise remains a cancellation requirement for the actual arithmetic weights. Making `δ` very small controls approximation error but can increase the number of occupied cells and leave a sum as difficult as the original one. The source makes no bound on that number, no uniform cancellation claim for `m_j`, and no complexity claim for computing the grid or the arithmetic factors. The division by `1+LB` is a choice of approximation accuracy, not a source of arithmetic saving.

This distinction provides a direct check against a circular argument: an application must supply a separate theorem for `Pδ` or a sufficiently small actual centered energy. It may not assume the desired cancellation under a new name such as a port, fiber, determinant, or geometric volume.

## Exact centered covariance and a total covariance bound

For nonnegative weights `ν(n)`, real signed data `σ(n)`, and window values `W(n)` on a finite cell `C`, define

\[
M_C=\sum_{n\in C}\nu(n),\qquad
\bar f_C=\frac{\sum_{n\in C}\nu(n)f(n)}{M_C}.
\]

Real division by zero makes the mean zero when `M_C=0`. This convention is harmless because nonnegativity then implies every `ν(n)=0` on the cell. Consequently

\[
\sum_{n\in C}\nu(n)(f(n)-\bar f_C)=0.
\]

Expanding the centered product and using this identity proves

\[
\sum_{n\in C}\nu(n)\sigma(n)W(n)
=\bar W_C\sum_{n\in C}\nu(n)\sigma(n)
+\operatorname{Cov}_C,
\]

where

\[
\operatorname{Cov}_C=\sum_{n\in C}\nu(n)
(\sigma(n)-\bar\sigma_C)(W(n)-\bar W_C).
\]

Define the actual centered energies

\[
\mathcal E_C(f)=\sum_{n\in C}\nu(n)(f(n)-\bar f_C)^2.
\]

Weighted Cauchy–Schwarz gives `Cov_C²≤𝔈_C(σ)𝔈_C(W)`. For finite cells, applying Cauchy–Schwarz a second time yields

\[
\boxed{
\left(\sum_C\operatorname{Cov}_C\right)^2
\le\left(\sum_C\mathcal E_C(\sigma)\right)
\left(\sum_C\mathcal E_C(W)\right).
}
\]

This is the precise finite total covariance theorem, again with no number-of-cells loss. It controls covariance by measured centered energies; it does not assert that either energy has the magnitude required for the supplied `H₄₄` target or for the distinct-`n`, distinct-cofactor remainder `𝓡`.

For any actual real arithmetic weight `a`, an exact mathematical specialization is `ν(n)=|a(n)|` and `σ(n)=a(n)/|a(n)|`, with the zero convention. If `a(n)≠0`, cancellation of the nonzero denominator gives `ν(n)σ(n)=a(n)`; if `a(n)=0`, both sides are zero. Here `a` is the entire displayed arithmetic product, so `σ` includes the sign of both truncated Mangoldt factors as well as the Möbius sign. Substituting `σ(n)=μ(n+2)` alone can lose the sign of the truncated-factor product and is not this specialization. Thus the generic covariance identities can retain all arithmetic signs. This algebraic specialization is explained here; the Lean declarations are stated for supplied `ν,σ` and do not introduce a separate formal signed-normalization definition.

## Hostile check: discarding signs loses the requested readout

The source includes the exact elementary benchmark

\[
M\ge0\quad\Longrightarrow\quad
M\le\max\{|e-M|,|e+M|\}.
\]

Two signed masses `+M` and `−M` have the same unsigned mass. Any estimator restricted to that unsigned datum outputs the same `e` for both, and the triangle inequality forces the stated error. This is an obstruction for an observation that discards the sign; it is **not** an example asserting that a specific pair of Möbius sums realizes arbitrary signs, and is not a counterexample to a true arithmetic cancellation conjecture. A separately constructed collision using actual arithmetic values would be stronger evidence about a particular geometric encoding.

The analytic route for this benchmark is distinct from the constructive decomposition: the former uses indistinguishability of two observations and a target gap; the latter partitions actual summands and bounds only the change in the window.

## Declaration correspondence

| Declaration | Mathematical role, hypotheses, and primary proof |
| --- | --- |
| `fiber` | Finite preimage of the supplied port; no arithmetic assumption. |
| `fiberMass` | Exact signed sum on that finite preimage. |
| `sampledSum` | Pair the exact mass with the supplied cell sample. |
| `totalVariation` | Sum of absolute values of the unchanged weight. |
| `radialRemainder` | Exact difference caused only by changing window values. |
| `sampledSum_eq_sum` | Reassemble disjoint fibers using Mathlib's finite fiberwise sum theorem. |
| `signed_radial_decomposition` | Expand the pointwise identity and sum. |
| `radialRemainder_abs_le` | Triangle inequality and the supplied pointwise window-error bound. |
| `signed_transfer_bound` | Add the separate main-sum and error bounds; cancellation remains a premise. |
| `gridPort` | Integer floor of radial coordinate divided by the positive mesh. |
| `gridCenter` | Left endpoint of a grid cell. |
| `grid_distance_le` | Multiply the two real floor inequalities by the positive mesh. |
| `grid_radialRemainder_abs_le` | Combine the grid distance, Lipschitz premise, and total-variation estimate. |
| `truncatedMangoldt` | Explicit divisor cutoff using the actual Möbius function; zero-argument convention stated above. |
| `truncationEnvelope` | Uniform positive finite envelope, independent of the argument map. |
| `moebius_real_abs_le_one` | Cast Mathlib's integer absolute-value bound to the reals. |
| `truncationEnvelope_nonneg` | Every logarithm in the cutoff range is nonnegative. |
| `truncatedMangoldt_abs_le_envelope` | Triangle inequality and the actual Möbius absolute-value bound. |
| `truncationEnvelope_le_mul_log` | Pointwise logarithm bound and cardinality of the cutoff interval. |
| `progression` | Exact finite residue-class restriction. |
| `progression_card_le` | Inject the residue class into the range of the integer quotient. |
| `shiftedMobiusWeight` | Actual `Λ(n)μ(n+2)` times both unmodified truncated factors. |
| `shiftedMobiusWeight_abs_le` | Nonnegative Mangoldt bound, Möbius bound, and both truncation envelopes. |
| `shiftedMobius_totalVariation_le` | Sum the pointwise bound and retain the progression endpoint term. |
| `shiftedMobius_grid_error_le` | Concrete principal uniform approximation theorem. |
| `uniform_grid_accuracy` | Choose `δ=ε/(1+LB)` before either argument map, radius map, or admissible window. |
| `weighted_covariance_sq_le` | Weighted finite Cauchy–Schwarz; no smallness premise on the covariance. |
| `weightedMean` | Actual weighted average, with real zero-division convention. |
| `weightedMean_centering` | Expand the average; handle zero mass using nonnegative weights. |
| `weighted_covariance_decomposition` | Exact expansion of one centered product and weighted centering. |
| `centered_covariance_sq_le` | Apply weighted Cauchy–Schwarz to the two centered functions. |
| `centeredCovariance` | Actual centered cross-product on a finite fiber. |
| `centeredEnergy` | Actual centered squared variation on a finite fiber. |
| `fiber_covariance_decomposition` | Sum the exact covariance identity over all occupied fibers. |
| `total_fiber_covariance_sq_le` | Apply Cauchy–Schwarz again to the actual cell covariances and energies. |
| `erased_sign_error_at_least_mass` | Triangle inequality for two target values separated by `2M`. |

The private `log_ratio_nonneg` helper proves positivity of the cutoff logarithm by `1≤R/d` on `1≤d≤R`; it has no separate arithmetic hypothesis.

## Pinned upstream dependencies and comparison

- Baseline repository inspection: `grwtsk/math` commit `15b6c17a6593c5c16e35fb9d96c14ec6711a96e1`.
- Lean: `leanprover/lean4:v4.34.1`.
- Mathlib: `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- Mathlib contributors, [finite sums over fibers](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/BigOperators/Group/Finset/Basic.lean), especially the additive theorem generated from `prod_fiberwise_of_maps_to`.
- Mathlib contributors, [finite triangle inequalities](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/BigOperators/Group/Finset.lean), `Finset.abs_sum_le_sum_abs`.
- Mathlib contributors, [finite Cauchy–Schwarz](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/BigOperators/Ring/Finset.lean), `Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul`.
- Mathlib contributors, [real floor inequalities](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Algebra/Order/Floor/Ring.lean), `Int.floor_le` and `Int.lt_floor_add_one`.
- Mathlib contributors, [Möbius function](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/ArithmeticFunction/Moebius.lean), `ArithmeticFunction.moebius` and `ArithmeticFunction.abs_moebius_le_one`.
- Bhavik Mehta and Mathlib contributors, [von Mangoldt function](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/NumberTheory/ArithmeticFunction/VonMangoldt.lean), `ArithmeticFunction.vonMangoldt`, `vonMangoldt_nonneg`, and `vonMangoldt_le_log`.
- Mathlib contributors, [real logarithm](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/SpecialFunctions/Log/Basic.lean), positivity and monotonicity on positive inputs.

The source imports these dependencies without modifying their definitions, toolchain pins, or root build targets. It adapts standard finite statements to the exact arithmetic consumer. It is not a second independent proof of Cauchy–Schwarz, and source novelty is not inferred from successful elaboration.

## Exact-source validation

- Lean source SHA-256: `2beb28e9df1751cd0808fcff6dd4c7428b442e30a402eab32518f4ecd6da37a0`.
- Direct elaboration/typechecking with `-DwarningAsError=true`: **PASS**; the strict five-module aggregate build repeated this module in 2.377412690 seconds, using Lean 4.34.1 and the pinned Mathlib cache.
- Produced `.olean` SHA-256: `954e2417776ec7440c4cef0eee3e3ca936493d10675ba7f8c31fab784b6e9b71`.
- Fresh imported-environment replay: **PASS**, 558.860673449 seconds, using `leanchecker --fresh --verbose ArithmeticContinuationCheck`. All recorded source and imported-object inputs were unchanged across the check.
- Transitive named-declaration axiom audit: **PASS** for all **86 public theorems** in the five-module batch, with no missing theorem and no unexpected axiom. The only reported axioms were `propext`, `Classical.choice`, and `Quot.sound`.
- Separate-agent analytic review: **PASS** for the actual finite arithmetic statements and proof, followed by a wording correction specifying natural-valued argument maps. The primary argument and hostile sign-erasure check above are authored analysis; the separate review is a mathematical check, not an independently derived second proof of the upstream inequalities.
- No `sorry`, `admit`, new axioms, `native_decide`, altered upstream definitions, or unproved cancellation premise is hidden in a theorem conclusion.

The verified batch consisted of `FourIntegerKakeyaSeparation`, `FourIntegerQuadraticFibers`, `QuadraticShiftedMobiusFiber`, `ShiftedMobiusRadialDecomposition`, and `TwinPrimePowerEstimate`. Its recorded imported closure contained **5,097 modules**, **20,328 compiled objects**, and **4,150,812,432 bytes**. Those imported objects were hash-bound and unchanged during the fresh replay. The full upstream source cache was not rebuilt. The fresh check ran the same Lean kernel in a separate process; it is not an independent kernel implementation or an independently derived analytic proof. These batch results do not retrospectively include subsequently added port, quintic, or determinant modules.

Operational command files, logs, and compiled objects are not maintained mathematical source. Coordination is recorded in [grwtsk/math issue #1874](https://github.com/grwtsk/math/issues/1874).
