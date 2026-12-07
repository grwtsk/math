/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredRHPaths
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredGalerkinSchur
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredSchurGap

/-! # Effective residual thresholds for the original Schur elimination
Martone, *Exhausting support windows by certified Schur bounds*, §7.
The common physical gap, graph-norm approximation of the actual minimizing
columns and observation accuracy have distinct roles in obtaining a certificate.
-/
noncomputable section
open Matrix
open scoped ComplexOrder
namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurExhaustion
open GRWTSK.FunctionalAnalysis.EnergySchur

variable {H E : Type*} [NormedAddCommGroup H] [NormedSpace ℂ H]
  [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]

/-- Sums of squared column enclosures bound all complex coherent residuals. -/
theorem column_residual_majorant {k : ℕ} (res : Fin k → H) (x : Fin k → ℂ) :
    ‖∑ j, x j • res j‖ ^ 2 ≤ (∑ j, ‖res j‖ ^ 2) * ∑ j, ‖x j‖ ^ 2 := by
  have ht : ‖∑ j, x j • res j‖ ≤ ∑ j, ‖res j‖ * ‖x j‖ := by
    simpa only [norm_smul, mul_comm] using norm_sum_le Finset.univ (fun j => x j • res j)
  exact (pow_le_pow_left₀ (norm_nonneg _) ht 2).trans
    (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun j => ‖res j‖) (fun j => ‖x j‖))

/-- Approximation of each inverse column in physical residual norm supplies a
single finite trial family at any positive total tolerance, including k=0. -/
theorem exists_trial_columns {k : ℕ} {T : Type*} (trial : Fin k → T → Prop)
    (res : Fin k → T → H)
    (hdense : ∀ i t, 0 < t → ∃ u, trial i u ∧ ‖res i u‖ < t)
    {r : ℝ} (hr : 0 < r) :
    ∃ u : Fin k → T, (∀ i, trial i (u i)) ∧ ∀ x : Fin k → ℂ,
      ‖∑ i, x i • res i (u i)‖ ^ 2 ≤ r ^ 2 * ∑ i, ‖x i‖ ^ 2 := by
  let s : ℝ := Real.sqrt k + 1
  have hs : 0 < s := by dsimp [s]; positivity
  choose u hu hres using fun i => hdense i (r/s) (div_pos hr hs)
  refine ⟨u, hu, fun x => (column_residual_majorant (fun i => res i (u i)) x).trans ?_⟩
  apply mul_le_mul_of_nonneg_right _ (Finset.sum_nonneg fun i _ => sq_nonneg _)
  have hsum : (∑ i, ‖res i (u i)‖ ^ 2) ≤ (k : ℝ) * (r/s)^2 := by
    simpa using Finset.sum_le_sum (fun (i : Fin k) (_ : i ∈ Finset.univ) =>
      pow_le_pow_left₀ (norm_nonneg _) (hres i).le 2)
  apply hsum.trans
  rw [div_pow, ← mul_div_assoc]
  apply (div_le_iff₀ (sq_pos_of_pos hs)).2
  have ha := Real.sq_sqrt (Nat.cast_nonneg (α := ℝ) k)
  have hb := Real.sqrt_nonneg (k : ℝ)
  have hks : (k : ℝ) ≤ s^2 := by dsimp [s]; nlinarith
  simpa [mul_comm] using mul_le_mul_of_nonneg_left hks (sq_nonneg r)

/-- From the strict full-form gap on the original orthogonal splitting, test
at the minimizing correction to get the same retained-space gap. -/
theorem retained_gap_of_full_gap {k : ℕ} (C : (Fin k → ℂ) →L⋆[ℂ] StrongDual ℂ E)
    (low : (Fin k → ℂ) → ℝ) (mass : E → (Fin k → ℂ) → ℝ) {κ : ℝ} (hκ : 0 ≤ κ)
    (horth : ∀ z x, (∑ j, ‖x j‖ ^ 2) ≤ mass z x)
    (hsourceGap : ∀ z x, κ * mass z x ≤ energy C low z x) :
    ∀ x, κ * (∑ j, ‖x j‖ ^ 2) ≤ schur C low x := by
  intro x
  simpa only [energy_at_minimum] using
    (mul_le_mul_of_nonneg_left (horth (-correction C x) x) hκ).trans
      (hsourceGap (-correction C x) x)

