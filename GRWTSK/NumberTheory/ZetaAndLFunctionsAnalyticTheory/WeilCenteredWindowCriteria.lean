/-
Copyright (c) 2026 grwtsk contributors.
Released under the MIT license as described in the repository LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilCenteredArithmetic
import GRWTSK.FunctionalAnalysis.EnergySchur
import Mathlib.Analysis.Matrix.PosDef

/-!
# Window criteria for the complete centered arithmetic Weil form

The finite-matrix path specializes (4.4) of Martone, *Weil positivity from
signed transfer slices* (5 December 2026), to grid width `2⁻ⁿ` and `2ⁿ`
transfer rates. The Schur path uses (9.3)–(9.4). Both return to the same
complex smooth compactly supported tests. A supplier must identify its
observations with the arithmetic form on every test of the stated window.
-/

set_option autoImplicit false
noncomputable section
open Set Filter Matrix MeasureTheory
open scoped ContDiff Topology ComplexOrder ComplexConjugate

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic

/-- Tests are extended by zero to the line. -/
def WindowPositive (A : ℕ) : Prop :=
  ∀ f : ℝ → ℂ, ContDiff ℝ ∞ f → HasCompactSupport f →
    tsupport f ⊆ Icc (-(A : ℝ)) A → 0 ≤ form f

/-- Compactness chooses one covered radius for each test. -/
theorem positive_of_exhausting_windows
    (h : ∀ j : ℕ, ∃ A : ℕ, j ≤ A ∧ WindowPositive A) : Positive := by
  intro f hf hc
  obtain ⟨R, hR⟩ := hc.isCompact.isBounded.subset_closedBall (0 : ℝ)
  obtain ⟨j, hj⟩ := exists_nat_ge R
  obtain ⟨A, hA, hpos⟩ := h j
  have hRA : R ≤ (A : ℝ) := hj.trans (by exact_mod_cast hA)
  apply hpos f hf hc
  refine hR.trans ?_
  rw [Real.closedBall_eq_Icc, zero_sub, zero_add]
  exact Icc_subset_Icc (neg_le_neg hRA) hRA

/-- Interior nodes of the mesh of width `2⁻ⁿ` on `[-A,A]`. -/
abbrev InteriorNode (A n : ℕ) := Fin (2 * A * 2 ^ n - 1)

def nodalSamples (A n : ℕ) (f : ℝ → ℂ) (i : InteriorNode A n) : ℂ :=
  f (-(A : ℝ) + ((i.val : ℝ) + 1) * (1 / 2 : ℝ) ^ n)

/-- Real part of the Hermitian quadratic evaluation in coefficient coordinates. -/
def matrixValue {ι : Type*} [Fintype ι] (M : Matrix ι ι ℂ) (x : ι → ℂ) : ℝ :=
  (star x ⬝ᵥ (M *ᵥ x)).re

/-- The squared Sobolev norm used in the transfer and interpolation budgets. -/
def sobolevMass (f : ℝ → ℂ) : ℝ :=
  ∫ t : ℝ, ‖f t‖ ^ 2 + ‖deriv f t‖ ^ 2 + ‖deriv (deriv f) t‖ ^ 2

/-- Both the mesh error and the truncation error tend to zero on this schedule. -/
def hierarchyError (C mass : ℝ) (n : ℕ) : ℝ :=
  8 * C * mass * (1 / 2 : ℝ) ^ n + (3 / 8) * mass * ((1 / 2 : ℝ) ^ n) ^ 2

private theorem hierarchyError_tendsto (C mass : ℝ) :
    Tendsto (hierarchyError C mass) atTop (𝓝 0) := by
  have ht := tendsto_pow_atTop_nhds_zero_of_lt_one
    (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (1 / 2 : ℝ) < 1)
  unfold hierarchyError
  simpa only [zero_pow (by decide : 2 ≠ 0), mul_zero, add_zero] using
    ((ht.const_mul (8 * C * mass)).add ((ht.pow 2).const_mul (3 / 8 * mass)))

/-- A supplier gives a complete signed matrix approximation on every
smooth test, and a certified lower matrix on every complex coefficient vector.
The latter may, for instance, be an interval approximation minus its operator
error as in (4.5). The upper and lower matrices need not converge together. -/
structure RefiningMatrices (A : ℕ) where
  continuity : ℝ
  transfer : ∀ n, Matrix (InteriorNode A n) (InteriorNode A n) ℂ
  lower : ∀ n, Matrix (InteriorNode A n) (InteriorNode A n) ℂ
  approximation : ∀ (f : ℝ → ℂ), ContDiff ℝ ∞ f → HasCompactSupport f →
    tsupport f ⊆ Icc (-(A : ℝ)) A → ∀ n,
      |form f - matrixValue (transfer n) (nodalSamples A n f)| ≤
        hierarchyError continuity (sobolevMass f) n
  enclosure : ∀ n (x : InteriorNode A n → ℂ),
    matrixValue (lower n) x ≤ matrixValue (transfer n) x

/-- Lower matrices need only pass on an unbounded subsequence of levels.
For a negative test, every sufficiently accurate transfer matrix would give
a negative value on its nodal samples. -/
theorem windowPositive_of_refining_matrices {A : ℕ} (M : RefiningMatrices A)
    (hpass : ∀ k : ℕ, ∃ n ≥ k, (M.lower n).PosSemidef) : WindowPositive A := by
  intro f hf hc hs
  by_contra! hneg
  have he := (hierarchyError_tendsto M.continuity (sobolevMass f)).eventually_lt_const
    (by linarith : 0 < -form f)
  obtain ⟨k, hk⟩ := eventually_atTop.1 he
  obtain ⟨n, hn, hpsd⟩ := hpass k
  have hnonneg := (hpsd.re_dotProduct_nonneg (nodalSamples A n f)).trans
    (M.enclosure n (nodalSamples A n f))
  have herr := (abs_le.mp (M.approximation f hf hc hs n)).1
  linarith [hk n hn]

