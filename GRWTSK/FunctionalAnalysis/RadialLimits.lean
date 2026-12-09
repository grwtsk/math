/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import GRWTSK.FunctionalAnalysis.RadialCalculus

/-!
# Radial Hessian traces and infinite-dimensional obstructions

The consumer is Sections 5 and A of *Radial Differentiation Across Dimensions*
(7 December 2026).  This file implements genuine finite traces, absolutely
summable weighted diagonal traces, and a continuous-linear-functional
obstruction on the actual Hilbert space `lp (fun _ : ℕ => ℝ) 2`.

No unweighted infinite trace is postulated.  The weights and the chosen unit
directions are explicit mathematical data.  For an orthonormal basis and
nonnegative summable weights these are the spectral diagonal expressions for
the covariance-weighted Hessian trace.  The construction below does not replace
an arbitrary trace-class-operator spectral theorem by a certificate field.
-/

noncomputable section

namespace GRWTSK.Analysis.RadialLimits

open scoped BigOperators RealInnerProductSpace ENNReal
open Filter

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- The transverse Hessian of a squared-radius profile, with scalar derivatives
`s₁ = F_s` and `s₂ = F_ss` supplied at the base point. -/
def radialHessian (s₁ s₂ : ℝ) (b h k : H) : ℝ :=
  2 * s₁ * ⟪h, k⟫ + 4 * s₂ * ⟪b, h⟫ * ⟪b, k⟫

theorem radialHessian_unit_diagonal (s₁ s₂ : ℝ) (b e : H) (he : ‖e‖ = 1) :
    radialHessian s₁ s₂ b e e = 2 * s₁ + 4 * s₂ * ⟪b, e⟫ ^ 2 := by
  have hself : ⟪e, e⟫ = 1 := by rw [real_inner_self_eq_norm_sq, he]; norm_num
  simp only [radialHessian, hself]
  ring

