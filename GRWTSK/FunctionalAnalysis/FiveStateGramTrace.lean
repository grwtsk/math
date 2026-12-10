/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import GRWTSK.FunctionalAnalysis.RadialWeightedTrace
import GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram

/-!
# The actual five-state Gram matrix as a weighted trace

The row map includes the original square-root row multiplier and all five
columns. Its continuous Gram form has exactly the entries of the previously
defined Gram matrix. A weight supported at one index extracts the fourth
normalized state without changing its arithmetic labels or weights.

The quantitative conclusion controls approximation. It does not estimate the
signed cofactor remainder or infer cancellation from smoothness or topology.
The final moving-coordinate example makes the failure of uniform projection
control explicit, despite convergence on every fixed Hilbert-space vector.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.Analysis.FiveStateGramTrace

open scoped BigOperators RealInnerProductSpace
open WithLp Matrix
open GRWTSK.Analysis.RadialWeightedTrace
open GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram

universe u

abbrev StateSpace := EuclideanSpace ℝ (Fin 5)

def stateBasis (j : Fin 5) : StateSpace := EuclideanSpace.single j 1

@[simp] theorem norm_stateBasis (j : Fin 5) : ‖stateBasis j‖ = 1 := by
  simp [stateBasis]

/-- A single supported weight, with total absolute mass exactly one. -/
def readoutWeight (n : ℕ) : ℝ := if n = 0 then 1 else 0

theorem summable_readoutWeight : Summable (fun n => ‖readoutWeight n‖) := by
  simpa only [readoutWeight, apply_ite norm, norm_one, norm_zero] using
    (hasSum_ite_eq (0 : ℕ) (1 : ℝ)).summable

