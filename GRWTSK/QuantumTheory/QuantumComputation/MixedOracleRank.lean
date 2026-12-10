import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Tactic.Abel

/-!
# Rank of the difference of two oracle computations

Replacing one factor of an ordered matrix product can change its rank distance
by at most the rank of the difference of those factors. Thus a sequence of
`q` queries with per-query rank difference at most `r` agrees on a subspace
of codimension at most `q * r`, including after restriction to an initial
support. The matrices need not be unitary. The density-operator and measurement
steps in a mixed-state discrimination argument are separate from this lemma.
-/

namespace GRWTSK.QuantumComputation.MixedOracleRank

open Matrix Module

variable {K ι : Type*} [Field K] [Fintype ι]

private theorem rank_sum_le (A B : Matrix ι ι K) :
    (A + B).rank ≤ A.rank + B.rank := by
  unfold Matrix.rank
  rw [Matrix.mulVecLin_add]
  apply (Submodule.finrank_mono _).trans
    (Submodule.finrank_add_le_finrank_add_finrank A.mulVecLin.range B.mulVecLin.range)
  rintro _ ⟨x, rfl⟩
  exact Submodule.add_mem_sup ⟨x, rfl⟩ ⟨x, rfl⟩

/-- A change to each factor costs at most the sum of their rank distances. -/
theorem rank_mul_sub_mul_le (A B C D : Matrix ι ι K) :
    (A * C - B * D).rank ≤ (A - B).rank + (C - D).rank := by
  have expand : A * C - B * D = (A - B) * C + B * (C - D) := by
    rw [sub_mul, mul_sub]
    abel
  rw [expand]
  exact (rank_sum_le _ _).trans
    (Nat.add_le_add (Matrix.rank_mul_le_left _ _) (Matrix.rank_mul_le_right _ _))

/-- The paired lists retain the order of the gates in each complete product. -/
theorem rank_prod_sub_prod_le [DecidableEq ι] (steps : List (Matrix ι ι K × Matrix ι ι K)) (r : ℕ)
    (h : ∀ p ∈ steps, (p.1 - p.2).rank ≤ r) :
    ((steps.map Prod.fst).prod - (steps.map Prod.snd).prod).rank ≤ steps.length * r := by
  induction steps with
  | nil => simp
  | cons p tail ih =>
    have hp := h p (by simp)
    have ht := ih (fun s hs => h s (List.mem_cons_of_mem _ hs))
    simp only [List.map_cons, List.prod_cons, List.length_cons, Nat.succ_mul]
    exact (rank_mul_sub_mul_le _ _ _ _).trans
      ((Nat.add_le_add hp ht).trans_eq (Nat.add_comm _ _))

/-- Shared query-independent left and right interleavers preserve a rank bound. -/
theorem rank_interleaved_sub_le (L R A B : Matrix ι ι K) :
    (L * A * R - L * B * R).rank ≤ (A - B).rank := by
  rw [← sub_mul, ← mul_sub]
  exact (Matrix.rank_mul_le_left _ _).trans (Matrix.rank_mul_le_right _ _)

/-- On an arbitrary initial support `S`, the kernel consists of the vectors on
which the two complete products agree. Its codimension in `S` is at most `q*r`. -/
theorem support_finrank_le_ker_add_queries [DecidableEq ι] (steps : List (Matrix ι ι K × Matrix ι ι K))
    (r : ℕ) (h : ∀ p ∈ steps, (p.1 - p.2).rank ≤ r) (S : Submodule K (ι → K)) :
    finrank K S ≤ finrank K (LinearMap.ker
      (((steps.map Prod.fst).prod - (steps.map Prod.snd).prod).mulVecLin.comp S.subtype)) +
        steps.length * r := by
  let M := (steps.map Prod.fst).prod - (steps.map Prod.snd).prod
  let f := M.mulVecLin.comp S.subtype
  have himage : finrank K f.range ≤ M.rank :=
    Submodule.finrank_mono (LinearMap.range_comp_le_range S.subtype M.mulVecLin)
  calc
    finrank K S = finrank K f.ker + finrank K f.range := by
      rw [Nat.add_comm, f.finrank_range_add_finrank_ker]
    _ ≤ _ := Nat.add_le_add_left (himage.trans (rank_prod_sub_prod_le steps r h)) _

end GRWTSK.QuantumComputation.MixedOracleRank
