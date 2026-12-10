/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Matrix.PosDef
import Mathlib.Algebra.Order.Star.Real
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.Tactic

/-!
# A regularized Gram determinant controls its retained energy

For a real positive semidefinite five by five matrix, regularizing the first
four directions leaves a determinant quantitatively equivalent to the last
diagonal entry. The proof uses the actual positive semidefinite matrix and
its scalar Schur complement, including the singular last-entry case.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.RegularizedGramEnergy

open Matrix
open scoped Matrix

private theorem det_conjugate {n : Type*} [Fintype n] [DecidableEq n]
    (U : Matrix.unitaryGroup n ℝ) (M : Matrix n n ℝ) :
    (Unitary.conjStarAlgAut ℝ _ U M).det = M.det := by
  simp only [Unitary.conjStarAlgAut_apply, det_mul]
  have hu : (U : Matrix n n ℝ).det * (star (U : Matrix n n ℝ)).det = 1 := by
    rw [← det_mul]
    simp
  calc
    (U : Matrix n n ℝ).det * M.det * (star (U : Matrix n n ℝ)).det =
      ((U : Matrix n n ℝ).det * (star (U : Matrix n n ℝ)).det) * M.det := by ring
    _ = M.det := by rw [hu, one_mul]

private theorem det_add_scalar_eq_product {n : Type*} [Fintype n] [DecidableEq n]
    {S : Matrix n n ℝ} (hS : S.PosSemidef) (lam : ℝ) :
    (S + lam • (1 : Matrix n n ℝ)).det =
      ∏ i, (hS.isHermitian.eigenvalues i + lam) := by
  have hs := hS.isHermitian.spectral_theorem
  have he : S + lam • (1 : Matrix n n ℝ) =
      Unitary.conjStarAlgAut ℝ _ hS.isHermitian.eigenvectorUnitary
        (Matrix.diagonal hS.isHermitian.eigenvalues + lam • (1 : Matrix n n ℝ)) := by
    rw [map_add, map_smul, map_one]
    simpa using congrArg (fun M : Matrix n n ℝ => M + lam • (1 : Matrix n n ℝ)) hs
  rw [he, det_conjugate]
  have hd : Matrix.diagonal hS.isHermitian.eigenvalues + lam • (1 : Matrix n n ℝ) =
      Matrix.diagonal (fun i => hS.isHermitian.eigenvalues i + lam) := by
    ext i j
    by_cases hij : i = j <;> simp [hij]
  rw [hd, Matrix.det_diagonal]

/-- Spectral bounds using the trace of a positive semidefinite matrix. -/
theorem det_add_scalar_bounds {n : Type*} [Fintype n] [DecidableEq n]
    {S : Matrix n n ℝ} (hS : S.PosSemidef) {lam T : ℝ}
    (hlam : 0 ≤ lam) (hT : S.trace ≤ T) :
    lam ^ Fintype.card n ≤ (S + lam • (1 : Matrix n n ℝ)).det ∧
      (S + lam • (1 : Matrix n n ℝ)).det ≤ (lam + T) ^ Fintype.card n := by
  have ht : S.trace = ∑ i, hS.isHermitian.eigenvalues i := by
    simpa using hS.isHermitian.trace_eq_sum_eigenvalues
  have heig (i : n) : hS.isHermitian.eigenvalues i ≤ T := by
    apply le_trans _ hT
    rw [ht]
    exact Finset.single_le_sum (fun j _ => hS.eigenvalues_nonneg j) (Finset.mem_univ i)
  rw [det_add_scalar_eq_product hS]
  constructor
  · calc
      lam ^ Fintype.card n = ∏ _i : n, lam := by simp
      _ ≤ ∏ i, (hS.isHermitian.eigenvalues i + lam) := by
        apply Finset.prod_le_prod₀ (fun _ _ => hlam)
        intro i _
        linarith [hS.eigenvalues_nonneg i]
  · calc
      ∏ i, (hS.isHermitian.eigenvalues i + lam) ≤ ∏ _i : n, (lam + T) := by
        apply Finset.prod_le_prod₀
        · intro i _
          exact add_nonneg (hS.eigenvalues_nonneg i) hlam
        · intro i _
          linarith [heig i]
      _ = (lam + T) ^ Fintype.card n := by simp

