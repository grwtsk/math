# Five-state Gram traces and uniform approximation

Authors: grwtsk contributors.

## Source identity and mathematical consumer

The maintained source is [FiveStateGramTrace.lean](FiveStateGramTrace.lean),
namespace GRWTSK.Analysis.FiveStateGramTrace. Its exact source SHA-256 is
2267f99258f610197161ed9cd3c5da6273b6b17c1dba77a5647431a045dca054.

The continuation is coordinated in [issue #1876](https://github.com/grwtsk/math/issues/1876).

This is a local mathematical consequence of the existing five-state Gram
construction and the weighted-trace theory introduced at
[grwtsk/math commit f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783](https://github.com/grwtsk/math/commit/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783).
Its consumer is the exact Equation (38) energy from the supplied arithmetic
reduction. The module identifies that energy with an actual weighted diagonal
trace and proves a quantitative approximation bound. It does not prove
cancellation of the cofactor remainder.

The arithmetic matrix is represented by the existing
[FourthDifferenceGram.lean](../LinearAndMultilinearAlgebraMatrixTheory/FourthDifferenceGram.lean),
read at repository revision
85f1d5bc6da50437de75b910bd15938b3b628b79. The theorem is parametric in the
actual finite sample matrix. Instantiation with the prescribed arithmetic
samples preserves every entry; no assertion that an arbitrary substitute
matrix equals the arithmetic matrix is admitted.

The source correspondence for the imported radial modules refers to the
private report *Radial differentiation across dimensions: Mandelbrot lifts
and four boundary theories*, edition 7 December 2026. The present work inspected
the pinned maintained modules and their provenance. It does not claim a new
formalization or an independent reading of the original private report.

## Exact construction and primary proof

Let I be any finite row index type, let M be a nonnegative real number,
and let Z be a real matrix with rows in I and columns in Fin 5.
Both source and target below have their genuine Euclidean norms. Define

$$
C_Z:\mathbb R^5\longrightarrow\mathbb R^I,\qquad
(C_Zx)_m=\sqrt M\sum_{j=0}^4 Z_{mj}x_j.
$$

The formal definition is a finite sum of coordinate continuous linear maps
multiplied by the actual column vectors. Consequently it is a continuous
linear map without a supplied continuity certificate.

For any continuous linear map A into a real inner product space, define

$$
G_A(x,y)=\langle Ax,Ay\rangle.
$$

The source constructs this as an actual continuous bilinear form by composing
the continuous inner-product map with A in both arguments.
For every pair of standard basis vectors,

$$
G_{C_Z}(e_i,e_j)
 =M\sum_{m\in I}Z_{mi}Z_{mj}
 =H(Z)_{ij}.
$$

The equality holds for all twenty-five entries. The hypothesis M ≥ 0 is
used precisely in the identity \((\sqrt M)^2=M\). Zero rows, an empty row type,
and M = 0 are permitted.

Set w(0) = 1 and w(n) = 0 for n > 0, and use the constant sequence of unit
directions e(n) = e_4. These directions need not be orthonormal: the imported
weighted-trace theorem explicitly requires unit directions, not an
orthonormal basis. The actual absolutely convergent series then gives

$$
\operatorname{weightedTrace}_{e,w}(G_{C_Z})
 =G_{C_Z}(e_4,e_4)
 =\|C_Ze_4\|^2
 =H(Z)_{44}.
$$

This finite-support representation has total absolute weight one. It
does not average several columns or replace the arithmetic signs by a
different measure.

For the original five samples Y and the existing normalized forward
difference matrix Z = normalizedSamples(h,Y), the existing Gram identity
now gives the exact trace formula

$$
\operatorname{weightedTrace}_{e,w}(G_{C_Z})
 =h^{-8}c^{\mathsf T}Kc,\qquad
c=(1,-4,6,-4,1),\quad K=M Y^{\mathsf T}Y.
$$

In Lean the factor is \((h^{-1})^8\), using totalized inversion. The identity
is algebraic even at h = 0 under that convention. Its intended finite
difference interpretation uses the positive mesh h = \((\log X)^{-32}\).
No diagonal-only approximation to K occurs.

For two continuous row maps A and B, expand

$$
G_A(x,y)-G_B(x,y)
 =\langle(A-B)x,Ay\rangle
  +\langle Bx,(A-B)y\rangle.
$$

Cauchy–Schwarz and the operator bounds imply

$$
\|G_A-G_B\|
 \le(\|A\|+\|B\|)\|A-B\|.
$$

Apply the actual imported theorem
GRWTSK.Analysis.RadialWeightedTrace.weightedTrace_lipschitz_bound to
these two Gram forms. Since the readout weight has absolute mass one,
the resulting quantitative source comparison is

$$
\boxed{
|H(Z)_{44}-H(W)_{44}|
 \le
 (\|C_Z\|+\|C_W\|)\,\|C_Z-C_W\|.
}
$$

This bound is unconditional for the displayed finite matrices and M ≥ 0.
It assumes neither a small Gram energy nor a small signed arithmetic
remainder.

An elementary analytical check gives the same conclusion directly:
for a unit vector u, the reverse triangle inequality bounds
\(\big|\|Au\|-\|Bu\|\big|\) by \(\|(A-B)u\|\); multiplying by
\(\|Au\|+\|Bu\|\) gives the bound on the difference of squares.
This check shares the same Hilbert and norm inequalities. It is not
independent human review or an independent proof implementation.

## What this supplies to a growing arithmetic family

Let Z depend on X and on all admissible arithmetic parameters, and let W
be a proposed finite or radial approximation. The formal comparison applies
to each actual parameter choice. To obtain a uniform estimate, one must prove

$$
\sup_{\text{admissible parameters}}
(\|C_Z\|+\|C_W\|)\|C_Z-C_W\|
 \le \eta(X).
$$

Then the original last-state energies differ by at most \(\eta(X)\),
uniformly. If \(\eta(X)=O(X^2/\log^A X)\) for A > 10, this approximation
is below the target Equation (38) scale. The displayed supremum condition is
an explicit analytical application requirement; the module does not assume
that it has been verified for a proposed arithmetic approximation.

The earlier exact cofactor reduction expresses the energy as

$$
H(Z)_{44}=\mathcal R+E_{\mathrm{collision}}.
$$

Consequently a sufficiently small collision error and a sufficiently
small approximation error transfer an upper bound for one representation
to another. They do not supply an upper bound for the retained main
quantity. In particular, replacing the representation of
\(\mathcal R\) by a trace does not prove
\(\mathcal R\ll X^2/\log^{10}X\).

The trace definition itself can retain signed inputs. The generic
absolute-weight norm estimates lose cancellation gains. Any such gain
for the actual Möbius factors must come from an additional arithmetic
argument, whose coefficient dependence, masks, truncations and radial
window remain explicit.

## A concrete failure of uniform projection control

The imported RadialLimits module uses the actual Hilbert space
\(\ell^2(\mathbb N;\mathbb R)\) and the projection \(P_N\) onto coordinates
0 through N − 1. For every fixed x it proves \(P_Nx\to x\).
Continuity of the norm and squaring therefore give

$$
\|P_Nx\|^2\longrightarrow\|x\|^2.
$$

However, the actual moving coordinate vector \(x_N=e_N\) has norm one and
satisfies \(P_Nx_N=0\). The new module proves

$$
\big|\|x_N\|^2-\|P_Nx_N\|^2\big|=1
$$

for every N. Taking epsilon = 1/2 disproves uniform squared-energy
convergence on the unit ball. The formal theorem includes all quantifiers,
rather than replacing them by a verbal claim about uniformity.

This example addresses the specific invalid inference from convergence
for each fixed object to a uniform estimate for a growing family.
It is not a counterexample to the proposed estimate for the actual
Möbius-weighted arithmetic family. Such a family could possess additional
tail control; that control must be established from its arithmetic source.

## Applicability of the new radial calculus

The inspected squared-radius calculus concerns
\(U(a,b)=\varphi(a,\|b\|^2)\). Its derivative theorems retain local or
global regularity hypotheses on \(\varphi\). Its odd-axis vanishing
theorem concerns transverse derivatives at b = 0.

Two distinctions are necessary for the arithmetic application.

1. The individual kernel \(t\mapsto(t-\log d)_+^5\) is C⁴. Its fifth
   derivative has a jump at \(t=\log d\), so it is not globally C⁵.
   A sum may have special cancellations at a particular knot, but no
   all-order regularity follows solely from this kernel construction.
   The all-order radial formulas cannot be invoked without verifying
   the required regularity on the actual domain.
2. The arithmetic radial parameter is the axial scalar
   \(t=\log R\). Vanishing of odd transverse derivatives at b = 0
   does not annihilate its fourth axial finite difference.
   The exact full signed coefficient vector remains present in the
   trace identity above.

The new bridge is valid without either smoothness assumption because
its source is the actual finite matrix. It provides an exact route from
the arithmetic samples to the imported general weighted-trace estimate.

## Per-declaration correspondence

Every declaration below has prefix GRWTSK.Analysis.FiveStateGramTrace.
All are local consequences of the explicitly identified mathematical
objects. None is attributed to an unseen paper theorem.

| Declaration | Exact statement or method and consumer |
|---|---|
| norm_stateBasis | Each of the five actual Euclidean coordinate vectors has norm one; supplies the trace direction premise. |
| summable_readoutWeight | The norms of the weight supported at zero form a summable series; finite-support specialization of Mathlib hasSum_ite_eq. |
| readoutWeight_mass | The total absolute weight equals one; prevents an artificial dimension factor. |
| weightedTrace_readout | For any continuous bilinear form and any vector, the actual supported trace equals its diagonal evaluation. No unit-vector hypothesis is needed for this identity. |
| gramForm_apply | Evaluation of the constructed continuous Gram form equals the actual inner product of the two image vectors. |
| gramForm_diagonal | Its diagonal equals the squared norm of the image vector. |
| gramForm_difference_norm | The operator norm of the difference of two Gram forms is at most \((\|A\|+\|B\|)\|A-B\|\), proved by the displayed bilinear expansion. |
| gram_readout_error | For any unit vector, the difference of squared image norms is bounded by the same quantity; applies the imported weightedTrace_lipschitz_bound. |
| stateMap_apply | The complete actual row map is \(\sqrt M\) times the matrix-vector sum over all five columns. |
| stateMap_basis | Its value at a coordinate vector is the corresponding actual column scaled by the square root of M. |
| stateGram_entry | Every entry of the continuous Gram form equals the existing matrix gram M Z under M ≥ 0. |
| fourth_weightedTrace_eq | The supported trace equals the existing matrix entry H44, without deleting labels or columns. |
| normalized_fourth_weightedTrace_eq | For the normalized five samples the same trace equals the complete \(h^{-8}c^{\mathsf T}Kc\), using the existing fourth_energy_identity. |
| fourth_gram_error | The boxed quantitative difference bound for two actual finite five-state Gram matrices. |
| fixed_projection_energy_tendsto | Strong convergence from RadialLimits gives convergence of squared energies for each fixed real \(\ell^2\) vector. |
| moving_projection_energy_error | The actual Nth coordinate vector has squared-energy error exactly one under the N-coordinate projection. |
| no_uniform_projection_energy_convergence | The displayed epsilon/threshold/all-unit-vectors statement is false; the moving coordinate vector gives a contradiction at epsilon = 1/2. |

The definitions StateSpace, stateBasis, readoutWeight, gramForm, stateColumn
and stateMap expose the actual mathematical objects. They are not wrappers
around a desired estimate.

## Pinned dependencies and source observations

The local byline of each repository module is grwtsk contributors.

| Canonical dependency | Pinned revision and source SHA-256 | Role |
|---|---|---|
| [RadialCalculus.lean](https://github.com/grwtsk/math/blob/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783/GRWTSK/FunctionalAnalysis/RadialCalculus.lean) | f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783; a45eaf2ddb75cbe2f70770bad9a7a1c136ce6747ba5dd826f6539be71ceb4366 | Transitive import and the inspected regularity/derivative scope. |
| [RadialLimits.lean](https://github.com/grwtsk/math/blob/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783/GRWTSK/FunctionalAnalysis/RadialLimits.lean) | Same commit; d95110f03ca07a53d1f35ade41de5bc997f05e7add1e61a2682d68fdf7c5776a | Actual real \(\ell^2\), coordinate unit vectors, projections and strong convergence. |
| [RadialWeightedTrace.lean](https://github.com/grwtsk/math/blob/f6e7d2f18ccbaa170c2f033bf6bc426fe9e9c783/GRWTSK/FunctionalAnalysis/RadialWeightedTrace.lean) | Same commit; 2b6d29e731a22e1a1d4eeda8b0d4d2eb42cc05eb58beb018fdb081962b8b351e | The actual weighted trace and its operator-norm Lipschitz theorem. |
| [FourthDifferenceGram.lean](https://github.com/grwtsk/math/blob/85f1d5bc6da50437de75b910bd15938b3b628b79/GRWTSK/LinearAndMultilinearAlgebraMatrixTheory/FourthDifferenceGram.lean) | 85f1d5bc6da50437de75b910bd15938b3b628b79; 0e3dc1da67d05dead87de43b711bfd889d5f34bda9986d5fddfa7864c063b5f4 | Existing actual Gram matrix, normalized samples, coefficient vector and full fourth-difference identity. |

Mathlib is pinned at d13f23b723b8a846827a245b89c10fc7d3f11612,
with Lean 4.34.1. Its upstream Apache 2.0 notices remain in that dependency.

- Joseph Myers, Sébastien Gouëzel and Heather Macbeth,
  [PiL2.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/PiL2.lean):
  actual Euclidean spaces, coordinate maps and inner-product sums.
  SHA-256 e721db719dcfdaa8b26fca4dded8b6b7b47206e46fe600294aa2fed1ad130036.
- Zhouhang Zhou, Sébastien Gouëzel and Frédéric Dupuis,
  [InnerProductSpace/LinearMap.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/InnerProductSpace/LinearMap.lean):
  actual continuous inner-product map.
  SHA-256 8b88e65383029c397906c6029ea3d593502074a222207b13226b6af5b9bf0aba.
- Jan-David Salchow, Sébastien Gouëzel and Jean Lo,
  [Normed/Operator/Bilinear.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Normed/Operator/Bilinear.lean):
  bilinear composition and the bilinear operator norm bound.
  SHA-256 5ccbf881492c435b839474ca19c12396c158a154ed7ca9d6640b2c0ce1a06714.
- Johannes Hölzl and Mitchell Lee,
  [InfiniteSum/Basic.lean](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Topology/Algebra/InfiniteSum/Basic.lean):
  the actual finite-support infinite-sum identities.
  SHA-256 094ff4ec7f2d9bf9771423a60b18c521a2eae76cccb07dde114c14e4a2de3a73.

## Verification scope

At the exact new Lean source SHA-256 above:

- Strict source compilation with Lean 4.34.1 and warningAsError=true:
  **PASS**, exit code 0, no diagnostics.
- Exact-source recompilation of all four canonical repository dependencies
  in the private build environment: **PASS**. Their source hashes match
  the pinned maintained files listed above.
- Transitive axiom audit of the 17 new declarations: **PASS** in the completed aggregate audit below.
- Fresh kernel replay of the combined import closure: **PASS**, at the exact scope recorded below.
- Whole-repository build, rebuilding all upstream Mathlib sources,
  independent human mathematical review, independent proof implementation
  and exact-statement novelty assessment: **NOT_RUN**.

The imported radial source records separately report successful
module-local replay of their own modules and an incomplete full-closure
fresh replay at their original source revision. Those historical
observations are not promoted to a fresh verification claim for this
continuation. Compilation, axiom auditing and replay must be reported at
their actual completed scope. Kernel replay uses the same Lean kernel,
not an independent implementation.

The source correspondence and complete analytical proof are given above.
Neither the strict build nor the successful kernel replay supplies
the missing uniform arithmetic cancellation estimate.

## Completed aggregate verification at the frozen sources

This module participated in the five-module continuation checked as `RadialArithmeticAsymptoticsCheck`. Every new Lean source was frozen before the aggregate check; its digest is recorded above. Strict compilation of all five new modules and the aggregate passed with Lean 4.34.1 and warnings promoted to errors.

The transitive axiom audit reported all 146 expected public theorems, with none missing and no axioms beyond `propext`, `Classical.choice`, and `Quot.sound`. The private asymptotic helper is reached through the public theorems that use it.

Fresh replay with `leanchecker --fresh --verbose RadialArithmeticAsymptoticsCheck` passed, exit code 0, in 524.7025059919979 seconds. The bound import closure contains 4,846 modules and 19,348 recorded compiled objects, totaling 3,957,027,616 bytes. Source and compiled-input hashes were unchanged before and after the check. The checker binary SHA-256 is `ccef1bfe9bfeecea65137d94a69033c1a89f360711f50fa3178e7ba3e696fcbe`; its output SHA-256 is `668bc5a3f599a2200c86b59bca4389bf4387e7d8d96f34d1a86889e40bf15cfa`. The axiom-audit output SHA-256 is `dd79d1d9319a16cb7948ef4f6632c8791b0af711014fe0dce9e7f98bb6f28a44`.

This is a fresh process using the same Lean kernel, not a distinct kernel implementation. The pinned upstream compilation cache was reused; a complete rebuild of upstream sources, repository-wide verification, independent external human review, and verification by a different kernel implementation remain NOT_RUN. Unrelated repository candidates are outside this check. The historical incomplete full-closure replay of the requested commit is not relabeled by this successful, separately scoped continuation.

The completed checks establish the displayed formal statements with their exact hypotheses. They do not discharge the stated elementary source suppliers automatically, complete unformalized analytical source identifications, or prove the remaining positive upper bound for the arithmetic remainder.
