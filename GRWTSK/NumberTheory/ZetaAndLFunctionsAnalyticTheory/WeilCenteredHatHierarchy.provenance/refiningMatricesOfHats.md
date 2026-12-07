# A concrete arithmetic matrix constructor for the dyadic hierarchy

Local attribution is grwtsk contributors. Canonical declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.refiningMatricesOfHats` in [WeilCenteredHatHierarchy.lean](../WeilCenteredHatHierarchy.lean).

R.A. Jacob Martone, *Weil positivity from signed transfer slices*, supplied 5 December 2026 edition, Theorem 3.1, equations (3.1)–(3.2), and Theorem 4.1, equations (4.4)–(4.5), pp. 6–8. PDF SHA-256 `0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981`. The dyadic schedule is a local specialization. [Original normalized tent](../../../RealFunctions/TentWeight.lean), [signed transfer truncation](../WeilCenteredTransfer.lean), [all-window matrix consumer](../WeilCenteredWindowCriteria.lean).

For M=2ⁿ and h=2⁻ⁿ, the entries are the four real signed truncations in the complex polarization formula, with the −i factor for a conjugate-linear first argument. The constructor requests the covariance of these entries on coherent hat combinations and the interpolation error between the two finite truncations. It derives the missing transfer residue on the original smooth test from the previously proved nonnegative remainder. The derivative energy is bounded by the sum of its own energy and the nonnegative zeroth- and second-derivative energies. The omitted residue thus costs at most 3h²‖f‖²_H²/8. The triangle inequality adds the supplied 8Ch‖f‖²_H² interpolation cost. Positivity of the difference between the transfer matrix and its finite lower enclosure gives the required bound on every complex coefficient vector.

Hat interpolants have derivative jumps at their vertices. Applying a C¹ estimate directly to a hat would change its hypotheses. Here the C¹ transfer theorem acts on the original smooth test only. Coherent finite expansion and the quantitative finite-truncation interpolation estimate remain supplier obligations. The matrix entries, signed part and complete half-line rate integrals are fixed. Checking positive semidefiniteness of the lower matrices at arbitrarily fine meshes and unbounded radii remains the independent return to global positivity.

## Finite coherent expansion

On the span of the real hats the matrix premise also has a direct analytical proof. For two linear combinations \(v,w\) write \((v,w)=\int\bar v(t)w(t)\,dt\), \(T_u v(t)=v(t+u)\), and \(L_\pm(v)=\int v(t)e^{\pm t/2}\,dt\). Polarizing the finite signed truncation gives
\[
\begin{aligned}
B_M(v,w)={}&-C(v,w)
 +\overline{L_+(v)}L_-(w)+\overline{L_-(v)}L_+(w)\\
&-\sum_{q\le e^{2A}}\frac{\Lambda(q)}{\sqrt q}
   \big[(v,T_{\log q}w)+(v,T_{-\log q}w)\big]\\
&+\sum_{j<M}\int_0^\infty e^{-a_j u}
       \big((T_u-1)v,(T_u-1)w\big)\,du .
\end{aligned}
\]
Each pole functional exists by compact support and Cauchy–Schwarz. The two prime shifts are adjoints and the real diagonal of their sum is twice the real autocorrelation at the positive shift. For the rate integral, Cauchy–Schwarz and isometry of translations bound the absolute integrand by \(4e^{-a_j u}\|v\|_2\|w\|_2\), which integrates to \(4\|v\|_2\|w\|_2/a_j\). The translated hats depend continuously on \(u\) in \(L^2\). Hence the displayed expression is a Hermitian sesquilinear form with diagonal exactly the repository's finite signed truncation, including both poles and all active primes. Its two-slot expansion on the finite sum is \(\sum_{ij}\bar c_i B_M(h_i,h_j)c_j\). The four diagonal evaluations defining `hatTransferMatrix` recover \(B_M(h_i,h_j)\) with the conjugate-linear first-slot convention. This gives the matrix identity analytically on the actual hat span. The corresponding Lean premise remains explicit, as does the independent quantitative interpolation estimate.

Evidence for source Git blob `d1ed8eb88e23d92de0dddec05ebbbd11f096960f` uses Lean v4.34.1. Elaboration and compilation passed. Kernel replay from the imported environment passed. The transitive axiom audit returned `propext`, `Classical.choice`, and `Quot.sound`. Independent mathematical review and import-transitive kernel replay from an empty environment are `NOT_RUN`. No novelty is claimed.
