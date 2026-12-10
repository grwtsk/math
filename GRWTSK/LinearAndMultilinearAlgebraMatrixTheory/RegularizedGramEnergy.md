# Regularized Gram determinant and retained energy

Local source attribution: grwtsk contributors.

## Maintained statement and consumer

Source: [RegularizedGramEnergy.lean](RegularizedGramEnergy.lean).
Namespace:
`GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.RegularizedGramEnergy`.

Let $H\in\mathbb R^{5\times5}$ be positive semidefinite, indexed by
$0,1,2,3,4$, and write

\[
H=\begin{pmatrix}A&z\\z^T&d\end{pmatrix},\qquad
d=H_{44},\quad T=\operatorname{tr}A,\quad
P_4=\operatorname{diag}(1,1,1,1,0).
\]

For every $\lambda>0$, the main formal theorem is

\[
\boxed{
d\le\frac{\det(H+\lambda P_4)}{\lambda^4}
\le\left(1+\frac{T}{\lambda}\right)^4d.
}
\]

When $T\le\lambda$, the adjacent source proves the explicit error estimate

\[
\boxed{
0\le\frac{\det(H+\lambda P_4)}{\lambda^4}-d
\le\frac{15dT}{\lambda}.
}
\]

These are theorems about the actual matrix determinant, deduced from positive
semidefiniteness. The determinant comparison is not an input hypothesis under
a renamed predicate. Singular matrices, including $d=0$, are covered.

The consumer is the five-state finite-difference Gram construction in the
supplied conversation reduction. Its entries are real: $F_5$, the truncated
Mangoldt weights, the radial window, and the finite-difference coefficients
are all real. Thus this real matrix theorem applies to that construction;
no complex generalization is required for the stated source.

## Formal declaration correspondence

All names below belong to the displayed namespace.

| Declaration | Exact conclusion |
| --- | --- |
| `det_add_scalar_bounds` | For any finite real PSD matrix $S$, $\operatorname{tr}S\le T$, and $\lambda\ge0$: $\lambda^n\le\det(S+\lambda I)\le(\lambda+T)^n$. |
| `block` | The actual symmetric scalar-corner block matrix, indexed by $n\sqcup\{0\}$. |
| `scalarSchur` | The matrix $A-d^{-1}zz^T$. |
| `block_comparison` | The unnormalized determinant comparison for a four-by-four leading block and one retained scalar corner. |
| `leadingBlock`, `lastColumn`, `P4` | The actual first four principal coordinates, their coupling to coordinate four, and exactly $\operatorname{diag}(1,1,1,1,0)$. |
| `regularized_comparison` | For arbitrary $H:\mathrm{Matrix}(\mathrm{Fin}\,5)(\mathrm{Fin}\,5)\,\mathbb R$, $d\lambda^4\le\det(H+\lambda P_4)\le d(\lambda+T)^4$. |
| `normalized_comparison` | The boxed normalized comparison above. |
| `normalized_error` | The error is between zero and $15dT/\lambda$, assuming $T\le\lambda$. |
| `signed_remainder_necessary` | If an independent bound gives $\lvertd-\mathcal R\rvert\le\varepsilon$, then $\lvert\mathcal R\rvert\le\lambda^{-4}\det(H+\lambda P_4)+\varepsilon$. |
| `signed_remainder_transfer` | Under the same collision bound and $T\le\lambda$, $\lvert\lambda^{-4}\det(H+\lambda P_4)-\mathcal R\rvert\le15dT/\lambda+\varepsilon$. |
| `logarithmic_error_budget` | The exact $15C_1C_2X^2/L^{28}$ substitution from the source's coarse energy and trace bounds. |

The private helper proofs establish unitary invariance of determinant, the
spectral product after scalar regularization, positivity and trace control of
the scalar Schur complement, the zero-corner case, and reindexing from the
block representation to the actual `Fin 5` matrix. The finite permutation
does not change the determinant or positive semidefiniteness.

## Complete proof of the matrix comparison

Positive semidefiniteness first gives $d\ge0$ and $T\ge0$. Separate the
zero and positive cases for the last diagonal entry.

### The singular corner $d=0$

For a positive semidefinite matrix, $v^THv=0$ implies $Hv=0$. One way to
see this directly is to apply positivity to $v+tx$ for every real $t$:
if $v^THv=0$, the coefficient $2v^THx$ must vanish for every $x$.
Taking $v=e_4$ shows the last column vanishes when $H_{44}=0$; symmetry
also makes the last row zero.

The regularizer has zero last row and column, so $H+\lambda P_4$ still has
a zero last column and hence zero determinant. Both sides of the comparison
are zero. The formal proof uses Mathlib's PSD zero-quadratic-form equivalence
and then the determinant formula for a block-triangular matrix. No limit
argument and no strict positivity of $H$ are needed.