theorem positive_of_refining_matrices
    (h : ∀ j : ℕ, ∃ A : ℕ, j ≤ A ∧ ∃ M : RefiningMatrices A,
      ∀ k : ℕ, ∃ n ≥ k, (M.lower n).PosSemidef) : Positive := by
  apply positive_of_exhausting_windows
  intro j
  obtain ⟨A, hA, M, hM⟩ := h j
  exact ⟨A, hA, windowPositive_of_refining_matrices M hM⟩

section Schur

open GRWTSK.FunctionalAnalysis.EnergySchur

variable {E H V : Type*}
  [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
  [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [NormedAddCommGroup V] [NormedSpace ℂ V]

/-- The physical residual represents minus the energy-dual residual on the
entire complement. Coercivity then bounds the dual penalty by `‖R x‖² / δ`. -/
private theorem residual_penalty_le (embed : E →L[ℂ] H)
    (C : V →L⋆[ℂ] StrongDual ℂ E) (X : V →L[ℂ] E) (R : V → H)
    {δ : ℝ} (hδ : 0 < δ) (hfloor : ∀ z, δ * ‖embed z‖ ^ 2 ≤ ‖z‖ ^ 2)
    (hrep : ∀ x z, residual C X x z = -inner ℂ (R x) (embed z)) (x : V) :
    ‖residual C X x‖ ^ 2 ≤ ‖R x‖ ^ 2 / δ := by
  have hs := Real.sqrt_pos.2 hδ
  have hn : ‖residual C X x‖ ≤ ‖R x‖ / Real.sqrt δ := by
    apply ContinuousLinearMap.opNorm_le_bound _ (div_nonneg (norm_nonneg _) hs.le)
    intro z
    have hz : ‖embed z‖ ≤ ‖z‖ / Real.sqrt δ := by
      apply (le_div_iff₀ hs).2
      apply le_of_sq_le_sq _ (norm_nonneg _)
      rw [mul_pow, Real.sq_sqrt hδ.le, mul_comm]
      exact hfloor z
    rw [hrep, norm_neg]
    calc
      ‖inner ℂ (R x) (embed z)‖ ≤ ‖R x‖ * ‖embed z‖ := norm_inner_le_norm _ _
      _ ≤ ‖R x‖ * (‖z‖ / Real.sqrt δ) := mul_le_mul_of_nonneg_left hz (norm_nonneg _)
      _ = _ := by ring
  simpa only [div_pow, Real.sq_sqrt hδ.le] using
    pow_le_pow_left₀ (norm_nonneg _) hn 2

/-- Residual-corrected acceptance on a whole arithmetic window. The test
decomposition, complementary coercivity, and identification of the residual
on its full domain are separate source hypotheses. The finite gate subtracts
both the observation error and the physical residual majorant. -/
theorem windowPositive_of_residual_schur (A : ℕ) {N : ℕ}
    (embed : E →L[ℂ] H) (C : (Fin N → ℂ) →L⋆[ℂ] StrongDual ℂ E) (d : (Fin N → ℂ) → ℝ)
    (X : (Fin N → ℂ) →L[ℂ] E) (R : (Fin N → ℂ) → H)
    (J D : Matrix (Fin N) (Fin N) ℂ) {δ η : ℝ} (hδ : 0 < δ)
    (hfloor : ∀ z, δ * ‖embed z‖ ^ 2 ≤ ‖z‖ ^ 2)
    (hsource : ∀ (f : ℝ → ℂ), ContDiff ℝ ∞ f → HasCompactSupport f →
      tsupport f ⊆ Icc (-(A : ℝ)) A → ∃ (z : E) (x : Fin N → ℂ), form f = energy C d z x)
    (hrep : ∀ x z, residual C X x z = -inner ℂ (R x) (embed z))
    (hobs : ∀ x, |trial C d X x - matrixValue J x| ≤ η * matrixValue 1 x)
    (hmajorant : ∀ x, ‖R x‖ ^ 2 ≤ matrixValue D x)
    (hfinite : (J - η • (1 : Matrix (Fin N) (Fin N) ℂ) - δ⁻¹ • D).PosSemidef) : WindowPositive A := by
  intro f hf hc hs
  obtain ⟨z, x, hid⟩ := hsource f hf hc hs
  rw [hid]
  apply (nonnegative_iff C d).2 _ z x
  apply schur_nonneg_of_observed C d X (matrixValue J) (fun v => η * matrixValue 1 v)
    (fun v => matrixValue D v / δ) hobs
  · intro v
    exact (residual_penalty_le embed C X R hδ hfloor hrep v).trans
      (div_le_div_of_nonneg_right (hmajorant v) hδ.le)
  · intro v
    have h := hfinite.re_dotProduct_nonneg v
    change 0 ≤ (star v ⬝ᵥ (_ *ᵥ v)).re at h
    simp only [sub_mulVec, smul_mulVec, dotProduct_sub, dotProduct_smul,
      Complex.sub_re, Complex.smul_re, smul_eq_mul] at h
    unfold matrixValue
    rw [div_eq_inv_mul]
    linarith

end Schur

end GRWTSK.NumberTheory.WeilCenteredArithmetic
