/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredGram
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredPhaseLocation
import Mathlib.LinearAlgebra.Matrix.PosDef

/-! # Rounding finite rows of the centered Weil Gram matrix

Martone, *Weil positivity from signed transfer slices*, §11.2, (11.6).
The row is stored as its Euclidean Riesz vector (conjugate of the
displayed matrix entries), so evaluation is linear in the coefficients.
-/
noncomputable section
open Matrix Complex MeasureTheory
open scoped ComplexConjugate ComplexOrder InnerProductSpace
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding

variable {ι κ : Type*} [Fintype ι] [Fintype κ]
local notation "Vec" => EuclideanSpace ℂ ι

/-- The entries of the matrix are the original (linear) row coefficients. -/
def featureMatrix (v : κ → Vec) : Matrix κ ι ℂ := fun j i => conj (v j i)

/-- Exact positive Gram construction with the supplied natural multiplicities. -/
def gram [DecidableEq κ] (m : κ → ℕ) (v : κ → Vec) : Matrix ι ι ℂ :=
  (featureMatrix v)ᴴ * diagonal (fun j => (m j : ℂ)) * featureMatrix v

theorem gram_posSemidef [DecidableEq κ] (m : κ → ℕ) (v : κ → Vec) :
    (gram m v).PosSemidef := by
  apply Matrix.PosSemidef.conjTranspose_mul_mul_same
  exact Matrix.PosSemidef.diagonal (fun j => by
    change 0 ≤ (m j : ℂ)
    exact Complex.zero_le_real.mpr (Nat.cast_nonneg _))

/-- The actual coherent quadratic reading of the matrix at a coefficient vector. -/
theorem gram_quadratic [DecidableEq κ] (m : κ → ℕ) (v : κ → Vec) (c : Vec) :
    (star (WithLp.ofLp c) ⬝ᵥ (gram m v) *ᵥ (WithLp.ofLp c)).re =
      ∑ j, (m j : ℝ) * ‖inner ℂ (v j) c‖ ^ 2 := by
  let V := featureMatrix v
  have hV (j : κ) : (V *ᵥ WithLp.ofLp c) j = inner ℂ (v j) c := by
    rw [EuclideanSpace.inner_eq_star_dotProduct, dotProduct_comm]
    rfl
  have hdiag : (star (WithLp.ofLp c) ⬝ᵥ (gram m v) *ᵥ WithLp.ofLp c) =
      (star (V *ᵥ WithLp.ofLp c) ⬝ᵥ (diagonal (fun j => (m j : ℂ))) *ᵥ
        (V *ᵥ WithLp.ofLp c)) := by
    simp only [gram, V, star_mulVec, dotProduct_mulVec, vecMul_vecMul]
  rw [hdiag, dotProduct, Complex.re_sum]
  apply Finset.sum_congr rfl
  intro j _
  simp only [Pi.star_apply, mulVec_diagonal, hV]
  rw [show ∀ z : ℂ, star z * ((m j : ℂ) * z) = (m j : ℂ) * (z * conj z) by
    intro z; change conj z * _ = _; ring, Complex.mul_conj]
  rw [← Complex.ofReal_natCast, ← Complex.ofReal_mul, Complex.ofReal_re, Complex.normSq_eq_norm_sq]

private theorem row_error (v w c : Vec) {R e : ℝ} (hR : ‖v‖ ≤ R) (he : ‖v - w‖ ≤ e) :
    |‖inner ℂ v c‖ ^ 2 - ‖inner ℂ w c‖ ^ 2| ≤ (2 * R + e) * e * ‖c‖ ^ 2 := by
  have hdist := (abs_norm_sub_norm_le (inner ℂ v c) (inner ℂ w c)).trans
    ((inner_sub_left (𝕜 := ℂ) v w c) ▸ norm_inner_le_norm (𝕜 := ℂ) (v - w) c)
  have hw : ‖w‖ ≤ R + e := by
    have h := norm_sub_norm_le w v
    rw [norm_sub_rev] at h
    linarith
  have hv' := (norm_inner_le_norm (𝕜 := ℂ) v c).trans (mul_le_mul_of_nonneg_right hR (norm_nonneg c))
  have hw' := (norm_inner_le_norm (𝕜 := ℂ) w c).trans (mul_le_mul_of_nonneg_right hw (norm_nonneg c))
  rw [sq_sub_sq, abs_mul, abs_of_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))]
  have h := mul_le_mul (hdist.trans (mul_le_mul_of_nonneg_right he (norm_nonneg c)))
    (add_le_add hv' hw') (add_nonneg (norm_nonneg _) (norm_nonneg _))
    (mul_nonneg ((norm_nonneg _).trans he) (norm_nonneg c))
  nlinarith only [h]

/-- For every complex coefficient vector the entire weighted error is bounded
by its squared norm times the sum of the individual rank-one error budgets. -/
theorem gram_rounding_error [DecidableEq κ] (m : κ → ℕ) (v w : κ → Vec)
    (R e : κ → ℝ) (hR : ∀ j, ‖v j‖ ≤ R j) (he : ∀ j, ‖v j - w j‖ ≤ e j) (c : Vec) :
    |(star (WithLp.ofLp c) ⬝ᵥ gram m v *ᵥ WithLp.ofLp c).re -
      (star (WithLp.ofLp c) ⬝ᵥ gram m w *ᵥ WithLp.ofLp c).re| ≤
      (∑ j, (m j : ℝ) * ((2 * R j + e j) * e j)) * ‖c‖ ^ 2 := by
  rw [gram_quadratic, gram_quadratic, ← Finset.sum_sub_distrib, Finset.sum_mul]
  apply (Finset.abs_sum_le_sum_abs _ _).trans
  apply Finset.sum_le_sum
  intro j _
  rw [← mul_sub, abs_mul, abs_of_nonneg (Nat.cast_nonneg (m j))]
  simpa only [mul_assoc] using mul_le_mul_of_nonneg_left
    (row_error (v j) (w j) c (hR j) (he j)) (Nat.cast_nonneg (m j) : 0 ≤ (m j : ℝ))

/-- Features at the specified real sample heights and on the original test basis. -/
def centeredRows (φ : ι → testSpace.Vector) (t : κ → ℝ) : κ → Vec := fun j =>
  WithLp.toLp 2 (fun i => conj (centeredEvaluation (1 / 2 + I * (t j : ℂ)) (φ i)))

/-- A coherent reading evaluates the linear combination of the original tests
at every supplied height with its multiplicity. -/
theorem centered_gram_quadratic [DecidableEq κ] (m : κ → ℕ)
    (φ : ι → testSpace.Vector) (t : κ → ℝ) (c : Vec) :
    (star (WithLp.ofLp c) ⬝ᵥ gram m (centeredRows φ t) *ᵥ WithLp.ofLp c).re =
      ∑ j, (m j : ℝ) * ‖centeredEvaluation (1 / 2 + I * (t j : ℂ))
        (∑ i, c i • φ i)‖ ^ 2 := by
  rw [gram_quadratic]
  apply Finset.sum_congr rfl
  intro j _
  simp [centeredRows, EuclideanSpace.inner_eq_star_dotProduct, dotProduct,
    map_sum, map_smul, smul_eq_mul]

/-- At actual on-line zeros the height sample is the original complex
evaluation. Only the chosen zeros need lie on the critical line. -/
theorem centered_gram_at_zeros [DecidableEq κ] (z : κ → ZetaZero)
    (hline : ∀ j, (z j).val.re = 1 / 2) (φ : ι → testSpace.Vector) (c : Vec) :
    let m := fun j => WeilNegativeWitness.zeroMultiplicity (1 : DirichletCharacter ℂ 1) (z j)
    (star (WithLp.ofLp c) ⬝ᵥ gram m (centeredRows φ (fun j => (z j).val.im)) *ᵥ WithLp.ofLp c).re =
      ∑ j, (m j : ℝ) * ‖centeredEvaluation (z j).val (∑ i, c i • φ i)‖ ^ 2 := by
  intro m
  rw [centered_gram_quadratic]
  apply Finset.sum_congr rfl
  intro j _
  have hz : 1 / 2 + I * ((z j).val.im : ℂ) = (z j).val := by
    apply Complex.ext <;> simp [hline]
  rw [hz]

/-- Store the real and imaginary parts as exact rationals; conjugation converts
the matrix row to the Riesz convention. -/
def rationalRows (q : κ → ι → ℚ × ℚ) : κ → Vec := fun j =>
  WithLp.toLp 2 (fun i => conj (⟨((q j i).1 : ℝ), ((q j i).2 : ℝ)⟩ : ℂ))

/-- The rounded matrix is exactly PSD and all coherent readings obey the
specified feature error on this basis and these heights. -/
theorem centered_rounding_certificate [DecidableEq κ] (m : κ → ℕ)
    (φ : ι → testSpace.Vector) (t : κ → ℝ) (q : κ → ι → ℚ × ℚ)
    (R e : κ → ℝ) (hR : ∀ j, ‖centeredRows φ t j‖ ≤ R j)
    (he : ∀ j, ‖centeredRows φ t j - rationalRows q j‖ ≤ e j) :
    (gram m (rationalRows q)).PosSemidef ∧ ∀ c : Vec,
      |(star (WithLp.ofLp c) ⬝ᵥ gram m (centeredRows φ t) *ᵥ WithLp.ofLp c).re -
       (star (WithLp.ofLp c) ⬝ᵥ gram m (rationalRows q) *ᵥ WithLp.ofLp c).re| ≤
      (∑ j, (m j : ℝ) * ((2 * R j + e j) * e j)) * ‖c‖ ^ 2 :=
  ⟨gram_posSemidef _ _, gram_rounding_error _ _ _ _ _ hR he⟩

/-- The complete finite-head error adds the certified location cost for the
combined test to the rational feature-rounding cost for its coefficients. -/
theorem height_location_and_rounding [DecidableEq κ] (m : κ → ℕ)
    (φ : ι → testSpace.Vector) (s t δ : κ → ℝ) (hd : ∀ j, |s j - t j| ≤ δ j)
    (q : κ → ι → ℚ × ℚ) (R e : κ → ℝ) (hR : ∀ j, ‖centeredRows φ t j‖ ≤ R j)
    (he : ∀ j, ‖centeredRows φ t j - rationalRows q j‖ ≤ e j) (c : Vec) :
    let f : testSpace.Vector := ∑ i, c i • φ i
    |(star (WithLp.ofLp c) ⬝ᵥ gram m (centeredRows φ s) *ᵥ WithLp.ofLp c).re -
     (star (WithLp.ofLp c) ⬝ᵥ gram m (rationalRows q) *ᵥ WithLp.ofLp c).re| ≤
      (∑ j, (m j : ℝ) * δ j) * (2 * (∫ x, ‖f.val x‖) * ∫ x : ℝ, |x| * ‖f.val x‖) +
      (∑ j, (m j : ℝ) * ((2 * R j + e j) * e j)) * ‖c‖ ^ 2 := by
  intro f
  have hf : WeilNegativeWitness.Admissible f.val := f.property
  have hloc := finite_height_location_error Finset.univ m s t δ
    (fun j _ => hd j) hf.1.continuous hf.2
  let read (v : κ → Vec) := (star (WithLp.ofLp c) ⬝ᵥ gram m v *ᵥ WithLp.ofLp c).re
  apply (abs_sub_le (read (centeredRows φ s)) (read (centeredRows φ t)) (read (rationalRows q))).trans
  apply add_le_add _ (gram_rounding_error m _ _ R e hR he c)
  simpa only [read, centered_gram_quadratic, centeredEvaluation, LinearMap.coe_mk, AddHom.coe_mk]
    using hloc

end GRWTSK.NumberTheory.WeilCenteredArithmetic.GramRounding
