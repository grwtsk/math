/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Matrix.PosDef
import Mathlib.Algebra.Order.Star.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# A finite positive-node realization of a positive moment pencil

A positive definite mass matrix and a positive semidefinite shifted matrix
give a finite Stieltjes representation of their resolvent quadratic form.
The proof uses the mass matrix's inner product and the finite-dimensional
spectral theorem. Nodes may repeat and weights may be zero, so the result
uses at most the matrix dimension many nodes. Positive definiteness of the
shifted matrix makes all selected nodes strictly positive.
-/

namespace GRWTSK.WeilStieltjesSpectral

open Matrix
open scoped BigOperators InnerProductSpace

noncomputable section

/-- Spectral coordinates of a nonnegative symmetric operator give the scalar
Stieltjes representation of any family satisfying its resolvent equation. -/
theorem symmetric_resolvent_representation
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E] {m : ℕ} (hdim : Module.finrank ℝ E = m)
    (T : E →ₗ[ℝ] E) (hT : T.IsSymmetric)
    (hnonneg : ∀ y : E, 0 ≤ inner ℝ y (T y)) (g : E) (q : ℝ → E)
    (hsolve : ∀ x : ℝ, 0 ≤ x → q x+x • T (q x) = g) :
    ∃ v W : Fin m → ℝ,
      (∀ i, 0 ≤ v i) ∧ (∀ i, 0 ≤ W i) ∧
      ((∀ y : E, y ≠ 0 → 0 < inner ℝ y (T y)) → ∀ i, 0 < v i) ∧
      ∀ x : ℝ, 0 ≤ x → inner ℝ g (q x) = ∑ i, W i / (1+x*v i) := by
  let B := hT.eigenvectorBasis hdim
  let v := hT.eigenvalues hdim
  let W : Fin m → ℝ := fun i => (B.repr g i)^2
  have heigen (i : Fin m) : T (B i) = v i • B i :=
    hT.apply_eigenvectorBasis hdim i
  have hvalue (i : Fin m) : inner ℝ (B i) (T (B i)) = v i := by
    rw [heigen, inner_smul_right, real_inner_self_eq_norm_sq, B.norm_eq_one]
    simp
  have hv (i : Fin m) : 0 ≤ v i := by
    rw [← hvalue i]
    exact hnonneg (B i)
  refine ⟨v, W, hv, (fun i => sq_nonneg _), ?_, ?_⟩
  · intro hstrict i
    rw [← hvalue i]
    exact hstrict (B i) (B.orthonormal.ne_zero i)
  · intro x hx
    have hcoords (i : Fin m) : B.repr (q x) i = B.repr g i / (1+x*v i) := by
      have h := congrArg (fun y : E => B.repr y i) (hsolve x hx)
      simp only [map_add, map_smul, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul] at h
      have hd := hT.eigenvectorBasis_apply_self_apply hdim (q x) i
      change B.repr (T (q x)) i = v i * B.repr (q x) i at hd
      rw [hd] at h
      have hden : 0 < 1+x*v i := add_pos_of_pos_of_nonneg (by norm_num)
        (mul_nonneg hx (hv i))
      apply (eq_div_iff hden.ne').2
      nlinarith only [h]
    calc
      inner ℝ g (q x) = ∑ i, inner ℝ g (B i)*inner ℝ (B i) (q x) :=
        (B.sum_inner_mul_inner g (q x)).symm
      _ = ∑ i, W i / (1+x*v i) := by
        apply Finset.sum_congr rfl
        intro i _
        rw [← real_inner_comm g (B i), ← B.repr_apply_apply g i,
          ← B.repr_apply_apply (q x) i, hcoords i]
        dsimp [W]
        ring

/-- A positive definite mass matrix and a semidefinite shifted matrix admit
an exact finite-node resolvent representation, with nonnegative weights. -/
theorem pencil_representation {m : ℕ} (H S : Matrix (Fin m) (Fin m) ℝ)
    (hH : H.PosDef) (hS : S.PosSemidef) (b : Fin m → ℝ) :
    ∃ v W : Fin m → ℝ,
      (∀ i, 0 ≤ v i) ∧ (∀ i, 0 ≤ W i) ∧
      (S.PosDef → ∀ i, 0 < v i) ∧
      ∀ x : ℝ, 0 ≤ x →
        b ⬝ᵥ ((H+x • S)⁻¹ *ᵥ b) = ∑ i, W i / (1+x*v i) := by
  let E := Fin m → ℝ
  let instNormed : NormedAddCommGroup E := H.toNormedAddCommGroup hH
  let instSemi : SeminormedAddCommGroup E := instNormed.toSeminormedAddCommGroup
  let instInner : InnerProductSpace ℝ E := H.toInnerProductSpace hH.posSemidef
  have hinner (y z : E) : inner ℝ y z = y ⬝ᵥ (H *ᵥ z) := by
    change (H *ᵥ z) ⬝ᵥ star y = y ⬝ᵥ (H *ᵥ z)
    simp only [star_trivial, dotProduct_comm]
  let T : E →ₗ[ℝ] E := (H⁻¹*S).mulVecLin
  let g : E := H⁻¹ *ᵥ b
  let q : ℝ → E := fun x => (H+x • S)⁻¹ *ᵥ b
  have hHdet : IsUnit H.det := (Matrix.isUnit_iff_isUnit_det H).mp hH.isUnit
  have hHT (y : E) : H *ᵥ T y = S *ᵥ y := by
    change H *ᵥ ((H⁻¹*S) *ᵥ y) = S *ᵥ y
    rw [Matrix.mulVec_mulVec, ← Matrix.mul_assoc,
      Matrix.mul_nonsing_inv H hHdet, Matrix.one_mul]
  have hTinner (y z : E) : inner ℝ y (T z) = y ⬝ᵥ (S *ᵥ z) := by
    rw [hinner, hHT]
  have hT : LinearMap.IsSymmetric (𝕜 := ℝ) (E := E) T := by
    intro y z
    rw [← real_inner_comm (T y) z, hTinner, hTinner]
    simpa only [star_trivial] using hS.isHermitian.star_dotProduct_mulVec_comm z y
  have hnonneg (y : E) : 0 ≤ inner ℝ y (T y) := by
    rw [hTinner]
    simpa only [star_trivial] using hS.dotProduct_mulVec_nonneg y
  have hsolve (x : ℝ) (hx : 0 ≤ x) : q x+x • T (q x) = g := by
    have hp : (H+x • S).PosDef := hH.add_posSemidef (hS.smul hx)
    have hpdet : IsUnit (H+x • S).det :=
      (Matrix.isUnit_iff_isUnit_det _).mp hp.isUnit
    have he : (H+x • S) *ᵥ q x = b := by
      dsimp [q]
      rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ hpdet, Matrix.one_mulVec]
    have hr := congrArg (fun y : E => H⁻¹ *ᵥ y) he
    change q x+x • ((H⁻¹*S) *ᵥ q x) = H⁻¹ *ᵥ b
    simpa only [Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.mulVec_add,
      Matrix.mulVec_smul, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul H hHdet,
      Matrix.one_mulVec] using hr
  have hg : H *ᵥ g = b := by
    dsimp [g]
    rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv H hHdet, Matrix.one_mulVec]
  have hreturn (y : E) : inner ℝ g y = b ⬝ᵥ y := by
    rw [hinner]
    have hsym : g ⬝ᵥ (H *ᵥ y) = y ⬝ᵥ (H *ᵥ g) := by
      simpa only [star_trivial] using hH.isHermitian.star_dotProduct_mulVec_comm g y
    rw [hsym, hg, dotProduct_comm]
  obtain ⟨v, W, hv, hW, hstrict, hrepr⟩ :=
    symmetric_resolvent_representation
      (show Module.finrank ℝ E = m from Module.finrank_fin_fun ℝ) T hT hnonneg g q hsolve
  refine ⟨v, W, hv, hW, ?_, ?_⟩
  · intro hSstrict
    apply hstrict
    intro y hy
    rw [hTinner]
    simpa only [star_trivial] using hSstrict.dotProduct_mulVec_pos hy
  · intro x hx
    simpa only [hreturn, q] using hrepr x hx

/-- A positive shifted matrix gives strictly positive nodes; zero weights and
repeated nodes are permitted, hence there are at most `m` active channels. -/
theorem positive_pencil_representation {m : ℕ} (H S : Matrix (Fin m) (Fin m) ℝ)
    (hH : H.PosDef) (hS : S.PosDef) (b : Fin m → ℝ) :
    ∃ v W : Fin m → ℝ,
      (∀ i, 0 < v i) ∧ (∀ i, 0 ≤ W i) ∧
      ∀ x : ℝ, 0 ≤ x →
        b ⬝ᵥ ((H+x • S)⁻¹ *ᵥ b) = ∑ i, W i / (1+x*v i) := by
  obtain ⟨v, W, _hv, hW, hstrict, hrepr⟩ := pencil_representation H S hH hS.posSemidef b
  exact ⟨v, W, hstrict hS, hW, hrepr⟩

end

end GRWTSK.WeilStieltjesSpectral
