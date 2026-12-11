/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesMomentMatrix
import Mathlib.Algebra.BigOperators.Fin

/-!
# Variational optimality and monotone order of the constructed gamma compression

The moment inverse is the maximizer of the completed-square lower functional
over all polynomial predictors of the prescribed degree. Appending a zero
coefficient preserves the polynomial, so increasing the matrix size increases
the actual gamma compression. These results apply to the constructed countable
gamma moment pencil and do not assume Gaussian nodes, moment matching, or the
desired order relation as hypotheses.
-/

namespace GRWTSK.WeilStieltjesCompressionOrder

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open GRWTSK.WeilStieltjesMomentMatrix
open Matrix
open scoped BigOperators

noncomputable section

/-- The real matrix completed-square identity at a normal-equation solution. -/
theorem matrix_completed_square {m : ℕ} {A : Matrix (Fin m) (Fin m) ℝ}
    {b q : Fin m → ℝ} (hA : A.IsHermitian) (hnormal : A *ᵥ q = b)
    (c : Fin m → ℝ) :
    (c-q) ⬝ᵥ (A *ᵥ (c-q)) =
      c ⬝ᵥ (A *ᵥ c)-2*(b ⬝ᵥ c)+b ⬝ᵥ q := by
  have hsym : q ⬝ᵥ (A *ᵥ c) = c ⬝ᵥ (A *ᵥ q) := by
    simpa only [star_trivial] using hA.star_dotProduct_mulVec_comm q c
  rw [Matrix.mulVec_sub, sub_dotProduct, dotProduct_sub, dotProduct_sub,
    hsym, hnormal, dotProduct_comm c b, dotProduct_comm q b]
  ring

/-- A positive semidefinite pencil makes the normal solution variationally optimal. -/
theorem matrix_variational_le {m : ℕ} {A : Matrix (Fin m) (Fin m) ℝ}
    {b q : Fin m → ℝ} (hA : A.PosSemidef) (hnormal : A *ᵥ q = b)
    (c : Fin m → ℝ) :
    2*(b ⬝ᵥ c)-c ⬝ᵥ (A *ᵥ c) ≤ b ⬝ᵥ q := by
  have hnonneg := hA.dotProduct_mulVec_nonneg (c-q)
  simp only [star_trivial] at hnonneg
  rw [matrix_completed_square hA.isHermitian hnormal c] at hnonneg
  linarith

/-- The constructed compression is the trial functional at its own predictor. -/
theorem compression_eq_trial {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) :
    compression J m x =
      trial (weight J) (node J)
        (fun i => evaluate (coefficients J m x) (node J i)) x := by
  rw [compression_eq_linear hJ, trial, normal_moment_identity hJ m hx]
  ring

/-- Exact positive quadratic error from any predictor to the moment-inverse optimum. -/
theorem compression_sub_trial {J : ℕ} (hJ : 1 ≤ J) {m : ℕ}
    (c : Fin m → ℝ) {x : ℝ} (hx : 0 ≤ x) :
    compression J m x-trial (weight J) (node J) (fun i => evaluate c (node J i)) x =
      2*x*((c-coefficients J m x) ⬝ᵥ
        ((pencil J m x) *ᵥ (c-coefficients J m x))) := by
  rw [trial, linear_eq_dot hJ, quadratic_eq_dot hJ]
  unfold compression
  rw [matrix_completed_square (pencil_hermitian J m x) (coefficients_normal hJ m hx) c]
  ring

/-- Every polynomial predictor of degree below `m` lies below the actual compression. -/
theorem trial_le_compression {J : ℕ} (hJ : 1 ≤ J) {m : ℕ}
    (c : Fin m → ℝ) {x : ℝ} (hx : 0 ≤ x) :
    trial (weight J) (node J) (fun i => evaluate c (node J i)) x ≤ compression J m x := by
  rw [trial, linear_eq_dot hJ, quadratic_eq_dot hJ]
  unfold compression
  exact mul_le_mul_of_nonneg_left
    (matrix_variational_le (pencil_posDef hJ m hx).posSemidef
      (coefficients_normal hJ m hx) c) (by positivity)

