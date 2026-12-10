/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Algebra.Order.Star.Real
import Mathlib.Tactic

/-!
# The complete five-state fourth-difference Gram identity

This module connects the actual centered five-point coefficient vector to
the last state of a normalized forward-difference Gram matrix. All twenty-five
entries of the original Gram matrix participate in its quadratic form.
The identities are algebraic and do not assert any small arithmetic energy.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram

open Matrix
open scoped BigOperators

universe u
variable {ι : Type u} [Fintype ι]

/-- The complete fourth-difference coefficient vector in sample order. -/
def coefficients : Fin 5 → ℝ := ![1, -4, 6, -4, 1]

/-- The entire coefficient matrix from (35), including its mixed signs. -/
def coefficientMatrix : Matrix (Fin 5) (Fin 5) ℝ :=
  fun i j => coefficients i * coefficients j

theorem full_signed_matrix_identity (K : Matrix (Fin 5) (Fin 5) ℝ) :
    (∑ i, ∑ j, coefficientMatrix i j * K i j) =
      coefficients ⬝ᵥ (K *ᵥ coefficients) := by
  simp only [Matrix.mulVec, dotProduct, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i hi
  apply Finset.sum_congr rfl
  intro j hj
  unfold coefficientMatrix
  ring

/-- A real Gram matrix with the original row multiplier. -/
def gram (M : ℝ) (Y : Matrix ι (Fin 5) ℝ) : Matrix (Fin 5) (Fin 5) ℝ :=
  M • (Y.transpose * Y)

theorem gram_entry (M : ℝ) (Y : Matrix ι (Fin 5) ℝ) (i j : Fin 5) :
    gram M Y i j = M * ∑ m, Y m i * Y m j := by
  simp [gram, Matrix.mul_apply]

theorem gram_posSemidef (M : ℝ) (hM : 0 ≤ M) (Y : Matrix ι (Fin 5) ℝ) :
    (gram M Y).PosSemidef := by
  have ht : Y.conjTranspose = Y.transpose := by
    ext i j
    rfl
  unfold gram
  rw [← ht]
  exact (Matrix.posSemidef_conjTranspose_mul_self Y).smul hM

/-- The full quadratic form of a Gram matrix is the original row energy. -/
theorem gram_quadratic (M : ℝ) (Y : Matrix ι (Fin 5) ℝ) (c : Fin 5 → ℝ) :
    c ⬝ᵥ (gram M Y *ᵥ c) = M * ∑ m, ((Y *ᵥ c) m) ^ 2 := by
  unfold gram
  rw [Matrix.smul_mulVec, dotProduct_smul]
  change M * (c ⬝ᵥ ((Y.transpose * Y) *ᵥ c)) = _
  rw [← Matrix.mulVec_mulVec, Matrix.dotProduct_transpose_mulVec]
  simp only [dotProduct, pow_two]

/-- All states use normalized forward differences of the same five samples.
For a finite state index k, later samples j>k are absent from that state. -/
def normalizedState (h : ℝ) (y : Fin 5 → ℝ) (k : Fin 5) : ℝ :=
  (h⁻¹) ^ k.val * ∑ j : Fin 5,
    if j.val ≤ k.val then
      (-1 : ℝ) ^ (k.val - j.val) * (Nat.choose k.val j.val : ℝ) * y j
    else 0

def normalizedSamples (h : ℝ) (Y : Matrix ι (Fin 5) ℝ) : Matrix ι (Fin 5) ℝ :=
  fun m k => normalizedState h (Y m) k

/-- The last state is the complete centered five-point combination. -/
theorem normalizedState_four (h : ℝ) (y : Fin 5 → ℝ) :
    normalizedState h y 4 = (h⁻¹) ^ 4 *
      (y 0 - 4 * y 1 + 6 * y 2 - 4 * y 3 + y 4) := by
  unfold normalizedState
  congr 1
  norm_num [Fin.sum_univ_succ, Nat.choose]
  ring

omit [Fintype ι] in
theorem mulVec_coefficients (Y : Matrix ι (Fin 5) ℝ) (m : ι) :
    (Y *ᵥ coefficients) m =
      Y m 0 - 4 * Y m 1 + 6 * Y m 2 - 4 * Y m 3 + Y m 4 := by
  norm_num [Matrix.mulVec, dotProduct, coefficients, Fin.sum_univ_succ]
  ring

omit [Fintype ι] in
theorem normalizedSamples_four (h : ℝ) (Y : Matrix ι (Fin 5) ℝ) (m : ι) :
    normalizedSamples h Y m 4 = (h⁻¹) ^ 4 * (Y *ᵥ coefficients) m := by
  rw [mulVec_coefficients]
  exact normalizedState_four h (Y m)

/-- The exact Equation (38) energy identity. No arithmetic estimate is used.
With positive mesh, `(h⁻¹)^8` is the usual `h^(-8)`. -/
theorem fourth_energy_identity (M h : ℝ) (Y : Matrix ι (Fin 5) ℝ) :
    gram M (normalizedSamples h Y) 4 4 =
      (h⁻¹) ^ 8 * (coefficients ⬝ᵥ (gram M Y *ᵥ coefficients)) := by
  rw [gram_entry, gram_quadratic]
  simp_rw [normalizedSamples_four]
  calc
    M * ∑ m, ((h⁻¹) ^ 4 * (Y *ᵥ coefficients) m) *
        ((h⁻¹) ^ 4 * (Y *ᵥ coefficients) m) =
      M * ∑ m, (h⁻¹) ^ 8 * ((Y *ᵥ coefficients) m) ^ 2 := by
        congr 1
        apply Finset.sum_congr rfl
        intro m hm
        ring
    _ = _ := by rw [← Finset.mul_sum]; ring

/-- An equivalent form without inverse powers, on the actual nonzero mesh. -/
theorem fourth_energy_identity_mul (M h : ℝ) (hh : h ≠ 0)
    (Y : Matrix ι (Fin 5) ℝ) :
    coefficients ⬝ᵥ (gram M Y *ᵥ coefficients) =
      h ^ 8 * gram M (normalizedSamples h Y) 4 4 := by
  rw [fourth_energy_identity]
  field_simp

/-- A target bound transfers exactly to the complete quadratic form with
its h^8 scaling. It cannot follow from treating only the diagonal of K. -/
theorem fourth_energy_bound_iff (M h B : ℝ) (hh : 0 < h)
    (Y : Matrix ι (Fin 5) ℝ) :
    gram M (normalizedSamples h Y) 4 4 ≤ B ↔
      coefficients ⬝ᵥ (gram M Y *ᵥ coefficients) ≤ h ^ 8 * B := by
  rw [fourth_energy_identity_mul M h hh.ne' Y]
  exact (mul_le_mul_iff_right₀ (pow_pos hh 8)).symm

/-- The Gram matrix of all five normalized states is positive semidefinite. -/
theorem normalizedGram_posSemidef (M h : ℝ) (hM : 0 ≤ M)
    (Y : Matrix ι (Fin 5) ℝ) :
    (gram M (normalizedSamples h Y)).PosSemidef :=
  gram_posSemidef M hM _

end GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram
