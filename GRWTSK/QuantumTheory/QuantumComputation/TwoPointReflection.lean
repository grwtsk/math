/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Data.Matrix.Block
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.CStarAlgebra.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Module
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Ring

/-! # Rank of a tagged rank-one reflection update

Changing the marked unit vector from `u` to `v` changes only the span of
those two vectors. The inactive tag can carry an arbitrary common matrix.
The Euclidean operator distance is exactly twice the square root of one
minus the squared absolute overlap. With the negative reference reflection
on the inactive tag, the full matrix is a traceless self-adjoint involution.
-/

namespace GRWTSK.QuantumComputation.TwoPointReflection

open Matrix
open scoped Matrix BigOperators

variable {ι : Type*}

/-- The outer product `|v⟩⟨v|`. -/
def projector (v : ι → ℂ) : Matrix ι ι ℂ := vecMulVec v (star v)

theorem projector_adjoint (v : ι → ℂ) : (projector v)ᴴ = projector v := by
  simp [projector]

theorem projector_idempotent [Fintype ι] (v : ι → ℂ) (hv : star v ⬝ᵥ v = 1) :
    projector v * projector v = projector v := by
  simp [projector, vecMulVec_mul_vecMulVec, hv]

theorem projector_rank [Fintype ι] (v : ι → ℂ) (hv : star v ⬝ᵥ v = 1) : (projector v).rank = 1 := by
  have hv0 : v ≠ 0 := by rintro rfl; simp at hv
  have image : LinearMap.range (projector v).mulVecLin = ℂ ∙ v := by
    apply le_antisymm
    · rintro _ ⟨x, rfl⟩
      change vecMulVec v (star v) *ᵥ x ∈ ℂ ∙ v
      rw [vecMulVec_mulVec, op_smul_eq_smul]
      exact Submodule.smul_mem _ _ (Submodule.mem_span_singleton_self v)
    · rw [Submodule.span_singleton_le_iff_mem]
      refine ⟨v, ?_⟩
      change vecMulVec v (star v) *ᵥ v = v
      simp [vecMulVec_mulVec, hv]
  rw [Matrix.rank, image, finrank_span_singleton hv0]

/-- Reflection that flips the marked vector and fixes its orthogonal complement. -/
def reflection [DecidableEq ι] (v : ι → ℂ) : Matrix ι ι ℂ := 1 - (projector v + projector v)

theorem reflection_adjoint [DecidableEq ι] (v : ι → ℂ) : (reflection v)ᴴ = reflection v := by
  simp [reflection, projector_adjoint]

theorem reflection_involution [Fintype ι] [DecidableEq ι] (v : ι → ℂ) (hv : star v ⬝ᵥ v = 1) :
    reflection v * reflection v = 1 := by
  unfold reflection
  noncomm_ring [projector_idempotent v hv]

/-- Place a vector on the active (left) tag and extend it by zero. -/
def active {κ : Type*} (v : ι → ℂ) : ι ⊕ κ → ℂ := Sum.elim v (fun _ => 0)

/-- The active tag carries the reflection and the inactive tag carries `D`. -/
def tagged [DecidableEq ι] {κ : Type*} (v : ι → ℂ) (D : Matrix κ κ ℂ) : Matrix (ι ⊕ κ) (ι ⊕ κ) ℂ :=
  fromBlocks (reflection v) 0 0 D

theorem tagged_difference [DecidableEq ι] {κ : Type*} (v u : ι → ℂ) (D : Matrix κ κ ℂ) :
    tagged v D - tagged u D =
      (2 : ℂ) • (projector (active (κ := κ) u) - projector (active v)) := by
  ext i j
  cases i <;> cases j <;> simp [tagged, reflection, projector, active, vecMulVec_apply]
  ring

private theorem rank_two_dyads {η : Type*} [Fintype η] (u v : η → ℂ) :
    ((2 : ℂ) • (projector u - projector v)).rank ≤ 2 := by
  let C : Matrix η Bool ℂ := fun i b => if b then v i else u i
  let R : Matrix Bool η ℂ := fun b j => if b then -2 * star (v j) else 2 * star (u j)
  have factor : (2 : ℂ) • (projector u - projector v) = C * R := by
    ext i j
    rw [Matrix.mul_apply]
    simp [C, R, projector, vecMulVec_apply]
    ring
  rw [factor]
  exact (Matrix.rank_mul_le_left C R).trans (by simpa using C.rank_le_card_width)

