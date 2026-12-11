/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesMultiNode
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.LinearAlgebra.Matrix.PosDef

/-!
# The actual gamma moment matrix and its lower resolvent

This file constructs the finite moment pencil of the countable arithmetic
gamma measure. Its positive definiteness is proved from the infinitely many
distinct positive gamma nodes. The matrix inverse therefore solves the normal
equations; no inverse or Gaussian-order hypothesis is assumed.
-/

namespace GRWTSK.WeilStieltjesMomentMatrix

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open Matrix
open scoped BigOperators

noncomputable section

/-- Every nonnegative gamma moment is absolutely summable. -/
theorem summable_moment {J : ℕ} (hJ : 1 ≤ J) (k : ℕ) :
    Summable (fun i => weight J i * node J i ^ k) := by
  apply Summable.of_nonneg_of_le
    (fun i => mul_nonneg (weight_pos J i).le (pow_nonneg (node_pos J i).le k))
    (fun i => ?_) (summable_weight hJ)
  have hu : node J i ≤ 1 := (node_le hJ i).trans (by norm_num)
  have hp : node J i ^ k ≤ 1 := pow_le_one₀ (node_pos J i).le hu
  simpa using mul_le_mul_of_nonneg_left hp (weight_pos J i).le

theorem node_injective (J : ℕ) : Function.Injective (node J) := by
  intro i j h
  have hi : 0 < alpha J i := by unfold alpha; positivity
  have hj : 0 < alpha J j := by unfold alpha; positivity
  have hs : (alpha J i)^2 = (alpha J j)^2 := by
    exact inv_injective h
  have ha : alpha J i = alpha J j := by nlinarith
  have he : (i : ℝ) = (j : ℝ) := by
    unfold alpha at ha
    linarith
  exact_mod_cast he

def coefficientPolynomial {m : ℕ} (c : Fin m → ℝ) : Polynomial ℝ :=
  ∑ r : Fin m, Polynomial.monomial (r : ℕ) (c r)

@[simp] theorem coefficientPolynomial_eval {m : ℕ} (c : Fin m → ℝ) (u : ℝ) :
    (coefficientPolynomial c).eval u = evaluate c u := by
  simp only [coefficientPolynomial, Polynomial.eval_finsetSum,
    Polynomial.eval_monomial, evaluate]

@[simp] theorem coefficientPolynomial_coeff {m : ℕ} (c : Fin m → ℝ) (r : Fin m) :
    (coefficientPolynomial c).coeff (r : ℕ) = c r := by
  simp [coefficientPolynomial, Polynomial.coeff_monomial, Fin.val_inj]

theorem coefficientPolynomial_ne_zero {m : ℕ} {c : Fin m → ℝ} (hc : c ≠ 0) :
    coefficientPolynomial c ≠ 0 := by
  intro hp
  apply hc
  funext r
  have h := congrArg (fun p : Polynomial ℝ => p.coeff (r : ℕ)) hp
  simpa using h

/-- A nonzero finite polynomial cannot vanish on every arithmetic gamma node. -/
theorem exists_evaluate_ne_zero (J : ℕ) {m : ℕ} {c : Fin m → ℝ} (hc : c ≠ 0) :
    ∃ i, evaluate c (node J i) ≠ 0 := by
  by_contra! h
  have hz : coefficientPolynomial c = 0 := by
    apply Polynomial.eq_zero_of_infinite_isRoot
    apply (Set.infinite_range_of_injective (node_injective J)).mono
    intro u hu
    obtain ⟨i, rfl⟩ := hu
    simpa [Polynomial.IsRoot] using h i
  exact coefficientPolynomial_ne_zero hc hz

def gammaMoment (J k : ℕ) : ℝ := moment (weight J) (node J) k

def gram (J m : ℕ) : Matrix (Fin m) (Fin m) ℝ :=
  fun r s => gammaMoment J ((r : ℕ) + (s : ℕ))

def shiftedGram (J m : ℕ) : Matrix (Fin m) (Fin m) ℝ :=
  fun r s => gammaMoment J ((r : ℕ) + (s : ℕ) + 1)