/-- A real symmetric block matrix with a scalar final block. -/
def block {n : Type*} (A : Matrix n n ℝ) (z : n → ℝ) (d : ℝ) :
    Matrix (n ⊕ Fin 1) (n ⊕ Fin 1) ℝ :=
  Matrix.fromBlocks A (fun i _ => z i) (fun _ j => z j) (Matrix.diagonal fun _ => d)

/-- The scalar Schur complement, meaningful without any invertibility of `A`. -/
def scalarSchur {n : Type*} (A : Matrix n n ℝ) (z : n → ℝ) (d : ℝ) : Matrix n n ℝ :=
  A - d⁻¹ • Matrix.vecMulVec z z

private theorem scalar_matrix_inv {d : ℝ} (hd : d ≠ 0) :
    (Matrix.diagonal (fun _ : Fin 1 => d))⁻¹ = Matrix.diagonal (fun _ : Fin 1 => d⁻¹) := by
  apply Matrix.inv_eq_right_inv
  ext i j
  fin_cases i
  fin_cases j
  simp [Matrix.mul_apply, hd]

private theorem schur_psd {n : Type*} [Fintype n] [DecidableEq n]
    {A : Matrix n n ℝ} {z : n → ℝ} {d : ℝ}
    (hH : (block A z d).PosSemidef) (hd : 0 < d) :
    (scalarSchur A z d).PosSemidef := by
  let D : Matrix (Fin 1) (Fin 1) ℝ := Matrix.diagonal fun _ => d
  let B : Matrix n (Fin 1) ℝ := fun i _ => z i
  have hD : D.PosDef := Matrix.PosDef.diagonal (fun _ => hd)
  let _ : Invertible D := hD.isUnit.invertible
  have hblock : (Matrix.fromBlocks A B Bᴴ D).PosSemidef := by
    have hB : Bᴴ = (fun (_ : Fin 1) j => z j) := by rfl
    rw [hB]
    exact hH
  have hs := (hD.fromBlocks₂₂ A B).mp hblock
  have hiD : D⁻¹ = Matrix.diagonal (fun _ : Fin 1 => d⁻¹) := scalar_matrix_inv hd.ne'
  convert hs using 1
  ext i j
  change A i j - d⁻¹ * (z i * z j) = A i j - (B * D⁻¹ * Bᴴ) i j
  rw [hiD, Matrix.mul_apply, Fin.sum_univ_one, Matrix.mul_apply, Fin.sum_univ_one]
  change A i j - d⁻¹ * (z i * z j) = A i j - z i * d⁻¹ * z j
  ring

private theorem schur_trace_le {n : Type*} [Fintype n]
    (A : Matrix n n ℝ) (z : n → ℝ) {d : ℝ} (hd : 0 ≤ d) :
    (scalarSchur A z d).trace ≤ A.trace := by
  apply Finset.sum_le_sum
  intro i _
  change A i i - d⁻¹ * (z i * z i) ≤ A i i
  exact sub_le_self _ (mul_nonneg (inv_nonneg.mpr hd) (mul_self_nonneg _))

private theorem determinant_schur {n : Type*} [Fintype n] [DecidableEq n]
    (A : Matrix n n ℝ) (z : n → ℝ) {d : ℝ} (hd : 0 < d) (lam : ℝ) :
    (block (A + lam • 1) z d).det =
      d * (scalarSchur A z d + lam • (1 : Matrix n n ℝ)).det := by
  let D : Matrix (Fin 1) (Fin 1) ℝ := Matrix.diagonal fun _ => d
  let B : Matrix n (Fin 1) ℝ := fun i _ => z i
  let C : Matrix (Fin 1) n ℝ := fun _ j => z j
  have hD : D.PosDef := Matrix.PosDef.diagonal (fun _ => hd)
  let _ : Invertible D := hD.isUnit.invertible
  change (Matrix.fromBlocks (A + lam • 1) B C D).det = _
  rw [Matrix.det_fromBlocks₂₂]
  have hdD : D.det = d := by simp [D]
  have hiD : D⁻¹ = Matrix.diagonal (fun _ : Fin 1 => d⁻¹) := scalar_matrix_inv hd.ne'
  rw [hdD]
  congr 1
  congr 1
  ext i j
  change (A + lam • 1) i j - (B * ⅟D * C) i j =
    (A - d⁻¹ • Matrix.vecMulVec z z + lam • 1) i j
  rw [invOf_eq_nonsing_inv, hiD, Matrix.mul_apply, Fin.sum_univ_one,
    Matrix.mul_apply, Fin.sum_univ_one]
  change A i j + lam * (1 : Matrix n n ℝ) i j - z i * d⁻¹ * z j =
    A i j - d⁻¹ * (z i * z j) + lam * (1 : Matrix n n ℝ) i j
  ring