/-- Embed a coefficient vector by appending a zero coefficient at the top degree. -/
def extend {m : ℕ} (c : Fin m → ℝ) : Fin (m+1) → ℝ := Fin.snoc c 0

/-- Zero extension preserves the represented polynomial at every real node. -/
@[simp] theorem evaluate_extend {m : ℕ} (c : Fin m → ℝ) (u : ℝ) :
    evaluate (extend c) u = evaluate c u := by
  simp [evaluate, extend, Fin.sum_univ_castSucc]

/-- Thus zero extension preserves the exact countable trial functional. -/
@[simp] theorem trial_extend {ι : Type*} {m : ℕ} (w u : ι → ℝ)
    (c : Fin m → ℝ) (x : ℝ) :
    trial w u (fun i => evaluate (extend c) (u i)) x =
      trial w u (fun i => evaluate c (u i)) x := by
  simp only [evaluate_extend]

/-- Adding a coefficient cannot decrease the constructed gamma compression. -/
theorem compression_le_succ {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) : compression J m x ≤ compression J (m+1) x := by
  calc
    compression J m x =
        trial (weight J) (node J)
          (fun i => evaluate (coefficients J m x) (node J i)) x :=
      compression_eq_trial hJ m hx
    _ = trial (weight J) (node J)
          (fun i => evaluate (extend (coefficients J m x)) (node J i)) x := by
      rw [trial_extend]
    _ ≤ compression J (m+1) x := trial_le_compression hJ (extend (coefficients J m x)) hx

/-- The actual countable-gamma lower rules form a monotone sequence. -/
theorem compression_monotone {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    Monotone (fun m : ℕ => compression J m x) :=
  monotone_nat_of_le_succ (fun m => compression_le_succ hJ m hx)

/-- Arbitrary finite changes of the coefficient budget preserve the order. -/
theorem compression_le_of_le {J m n : ℕ} (hJ : 1 ≤ J) (hmn : m ≤ n)
    {x : ℝ} (hx : 0 ≤ x) : compression J m x ≤ compression J n x :=
  compression_monotone hJ hx hmn

/-- The exact gamma defect decreases with the number of coefficients. -/
theorem defect_antitone {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    Antitone (fun m : ℕ => gammaTail J x-compression J m x) := by
  intro m n hmn
  exact sub_le_sub_left (compression_le_of_le hJ hmn hx) (gammaTail J x)

@[simp] theorem gammaMoment_zero (J : ℕ) : gammaMoment J 0 = mass J := by
  simp [gammaMoment, moment, mass]

@[simp] theorem gammaMoment_one (J : ℕ) : gammaMoment J 1 = firstMoment J := by
  simp [gammaMoment, moment, firstMoment]

/-- With no coefficients the constructed transfer is zero. -/
@[simp] theorem compression_zero (J : ℕ) (x : ℝ) : compression J 0 x = 0 := by
  simp [compression, dotProduct]

/-- The first moment-inverse compression is exactly the one-node object in #1864. -/
theorem compression_one_eq_compressedTail {J : ℕ} (hJ : 1 ≤ J)
    {x : ℝ} (hx : 0 ≤ x) : compression J 1 x = compressedTail J x := by
  have hm : 0 < mass J := mass_pos hJ
  have hf : 0 ≤ firstMoment J :=
    tsum_nonneg (fun i => mul_nonneg (weight_pos J i).le (node_pos J i).le)
  have hd : 0 < mass J+x*firstMoment J := by positivity
  have he := congrFun (coefficients_normal hJ 1 hx) 0
  simp [Matrix.mulVec, dotProduct, pencil, gram, shiftedGram,
    momentVector, gammaMoment_zero, gammaMoment_one] at he
  have hc : coefficients J 1 x 0 = mass J / (mass J+x*firstMoment J) := by
    apply (eq_div_iff hd.ne').2
    simpa [mul_comm] using he
  unfold compression
  simp only [dotProduct, Fin.sum_univ_one, momentVector, Fin.val_zero, gammaMoment_zero, hc]
  unfold compressedTail meanNode kernel
  have hk : 0 < 1+x*(firstMoment J / mass J) := by positivity
  field_simp [hm.ne', hd.ne', hk.ne']

end

end GRWTSK.WeilStieltjesCompressionOrder