theorem readoutWeight_mass : (∑' n, ‖readoutWeight n‖) = 1 := by
  simp only [readoutWeight, apply_ite norm, norm_one, norm_zero, tsum_ite_eq]

theorem weightedTrace_readout {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (A : BilinearForm (H := E)) (e : E) :
    weightedTrace (fun _ : ℕ => e) readoutWeight A = A e e := by
  simp [weightedTrace, readoutWeight, ite_mul]

section GeneralGram

variable {E K : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup K] [InnerProductSpace ℝ K]

/-- The actual continuous bilinear Gram form of a continuous row map. -/
def gramForm (A : E →L[ℝ] K) : BilinearForm (H := E) :=
  (innerSL ℝ).bilinearComp A A

@[simp] theorem gramForm_apply (A : E →L[ℝ] K) (x y : E) :
    gramForm A x y = ⟪A x, A y⟫ := rfl

theorem gramForm_diagonal (A : E →L[ℝ] K) (x : E) :
    gramForm A x x = ‖A x‖ ^ 2 := by
  simp

/-- The form difference is bounded before applying any trace readout. -/
theorem gramForm_difference_norm (A B : E →L[ℝ] K) :
    ‖gramForm A - gramForm B‖ ≤ (‖A‖ + ‖B‖) * ‖A - B‖ := by
  apply ContinuousLinearMap.opNorm_le_bound₂ _ (by positivity)
  intro x y
  have hid : (gramForm A - gramForm B) x y =
      ⟪(A - B) x, A y⟫ + ⟪B x, (A - B) y⟫ := by
    simp only [_root_.sub_apply, gramForm_apply,
      inner_sub_left, inner_sub_right]
    ring
  rw [hid]
  calc
    ‖⟪(A - B) x, A y⟫ + ⟪B x, (A - B) y⟫‖ ≤
        ‖⟪(A - B) x, A y⟫‖ + ‖⟪B x, (A - B) y⟫‖ := norm_add_le _ _
    _ ≤ ‖(A - B) x‖ * ‖A y‖ + ‖B x‖ * ‖(A - B) y‖ :=
      add_le_add (norm_inner_le_norm _ _) (norm_inner_le_norm _ _)
    _ ≤ (‖A - B‖ * ‖x‖) * (‖A‖ * ‖y‖) +
        (‖B‖ * ‖x‖) * (‖A - B‖ * ‖y‖) := by
      gcongr
      · exact (A - B).le_opNorm x
      · exact A.le_opNorm y
      · exact B.le_opNorm x
      · exact (A - B).le_opNorm y
    _ = ((‖A‖ + ‖B‖) * ‖A - B‖) * ‖x‖ * ‖y‖ := by ring

/-- The new weighted-trace theorem transfers the actual Gram-form error,
with no dimension factor because the readout has absolute mass one. -/
theorem gram_readout_error (A B : E →L[ℝ] K) (e : E) (he : ‖e‖ = 1) :
    |‖A e‖ ^ 2 - ‖B e‖ ^ 2| ≤ (‖A‖ + ‖B‖) * ‖A - B‖ := by
  have h := weightedTrace_lipschitz_bound (fun _ : ℕ => e) (fun _ => he)
    readoutWeight summable_readoutWeight (gramForm A) (gramForm B)
  rw [readoutWeight_mass, one_mul, weightedTrace_readout,
    weightedTrace_readout, gramForm_diagonal, gramForm_diagonal,
    Real.norm_eq_abs] at h
  exact h.trans (gramForm_difference_norm A B)

end GeneralGram

section FiveStates

variable {ι : Type u} [Fintype ι]

/-- The original row multiplier is built into each actual column vector. -/
def stateColumn (M : ℝ) (Z : Matrix ι (Fin 5) ℝ) (j : Fin 5) :
    EuclideanSpace ℝ ι := toLp 2 (fun m => Real.sqrt M * Z m j)

/-- The complete map from five state coefficients to the original rows. -/
def stateMap (M : ℝ) (Z : Matrix ι (Fin 5) ℝ) :
    StateSpace →L[ℝ] EuclideanSpace ℝ ι :=
  ∑ j : Fin 5, (EuclideanSpace.proj j).smulRight (stateColumn M Z j)

theorem stateMap_apply (M : ℝ) (Z : Matrix ι (Fin 5) ℝ)
    (x : StateSpace) (m : ι) :
    stateMap M Z x m = Real.sqrt M * ∑ j : Fin 5, Z m j * x j := by
  simp only [stateMap, _root_.sum_apply,
    ContinuousLinearMap.smulRight_apply, ofLp_sum, Finset.sum_apply, PiLp.smul_apply,
    stateColumn, smul_eq_mul, EuclideanSpace.coe_proj]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro j hj
  ring

theorem stateMap_basis (M : ℝ) (Z : Matrix ι (Fin 5) ℝ) (j : Fin 5) :
    stateMap M Z (stateBasis j) = stateColumn M Z j := by
  ext m
  rw [stateMap_apply]
  simp [stateBasis, stateColumn]

/-- Every Gram entry, including mixed entries, agrees with the source matrix. -/
theorem stateGram_entry (M : ℝ) (hM : 0 ≤ M) (Z : Matrix ι (Fin 5) ℝ)
    (i j : Fin 5) :
    gramForm (stateMap M Z) (stateBasis i) (stateBasis j) = gram M Z i j := by
  rw [gramForm_apply, stateMap_basis, stateMap_basis, gram_entry]
  simp only [stateColumn, PiLp.inner_apply, RCLike.inner_apply,
    conj_trivial]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro m hm
  calc
    Real.sqrt M * Z m j * (Real.sqrt M * Z m i) =
        (Real.sqrt M) ^ 2 * (Z m i * Z m j) := by ring
    _ = M * (Z m i * Z m j) := by rw [Real.sq_sqrt hM]

theorem fourth_weightedTrace_eq (M : ℝ) (hM : 0 ≤ M)
    (Z : Matrix ι (Fin 5) ℝ) :
    weightedTrace (fun _ : ℕ => stateBasis 4) readoutWeight
      (gramForm (stateMap M Z)) = gram M Z 4 4 := by
  rw [weightedTrace_readout, stateGram_entry M hM]

/-- The trace extracts the complete signed five-point quadratic form, with
the original eighth inverse mesh power and no discarded Gram entries. -/
theorem normalized_fourth_weightedTrace_eq (M h : ℝ) (hM : 0 ≤ M)
    (Y : Matrix ι (Fin 5) ℝ) :
    weightedTrace (fun _ : ℕ => stateBasis 4) readoutWeight
      (gramForm (stateMap M (normalizedSamples h Y))) =
      (h⁻¹) ^ 8 * (coefficients ⬝ᵥ (gram M Y *ᵥ coefficients)) := by
  rw [fourth_weightedTrace_eq M hM, fourth_energy_identity]

/-- A quantitative comparison of the actual last-state source energies. -/
theorem fourth_gram_error (M : ℝ) (hM : 0 ≤ M)
    (Z W : Matrix ι (Fin 5) ℝ) :
    |gram M Z 4 4 - gram M W 4 4| ≤
      (‖stateMap M Z‖ + ‖stateMap M W‖) * ‖stateMap M Z - stateMap M W‖ := by
  have h := gram_readout_error (stateMap M Z) (stateMap M W) (stateBasis 4)
    (norm_stateBasis 4)
  rw [← gramForm_diagonal, ← gramForm_diagonal,
    stateGram_entry M hM, stateGram_entry M hM] at h
  exact h

end FiveStates

section Projection

open Filter GRWTSK.Analysis.RadialLimits

/-- Each fixed row vector is approximated in squared norm. -/
theorem fixed_projection_energy_tendsto (x : RealL2) :
    Tendsto (fun N => ‖coordinateProjection N x‖ ^ 2) atTop (nhds (‖x‖ ^ 2)) :=
  (coordinateProjection_tendsto x).norm.pow 2

/-- A source growing with the truncation remains entirely outside it. -/
theorem moving_projection_energy_error (N : ℕ) :
    |‖coordinateUnit N‖ ^ 2 - ‖coordinateProjection N (coordinateUnit N)‖ ^ 2| = 1 := by
  rw [norm_coordinateUnit, coordinateProjection_unit_next]
  norm_num

/-- Strong convergence supplies no uniform squared-energy approximation on
the unit ball, hence no uniform bound for an unspecified growing source. -/
theorem no_uniform_projection_energy_convergence :
    ¬ ∀ ε : ℝ, 0 < ε → ∃ N₀ : ℕ, ∀ N : ℕ, N₀ ≤ N →
      ∀ x : RealL2, ‖x‖ ≤ 1 →
        |‖x‖ ^ 2 - ‖coordinateProjection N x‖ ^ 2| ≤ ε := by
  intro h
  obtain ⟨N, hN⟩ := h (1 / 2) (by norm_num)
  have hbad := hN N le_rfl (coordinateUnit N) (by simp)
  rw [moving_projection_energy_error] at hbad
  norm_num at hbad

end Projection

end GRWTSK.Analysis.FiveStateGramTrace
