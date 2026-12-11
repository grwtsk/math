# Multi-node gamma compression: source, proof, and scope

Local source attribution: grwtsk contributors.

## Mathematical consumer and source identity

This development extends the actual countable gamma-tail construction used in
[issue #1864](https://github.com/grwtsk/math/issues/1864). Its consumer is the
finite lower approximation to the arithmetic gamma multiplier, together with
the cutoff and node-budget comparisons that use the difference between the
exact and compressed forms on the same trial vector.

The base source is `grwtsk/math` main at
`954d1291f53fff12a0a4d505a2795f793193d74e`. The arithmetic definitions come from
[`WeilStieltjesWindowDefect.lean`](https://github.com/grwtsk/math/blob/954d1291f53fff12a0a4d505a2795f793193d74e/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilStieltjesWindowDefect.lean),
blob `2d0d36d103bad81a738a9d1fa2048a806733e175`. The prior cutoff comparison is
[`WeilSchurCutoffGrowth.lean`](https://github.com/grwtsk/math/blob/954d1291f53fff12a0a4d505a2795f793193d74e/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilSchurCutoffGrowth.lean),
blob `f59ca86ab5ca29304a0f2e0e5d308d046807f89c`.
The physical normalization and high-band mass estimate are reused from
[`WeilStieltjesFourierWindow.lean`](https://github.com/grwtsk/math/blob/954d1291f53fff12a0a4d505a2795f793193d74e/GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilStieltjesFourierWindow.lean),
blob `ab9bcb8906bb5bc545a09bea3f32a060fec17e8b`.

The toolchain is Lean **4.34.1** with Mathlib revision
[`d13f23b723b8a846827a245b89c10fc7d3f11612`](https://github.com/leanprover-community/mathlib4/tree/d13f23b723b8a846827a245b89c10fc7d3f11612).
The existing root import surface and dependency pins are unchanged. The new
entry point is [WeilMultiNodeCompression.lean](WeilMultiNodeCompression.lean).

These are local proofs of the stated construction and its consequences, not a
claimed direct formalization of an identified paper edition. Mathlib supplies
the polynomial, finite-dimensional spectral, matrix inverse, real analysis,
and summation results cited by their names in the source. Relevant primary
upstream locators are `Mathlib/LinearAlgebra/Lagrange.lean`,
`Mathlib/Analysis/InnerProductSpace/Spectrum.lean`,
`Mathlib/Analysis/Matrix/PosDef.lean`, and
`Mathlib/LinearAlgebra/Matrix/PosDef.lean`, at the revision above. Their upstream
authorship and licenses remain with the Mathlib contributors. AI assistance
was used for local proof development, review, and execution of the checks.

## Exact objects

For `J >= 1`, the source has

\[
\alpha_i=2(J+i)+\tfrac12,\qquad w_i=\alpha_i^{-3},\qquad
u_i=\alpha_i^{-2},\qquad
\Gamma_J(x)=2\sum_{i\ge0}w_i\frac{x}{1+xu_i}.
\]

Here `x` is **squared angular frequency**. No frequency rescaling is introduced.
Write `M_k = sum_i w_i u_i^k`, and for indices `r,s : Fin m` put

\[
H_{rs}=M_{r+s},\qquad S_{rs}=M_{r+s+1},\qquad b_r=M_r,
\qquad R_{J,m}(x)=2x\,b^T(H+xS)^{-1}b.
\]

The definitions `gammaMoment`, `gram`, `shiftedGram`, `pencil`, `momentVector`,
`coefficients`, and `compression` in namespace
`GRWTSK.WeilStieltjesMomentMatrix` are precisely these objects. The scalar
argument is nonnegative in all order and convergence theorems.

## Primary analytical argument

All moments are summable because `0 < u_i <= 4/25 < 1` and the gamma masses are
summable. If a nonzero vector of `m` coefficients represented a polynomial
vanishing on every gamma node, that polynomial would have infinitely many
distinct roots. Thus its squared norm against the positive gamma atoms is
strictly positive. This proves positive definiteness of `H`, `S`, and
`H+xS` for `x >= 0` before the inverse is used. In particular, Lean's totalized
matrix inverse is not used as a substitute for nonsingularity.

For any polynomial predictor `p` of degree less than `m`, completing the square
at each atom gives

\[
\Gamma_J(x)-2x\left(2\sum_iw_ip(u_i)
 -\sum_iw_i(1+xu_i)p(u_i)^2\right)
=2\sum_iw_i\frac{x}{1+xu_i}
 [1-(1+xu_i)p(u_i)]^2.
\]

Both countable sides are justified from the proved moment summability. The
matrix inverse supplies the normal equations. At its solution, the quadratic
and linear moments agree, so the value is `R`, it is nonnegative, and the
displayed residual is the exact difference `Gamma - R`.

The finite matrix completed-square identity shows that this solution maximizes
the trial functional among all `m`-coefficient predictors. Appending a zero
coefficient embeds the predictor space for `m` in that for `m+1`. Consequently
`0 <= R_m <= R_(m+1) <= Gamma`. The empty case is `R_0=0`; the one-dimensional
case is exactly the existing `compressedTail`, not merely an expression with
similar normalization. The two-dimensional solution is identified with the
explicit rational four-moment formula, and its Gram and pencil determinants
are proved positive for the actual gamma measure.

There is also an actual finite-node representation. Give coefficient space the
inner product `y^T H z`, take `T=H^-1 S`, and set `g=H^-1 b` and
`q_x=(H+xS)^-1 b`. Then `T` is self-adjoint and positive, and
`q_x+x T q_x=g`. The finite-dimensional spectral theorem gives a single
orthonormal basis, positive eigenvalues `v_r`, and weights
`W_r=|<e_r,g>_H|^2 >= 0`, all independent of `x`. Therefore

\[
R_{J,m}(x)=2\sum_{r:\mathrm{Fin}\,m}W_r\frac{x}{1+xv_r}
\quad\text{for every }x\ge0.
\]

Repeated nodes and zero weights are allowed; this is an at-most-`m` active-node
representation. The existential quantifier for nodes and weights precedes the
universal frequency quantifier. A pointwise, frequency-dependent choice would
not be the theorem needed here.

Uniform approximation is proved without Gaussian-node assumptions. On `0<=x<=B`
choose `a=(1+4B/25)^-1`, `rho=1-a`, and recursively construct
`p_0=0`, `p_(m+1)=a+[1-a(1+xu)]p_m`. Its exact residual is
`[1-a(1+xu)]^m`, with base between zero and `rho<1` throughout the gamma node
range. Variational optimality yields

\[
0\le\Gamma_J(x)-R_{J,m}(x)
\le2M_0B\,\rho^{2m}\qquad(0\le x\le B).
\]

The geometric budget tends to zero, proving `TendstoUniformlyOn` on every
`Set.Icc 0 B`, as well as pointwise convergence for every nonnegative `x`.

## Actual separated-block norm floor

The finite geometry is supplied for the actual gamma atoms. For
`k=0,...,m`, use the `J` offsets in `[2kJ,(2k+1)J)`. Each mass is at least
`((4m+4)J)^-3`. Nodes selected from blocks `k,l` have separation at least
`|k-l| d`, where

\[
d=\frac{4}{(4m+4)^3J^2}.
\]

The Lagrange denominator at position `k` is therefore at least
`d^m k!(m-k)!` in absolute value. Summing reciprocal denominators gives
`2^m/(m!d^m)`. The leading-coefficient interpolation identity for a monic
degree-`m` polynomial implies that some entire block has polynomial magnitude
at least the reciprocal of that budget. If every block contained a smaller
value, choosing one such value from each block would contradict the leading
coefficient `1`. Thus a whole block, containing `J` atoms, contributes to the
norm floor; the proof does not lose that factor of `J` by selecting only one atom.

Consequently every real monic degree-`m` polynomial satisfies

\[
\sum_iw_i P(u_i)^2\ge\frac{\beta_m}{J^{4m+2}},\qquad
\beta_m=\frac{(m!)^2[4/(4m+4)^3]^{2m}}{4^m(4m+4)^3}
=\frac{4^m(m!)^2}{(4m+4)^{6m+3}}.
\]

This is a fully instantiated actual-measure theorem. It uses a conservative
spacing constant, rather than claiming the sharper spacing of the analytic
continuation. The exponent and logarithmic node-cost scale are preserved.
Define

\[
c_m=(1-1/\pi)\,2(25/29)^{2m+1}\beta_m.
\]

`WeilMultiNodeConstants` proves its positivity and, for `m>=1`,

\[
-\log c_m\le4m\log(m+1)+20m.
\]

For the factorial estimate, the single term `m^m/m!` is at most `exp(m)`.
Taking logarithms gives `log(m!)>=m log m-m`. The other bounds are elementary:
`log(m+1)<=m log 2`, `m log((m+1)/m)<=1`, `log 2<=4/5`, and
`log(29/25)<=4/25`. Thus the logarithmic constant profile is proved for this
specific displayed constant, not left as an input.

## Gaussian certificate comparison

The Gaussian modules accept nonnegative weights, distinct nonnegative nodes,
and the explicit first `2m` raw moment identities. They then **derive** a
degree-less-than-`m` reciprocal interpolant by Lagrange interpolation. Polynomial
uniqueness proves its normalized nodal residual. Moment matching transports
both the linear and quadratic predictor functionals, yielding

\[
\Gamma_J(x)-R_{J,m}(x)
=2\sum_i w_i\,p_m(u_i)^2\frac{x}{1+xu_i}
 \prod_r\left(\frac{x}{1+xv_r}\right)^2,
\quad p_m(u)=\prod_r(u-v_r).
\]

The equality of that certificate rule with the actual inverse is proved in
`GRWTSK.WeilStieltjesGaussianBridge.compression_eq_rule`; it is not an input.
The product formula proves monotonicity of the certified defect in frequency.
The certificate-based band bound separately states the normalized nodal bound
it consumes.

If the certificate nodes also satisfy `v_r<=4/25`, the scalar kernel floor
`x*(25/29)<=x/(1+xu)` for `0<=x<=1` combines with the actual monic norm floor
to prove the pointwise defect bound, including its `J^(-4m-2)` scaling. This
derivation is in `WeilMultiNodeDefectFloor`; it does not assume a defect floor.

The spectral representation above does not by itself constitute the formal
proof of distinctness, strictly positive individual weights, node locations
below the endpoint, or exactness through degree `2m-1`. Those stronger Gaussian
properties remain certificate inputs to the Gaussian product theorem. They
are unnecessary for the actual inverse construction, positive finite-node
realization, monotone dimension sequence, or uniform convergence theorem.

The two approaches share the finite moment identities and the completed-square
functional. They are mathematically consistent comparisons, not two independent
proofs of every claim. The explicit two-atom algebra and zero-, one-, and
two-dimensional cases provide additional normalization checks. The geometric
approximation supplies a route to convergence independent of Gaussian existence.

## Rounding and cutoff consumers

`GRWTSK.WeilStieltjesMultiNode.Rounding` proves that decreasing nonnegative
weights and increasing nonnegative nodes preserves lower order. On `0<=x<=B`,
the aggregate error is bounded by

\[
2B\sum_r(W_r-\widetilde W_r)
 +2B^2\sum_r\widetilde W_r(\widetilde v_r-v_r).
\]

For angular frequencies `|t|<=T`, put `B=T^2`. These are exact-real rounding
certificates; they do not constitute a verified finite-precision bit-complexity
implementation or a certified algorithm for extracting all Gaussian nodes.

The cutoff module proves the precise logarithmic consequence of a supported
defect floor `c/(LJ)^(4m+2)`, nonnegative lower energy, and the same-trial upper
bound `K L^3 exp(9L/2-4*pi*exp L)`. Its leading fixed-node coefficient is
`2*pi/(2*m+1)`. The sharp variable-node result is explicitly along integer
window lengths: for every `kappa<pi`, eventually `kappa*exp(t)<=t*m(t)`, under
the stated sublinear logarithmic head budget and constant-profile assumptions.
The aggregate's `eventually_node_scale_with_explicit_constant` discharges the
constant-positivity and logarithmic-profile inputs for the displayed `c_m`.

The cutoff theorem does not supply the arithmetic sign or the trial-energy
upper estimate. Physical Fourier/Plancherel identification and the supported
test defect must refer to the same exact and lower energies; they cannot be
inferred from a scalar theorem with unrelated variables.

The new `WeilMultiNodeFourierWindow` module proves the support-dependent defect
for the certificate rule. It defines the actual density

\[
 [\Gamma_J((2\pi\xi)^2)-R_{J,m}((2\pi\xi)^2)]
 |\mathcal Ff(\xi)|^2
\]

in Mathlib's cycles-per-unit Fourier convention and proves its measurability
and integrability. For a Schwartz test supported in `[-L/2,L/2]`, `L>=1`,
the existing support estimate and Plancherel put at least `1-1/pi` of its
squared norm outside `|xi|<=1/(2*pi*L)`. The derived pointwise floor applies
there, giving

\[
\frac{c_m}{(LJ)^{4m+2}}\|f\|_2^2
\le\int_{\mathbb R}
 [\Gamma_J((2\pi\xi)^2)-R_{J,m}((2\pi\xi)^2)]
 |\mathcal Ff(\xi)|^2\,d\xi.
\]

Its `trial_log_cutoff` therefore has no assumed supported-defect floor. On a
unit-norm supported test it retains the finite Gaussian certificate, the
signed-energy identification, lower-energy nonnegativity, and the prolate
trial upper estimate. Those are the precise remaining inputs of the return
to #1864. Uniform finite-band convergence does not assert uniform convergence
over all frequencies or an all-frequency operator-norm approximation.

## Declaration map

Each row identifies the maintained source and its principal fully qualified
declarations. The complete statements and retained hypotheses are in those
source files.

| Source | Principal declarations and consumer |
|---|---|
| [WeilStieltjesMultiNode.lean](WeilStieltjesMultiNode.lean) | `GRWTSK.WeilStieltjesMultiNode.exact_variational_error`, `normal_solution_lower`, `exact_error_of_normal`, `hasSum_evaluate`, `hasSum_quadratic`: countable atom and moment core. |
| [WeilStieltjesMomentMatrix.lean](WeilStieltjesMomentMatrix.lean) | `GRWTSK.WeilStieltjesMomentMatrix.pencil_posDef`, `shiftedGram_posDef`, `coefficients_normal`, `compression_nonneg`, `compression_le_gammaTail`, `gammaTail_sub_compression`: actual arithmetic construction. |
| [WeilStieltjesCompressionOrder.lean](WeilStieltjesCompressionOrder.lean) | `GRWTSK.WeilStieltjesCompressionOrder.trial_le_compression`, `compression_monotone`, `compression_one_eq_compressedTail`: optimality, nested order, and source compatibility. |
| [WeilStieltjesFiniteBand.lean](WeilStieltjesFiniteBand.lean) | `GRWTSK.WeilStieltjesFiniteBand.geometric_residual`, `compression_error_bounds`, `compression_tendstoUniformlyOn`, `compression_tendsto`: constructive residual and convergence. |
| [WeilStieltjesSpectral.lean](WeilStieltjesSpectral.lean) | `GRWTSK.WeilStieltjesSpectral.symmetric_resolvent_representation`, `pencil_representation`, `positive_pencil_representation`: finite-dimensional spectral realization. |
| [WeilStieltjesSpectralBridge.lean](WeilStieltjesSpectralBridge.lean) | `GRWTSK.WeilStieltjesSpectralBridge.exists_positive_rule`: actual gamma representation, with fixed nodes and weights for all frequencies. |
| [WeilStieltjesGaussian.lean](WeilStieltjesGaussian.lean) | `GRWTSK.WeilStieltjesMultiNode.Gaussian.exists_reciprocal_predictor`, `polynomial_reciprocal_residual`, `exact_product_error`, `defect_mono`, `finite_band_error`: finite moment certificate consequences. |
| [WeilStieltjesGaussianBridge.lean](WeilStieltjesGaussianBridge.lean) | `GRWTSK.WeilStieltjesGaussianBridge.compression_eq_rule`, `gammaTail_sub_compression_product`, `compression_defect_frequency_mono`: exact return from the certificate to the actual inverse. |
| [WeilMultiNodeTwoNode.lean](WeilMultiNodeTwoNode.lean) | `GRWTSK.WeilStieltjesMultiNode.TwoNode.tail_eq_resolvent_quotient`, `tail_eq_linear_predictor`, `tail_two_atoms`: four-moment identities and the exact two-atom check. |
| [WeilStieltjesTwoNodeBridge.lean](WeilStieltjesTwoNodeBridge.lean) | `GRWTSK.WeilStieltjesTwoNodeBridge.gamma_pencilDet_pos`, `compression_two_eq_tail`, `gamma_two_node_bounds`: actual gamma specialization. |
| [WeilMultiNodeRounding.lean](WeilMultiNodeRounding.lean) | `GRWTSK.WeilStieltjesMultiNode.Rounding.tail_rounded_le`, `tail_rounded_error_of_budgets`, `rounded_le_exact`: safe rounded finite channels. |
| [WeilMultiNodeCutoffGrowth.lean](WeilMultiNodeCutoffGrowth.lean) | `GRWTSK.NumberTheory.WeilMultiNodeCutoffGrowth.multinode_log_cutoff`, `eventually_multinode_log_cutoff`, `eventually_node_scale`: explicit conditional budgets. |
| [WeilMultiNodeSeparatedFloor.lean](WeilMultiNodeSeparatedFloor.lean) | `GRWTSK.WeilMultiNodeSeparatedFloor.monic_interpolation_identity`, `exists_large_block`, `gamma_norm_floor_of_index_separated_blocks`: interpolation, factorial budget, and countable norm floor. |
| [WeilGammaSeparatedBlocks.lean](WeilGammaSeparatedBlocks.lean) | `GRWTSK.WeilGammaSeparatedBlocks.node_separation`, `norm_budget_eq`, `gamma_polynomial_norm_floor`: complete actual arithmetic instantiation. |
| [WeilMultiNodeConstants.lean](WeilMultiNodeConstants.lean) | `GRWTSK.WeilMultiNodeConstants.normConstant_pos`, `windowConstant_pos`, `log_factorial_lower`, `neg_log_windowConstant_le`: explicit conservative constants and proved logarithmic cost. |
| [WeilMultiNodeDefectFloor.lean](WeilMultiNodeDefectFloor.lean) | `GRWTSK.WeilMultiNodeDefectFloor.pointwise_defect_floor`, `pointwise_floor_above`: derived certified gamma defect floor and high-frequency transfer. |
| [WeilMultiNodeFourierWindow.lean](WeilMultiNodeFourierWindow.lean) | `GRWTSK.WeilMultiNodeFourierWindow.defectDensity_integrable`, `window_defect_floor`, `trial_log_cutoff`: actual physical density, integrated supported floor, and cutoff consequence. |
| [WeilMultiNodeCompression.lean](WeilMultiNodeCompression.lean) | `GRWTSK.WeilMultiNodeCompression.construction`, `eventually_node_scale_with_explicit_constant`: entry contract and sharp variable-node consequence with explicit constant profile. |

## Verification and review

This section is finalized against the source hashes before publication. Formal
evidence, analytic completion, and independent review are separate assessments.

The mathematical review checked totalized-inverse and infinite-sum risks,
physical gamma normalization, the empty coefficient case, zero frequency,
zero-width bands, and the order of spectral quantifiers. No independent external
human review or independent prover replay is claimed. Exact-statement prior-art
novelty assessment: **NOT_RUN**. No novelty claim is made.

The final source snapshot contains **18 Lean modules and 212 theorem declarations**
(including helper theorems). All final checks below ran after the three existing
repository dependency files were matched byte-for-byte to their pinned Git blobs.

| Check | Result and exact scope |
|---|---|
| Aggregate Lake build | **PASS**, entry `GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilMultiNodeCompression`, 3206-target dependency graph. |
| Direct elaboration with warnings as errors | **PASS** for each of the 18 final source files using `lake env lean -DwarningAsError=true`. |
| Direct Lean kernel replay | **PASS** for every new module using `lake env leanchecker -v <module>`. This replays each module's declarations against its imported environment. |
| Transitive axiom audit | **PASS**, 381 source-namespace/private generated declarations examined. The union is exactly `propext`, `Classical.choice`, and `Quot.sound`. |
| Proof-gap and trust-bypass scan | **PASS**: no `sorry`, `admit`, new axiom declarations, unsafe declarations, native decision shortcuts, or skipped kernel checks in the maintained new source. |
| Source stability | **PASS**: hashes were unchanged from the start to the end of the final build, warning checks, module kernel replays, and axiom audit. |
| Fresh replay of the final aggregate's entire imported dependency closure | **NOT_RUN** for this final 18-module snapshot. Module replay above is the claimed kernel evidence. |
| Independent external prover / human review | **NOT_RUN**. The source review and parallel proof development are not represented as independent proof certification. |

The Lean release is `4.34.1`, commit
`5045d0056413266e57c625dcd7c365b10e377c52`, on x86_64 Linux. The kernel replay
uses Lean's own kernel; it is not an external prover. Build caches, execution
logs, and runtime artifacts are not part of this mathematical-source publication.


### Final Lean source identities

These SHA-256 values bind the verification scope to the exact published source
bytes. The enclosing Git commit binds this record and its sources together.

| Source | Theorem declarations | SHA-256 |
|---|---:|---|
| [WeilGammaSeparatedBlocks.lean](WeilGammaSeparatedBlocks.lean) | 16 | `60cf6718a4c5bb1d17c3e4742ab384ba8cd1fcb0ce0e75b4ce9adf9642e29914` |
| [WeilMultiNodeCompression.lean](WeilMultiNodeCompression.lean) | 2 | `38f1d7bac8c5563c0f079a7c141082e8541b6d6a36350fade56151721e27518c` |
| [WeilMultiNodeConstants.lean](WeilMultiNodeConstants.lean) | 11 | `d876f30db72d7e5d4258e861b55e8d048d1e0ebfc4bc89fbe79891927305dafb` |
| [WeilMultiNodeCutoffGrowth.lean](WeilMultiNodeCutoffGrowth.lean) | 14 | `1f7db86d8ef481617161b4043aac3f9d21c5064597a69be9775f89fbae1569a3` |
| [WeilMultiNodeDefectFloor.lean](WeilMultiNodeDefectFloor.lean) | 9 | `f3f39de6bf51e61e92daff3e69bbb304a99c102e5cc70d171ef79092b9dda5a6` |
| [WeilMultiNodeFourierWindow.lean](WeilMultiNodeFourierWindow.lean) | 7 | `cdd1e573abf21909b4bbe1f8e57abc6236f38779e8400ed72806f8eb9f2e601c` |
| [WeilMultiNodeRounding.lean](WeilMultiNodeRounding.lean) | 10 | `6c88d33b6b60d49e953a3ea98a664dca25ee9664cc54853cf49133252cc2583b` |
| [WeilMultiNodeSeparatedFloor.lean](WeilMultiNodeSeparatedFloor.lean) | 19 | `dfe9fe4a36815912c48838023d8f30b164179b7f530028f5331bdcae6220d22b` |
| [WeilMultiNodeTwoNode.lean](WeilMultiNodeTwoNode.lean) | 19 | `8c1ead29334d8c6c21b4df63168b13274c44a1ca28465dd51a938d401ca3947d` |
| [WeilStieltjesCompressionOrder.lean](WeilStieltjesCompressionOrder.lean) | 15 | `0af044580a9d07c981108f9e206c3a9e2ea631ae2e5a0dafb740ce9c71620593` |
| [WeilStieltjesFiniteBand.lean](WeilStieltjesFiniteBand.lean) | 20 | `fa09fffc092b8bd7528190cad32826f56de33e8f228b21b3531752b17339f9eb` |
| [WeilStieltjesGaussian.lean](WeilStieltjesGaussian.lean) | 18 | `b7d8f9de1dda2761ae3b658fb208331c5dbf0a14ddebe90bc7c7898e5a2ba125` |
| [WeilStieltjesGaussianBridge.lean](WeilStieltjesGaussianBridge.lean) | 4 | `d41722e6bbdfdd1c852605c92fdbdbac982b9536b52df718a70a5598f56ed85f` |
| [WeilStieltjesMomentMatrix.lean](WeilStieltjesMomentMatrix.lean) | 22 | `a920bd9c0a98bd524ed5d906c2d5fe51b5ba47da58898e31c2d7de41761d12ed` |
| [WeilStieltjesMultiNode.lean](WeilStieltjesMultiNode.lean) | 14 | `7a4cc35b8cb866b29d64f04b7c2538eb8121e268c4553aa17061ad6a77db0e21` |
| [WeilStieltjesSpectral.lean](WeilStieltjesSpectral.lean) | 3 | `49eda2e10d218f91ce496f0ca46afdc0c1e316c553cee6bd7dcf96228dfb10a2` |
| [WeilStieltjesSpectralBridge.lean](WeilStieltjesSpectralBridge.lean) | 1 | `1f60f3c2ff60fc2fe216c2fe95b26e65123da23f34781cee0b0f296daea19784` |
| [WeilStieltjesTwoNodeBridge.lean](WeilStieltjesTwoNodeBridge.lean) | 8 | `b47e67541df30dcfcf02498bc40fda8225e230ba965f5cb27a0198664506e8e6` |

