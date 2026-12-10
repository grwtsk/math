# The complete five-state Gram identity

Local attribution: grwtsk contributors.

Maintained source: [FourthDifferenceGram.lean](FourthDifferenceGram.lean).
Mathematical consumer: the exact energy normalization in the conversation's
Equation (38), including every mixed entry of the coefficient matrix (35).
Coordination: [grwtsk/math #1874](https://github.com/grwtsk/math/issues/1874).

## Objects and complete proof

Let the row index set be finite, let \(M\in\mathbb R\), and let
\(Y\) be a real matrix with five columns. In the arithmetic application,
\(Y_{m,j}=Y_m(r+(j-2)h)\); all original progression masks, divisor factors,
Möbius signs and radial window values remain inside these entries.

Define

\[
K=M Y^{T}Y,\qquad c=(1,-4,6,-4,1)^T,
\qquad C_{ij}=c_i c_j.
\]

The full coefficient matrix is

\[
C=\begin{pmatrix}
1&-4&6&-4&1\\
-4&16&-24&16&-4\\
6&-24&36&-24&6\\
-4&16&-24&16&-4\\
1&-4&6&-4&1
\end{pmatrix}.
\]

Expanding the matrix product gives the exact identities

\[
\sum_{i,j=0}^4 C_{ij}K_{ij}=c^T Kc,
\qquad
c^TKc=M\sum_m\left(\sum_{j=0}^4Y_{m,j}c_j\right)^2.
\]

No diagonal approximation is made. The signs in every cross term remain.
When \(M\ge0\), \(K\) is positive semidefinite because its quadratic form
is the nonnegative scalar \(M\) times a sum of squares. The source invokes
the existing positive-semidefinite Gram theorem for this standard fact.

For \(0\le k\le4\), define all five normalized states by

\[
Z_{m,k}=h^{-k}\sum_{j=0}^k
(-1)^{k-j}\binom{k}{j}Y_{m,j},\qquad H=MZ^TZ.
\]

The Lean definition uses \((h^{-1})^k\) and a sum over `Fin 5` with the
condition \(j\le k\). It has the usual source meaning when \(h>0\).
For \(k=4\), the exact binomial values give

\[
Z_{m,4}=h^{-4}(Y_{m,0}-4Y_{m,1}+6Y_{m,2}-4Y_{m,3}+Y_{m,4}).
\]

Squaring this equality and summing over the original finite rows proves

\[
\boxed{H_{44}=h^{-8}c^TKc.}
\]

For \(h\ne0\), this is equivalently \(c^TKc=h^8H_{44}\). In particular,
when \(h>0\),

\[
H_{44}\le B\quad\Longleftrightarrow\quad c^TKc\le h^8B.
\]

The final state matrix is itself a Gram matrix and is positive semidefinite
when \(M\ge0\). This provides the actual PSD hypothesis consumed by
[RegularizedGramEnergy.lean](RegularizedGramEnergy.lean).

## Exact source correspondence and limits

The primary source of the particular five-state normalization is the user's
conversation clarification in issue #1874, not an external paper claimed as
a new formalization. The proof is elementary finite linear algebra. It does
not use a derivative bound, a pointwise model for Möbius, or a cancellation
assumption.

The arithmetic application specializes the row type to the finite actual row
set and sets \(Y\) to the given row sums. The five columns retain the exact
sample order \(r-2h,r-h,r,r+h,r+2h\). Since the supplied scalar weights and
quintic primitive are real, real transpose equals the conjugate transpose
in that application. This module does not claim the corresponding general
complex-matrix statement without that reality observation.

No theorem here bounds \(H_{44}\). Proving the identity does not establish
Equation (38). The remaining distinct-cofactor signed remainder must be
estimated, or an independent valid estimate for the same energy must be
proved. The determinant comparison in the neighboring module also retains
this distinction.

The exact identities are proved even at \(h=0\) under Lean's total inverse
convention where appropriate; the inverse-free and inequality-equivalence
theorems explicitly require \(h\ne0\) and \(h>0\), respectively. No
arithmetic application is inferred from the zero-mesh convention.

## Declaration correspondence

All declarations below have prefix
`GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram`.

| Declaration | Statement and analytical source |
|---|---|
| `coefficients` | The exact five integer coefficients cast to the reals. |
| `coefficientMatrix` | The full rank-one matrix \(cc^T\). |
| `full_signed_matrix_identity` | Expands the full twenty-five-entry pairing into \(c^TKc\). |
| `gram` | The original row multiplier times \(Y^TY\). |
| `gram_entry` | Exact finite row-sum formula for every Gram entry. |
| `gram_posSemidef` | Nonnegative scaling of a standard PSD Gram matrix. |
| `gram_quadratic` | Associativity and transpose identities give the row sum of squares. |
| `normalizedState` | The supplied normalized forward difference with the exact finite binomial coefficients. |
| `normalizedSamples` | All five states of the original sample matrix. |
| `normalizedState_four` | Expands the five binomial coefficients at order four. |
| `mulVec_coefficients` | Expands the same signed row combination as a matrix-vector product. |
| `normalizedSamples_four` | Identifies the actual last state with that row product times \(h^{-4}\). |
| `fourth_energy_identity` | Squares the exact last-state identity and sums. |
| `fourth_energy_identity_mul` | Cancels the nonzero mesh power. |
| `fourth_energy_bound_iff` | Order-preserving multiplication by the positive number \(h^8\). |
| `normalizedGram_posSemidef` | Supplies PSD for the complete normalized state matrix. |

Upstream infrastructure is Mathlib at
`d13f23b723b8a846827a245b89c10fc7d3f11612`, including
[`Matrix/PosDef.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/LinearAlgebra/Matrix/PosDef.lean)
(`Matrix.posSemidef_conjTranspose_mul_self`, `Matrix.PosSemidef.smul`) and
[`Data/Matrix/Mul.lean`](https://github.com/leanprover-community/mathlib4/blob/d13f23b723b8a846827a245b89c10fc7d3f11612/Mathlib/Data/Matrix/Mul.lean)
(matrix-vector association and transpose/dot-product identities).
These standard suppliers retain their Mathlib contributors' attribution
and upstream license. The local source imports them without copying their
proofs or claiming an independent new Gram-positivity theorem.

An alternative analytical check is direct expansion of the five-term square:
each diagonal coefficient is \(c_i^2\) and each off-diagonal pair contributes
\(2c_ic_jY_iY_j\). The displayed complete coefficient matrix matches those
terms. This check addresses source correspondence; it is separate from
formal typechecking and is not a new independent proof of the arithmetic
estimate.

## Verification at the current source

Source SHA-256:
`0e3dc1da67d05dead87de43b711bfd889d5f34bda9986d5fddfa7864c063b5f4`.
Git blob: `3e94584e25fc32726c0796dc2c1ee5d623135466`.
Strict direct compilation with `-DwarningAsError=true` passed, exit 0,
no diagnostics, on Lean 4.34.1 and the pinned Mathlib cache. The source
contains 11 public theorems and five definitions.

The three-module integration batch comprised this source,
`RegularizedGramEnergy` and `ShiftTwoCofactorPorts`. Its transitive axiom
audit passed for all 51 public theorems, including the 11 in this source;
only `propext`, `Quot.sound` and `Classical.choice` were reported, with no
missing theorem or additional axiom. The audit log SHA-256 is
`abb436dc29d0e4395a44e73a1d83309273fed066830d712559429be8af741991`.

The separate replay `leanchecker --fresh --verbose CofactorEquation38Check`
passed, exit 0, in 497.070919303 seconds. The actual import closure had
4,822 modules, 19,276 object files and 3,938,232,464 bytes. Recorded source
and object hashes were unchanged before and after. The replay log SHA-256 is
`22b3c73b071aab9ee2b1087d30e230cc0e8f5fd258c4ebbc4696dfd5c9a224ba`.
This is the same Lean kernel in a fresh process, not an independent checker
implementation. Separate-agent mathematical review checked the exact sample
order, every normalized state, all twenty-five terms, and the mesh powers.

Imported dependency caches were not rebuilt from source. An external human
review and repository-wide build are NOT_RUN. Publication readback is
recorded separately in the coordinating issue.