/-- Taking a complete finite orthonormal trace produces the dimension factor. -/
theorem finite_radialHessian_trace {ι : Type*} [Fintype ι]
    (e : OrthonormalBasis ι ℝ H) (s₁ s₂ : ℝ) (b : H) :
    (∑ i, radialHessian s₁ s₂ b (e i) (e i)) =
      2 * s₁ * Fintype.card ι + 4 * s₂ * ‖b‖ ^ 2 := by
  simp_rw [radialHessian_unit_diagonal s₁ s₂ b _ (e.orthonormal.norm_eq_one _)]
  rw [Finset.sum_add_distrib]
  simp only [← Finset.mul_sum, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  rw [e.sum_sq_inner_left]
  ring

/-- The diagonal entries of the Hessian of squared norm are all two. -/
theorem squaredNorm_hessian_diagonal (e : H) (he : ‖e‖ = 1) :
    radialHessian 1 0 (0 : H) e e = 2 := by
  simp [radialHessian_unit_diagonal 1 0 0 e he]

theorem squaredNorm_finite_trace {ι : Type*} [Fintype ι]
    (e : OrthonormalBasis ι ℝ H) :
    (∑ i, radialHessian 1 0 (0 : H) (e i) (e i)) = 2 * Fintype.card ι := by
  simpa using finite_radialHessian_trace e 1 0 (0 : H)

/-- The partial unweighted traces diverge. -/
theorem squaredNorm_trace_tendsto_atTop :
    Tendsto (fun n : ℕ => (2 : ℝ) * n) atTop atTop :=
  tendsto_natCast_atTop_atTop.const_mul_atTop (by norm_num)

theorem inner_sq_le_of_norm_one (b e : H) (he : ‖e‖ = 1) :
    ⟪b, e⟫ ^ 2 ≤ ‖b‖ ^ 2 := by
  have h : |⟪b, e⟫| ≤ ‖b‖ := by
    simpa only [Real.norm_eq_abs, he, mul_one] using (norm_inner_le_norm (𝕜 := ℝ) b e)
  nlinarith [sq_abs ⟪b, e⟫, norm_nonneg b, abs_nonneg ⟪b, e⟫]

/-- Absolute summability of weights controls every fixed radial rank-one term. -/
theorem summable_weighted_inner_sq (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (b : H) :
    Summable (fun n => w n * ⟪b, e n⟫ ^ 2) := by
  apply (hw.mul_right (‖b‖ ^ 2)).of_norm_bounded
  intro n
  rw [norm_mul, Real.norm_eq_abs (⟪b, e n⟫ ^ 2), abs_of_nonneg (sq_nonneg _)]
  exact mul_le_mul_of_nonneg_left (inner_sq_le_of_norm_one b (e n) (he n)) (norm_nonneg _)

/-- Spectral weighted squared-radius term. -/
def weightedRadialEnergy (e : ℕ → H) (w : ℕ → ℝ) (b : H) : ℝ :=
  ∑' n, w n * ⟪b, e n⟫ ^ 2

def weightedRadialTrace (e : ℕ → H) (w : ℕ → ℝ)
    (s₁ s₂ : ℝ) (b : H) : ℝ :=
  ∑' n, w n * radialHessian s₁ s₂ b (e n) (e n)

theorem summable_weighted_radialHessian (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (s₁ s₂ : ℝ) (b : H) :
    Summable (fun n => w n * radialHessian s₁ s₂ b (e n) (e n)) := by
  have h := ((summable_norm_iff.mp hw).mul_left (2 * s₁)).add
    ((summable_weighted_inner_sq e he w hw b).mul_left (4 * s₂))
  convert h using 1
  funext n
  rw [radialHessian_unit_diagonal s₁ s₂ b _ (he n)]
  ring

/-- The infinite spectral trace formula has no formal substitution of infinity
for a dimension.  Both series are proved summable. -/
theorem weightedRadialTrace_eq (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (s₁ s₂ : ℝ) (b : H) :
    weightedRadialTrace e w s₁ s₂ b =
      2 * s₁ * (∑' n, w n) + 4 * s₂ * weightedRadialEnergy e w b := by
  have hw' : Summable w := summable_norm_iff.mp hw
  have hb := summable_weighted_inner_sq e he w hw b
  unfold weightedRadialTrace weightedRadialEnergy
  calc
    (∑' n, w n * radialHessian s₁ s₂ b (e n) (e n)) =
        ∑' n, (2 * s₁ * w n + 4 * s₂ * (w n * ⟪b, e n⟫ ^ 2)) := by
      congr 1
      funext n
      rw [radialHessian_unit_diagonal s₁ s₂ b _ (he n)]
      ring
    _ = _ := by
      rw [Summable.tsum_add (hw'.mul_left _) (hb.mul_left _), tsum_mul_left,
        tsum_mul_left]

theorem weightedRadialTrace_axis (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) (s₁ s₂ : ℝ) :
    weightedRadialTrace e w s₁ s₂ 0 = 2 * s₁ * (∑' n, w n) := by
  rw [weightedRadialTrace_eq e he w hw]
  simp [weightedRadialEnergy]

/-- A concrete positive summable sequence for the chosen spectral weighting. -/
def dyadicWeight (n : ℕ) : ℝ := (1 / 2) ^ (n + 1)

theorem hasSum_dyadicWeight : HasSum dyadicWeight 1 := by
  have h : HasSum (fun n : ℕ => (1 / 2 : ℝ) ^ n) 2 := by
    convert hasSum_geometric_of_norm_lt_one (ξ := (1 / 2 : ℝ)) (by norm_num) using 1
    norm_num
  convert h.mul_left (1 / 2 : ℝ) using 1
  · funext n
    simp [dyadicWeight, pow_succ, mul_comm]
  · norm_num

theorem dyadicWeight_pos (n : ℕ) : 0 < dyadicWeight n := by
  unfold dyadicWeight
  positivity

/-- The same bounded Hessian has weighted trace two at every truncation limit. -/
theorem squaredNorm_dyadic_trace (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1) :
    weightedRadialTrace e dyadicWeight 1 0 0 = 2 := by
  rw [weightedRadialTrace_axis e he dyadicWeight hasSum_dyadicWeight.summable.norm]
  rw [hasSum_dyadicWeight.tsum_eq]
  norm_num

/-- Actual countably infinite real Hilbert space. -/
abbrev RealL2 := lp (fun _ : ℕ => ℝ) 2

def coordinateUnit (n : ℕ) : RealL2 := lp.single 2 n 1

@[simp] theorem norm_coordinateUnit (n : ℕ) : ‖coordinateUnit n‖ = 1 := by
  simp [coordinateUnit, lp.norm_single (by norm_num : (0 : ℝ≥0∞) < 2)]

/-- Compatible finite coordinate functionals with coefficients `n+1` cannot
extend to a continuous linear functional on ℓ². -/
theorem no_continuous_linear_extension_of_growing_coordinates :
    ¬ ∃ T : RealL2 →L[ℝ] ℝ, ∀ n : ℕ, T (coordinateUnit n) = (n : ℝ) + 1 := by
  rintro ⟨T, hT⟩
  obtain ⟨n, hn⟩ := exists_nat_gt ‖T‖
  have h := T.le_opNorm (coordinateUnit n)
  rw [norm_coordinateUnit, mul_one, hT] at h
  have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  rw [Real.norm_eq_abs, abs_of_nonneg (by linarith)] at h
  linarith

/-- Finite coordinate projection, as an actual bounded operator on ℓ². -/
def coordinateProjection (N : ℕ) : RealL2 →L[ℝ] RealL2 :=
  ∑ i ∈ Finset.range N,
    (lp.singleContinuousLinearMap ℝ (fun _ : ℕ => ℝ) 2 i).comp
      (lp.evalCLM ℝ (fun _ : ℕ => ℝ) 2 i)

theorem coordinateProjection_apply (N : ℕ) (x : RealL2) :
    coordinateProjection N x = ∑ i ∈ Finset.range N, lp.single 2 i (x i) := by
  simp [coordinateProjection, lp.evalCLM, lp.evalₗ]
  rfl

theorem coordinateProjection_apply_coordinate (N : ℕ) (x : RealL2) (j : ℕ) :
    coordinateProjection N x j = if j < N then x j else 0 := by
  simp only [coordinateProjection_apply, lp.coeFn_sum, Finset.sum_apply,
    lp.coeFn_single, Finset.sum_pi_single, Finset.mem_range]

/-- Every fixed vector is recovered in Hilbert norm. -/
theorem coordinateProjection_tendsto (x : RealL2) :
    Tendsto (fun N => coordinateProjection N x) atTop (nhds x) := by
  simpa only [coordinateProjection_apply] using
    (lp.hasSum_single (by norm_num : (2 : ℝ≥0∞) ≠ ⊤) x).tendsto_sum_nat

theorem coordinateProjection_unit_next (N : ℕ) :
    coordinateProjection N (coordinateUnit N) = 0 := by
  rw [coordinateProjection_apply]
  apply Finset.sum_eq_zero
  intro i hi
  have hne : N ≠ i := Nat.ne_of_gt (Finset.mem_range.mp hi)
  simp [coordinateUnit, lp.single_apply, hne.symm]

/-- Strong convergence does not imply operator-norm convergence.  A unit vector
outside the current truncation witnesses an error of at least one. -/
theorem one_le_coordinateProjection_operator_error (N : ℕ) :
    1 ≤ ‖ContinuousLinearMap.id ℝ RealL2 - coordinateProjection N‖ := by
  have h := (ContinuousLinearMap.id ℝ RealL2 - coordinateProjection N).le_opNorm
    (coordinateUnit N)
  simpa only [sub_apply, ContinuousLinearMap.id_apply,
    coordinateProjection_unit_next, sub_zero, norm_coordinateUnit, mul_one] using h

theorem coordinateProjection_operator_error_le_one (N : ℕ) :
    ‖ContinuousLinearMap.id ℝ RealL2 - coordinateProjection N‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro x
  rw [one_mul]
  apply lp.norm_mono (by norm_num : (2 : ℝ≥0∞) ≠ 0)
  intro j
  change ‖x j - coordinateProjection N x j‖ ≤ ‖x j‖
  rw [coordinateProjection_apply_coordinate]
  split_ifs <;> simp

theorem coordinateProjection_operator_error_eq_one (N : ℕ) :
    ‖ContinuousLinearMap.id ℝ RealL2 - coordinateProjection N‖ = 1 :=
  le_antisymm (coordinateProjection_operator_error_le_one N)
    (one_le_coordinateProjection_operator_error N)

theorem two_le_squaredNorm_hessian_projection_error (N : ℕ) :
    2 ≤ ‖(2 : ℝ) • (ContinuousLinearMap.id ℝ RealL2 - coordinateProjection N)‖ := by
  rw [norm_smul]
  norm_num
  linarith [one_le_coordinateProjection_operator_error N]

theorem squaredNorm_hessian_projection_error_eq_two (N : ℕ) :
    ‖(2 : ℝ) • (ContinuousLinearMap.id ℝ RealL2 - coordinateProjection N)‖ = 2 := by
  rw [norm_smul, coordinateProjection_operator_error_eq_one]
  norm_num

section ActualHessian

open GRWTSK.Analysis.RadialCalculus

/-- Return to the original observable: the abstract radial form above is its
actual second transverse Fréchet derivative. -/
theorem actual_transverse_hessian_eq_radialHessian {φ : ℝ × ℝ → ℝ}
    (hφ : ContDiff ℝ 2 φ) (p : ℝ × H) (h k : H) :
    fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q (0, h)) p (0, k) =
      radialHessian (fderiv ℝ φ (squaredRadialData p) (0, 1))
        (fderiv ℝ (fderiv ℝ φ) (squaredRadialData p) (0, 1) (0, 1)) p.2 h k :=
  secondFDeriv_radialLift_transverse_of_contDiff hφ p h k

theorem actual_finite_transverse_trace {ι : Type*} [Fintype ι]
    (e : OrthonormalBasis ι ℝ H) {φ : ℝ × ℝ → ℝ}
    (hφ : ContDiff ℝ 2 φ) (p : ℝ × H) :
    (∑ i, fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q (0, e i))
      p (0, e i)) =
      2 * fderiv ℝ φ (squaredRadialData p) (0, 1) * Fintype.card ι +
        4 * fderiv ℝ (fderiv ℝ φ) (squaredRadialData p) (0, 1) (0, 1) * ‖p.2‖ ^ 2 := by
  simp_rw [actual_transverse_hessian_eq_radialHessian hφ]
  exact finite_radialHessian_trace e _ _ p.2

theorem actual_weighted_transverse_trace (e : ℕ → H) (he : ∀ n, ‖e n‖ = 1)
    (w : ℕ → ℝ) (hw : Summable fun n => ‖w n‖) {φ : ℝ × ℝ → ℝ}
    (hφ : ContDiff ℝ 2 φ) (p : ℝ × H) :
    (∑' i, w i * fderiv ℝ (fun q : ℝ × H => fderiv ℝ (radialLift φ) q (0, e i))
      p (0, e i)) =
      2 * fderiv ℝ φ (squaredRadialData p) (0, 1) * (∑' n, w n) +
        4 * fderiv ℝ (fderiv ℝ φ) (squaredRadialData p) (0, 1) (0, 1) *
          weightedRadialEnergy e w p.2 := by
  simp_rw [actual_transverse_hessian_eq_radialHessian hφ]
  exact weightedRadialTrace_eq e he w hw _ _ p.2

end ActualHessian

end GRWTSK.Analysis.RadialLimits