private theorem block_det_zero_of_zero_corner {n : Type*} [Fintype n] [DecidableEq n]
    {A : Matrix n n ℝ} {z : n → ℝ} (hH : (block A z 0).PosSemidef) (lam : ℝ) :
    (block (A + lam • 1) z 0).det = 0 := by
  let v : n ⊕ Fin 1 → ℝ := Pi.single (Sum.inr 0) 1
  have hv : star v ⬝ᵥ (block A z 0) *ᵥ v = 0 := by
    simp [v, block, Matrix.fromBlocks]
  have hzero := hH.dotProduct_mulVec_zero_iff.mp hv
  have hz : z = 0 := by
    ext i
    have hi := congrFun hzero (Sum.inl i)
    simpa [v, block, Matrix.fromBlocks] using hi
  rw [hz]
  change (Matrix.fromBlocks (A + lam • 1) (0 : Matrix n (Fin 1) ℝ)
    (0 : Matrix (Fin 1) n ℝ) (Matrix.diagonal (0 : Fin 1 → ℝ))).det = 0
  rw [Matrix.diagonal_zero', Matrix.det_fromBlocks_zero₂₁]
  simp

/-- The actual regularized block determinant is controlled on both sides by
its unregularized final diagonal entry, including a singular zero corner. -/
theorem block_comparison {A : Matrix (Fin 4) (Fin 4) ℝ} {z : Fin 4 → ℝ} {d lam : ℝ}
    (hH : (block A z d).PosSemidef) (hlam : 0 < lam) :
    d * lam ^ 4 ≤ (block (A + lam • 1) z d).det ∧
      (block (A + lam • 1) z d).det ≤ d * (lam + A.trace) ^ 4 := by
  have hd : 0 ≤ d := by
    simpa [block, Matrix.fromBlocks] using (hH.diag_nonneg (i := Sum.inr 0))
  rcases eq_or_lt_of_le hd with hd0 | hdpos
  · subst d
    rw [block_det_zero_of_zero_corner hH]
    simp
  · have hs := schur_psd hH hdpos
    obtain ⟨hl, hu⟩ := det_add_scalar_bounds hs hlam.le (schur_trace_le A z hdpos.le)
    simp only [Fintype.card_fin] at hl hu
    rw [determinant_schur A z hdpos]
    exact ⟨mul_le_mul_of_nonneg_left hl hd, mul_le_mul_of_nonneg_left hu hd⟩

/-- The four leading rows and columns, with the original ordering. -/
def leadingBlock (H : Matrix (Fin 5) (Fin 5) ℝ) : Matrix (Fin 4) (Fin 4) ℝ :=
  H.submatrix Fin.castSucc Fin.castSucc

/-- The four entries coupling the leading block to the retained final state. -/
def lastColumn (H : Matrix (Fin 5) (Fin 5) ℝ) : Fin 4 → ℝ := fun i => H i.castSucc 4

/-- Exactly `diag(1,1,1,1,0)`. -/
def P4 : Matrix (Fin 5) (Fin 5) ℝ := Matrix.diagonal fun i => if i = 4 then 0 else 1

private abbrev splitFive : Fin 4 ⊕ Fin 1 ≃ Fin 5 := finSumFinEquiv

private theorem reindex_block {H : Matrix (Fin 5) (Fin 5) ℝ} (hH : H.PosSemidef) :
    H.submatrix splitFive splitFive = block (leadingBlock H) (lastColumn H) (H 4 4) := by
  ext i j
  rcases i with i | i <;> rcases j with j | j
  · rfl
  · fin_cases j
    rfl
  · fin_cases i
    change H 4 j.castSucc = H j.castSucc 4
    simpa using hH.isHermitian.apply j.castSucc 4
  · fin_cases i
    fin_cases j
    rfl

private theorem reindex_P4 : P4.submatrix splitFive splitFive =
    block (1 : Matrix (Fin 4) (Fin 4) ℝ) 0 0 := by
  ext i j
  rcases i with i | i <;> rcases j with j | j <;>
    fin_cases i <;> fin_cases j <;>
    norm_num [P4, splitFive, block, Matrix.fromBlocks, Matrix.submatrix, finSumFinEquiv]

private theorem reindex_regularized {H : Matrix (Fin 5) (Fin 5) ℝ} (hH : H.PosSemidef)
    (lam : ℝ) :
    (H + lam • P4).submatrix splitFive splitFive =
      block (leadingBlock H + lam • 1) (lastColumn H) (H 4 4) := by
  change H.submatrix splitFive splitFive + lam • P4.submatrix splitFive splitFive = _
  rw [reindex_block hH, reindex_P4]
  ext i j
  rcases i with i | i <;> rcases j with j | j <;>
    simp [block, Matrix.fromBlocks]

/-- Unnormalized comparison for an arbitrary real PSD five by five matrix. -/
theorem regularized_comparison {H : Matrix (Fin 5) (Fin 5) ℝ} {lam : ℝ}
    (hH : H.PosSemidef) (hlam : 0 < lam) :
    H 4 4 * lam ^ 4 ≤ (H + lam • P4).det ∧
      (H + lam • P4).det ≤ H 4 4 * (lam + (leadingBlock H).trace) ^ 4 := by
  have hb : (block (leadingBlock H) (lastColumn H) (H 4 4)).PosSemidef := by
    rw [← reindex_block hH]
    exact hH.submatrix splitFive
  rw [← Matrix.det_submatrix_equiv_self splitFive (H + lam • P4), reindex_regularized hH lam]
  exact block_comparison hb hlam

/-- The normalized determinant retains exactly the last energy up to a
relative error controlled by the trace of the other four states. -/
theorem normalized_comparison {H : Matrix (Fin 5) (Fin 5) ℝ} {lam : ℝ}
    (hH : H.PosSemidef) (hlam : 0 < lam) :
    H 4 4 ≤ (H + lam • P4).det / lam ^ 4 ∧
      (H + lam • P4).det / lam ^ 4 ≤
        (1 + (leadingBlock H).trace / lam) ^ 4 * H 4 4 := by
  obtain ⟨hl, hu⟩ := regularized_comparison hH hlam
  refine ⟨(le_div_iff₀ (pow_pos hlam 4)).mpr hl, ?_⟩
  apply (div_le_iff₀ (pow_pos hlam 4)).mpr
  convert hu using 1
  field_simp

private theorem fourth_power_error {t : ℝ} (ht : 0 ≤ t) (ht1 : t ≤ 1) :
    (1 + t) ^ 4 - 1 ≤ 15 * t := by
  have ht2 : t ^ 2 ≤ t := by nlinarith
  have ht3 : t ^ 3 ≤ t := by
    calc t ^ 3 = t ^ 2 * t := by ring
         _ ≤ t * t := mul_le_mul_of_nonneg_right ht2 ht
         _ ≤ t := by nlinarith
  have ht4 : t ^ 4 ≤ t := by
    calc t ^ 4 = t ^ 3 * t := by ring
         _ ≤ t * t := mul_le_mul_of_nonneg_right ht3 ht
         _ ≤ t := by nlinarith
  nlinarith

/-- An explicit first-order error budget when the regularizer dominates
the leading trace. -/
theorem normalized_error {H : Matrix (Fin 5) (Fin 5) ℝ} {lam : ℝ}
    (hH : H.PosSemidef) (hlam : 0 < lam) (htrace : (leadingBlock H).trace ≤ lam) :
    0 ≤ (H + lam • P4).det / lam ^ 4 - H 4 4 ∧
      (H + lam • P4).det / lam ^ 4 - H 4 4 ≤
        15 * H 4 4 * (leadingBlock H).trace / lam := by
  have hd : 0 ≤ H 4 4 := hH.diag_nonneg
  have ht : 0 ≤ (leadingBlock H).trace := (hH.submatrix Fin.castSucc).trace_nonneg
  have hratio0 : 0 ≤ (leadingBlock H).trace / lam := div_nonneg ht hlam.le
  have hratio1 : (leadingBlock H).trace / lam ≤ 1 := (div_le_one hlam).mpr htrace
  obtain ⟨hl, hu⟩ := normalized_comparison hH hlam
  refine ⟨sub_nonneg.mpr hl, ?_⟩
  calc
    (H + lam • P4).det / lam ^ 4 - H 4 4 ≤
        H 4 4 * ((1 + (leadingBlock H).trace / lam) ^ 4 - 1) := by nlinarith
    _ ≤ H 4 4 * (15 * ((leadingBlock H).trace / lam)) :=
      mul_le_mul_of_nonneg_left (fourth_power_error hratio0 hratio1) hd
    _ = 15 * H 4 4 * (leadingBlock H).trace / lam := by ring

/-- An independent collision error makes a bound on the signed remainder
necessary for a bound on the normalized regularized determinant. -/
theorem signed_remainder_necessary {H : Matrix (Fin 5) (Fin 5) ℝ} {lam R err : ℝ}
    (hH : H.PosSemidef) (hlam : 0 < lam) (hcollision : |H 4 4 - R| ≤ err) :
    |R| ≤ (H + lam • P4).det / lam ^ 4 + err := by
  have hd : 0 ≤ H 4 4 := hH.diag_nonneg
  have hl := (normalized_comparison hH hlam).1
  have ht := abs_sub_le R (H 4 4) 0
  rw [sub_zero, sub_zero, abs_of_nonneg hd, abs_sub_comm R (H 4 4)] at ht
  linarith

/-- The normalized determinant equals the signed remainder up to the sum
of the explicit regularization error and an independently bounded collision. -/
theorem signed_remainder_transfer {H : Matrix (Fin 5) (Fin 5) ℝ} {lam R err : ℝ}
    (hH : H.PosSemidef) (hlam : 0 < lam) (htrace : (leadingBlock H).trace ≤ lam)
    (hcollision : |H 4 4 - R| ≤ err) :
    |(H + lam • P4).det / lam ^ 4 - R| ≤
      15 * H 4 4 * (leadingBlock H).trace / lam + err := by
  obtain ⟨he0, he⟩ := normalized_error hH hlam htrace
  have ht := abs_sub_le ((H + lam • P4).det / lam ^ 4) (H 4 4) R
  rw [abs_of_nonneg he0] at ht
  linarith

/-- Substitution of the source's coarse energy and trace scales. The only
growth condition on the constants is `C2 ≤ L^39`, ensuring trace domination. -/
theorem logarithmic_error_budget {H : Matrix (Fin 5) (Fin 5) ℝ}
    {C1 C2 X L : ℝ} (hH : H.PosSemidef) (hC1 : 0 ≤ C1)
    (hX : 0 < X) (hL : 1 ≤ L) (hgrowth : C2 ≤ L ^ 39)
    (hd : H 4 4 ≤ C1 * X ^ 2 * L ^ 11)
    (ht : (leadingBlock H).trace ≤ C2 * X ^ 2 * L ^ 21) :
    0 ≤ (H + (X ^ 2 * L ^ 60) • P4).det / (X ^ 2 * L ^ 60) ^ 4 - H 4 4 ∧
      (H + (X ^ 2 * L ^ 60) • P4).det / (X ^ 2 * L ^ 60) ^ 4 - H 4 4 ≤
        15 * C1 * C2 * X ^ 2 / L ^ 28 := by
  have hLp : 0 < L := by linarith
  have hlam : 0 < X ^ 2 * L ^ 60 := by positivity
  have htrace : (leadingBlock H).trace ≤ X ^ 2 * L ^ 60 := by
    calc
      (leadingBlock H).trace ≤ C2 * X ^ 2 * L ^ 21 := ht
      _ ≤ L ^ 39 * X ^ 2 * L ^ 21 := by
        exact mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_right hgrowth (sq_nonneg X)) (by positivity)
      _ = X ^ 2 * L ^ 60 := by ring
  obtain ⟨he0, he⟩ := normalized_error hH hlam htrace
  refine ⟨he0, he.trans ?_⟩
  have ht0 : 0 ≤ (leadingBlock H).trace := (hH.submatrix Fin.castSucc).trace_nonneg
  have hnum : 15 * H 4 4 * (leadingBlock H).trace ≤
      15 * (C1 * X ^ 2 * L ^ 11) * (C2 * X ^ 2 * L ^ 21) :=
    mul_le_mul (mul_le_mul_of_nonneg_left hd (by norm_num)) ht ht0 (by positivity)
  calc
    15 * H 4 4 * (leadingBlock H).trace / (X ^ 2 * L ^ 60) ≤
        15 * (C1 * X ^ 2 * L ^ 11) * (C2 * X ^ 2 * L ^ 21) / (X ^ 2 * L ^ 60) :=
      div_le_div_of_nonneg_right hnum hlam.le
    _ = 15 * C1 * C2 * X ^ 2 / L ^ 28 := by
      field_simp

end GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.RegularizedGramEnergy
