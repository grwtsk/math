# A single residual and the whole quadratic form

Declaration `GRWTSK.NumberTheory.WeilCenteredArithmetic.PhysicalPoleResidual.floor_of_unit_residual`. [Canonical Lean source](../WeilCenteredPhysicalPoleResidual.lean)

Local consequence of the odd-mode decomposition in *Cancellation of the negative pole on a physical Weil window*, proof of (1) after (3). On a complex Hilbert space take a bounded self-adjoint operator \(L\), a unit vector \(v\), a complementary floor \(-p\) with \(p\ge0\), and a bound \(\|Lv\|\le r\). Every vector \(x\) satisfies \(\Re\langle x,Lx\rangle\ge-(p+2r)\|x\|^2\). [Local argument](../WeilCenteredPhysicalPrimeBound.md#the-odd-pole-profile)

Write \(x=u+g\), where \(u=\langle v,x\rangle v\) and \(g\perp v\). Self-adjointness moves each mixed product onto \(Lu\), whose norm is at most \(r\|u\|\). Cauchy–Schwarz gives the loss \(r\|u\|^2+2r\|u\|\|g\|\), at most \(2r(\|u\|^2+\|g\|^2)\). Add the complementary floor and use orthogonality. The Lean proof uses the same decomposition through the determinant estimate at \(D=p+2r\). [Determinant comparison](floor_of_unit_residual_det.md)

The condition on the full norm of the residual is essential. The matrix with zero diagonal and both off-diagonal entries equal to \(t>0\) has zero diagonal reading on each coordinate and has eigenvalue \(-t\). Its residual on the first unit vector has norm \(t\).

The local consumer instantiates \(L=R_A-P_A\) for the bounded pole and prime perturbation. The decomposition uses bounded operators and introduces no form-domain regularity requirement on the projection of a smooth test. The source of the arithmetic operators is R.A. Jacob Martone, *Exhausting support windows by certified Schur bounds*, 5 December 2026, §§3–6, supplied PDF SHA-256 `81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0`. The Hilbert-space lemma is a local derivation. [Physical specialization](centered_pole_prime_floor.md)

Lean source blob `74693791b11b6c89b60bfb6a4dbd0ad0c8646a41`, SHA-256 `f781172ffe6e097d4437a526e6cbafdf25e64373c7606fb95e8d3e210ddc462d`. Lean v4.34.1, Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`. Target build and fresh module kernel replay against the existing imports passed. The declaration’s transitive axiom audit returned `propext`, `Classical.choice` and `Quot.sound`. Fresh replay of the entire dependency closure and independent analytical review are `NOT_RUN`.