/-- Keeping the inactive tag fixed makes the rank change at most two in the
entire matrix. This holds even before imposing normalization on the vectors. -/
theorem tagged_rank_le_two [Fintype ι] [DecidableEq ι] {κ : Type*} [Fintype κ] (v u : ι → ℂ) (D : Matrix κ κ ℂ) :
    (tagged v D - tagged u D).rank ≤ 2 := by
  rw [tagged_difference]
  exact rank_two_dyads _ _

theorem conjugate_reflection [Fintype ι] [DecidableEq ι] (U : Matrix ι ι ℂ)
    (hU : U * Uᴴ = 1) (u : ι → ℂ) : U * reflection u * Uᴴ = reflection (U *ᵥ u) := by
  simp [reflection, projector, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_add, Matrix.add_mul,
    mul_vecMulVec, vecMulVec_mul, vecMul_conjTranspose, hU]

/-- Controlled conjugation on the active tag. -/
theorem controlled_conjugate [Fintype ι] [DecidableEq ι] {κ : Type*} [Fintype κ] [DecidableEq κ]
    (U : Matrix ι ι ℂ) (hU : U * Uᴴ = 1) (u : ι → ℂ) (D : Matrix κ κ ℂ) :
    fromBlocks U 0 0 (1 : Matrix κ κ ℂ) * tagged u D * (fromBlocks U 0 0 (1 : Matrix κ κ ℂ))ᴴ =
      tagged (U *ᵥ u) D := by
  simp [tagged, fromBlocks_multiply, fromBlocks_conjTranspose, conjugate_reflection U hU]

theorem tagged_adjoint [DecidableEq ι] (v u : ι → ℂ) :
    (tagged v (-reflection u))ᴴ = tagged v (-reflection u) := by
  simp [tagged, fromBlocks_conjTranspose, reflection_adjoint]

/-- The reference block with opposite sign gives an exact involution. -/
theorem tagged_involution [Fintype ι] [DecidableEq ι] (v u : ι → ℂ)
    (hv : star v ⬝ᵥ v = 1) (hu : star u ⬝ᵥ u = 1) :
    tagged v (-reflection u) * tagged v (-reflection u) = 1 := by
  simp [tagged, fromBlocks_multiply, reflection_involution v hv, reflection_involution u hu,
    fromBlocks_one]

/-- Both unit vectors contribute unit trace to their respective projectors.
Consequently the two tagged reflection blocks have cancelling traces. -/
theorem tagged_trace [Fintype ι] [DecidableEq ι] (v u : ι → ℂ)
    (hv : star v ⬝ᵥ v = 1) (hu : star u ⬝ᵥ u = 1) :
    (tagged v (-reflection u)).trace = 0 := by
  have tr (w : ι → ℂ) (hw : star w ⬝ᵥ w = 1) :
      (reflection w).trace = (1 : Matrix ι ι ℂ).trace - (1 + 1) := by
    simp [reflection, projector, dotProduct_comm w (star w), hw]
  calc
    _ = (reflection v).trace - (reflection u).trace := by
      simp [Matrix.trace, Matrix.diag, tagged, Fintype.sum_sum_type, sub_eq_add_neg]
    _ = _ := by rw [tr v hv, tr u hu, sub_self]

private theorem sandwich [Fintype ι] (u v : ι → ℂ) :
    projector u * projector v * projector u =
      ((star u ⬝ᵥ v) * (star v ⬝ᵥ u)) • projector u := by
  simp [projector, vecMulVec_mul_vecMulVec, vecMulVec_smul, smul_mul_assoc, smul_smul]

open scoped Matrix.Norms.L2Operator