/-- After an observed trial solve, two copies of the observation charge and
the entire physical residual budget account for the gap lost in (7.2). -/
theorem corrected_trial_gap {k : ℕ} (C : (Fin k → ℂ) →L⋆[ℂ] StrongDual ℂ E)
    (low : (Fin k → ℂ) → ℝ) (X : (Fin k → ℂ) →L[ℂ] E)
    (J D : Matrix (Fin k) (Fin k) ℂ) {κ ε r δ : ℝ} (hδ : 0 < δ)
    (hgap : ∀ x, κ * matrixValue 1 x ≤ schur C low x)
    (hobs : ∀ x, |trial C low X x - matrixValue J x| ≤ ε * matrixValue 1 x)
    (hsize : ∀ x, matrixValue D x ≤ r^2 * matrixValue 1 x) :
    ∀ x, (κ - 2*ε - r^2/δ) * matrixValue 1 x ≤
      matrixValue (J - ε • (1 : Matrix (Fin k) (Fin k) ℂ) - δ⁻¹ • D) x := by
  intro x
  have hval : matrixValue (J - ε • (1 : Matrix (Fin k) (Fin k) ℂ) - δ⁻¹ • D) x =
      matrixValue J x - ε * matrixValue 1 x - δ⁻¹ * matrixValue D x := by
    simp only [matrixValue, sub_mulVec, smul_mulVec, dotProduct_sub, dotProduct_smul,
      Complex.sub_re, Complex.smul_re, smul_eq_mul]
  rw [hval, div_eq_inv_mul]
  have hm := mul_le_mul_of_nonneg_left (hsize x) (inv_nonneg.mpr hδ.le)
  linarith [hgap x, schur_le_trial C low X x, (abs_le.mp (hobs x)).2]

/-- Whole-window square completion with a measured prime residual and a
one-sided compact projection error. Here x and y are the physical norms of
the retained and complementary vectors, and b is the actual prime residual
norm on the retained vector. This keeps the compact finite block exact. -/
theorem mixed_residual_floor {x y b β d μ retained q : ℝ} (hd : 0 < d)
    (hfinite : μ*x^2 + 2*(b^2 + (β*x)^2)/d ≤ retained)
    (hsplit : retained - 2*(b+β*x)*y + (d+μ)*y^2 ≤ q) :
    μ*(x^2+y^2) ≤ q := by
  have h := (div_le_iff₀ hd).mp (show 2*(b^2 + (β*x)^2)/d ≤ retained - μ*x^2 by linarith)
  apply le_of_mul_le_mul_left (a := d) _ hd
  nlinarith [sq_nonneg (d*y-(b+β*x)), sq_nonneg (b-β*x),
    mul_le_mul_of_nonneg_left hsplit hd.le]

/-- Any accepted cofinal family of strict full-form floors returns the original
Mathlib RH. The family must encompass the entire complex test space on its
windows, regardless of how the certificates were found. -/
theorem riemannHypothesis_of_cofinal_schur_floors
    (h : ∀ j : ℕ, ∃ n ≥ 4*j, ∃ μ : ℝ, 0 < μ ∧ GalerkinSchur.WindowFloor ((n : ℝ)/4) μ) :
    _root_.RiemannHypothesis :=
  riemannHypothesis_of_positive (GalerkinSchur.positive_of_cofinal_quarter_windows h)

end GRWTSK.NumberTheory.WeilCenteredArithmetic.SchurExhaustion
