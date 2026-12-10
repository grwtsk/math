/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! # Correlation budgets for split readout

On a Boolean cube of size `N`, Walsh orthogonality bounds the signed sum of
inner products of two vector families on a rectangle. For a partition of the
`N × N` table, the areas of the transcript rectangles sum to `N²`. A second
application of Cauchy–Schwarz gives the budget for the full partition.
-/

namespace GRWTSK.QuantumComputation.SplitReadoutBudget

open Finset
open scoped BigOperators RealInnerProductSpace

/-- The unnormalized Walsh matrix, with coordinates indexed by a finite type. -/
def walsh {ι : Type*} [Fintype ι] (x y : ι → Bool) : ℝ :=
  ∏ i, if x i && y i then -1 else 1

private theorem walsh_columns {ι : Type*} [Fintype ι] [DecidableEq ι] (y z : ι → Bool) :
    (∑ x, walsh x y * walsh x z) = if y = z then (2 : ℝ) ^ Fintype.card ι else 0 := by
  classical
  let f (i : ι) (b : Bool) : ℝ :=
    (if b && y i then -1 else 1) * (if b && z i then -1 else 1)
  have hcoord (i : ι) : (∑ b, f i b) = if y i = z i then 2 else 0 := by
    cases hy : y i <;> cases hz : z i <;> norm_num [f, Fintype.sum_bool, hy, hz]
  simp only [walsh, ← Finset.prod_mul_distrib]
  change (∑ x : ι → Bool, ∏ i, f i (x i)) = _
  rw [show (∑ x : ι → Bool, ∏ i, f i (x i)) = ∏ i, ∑ b, f i b by
    simpa only [Fintype.piFinset_univ] using
      (Finset.sum_prod_piFinset (s := (Finset.univ : Finset Bool)) (g := f))]
  simp_rw [hcoord]
  split_ifs with h
  · subst z
    simp
  · obtain ⟨i, hi⟩ : ∃ i, y i ≠ z i := Function.ne_iff.mp h
    exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [hi])