/-- The operator norm here is the complex Euclidean operator norm. -/
theorem projector_distance [Fintype ι] [DecidableEq ι] (u v : ι → ℂ)
    (hu : star u ⬝ᵥ u = 1) (hv : star v ⬝ᵥ v = 1) :
    ‖projector u - projector v‖ = Real.sqrt (1 - ‖star u ⬝ᵥ v‖ ^ 2) := by
  have norm_one (w : ι → ℂ) (hw : star w ⬝ᵥ w = 1) : ‖WithLp.toLp 2 w‖ = 1 := by
    have h := inner_self_eq_norm_sq (𝕜 := ℂ) (WithLp.toLp 2 w)
    rw [EuclideanSpace.inner_toLp_toLp, dotProduct_comm, hw] at h
    norm_num at h
    nlinarith [norm_nonneg (WithLp.toLp 2 w)]
  have hoverlap := norm_inner_le_norm (𝕜 := ℂ) (WithLp.toLp 2 u) (WithLp.toLp 2 v)
  rw [EuclideanSpace.inner_toLp_toLp, dotProduct_comm, norm_one u hu, norm_one v hv, mul_one] at hoverlap
  let D := projector u - projector v
  let t := (star u ⬝ᵥ v) * (star v ⬝ᵥ u)
  have ht : t = ((‖star u ⬝ᵥ v‖ ^ 2 : ℝ) : ℂ) := by
    change _ * _ = _
    conv_lhs => rhs; rw [star_dotProduct]
    simpa only [Complex.ofReal_pow, Complex.star_def] using Complex.mul_conj' (star u ⬝ᵥ v)
  have hcubic : D ^ 3 = (1 - t) • D := calc
    _ = D - projector u * projector v * projector u + projector v * projector u * projector v := by
      dsimp [D]
      noncomm_ring [projector_idempotent u hu, projector_idempotent v hv]
    _ = _ := by
      rw [sandwich, sandwich, mul_comm (star v ⬝ᵥ u) (star u ⬝ᵥ v)]
      dsimp [D, t]
      module
  have hfourth : D ^ 4 = (1 - t) • D ^ 2 := by
    rw [pow_succ D 3, hcubic, smul_mul_assoc, sq]
  have hself : IsSelfAdjoint D := by
    change (projector u - projector v)ᴴ = _
    simp [D, projector_adjoint]
  have hnonneg : 0 ≤ 1 - ‖star u ⬝ᵥ v‖ ^ 2 := by nlinarith [norm_nonneg (star u ⬝ᵥ v)]
  change ‖D‖ = _
  by_cases hD : D = 0
  · have hsame : projector u = projector v := sub_eq_zero.mp hD
    have hscale : t • projector u = projector u := by
      rw [← sandwich, ← hsame, projector_idempotent u hu, projector_idempotent u hu]
    have hzero : (t - 1) • projector u = 0 := by rw [sub_smul, one_smul, hscale, sub_self]
    have hP : projector u ≠ 0 := by
      intro h
      have hr := projector_rank u hu
      simp [h] at hr
    have ht1 := sub_eq_zero.mp ((smul_eq_zero.mp hzero).resolve_right hP)
    rw [ht] at ht1
    have hreal : ‖star u ⬝ᵥ v‖ ^ 2 = 1 := by exact_mod_cast ht1
    simp [hD, hreal]
  have hnorm : ‖D‖ ^ 4 = (1 - ‖star u ⬝ᵥ v‖ ^ 2) * ‖D‖ ^ 2 := calc
    _ = ‖D ^ 4‖ := (hself.norm_pow_two_pow 2).symm
    _ = ‖(1 - t : ℂ)‖ * ‖D ^ 2‖ := by rw [hfourth, norm_smul]
    _ = _ := by
      rw [ht, ← Complex.ofReal_one, ← Complex.ofReal_sub, Complex.norm_real,
        Real.norm_eq_abs, abs_of_nonneg hnonneg]
      exact congrArg (_ * ·) (hself.norm_pow_two_pow 1)
  have hsquare : ‖D‖ ^ 2 = 1 - ‖star u ⬝ᵥ v‖ ^ 2 := by
    apply mul_right_cancel₀ (pow_ne_zero 2 (norm_ne_zero_iff.mpr hD))
    calc
      ‖D‖ ^ 2 * ‖D‖ ^ 2 = ‖D‖ ^ 4 := by ring
      _ = _ := hnorm
  rw [← hsquare, Real.sqrt_sq (norm_nonneg D)]

private theorem active_overlap {κ : Type*} [Fintype ι] [Fintype κ] (u v : ι → ℂ) :
    star (active (κ := κ) u) ⬝ᵥ active v = star u ⬝ᵥ v := by
  simp [active, dotProduct, Fintype.sum_sum_type]

/-- The Euclidean operator distance in the whole tagged space depends only
on the original two unit vectors' absolute overlap. -/
theorem tagged_distance [Fintype ι] [DecidableEq ι] {κ : Type*} [Fintype κ] [DecidableEq κ]
    (v u : ι → ℂ) (D : Matrix κ κ ℂ) (hv : star v ⬝ᵥ v = 1) (hu : star u ⬝ᵥ u = 1) :
    ‖tagged v D - tagged u D‖ = 2 * Real.sqrt (1 - ‖star u ⬝ᵥ v‖ ^ 2) := by
  rw [tagged_difference, norm_smul]
  have dist := projector_distance (active (κ := κ) u) (active v)
    ((active_overlap u u).trans hu) ((active_overlap v v).trans hv)
  rw [active_overlap] at dist
  rw [dist]
  norm_num

end GRWTSK.QuantumComputation.TwoPointReflection