### The positive corner $d>0$

Form the scalar Schur complement

\[
S=A-\frac{zz^T}{d}.
\]

For $x\in\mathbb R^4$, evaluate the quadratic form of $H$ at
$(x,-z^Tx/d)$. This gives

\[
x^TSx=\begin{pmatrix}x\\-z^Tx/d\end{pmatrix}^{\!T}
H\begin{pmatrix}x\\-z^Tx/d\end{pmatrix}\ge0.
\]

Thus $S$ is positive semidefinite. Moreover,

\[
\operatorname{tr}S=T-\frac{\sum_{i=0}^3z_i^2}{d}\le T.
\]

The determinant identity around the invertible scalar bottom block is

\[
\det(H+\lambda P_4)=d\det(S+\lambda I_4).
\]

This use of the Schur complement requires only $d>0$. The leading block
$A$, the Schur complement, and the complete matrix may all be singular.

Let $\mu_0,\ldots,\mu_3$ be the eigenvalues of $S$. They are
nonnegative, and their sum is its trace, so

\[
0\le\mu_i\le\sum_{j=0}^3\mu_j=\operatorname{tr}S\le T.
\]

Orthogonal diagonalization therefore gives

\[
\lambda^4\le\prod_{i=0}^3(\lambda+\mu_i)
=\det(S+\lambda I_4)\le(\lambda+T)^4.
\]

Multiplication by $d\ge0$ and division by $\lambda^4>0$ proves the
comparison. The formalization proves the spectral determinant identity and
the product bounds for arbitrary finite dimension before specializing to
four leading coordinates.

### The explicit relative error

Set $t=T/\lambda$. If $0\le T\le\lambda$, then $0\le t\le1$, and

\[
(1+t)^4-1=4t+6t^2+4t^3+t^4\le15t.
\]

Subtract $d$ from the normalized comparison and multiply the last
inequality by $d\ge0$. This gives the error bound $15dT/\lambda$. The
constant fifteen is valid throughout the entire interval $0\le t\le1$,
including its endpoint.

## Exact source scales: the $L^{-28}$ budget

In the supplied reduction, $L=\log X$. For the matrix theorem the variables
$X,L$ are simply real numbers with $X>0,L\ge1$. Suppose independently
established coarse bounds supply constants $C_1,C_2\ge0$ with

\[
d\le C_1X^2L^{11},\qquad
T\le C_2X^2L^{21},\qquad
\lambda=X^2L^{60}.
\]

The growth condition

\[
C_2\le L^{39}
\]

implies $T\le\lambda$. It is eventually true for any fixed $C_2$ as
$L\to\infty$, but the formal theorem retains it explicitly. Substituting
into the error bound gives

\[
\begin{aligned}
0\le\lambda^{-4}\det(H+\lambda P_4)-d
&\le\frac{15(C_1X^2L^{11})(C_2X^2L^{21})}{X^2L^{60}}\\
&=\boxed{\frac{15C_1C_2X^2}{L^{28}}}.
\end{aligned}
\]

This complete substitution, including all powers and the threshold condition,
is formalized in `logarithmic_error_budget`. The code only needs $C_1\ge0$
explicitly; the given trace bound and positive $X,L$ already force the
needed consistency for $C_2$.

The coarse bounds are explicit hypotheses of this theorem. This module does
not independently establish the divisor moments, the row estimates, or their
uniform constants for the user's arithmetic family.

## Why the signed remainder bound remains necessary

The supplied port-and-fiber expansion identifies the retained energy as

\[
d=H_{44}=M\sum_m\left|\sum_u B_{m,u}\mu(u)\right|^2.
\]

After removing equal-cofactor and same-$n$ collisions, its intended
decomposition is

\[
d=\mathcal R+E_{\rm coll}.
\]

An independently proved collision bound $|E_{\rm coll}|\le\varepsilon$
therefore implies

\[
\boxed{|\mathcal R|\le\lambda^{-4}\det(H+\lambda P_4)+\varepsilon.}
\]

Indeed $|\mathcal R|\le d+\varepsilon$, and the matrix comparison gives
$d\le\lambda^{-4}\det(H+\lambda P_4)$. This is the formal theorem
`signed_remainder_necessary`. It uses no sign assumption on $\mathcal R$.
It also needs no small-trace hypothesis: that hypothesis is required for the
explicit upper error bound, not for this necessity direction.

When the trace condition does hold, the stronger transfer is

\[
\boxed{
\left|\lambda^{-4}\det(H+\lambda P_4)-\mathcal R\right|
\le\frac{15dT}{\lambda}+\varepsilon.
}
\]

