/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic

/-! # The odd pole residual and the physical Weil floor

The one-dimensional decomposition in `WeilCenteredPhysicalPrimeBound.md`
applies to complex tests. Its arithmetic inputs are the norm of the compressed
prime operator and its residual on the normalized odd pole eigenvector.
-/

namespace GRWTSK.NumberTheory.WeilCenteredArithmetic.PhysicalPoleResidual

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

omit [CompleteSpace H] in
private theorem abs_pair_le (x y : H) : |(inner ℂ x y).re| ≤ ‖x‖ * ‖y‖ :=
  (Complex.abs_re_le_norm _).trans (norm_inner_le_norm x y)

/-- The determinant and the two diagonal conditions for the scalar comparison
matrix certify the lower bound on every vector of the original space. -/
theorem floor_of_unit_residual_det (L : H →L[ℂ] H) (hL : L.adjoint = L)
    (v : H) (hv : ‖v‖ = 1) {p r D : ℝ} (hLv : ‖L v‖ ≤ r)
    (hfloor : ∀ g : H, inner ℂ v g = 0 → -p * ‖g‖ ^ 2 ≤ (inner ℂ g (L g)).re)
    (hpD : p ≤ D) (hrD : r ≤ D) (hdet : r ^ 2 ≤ (D - p) * (D - r))
    (x : H) : -D * ‖x‖ ^ 2 ≤ (inner ℂ x (L x)).re := by
  let a := inner ℂ v x
  let u := a • v
  let g := x - u
  have hsplit : u + g = x := by simp [g]
  have hvg : inner ℂ v g = 0 := by
    simp [g, u, a, inner_sub_right, inner_smul_right, inner_self_eq_norm_sq_to_K, hv]
  have hug : inner ℂ u g = 0 := by simp [u, inner_smul_left, hvg]
  have mass : ‖x‖ ^ 2 = ‖u‖ ^ 2 + ‖g‖ ^ 2 := by
    rw [← hsplit]
    simpa only [pow_two] using norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero u g hug
  have hLu : ‖L u‖ ≤ ‖u‖ * r := by
    simpa [u, norm_smul, hv] using mul_le_mul_of_nonneg_left hLv (norm_nonneg a)
  have hdiag := (abs_le.mp (abs_pair_le u (L u))).1
  have hcross₁ := (abs_le.mp (abs_pair_le (L u) g)).1
  have hcross₂ := (abs_le.mp (abs_pair_le g (L u))).1
  have hsym : inner ℂ u (L g) = inner ℂ (L u) g := by
    simpa [hL] using (L.adjoint_inner_left g u).symm
  have hexp : (inner ℂ x (L x)).re =
      (inner ℂ u (L u)).re + (inner ℂ (L u) g).re +
      (inner ℂ g (L u)).re + (inner ℂ g (L g)).re := by
    rw [← hsplit, map_add, inner_add_left, inner_add_right, inner_add_right, hsym]
    simp only [Complex.add_re]
    ring
  have hproduct : (r * ‖u‖ * ‖g‖) ^ 2 ≤
      ((D - r) * ‖u‖ ^ 2) * ((D - p) * ‖g‖ ^ 2) := by
    calc
      _ = r ^ 2 * (‖u‖ ^ 2 * ‖g‖ ^ 2) := by ring
      _ ≤ ((D - p) * (D - r)) * (‖u‖ ^ 2 * ‖g‖ ^ 2) :=
        mul_le_mul_of_nonneg_right hdet (by positivity)
      _ = _ := by ring
  have hcross := two_mul_le_add_of_sq_le_mul
    (mul_nonneg (sub_nonneg.mpr hrD) (sq_nonneg ‖u‖))
    (mul_nonneg (sub_nonneg.mpr hpD) (sq_nonneg ‖g‖)) hproduct
  rw [mass, hexp]
  nlinarith [hfloor g hvg, mul_le_mul_of_nonneg_left hLu (norm_nonneg u),
    mul_le_mul_of_nonneg_left hLu (norm_nonneg g)]

