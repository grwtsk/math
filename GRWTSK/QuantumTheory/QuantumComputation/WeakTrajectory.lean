/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Analysis.InnerProductSpace.LinearMap
import Mathlib.Tactic.Linarith

/-! Error bounds for locally checking a weakly overlapping vector trajectory.
See `WeakTrajectory.md` for the verifier and affine-support obstruction. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.WeakTrajectory

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

/-- Local discrepancies control overlap at every prefix, for an arbitrary
candidate vector sequence and the normalized exact isometric trajectory. -/
theorem prefix_overlap (U : ℕ → E →ₗᵢ[ℂ] E) (ψ w : ℕ → E)
    (step : ∀ t, ψ (t+1) = U t (ψ t)) (unit : ∀ t, ‖ψ t‖ = 1) (j : ℕ) :
    ‖inner ℂ (ψ 0) (w 0)‖ ≤ ‖inner ℂ (ψ j) (w j)‖ +
      ∑ t ∈ Finset.range j, ‖U t (w t) - w (t+1)‖ := by
  induction j with
  | zero => simp
  | succ j ih =>
    have link : ‖inner ℂ (ψ j) (w j)‖ ≤
        ‖inner ℂ (ψ (j+1)) (w (j+1))‖ + ‖U j (w j) - w (j+1)‖ := by
      have eqn : inner ℂ (ψ j) (w j) = inner ℂ (ψ (j+1)) (w (j+1)) +
          inner ℂ (ψ (j+1)) (U j (w j) - w (j+1)) := by
        rw [inner_sub_right, add_sub_cancel, step, (U j).inner_map_map]
      rw [eqn]
      exact (norm_add_le _ _).trans <| add_le_add_right (by
        simpa only [unit, one_mul] using
          (norm_inner_le_norm (𝕜 := ℂ) (ψ (j+1)) (U j (w j) - w (j+1)))) _
    rw [Finset.sum_range_succ]
    linarith

/-- A self-adjoint projector's readout obeys the endpoint inequality. The
proof needs only its adjoint identity on the two supplied vectors. -/
theorem endpoint_bound (ψ w pψ pw : E) (unit : ‖ψ‖ = 1)
    (adj : inner ℂ ψ pw = inner ℂ pψ w) :
    ‖inner ℂ ψ w‖ ≤ ‖pψ‖ * ‖w‖ + ‖w - pw‖ := by
  have eqn : inner ℂ ψ w = inner ℂ pψ w + inner ℂ ψ (w - pw) := by
    rw [inner_sub_right, ← adj, add_sub_cancel]
  rw [eqn]
  exact (norm_add_le _ _).trans <| add_le_add (norm_inner_le_norm _ _) (by
    simpa only [unit, one_mul] using (norm_inner_le_norm (𝕜 := ℂ) ψ (w - pw)))

/-- The score obtained from the accessible overlaps lower-bounds the output
amplitude after accounting for the final candidate norm. -/
theorem score_bound (U : ℕ → E →ₗᵢ[ℂ] E) (ψ w : ℕ → E)
    (step : ∀ t, ψ (t+1) = U t (ψ t)) (unit : ∀ t, ‖ψ t‖ = 1) (T : ℕ)
    (pψ pw : E) (adj : inner ℂ (ψ T) pw = inner ℂ pψ (w T))
    {B : ℝ} (budget : ‖w T‖ ≤ B) :
    ‖inner ℂ (ψ 0) (w 0)‖ - (∑ t ∈ Finset.range T, ‖U t (w t) - w (t+1)‖) -
      ‖w T - pw‖ ≤ ‖pψ‖ * B := by
  have h₀ := prefix_overlap U ψ w step unit T
  have h₁ := endpoint_bound (ψ T) (w T) pψ pw (unit T) adj
  have h₂ := mul_le_mul_of_nonneg_left budget (norm_nonneg pψ)
  linarith

end GRWTSK.QuantumComputation.WeakTrajectory