Consequently, if the independent collision bound has the uniform form
$\varepsilon\le C_{\rm coll}X^2/L^{28}$, the coarse source bounds give

\[
\left|\lambda^{-4}\det(H+\lambda P_4)-\mathcal R\right|
\le(15C_1C_2+C_{\rm coll})\frac{X^2}{L^{28}}.
\]

Since $L\ge1$ makes $L^{-28}\le L^{-10}$, a uniform estimate

\[
\det(H+\lambda P_4)\ll\lambda^4X^2/L^{10}
\]

then implies the required signed bound $|\mathcal R|\ll X^2/L^{10}$.
Conversely the signed bound plus the same independent error budget implies
the determinant estimate. The two obligations differ only by an already
controlled error once those inputs are established. Moving to the entire
matrix has therefore made the relation exact; it has not proved the remaining
arithmetic cancellation.

This also explains why the ordinary, unregularized determinant is inadequate:
the PSD matrix $\operatorname{diag}(0,0,0,0,B)$, $B\ge0$, has determinant
zero for every $B$, while $H_{44}=B$. Its regularized determinant is
exactly $\lambda^4B$.

## Relation to the five-state finite difference

The source defines real samples $Y_m(t_j)$, $j=0,\ldots,4$, and

\[
Z_{m,k}=h^{-k}\sum_{j=0}^k(-1)^{k-j}\binom kjY_m(t_j),\qquad
H_{kl}=M\sum_m Z_{m,k}Z_{m,l}.
\]

For $M\ge0$, positive semidefiniteness follows directly from

\[
v^THv=M\sum_m\left(\sum_kv_kZ_{m,k}\right)^2\ge0.
\]

With $c=(1,-4,6,-4,1)^T$ and $K_{ij}=M\sum_mY_m(t_i)Y_m(t_j)$, the
exact fourth state is $H_{44}=h^{-8}c^TKc$ for $h\ne0$. The separate
finite-difference module handles that normalization. The present proof
consumes the resulting PSD matrix without changing the sample points,
weights, admissible progressions, or source functions.

The specific target called Equation (38) in the supplied reduction is
$H_{44}\ll X^2/L^{10}$. This module proves the exact matrix reduction and
its numerical error scale. It does not assert the unproved signed estimate,
and no twin-prime conclusion follows from this module alone.

## Source identity and verification scope

The arithmetic notation comes from the user's supplied conversation reduction,
transcribed for this continuation; its statements are not accepted as proved
merely because they were supplied. The matrix comparison and numerical budget
above are locally derived proofs.

The formal proof reuses primary Mathlib infrastructure at revision
`d13f23b723b8a846827a245b89c10fc7d3f11612`:

- [Matrix positivity and the scalar Schur criterion](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean).
- [The block determinant identity](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/SchurComplement.lean).
- [Hermitian spectral diagonalization](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Matrix/Spectrum.lean).
- [Nonnegative eigenvalues of PSD matrices](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Analysis/Matrix/PosDef.lean).

These are imported existing results; no novelty claim is made. The local
module compiled successfully with Lean `leanprover/lean4:v4.34.1` and warnings
promoted to errors, with exit code zero and no diagnostics. Its exact source
SHA-256 is
`f710f23626955a7a9bdce7ee8b96e306d023c52dd8c921730e478af77763c296`.
No `sorry`, custom axiom, or native decision extension is introduced.

The three-module integration batch comprised this source,
`FourthDifferenceGram` and `ShiftTwoCofactorPorts`. All three sources passed
strict compilation. The transitive axiom audit passed for all 51 public
theorems, including the eight public theorems in this source; only `propext`,
`Quot.sound` and `Classical.choice` were reported. No theorem was missing
and no additional axiom was reported. Audit log SHA-256:
`abb436dc29d0e4395a44e73a1d83309273fed066830d712559429be8af741991`.

`leanchecker --fresh --verbose CofactorEquation38Check` passed, exit 0, in
497.070919303 seconds. The actual imported closure comprised 4,822 modules,
19,276 object files and 3,938,232,464 bytes, with recorded source and object
hashes unchanged before and after. Fresh replay log SHA-256:
`22b3c73b071aab9ee2b1087d30e230cc0e8f5fd258c4ebbc4696dfd5c9a224ba`.
The replay used the same Lean kernel in a separate process; it was not an
independent checker implementation. Separate-agent mathematical review
checked both scalar-corner cases, the actual reindexing, the constant fifteen,
the logarithmic powers and the exact necessity/transfer directions.

Source rebuild of the imported cache, external human review and
repository-wide build/audit are NOT_RUN. Publication and exact-file readback
are recorded in [issue #1874](https://github.com/grwtsk/math/issues/1874).