/-- A residual on one unit vector and a lower bound on its orthogonal complement
give a lower bound for every vector, including both mixed terms. -/
theorem floor_of_unit_residual (L : H →L[ℂ] H) (hL : L.adjoint = L)
    (v : H) (hv : ‖v‖ = 1) {p r : ℝ} (hp : 0 ≤ p) (hLv : ‖L v‖ ≤ r)
    (hfloor : ∀ g : H, inner ℂ v g = 0 → -p * ‖g‖ ^ 2 ≤ (inner ℂ g (L g)).re)
    (x : H) : -(p + 2 * r) * ‖x‖ ^ 2 ≤ (inner ℂ x (L x)).re := by
  have hr := (norm_nonneg (L v)).trans hLv
  apply floor_of_unit_residual_det L hL v hv hLv hfloor (by linarith) (by linarith) _ x
  nlinarith [mul_nonneg hp hr, sq_nonneg r]

/-- The larger eigenvalue of the scalar comparison matrix supplies its least
admissible determinant bound, including the case of zero residual. -/
theorem floor_of_unit_residual_root (L : H →L[ℂ] H) (hL : L.adjoint = L)
    (v : H) (hv : ‖v‖ = 1) {p r : ℝ} (hLv : ‖L v‖ ≤ r)
    (hfloor : ∀ g : H, inner ℂ v g = 0 → -p * ‖g‖ ^ 2 ≤ (inner ℂ g (L g)).re)
    (x : H) :
    -((p + r + Real.sqrt ((p - r) ^ 2 + 4 * r ^ 2)) / 2) * ‖x‖ ^ 2 ≤
      (inner ℂ x (L x)).re := by
  let s := Real.sqrt ((p - r) ^ 2 + 4 * r ^ 2)
  have hs : s ^ 2 = (p - r) ^ 2 + 4 * r ^ 2 := Real.sq_sqrt (by positivity)
  have habs : |p - r| ≤ s := by
    rw [← Real.sqrt_sq_eq_abs]
    apply Real.sqrt_le_sqrt
    nlinarith [sq_nonneg r]
  apply floor_of_unit_residual_det L hL v hv hLv hfloor _ _ _ x
  · change p ≤ (p + r + s) / 2
    linarith [(abs_le.mp habs).2]
  · change r ≤ (p + r + s) / 2
    linarith [(abs_le.mp habs).1]
  · change r ^ 2 ≤ ((p + r + s) / 2 - p) * ((p + r + s) / 2 - r)
    nlinarith

/-- On the physical window the pole eigenvalue on the normalized odd profile
is `2 * (A - sinh A)`. A measured prime residual at `-exp A` controls the
whole prime/pole perturbation, with its exact eigenvalue correction. -/
theorem centered_pole_prime_floor (R P : H →L[ℂ] H) (hR : R.adjoint = R)
    (hP : P.adjoint = P) (A ε : ℝ) (v : H) (hv : ‖v‖ = 1)
    (hRv : R v = ((2 * (A - Real.sinh A) : ℝ) : ℂ) • v)
    (hperp : ∀ g : H, inner ℂ v g = 0 → 0 ≤ (inner ℂ g (R g)).re)
    (hPv : ‖P v + ((Real.exp A : ℝ) : ℂ) • v‖ ≤ ε) (x : H) :
    -(‖P‖ + 2 * (ε + |2 * (A - Real.sinh A) + Real.exp A|)) * ‖x‖ ^ 2 ≤
      (inner ℂ x ((R - P) x)).re := by
  have hsym : (R - P).adjoint = R - P := by simp [hR, hP]
  apply floor_of_unit_residual (R - P) hsym v hv (norm_nonneg P) _ _ x
  · let r := 2 * (A - Real.sinh A)
    have hrewrite : (R - P) v =
        (((r + Real.exp A : ℝ) : ℂ) • v) - (P v + ((Real.exp A : ℝ) : ℂ) • v) := by
      simp [r, hRv, add_smul]
    rw [hrewrite]
    calc
      _ ≤ ‖((r + Real.exp A : ℝ) : ℂ) • v‖ + ‖P v + ((Real.exp A : ℝ) : ℂ) • v‖ :=
        norm_sub_le _ _
      _ ≤ _ := by
        rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, hv, mul_one]
        exact (add_le_add (le_refl |r + Real.exp A|) hPv).trans_eq (add_comm _ _)
  · intro g hvg
    have hquad := (abs_le.mp (abs_pair_le g (P g))).2
    have hnorm := mul_le_mul_of_nonneg_left (P.le_opNorm g) (norm_nonneg g)
    change -‖P‖ * ‖g‖ ^ 2 ≤ (inner ℂ g (R g - P g)).re
    rw [inner_sub_right, Complex.sub_re]
    nlinarith [hperp g hvg]

end GRWTSK.NumberTheory.WeilCenteredArithmetic.PhysicalPoleResidual