/-- Parseval for a Walsh sum with real inner-product-space coefficients
supported on the column set `B`. No finite-dimensional assumption is needed. -/
theorem walsh_vector_energy {ι H : Type*} [Fintype ι] [DecidableEq ι]
    [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (B : Finset (ι → Bool)) (v : (ι → Bool) → H) :
    (∑ x, ‖∑ y ∈ B, walsh x y • v y‖ ^ 2) =
      2 ^ Fintype.card ι * ∑ y ∈ B, ‖v y‖ ^ 2 := by
  classical
  calc
    _ = ∑ x, ∑ y ∈ B, ∑ z ∈ B, walsh x y * walsh x z * ⟪v y, v z⟫ := by
      simp_rw [← real_inner_self_eq_norm_sq, sum_inner, inner_sum, real_inner_smul_left,
        real_inner_smul_right, mul_assoc]
    _ = ∑ y ∈ B, ∑ z ∈ B, (∑ x, walsh x y * walsh x z) * ⟪v y, v z⟫ := by
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro y _
      rw [Finset.sum_comm]
      simp_rw [Finset.sum_mul]
    _ = _ := by
      simp_rw [walsh_columns, ite_mul, zero_mul]
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro y hy
      simp [hy]

/-- A rectangle of area `|A| |B|` supports at most the stated absolute
correlation when the row and column vectors have squared norms at most
`E` and `K`, respectively. The vectors may depend on the rectangle. -/
theorem walsh_rectangle {ι H : Type*} [Fintype ι] [DecidableEq ι]
    [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (A B : Finset (ι → Bool)) (u v : (ι → Bool) → H) {E K : ℝ}
    (hE : 0 ≤ E)
    (hu : ∀ x ∈ A, ‖u x‖ ^ 2 ≤ E) (hv : ∀ y ∈ B, ‖v y‖ ^ 2 ≤ K) :
    |∑ x ∈ A, ∑ y ∈ B, walsh x y * ⟪u x, v y⟫| ≤
      √(2 ^ Fintype.card ι * E * K * (A.card * (B.card : ℝ))) := by
  classical
  let T (x : ι → Bool) := ∑ y ∈ B, walsh x y • v y
  have hrow : (∑ x ∈ A, ‖u x‖ ^ 2) ≤ A.card * E := by
    simpa only [Finset.sum_const, nsmul_eq_mul] using Finset.sum_le_sum hu
  have hcol : (∑ y ∈ B, ‖v y‖ ^ 2) ≤ B.card * K := by
    simpa only [Finset.sum_const, nsmul_eq_mul] using Finset.sum_le_sum hv
  have hT : (∑ x ∈ A, ‖T x‖ ^ 2) ≤ 2 ^ Fintype.card ι * (B.card * K) := calc
    _ ≤ ∑ x, ‖T x‖ ^ 2 := Finset.sum_le_univ_sum_of_nonneg (fun _ => sq_nonneg _)
    _ = _ := walsh_vector_energy B v
    _ ≤ _ := mul_le_mul_of_nonneg_left hcol (by positivity)
  calc
    _ = |∑ x ∈ A, ⟪u x, T x⟫| := by simp_rw [T, inner_sum, real_inner_smul_right]
    _ ≤ ∑ x ∈ A, |⟪u x, T x⟫| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ x ∈ A, ‖u x‖ * ‖T x‖ := Finset.sum_le_sum (fun _ _ => abs_real_inner_le_norm _ _)
    _ ≤ √(∑ x ∈ A, ‖u x‖ ^ 2) * √(∑ x ∈ A, ‖T x‖ ^ 2) :=
      Real.sum_mul_le_sqrt_mul_sqrt A _ _
    _ ≤ √(A.card * E) * √(2 ^ Fintype.card ι * (B.card * K)) := by gcongr
    _ = _ := by rw [← Real.sqrt_mul (by positivity)]; congr 1; ring

/-- For the Boolean cube take `N = 2 ^ n`. The rectangle correlations may
be negative, and the local hypothesis bounds each one only from above. -/
theorem correlation_budget {ι : Type*} (leaves : Finset ι)
    (area corr : ι → ℝ) {N E K γ : ℝ}
    (hN : 0 < N) (hE : 0 ≤ E) (hK : 0 ≤ K) (hγ : 0 ≤ γ)
    (harea : ∀ j ∈ leaves, 0 ≤ area j)
    (harea_sum : ∑ j ∈ leaves, area j ≤ N ^ 2)
    (hlocal : ∀ j ∈ leaves, corr j ≤ √(N * E * K * area j))
    (htotal : γ * N ^ 2 ≤ ∑ j ∈ leaves, corr j) :
    γ ^ 2 * N ≤ leaves.card * E * K := by
  have hsum := htotal.trans (Finset.sum_le_sum hlocal)
  have hsq := pow_le_pow_left₀ (by positivity : 0 ≤ γ * N ^ 2) hsum 2
  have hcs := Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul leaves
    (f := fun _ => N * E * K) (g := area) (r := fun j => √(N * E * K * area j))
    (fun _ _ => by positivity) harea
    (fun j hj => (Real.sq_sqrt (by positivity [harea j hj])).le)
  simp only [Finset.sum_const, nsmul_eq_mul] at hcs
  apply le_of_mul_le_mul_right (a := N ^ 3) _ (by positivity)
  calc
    γ ^ 2 * N * N ^ 3 = (γ * N ^ 2) ^ 2 := by ring
    _ ≤ _ := hsq.trans hcs
    _ ≤ _ := mul_le_mul_of_nonneg_left harea_sum (by positivity)
    _ = leaves.card * E * K * N ^ 3 := by ring

/-- A family of pairwise disjoint rectangles with total Gram correlation
at least `γ N²` incurs the budget `γ² N ≤ L E K`. Partial partitions
are allowed. Each leaf has its own row and column vectors. -/
theorem disjoint_rectangle_budget {ι j H : Type*} [Fintype ι] [DecidableEq ι]
    [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (leaves : Finset j) (A B : j → Finset (ι → Bool))
    (u v : j → (ι → Bool) → H) {E K γ : ℝ}
    (hE : 0 ≤ E) (hK : 0 ≤ K) (hγ : 0 ≤ γ)
    (hu : ∀ l ∈ leaves, ∀ x ∈ A l, ‖u l x‖ ^ 2 ≤ E)
    (hv : ∀ l ∈ leaves, ∀ y ∈ B l, ‖v l y‖ ^ 2 ≤ K)
    (hdisjoint : (leaves : Set j).PairwiseDisjoint (fun l => A l ×ˢ B l))
    (htotal : γ * (2 ^ Fintype.card ι) ^ 2 ≤
      ∑ l ∈ leaves, ∑ x ∈ A l, ∑ y ∈ B l, walsh x y * ⟪u l x, v l y⟫) :
    γ ^ 2 * 2 ^ Fintype.card ι ≤ leaves.card * E * K := by
  classical
  apply correlation_budget leaves (fun l => (A l).card * ((B l).card : ℝ)) _
    (by positivity) hE hK hγ (fun _ _ => by positivity) _ _ htotal
  · have hcount := (leaves.biUnion (fun l => A l ×ˢ B l)).card_le_univ
    rw [Finset.card_biUnion hdisjoint] at hcount
    simp only [Finset.card_product, Fintype.card_prod, Fintype.card_fun,
      Fintype.card_bool, ← sq] at hcount
    exact_mod_cast hcount
  · intro l hl
    exact (le_abs_self _).trans (walsh_rectangle (A l) (B l) (u l) (v l) hE (hu l hl) (hv l hl))

end GRWTSK.QuantumComputation.SplitReadoutBudget
