/- Copyright (c) 2026 grwtsk contributors. Released under MIT license. -/
import GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.BasicLinearAlgebra.FiniteClosedWalkTrace
import Mathlib.LinearAlgebra.Matrix.Charpoly.Eigs

/-!
# Multiplicities in the power traces of a finite return matrix

The closed-walk moment is the power sum of the roots of the *original*
characteristic polynomial. The proof works for Jordan blocks and singular
matrices. The adjacent note gives the local Satake interpretation when
the matrix is invertible.
-/

namespace GRWTSK.Algebra.LinearAlgebra.FiniteClosedWalkTrace

open Polynomial

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Evaluating at the negative matrix makes the linear factor `X + C a`
give exactly the characteristic polynomial at `a`. Splitting then extends
the determinant identity to every polynomial. -/
private theorem det_aeval_neg (A : Matrix V V ℂ) (p : ℂ[X]) :
    (aeval (-A) p).det = (A.charpoly.roots.map (fun z => p.eval (-z))).prod := by
  classical
  have hcard : A.charpoly.roots.card = Fintype.card V := by
    rw [← (IsAlgClosed.splits A.charpoly).natDegree_eq_card_roots, Matrix.charpoly_natDegree_eq_dim]
  have hp := IsAlgClosed.splits p
  induction hp using Submonoid.closure_induction with
  | mem q hq =>
    rcases hq with ⟨a, rfl⟩ | ⟨a, rfl⟩
    · simp [Matrix.algebraMap_eq_diagonal, hcard]
    · simpa [sub_eq_add_neg, add_comm, Matrix.algebraMap_eq_diagonal, Matrix.scalar_apply,
        Pi.algebraMap_def] using
        (A.eval_charpoly a).symm.trans
          ((IsAlgClosed.splits A.charpoly).eval_eq_prod_roots_of_monic A.charpoly_monic a)
  | one => simp
  | mul f g _ _ hf hg =>
    simp [Matrix.det_mul, hf, hg, Multiset.prod_map_mul]

/-- Powering the original matrix powers every root with its algebraic
multiplicity, including when different roots acquire the same power. -/
theorem roots_charpoly_pow (A : Matrix V V ℂ) (m : ℕ) :
    (A ^ m).charpoly.roots = A.charpoly.roots.map (fun z => z ^ m) := by
  classical
  let roots := A.charpoly.roots.map (fun z => z ^ m)
  have hc : (A ^ m).charpoly = (roots.map (X - C ·)).prod := by
    apply Polynomial.funext
    intro t
    have hd := det_aeval_neg A (C t - (-X) ^ m)
    simp only [map_sub, map_pow, map_neg, aeval_C, aeval_X, neg_neg, eval_sub,
      eval_C, eval_pow, eval_neg, eval_X] at hd
    simpa only [eval_sub, eval_C, eval_X, Matrix.eval_charpoly, Matrix.algebraMap_eq_diagonal,
      Pi.algebraMap_def, Matrix.scalar_apply, roots, eval_multiset_prod, Multiset.map_map,
      Function.comp_def, Algebra.algebraMap_self_apply] using
      hd
  rw [hc, roots_multiset_prod_X_sub_C]

/-- Recover the weighted closed-walk observation at every length from the
original matrix's multiset of eigenvalues. -/
theorem closedWalkMoment_eq_eigenvalue_power_sum (A : Matrix V V ℂ) (m : ℕ) :
    closedWalkMoment A m = (A.charpoly.roots.map (fun z => z ^ m)).sum := by
  rw [closedWalkMoment_eq_trace, Matrix.trace_eq_sum_roots_charpoly, roots_charpoly_pow]

end GRWTSK.Algebra.LinearAlgebra.FiniteClosedWalkTrace