def pencil (J m : ℕ) (x : ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  gram J m + x • shiftedGram J m

def momentVector (J m : ℕ) : Fin m → ℝ := fun r => gammaMoment J (r : ℕ)

def coefficients (J m : ℕ) (x : ℝ) : Fin m → ℝ :=
  (pencil J m x)⁻¹ *ᵥ momentVector J m

/-- Root-free compression of the actual countable gamma tail. -/
def compression (J m : ℕ) (x : ℝ) : ℝ :=
  2*x*(momentVector J m ⬝ᵥ coefficients J m x)

theorem pencil_hermitian (J m : ℕ) (x : ℝ) : (pencil J m x).IsHermitian := by
  apply Matrix.IsHermitian.ext
  intro r s
  simp [pencil, gram, shiftedGram, add_comm (s : ℕ) (r : ℕ)]

theorem linear_eq_dot {J : ℕ} (hJ : 1 ≤ J) {m : ℕ} (c : Fin m → ℝ) :
    linearMoment (weight J) (fun i => evaluate c (node J i)) =
      momentVector J m ⬝ᵥ c := by
  rw [linearMoment_evaluate _ _ c (fun r => summable_moment hJ r)]
  simp only [dotProduct, momentVector, gammaMoment]
  apply Finset.sum_congr rfl
  intro r _
  ring

theorem quadratic_eq_dot {J : ℕ} (hJ : 1 ≤ J) {m : ℕ}
    (c : Fin m → ℝ) (x : ℝ) :
    quadraticMoment (weight J) (node J) (fun i => evaluate c (node J i)) x =
      c ⬝ᵥ ((pencil J m x) *ᵥ c) := by
  rw [quadraticMoment_evaluate _ _ c x (fun k _ => summable_moment hJ k)]
  simp only [dotProduct, Matrix.mulVec, pencil, gram, shiftedGram, gammaMoment,
    Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  apply Finset.sum_congr rfl
  intro s _
  ring

/-- Positive definiteness follows from the actual gamma atoms. -/
theorem pencil_posDef {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    (pencil J m x).PosDef := by
  apply Matrix.PosDef.of_dotProduct_mulVec_pos (pencil_hermitian J m x)
  intro c hc
  simp only [star_trivial]
  rw [← quadratic_eq_dot hJ c x]
  obtain ⟨i, hi⟩ := exists_evaluate_ne_zero J hc
  exact (hasSum_quadratic (weight J) (node J) c x
    (fun k _ => summable_moment hJ k)).summable.tsum_pos
    (fun j => by have := weight_pos J j; have := node_pos J j; positivity)
    i (by
      have hw := weight_pos J i
      have hu := node_pos J i
      have hp : 0 < (evaluate c (node J i))^2 := sq_pos_of_ne_zero hi
      positivity)

theorem gram_posDef {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) : (gram J m).PosDef := by
  simpa [pencil] using pencil_posDef hJ m (show (0 : ℝ) ≤ 0 by norm_num)

theorem summable_shifted_moment {J : ℕ} (hJ : 1 ≤ J) (k : ℕ) :
    Summable (fun i => (weight J i * node J i) * node J i ^ k) := by
  convert summable_moment hJ (k+1) using 1
  ext i
  rw [pow_succ]
  ring

theorem shifted_moment (J k : ℕ) :
    moment (fun i => weight J i * node J i) (node J) k = gammaMoment J (k+1) := by
  apply tsum_congr
  intro i
  dsimp
  rw [pow_succ]
  ring

theorem shifted_quadratic_eq_dot {J : ℕ} (hJ : 1 ≤ J) {m : ℕ}
    (c : Fin m → ℝ) :
    quadraticMoment (fun i => weight J i * node J i) (node J)
      (fun i => evaluate c (node J i)) 0 = c ⬝ᵥ ((shiftedGram J m) *ᵥ c) := by
  rw [quadraticMoment_evaluate _ _ c 0 (fun k _ => summable_shifted_moment hJ k)]
  simp only [zero_mul, add_zero, shifted_moment, dotProduct, Matrix.mulVec,
    shiftedGram, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  apply Finset.sum_congr rfl
  intro s _
  ring

/-- The shifted moment matrix is also positive definite, since every gamma node is positive. -/
theorem shiftedGram_posDef {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) :
    (shiftedGram J m).PosDef := by
  apply Matrix.PosDef.of_dotProduct_mulVec_pos
    (Matrix.IsHermitian.ext (fun r s => by simp [shiftedGram, add_comm (s : ℕ) (r : ℕ)]))
  intro c hc
  simp only [star_trivial]
  rw [← shifted_quadratic_eq_dot hJ c]
  obtain ⟨i, hi⟩ := exists_evaluate_ne_zero J hc
  exact (hasSum_quadratic (fun j => weight J j * node J j) (node J) c 0
    (fun k _ => summable_shifted_moment hJ k)).summable.tsum_pos
    (fun j => by have := weight_pos J j; have := node_pos J j; positivity)
    i (by
      have := weight_pos J i
      have := node_pos J i
      have := sq_pos_of_ne_zero hi
      positivity)

/-- Normal equations for the specified inverse. -/
theorem coefficients_normal {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) :
    (pencil J m x) *ᵥ coefficients J m x = momentVector J m := by
  have hdet := (Matrix.isUnit_iff_isUnit_det _).mp (pencil_posDef hJ m hx).isUnit
  rw [coefficients, Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ hdet,
    Matrix.one_mulVec]

/-- Uniqueness of the normal-equation solution for the actual gamma pencil. -/
theorem coefficients_eq_of_normal {J : ℕ} (hJ : 1 ≤ J) {m : ℕ}
    (c : Fin m → ℝ) {x : ℝ} (hx : 0 ≤ x)
    (hc : (pencil J m x) *ᵥ c = momentVector J m) :
    coefficients J m x = c := by
  have hdet := (Matrix.isUnit_iff_isUnit_det _).mp (pencil_posDef hJ m hx).isUnit
  rw [coefficients, ← hc, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul _ hdet,
    Matrix.one_mulVec]

theorem normal_moment_identity {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) :
    quadraticMoment (weight J) (node J)
      (fun i => evaluate (coefficients J m x) (node J i)) x =
    linearMoment (weight J)
      (fun i => evaluate (coefficients J m x) (node J i)) := by
  rw [quadratic_eq_dot hJ, coefficients_normal hJ m hx, linear_eq_dot hJ,
    dotProduct_comm]

theorem compression_eq_linear {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) (x : ℝ) :
    compression J m x = 2*x*linearMoment (weight J)
      (fun i => evaluate (coefficients J m x) (node J i)) := by
  rw [linear_eq_dot hJ]
  rfl

/-- Nonnegativity for the actual countable gamma measure. -/
theorem compression_nonneg {J : ℕ} (hJ : 1 ≤ J) (m : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ compression J m x := by
  rw [compression_eq_linear hJ]
  exact normal_solution_nonneg (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) hx (normal_moment_identity hJ m hx)

/-- Lower order is unconditional for the actual gamma measure. -/
theorem compression_le_gammaTail {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) :
    compression J m x ≤ gammaTail J x := by
  rw [compression_eq_linear hJ]
  exact normal_solution_lower (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) (summable_weight hJ) hx
    (hasSum_evaluate (weight J) (node J) (coefficients J m x)
      (fun r => summable_moment hJ r)).summable
    (hasSum_quadratic (weight J) (node J) (coefficients J m x) x
      (fun k _ => summable_moment hJ k)).summable
    (normal_moment_identity hJ m hx)

/-- Exact countable positive residual for the constructed moment inverse. -/
theorem gammaTail_sub_compression {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {x : ℝ} (hx : 0 ≤ x) :
    gammaTail J x - compression J m x =
      ∑' i, residual (weight J) (node J)
        (fun j => evaluate (coefficients J m x) (node J j)) x i := by
  rw [compression_eq_linear hJ]
  exact exact_error_of_normal (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) (summable_weight hJ) hx
    (hasSum_evaluate (weight J) (node J) (coefficients J m x)
      (fun r => summable_moment hJ r)).summable
    (hasSum_quadratic (weight J) (node J) (coefficients J m x) x
      (fun k _ => summable_moment hJ k)).summable
    (normal_moment_identity hJ m hx)

end

end GRWTSK.WeilStieltjesMomentMatrix
