/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesMultiNode
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Algebra.Polynomial.Eval.Degree

/-!
# Exact positive-moment certificates for multi-node Stieltjes rules

The hypotheses are the raw moments through degree `2m-1` and distinct
nonnegative quadrature nodes. Reciprocal interpolation, the normal equation,
the countable square remainder, and the lower-order conclusion are derived.
Existence of Gaussian nodes and weights is not assumed to follow from these
conditional statements; the separate moment-matrix construction does not
require root extraction.
-/

namespace GRWTSK.WeilStieltjesMultiNode.Gaussian

open GRWTSK.WeilStieltjesWindowDefect
open scoped BigOperators

noncomputable section

variable {ι : Type*}

def rule {m : ℕ} (W v : Fin m → ℝ) (x : ℝ) : ℝ :=
  ∑ r : Fin m, 2 * W r * kernel x (v r)

theorem moment_matches_linear {m : ℕ} (w u : ι → ℝ) (W v c : Fin m → ℝ)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    linearMoment w (fun i => evaluate c (u i)) =
      linearMoment W (fun r => evaluate c (v r)) := by
  rw [linearMoment_evaluate w u c (fun r => hs _ (by omega)),
    linearMoment_evaluate W v c (fun _ => Summable.of_finite)]
  apply Finset.sum_congr rfl
  intro r _
  rw [hmatch _ (by omega)]

theorem moment_matches_quadratic {m : ℕ} (w u : ι → ℝ) (W v c : Fin m → ℝ)
    (x : ℝ) (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    quadraticMoment w u (fun i => evaluate c (u i)) x =
      quadraticMoment W v (fun r => evaluate c (v r)) x := by
  rw [quadraticMoment_evaluate w u c x hs,
    quadraticMoment_evaluate W v c x (fun _ _ => Summable.of_finite)]
  apply Finset.sum_congr rfl
  intro r _
  apply Finset.sum_congr rfl
  intro s _
  rw [hmatch _ (by omega), hmatch _ (by omega)]

theorem moment_matches_trial {m : ℕ} (w u : ι → ℝ) (W v c : Fin m → ℝ)
    (x : ℝ) (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    trial w u (fun i => evaluate c (u i)) x =
      trial W v (fun r => evaluate c (v r)) x := by
  rw [trial, trial, moment_matches_linear w u W v c hs hmatch,
    moment_matches_quadratic w u W v c x hs hmatch]

/-- The finite interpolation problem is solved using the actual Lagrange
polynomial; an interpolating predictor is not an additional hypothesis. -/
theorem exists_reciprocal_predictor {m : ℕ} (hm : 0 < m) (v : Fin m → ℝ)
    (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v) {x : ℝ} (hx : 0 ≤ x) :
    ∃ c : Fin m → ℝ, ∀ r, (1 + x*v r) * evaluate c (v r) = 1 := by
  let P : Polynomial ℝ := Lagrange.interpolate Finset.univ v
    (fun r => (1 + x*v r)⁻¹)
  have hi : Set.InjOn v (Finset.univ : Finset (Fin m)) := hinj.injOn
  have hd : P.degree < (m : WithBot ℕ) := by
    simpa [P] using Lagrange.degree_interpolate_lt
      (fun r => (1 + x*v r)⁻¹) hi
  have hnd : P.natDegree < m := by
    by_cases hz : P = 0
    · simpa [hz] using hm
    · exact (Polynomial.natDegree_lt_iff_degree_lt hz).2 hd
  have heval (z : ℝ) : evaluate (fun r : Fin m => P.coeff r) z = P.eval z := by
    rw [Polynomial.eval_eq_sum_range' hnd, evaluate]
    exact Fin.sum_univ_eq_sum_range (fun i => P.coeff i * z^i) m
  refine ⟨fun r => P.coeff r, ?_⟩
  intro r
  rw [heval]
  have hp : P.eval (v r) = (1 + x*v r)⁻¹ :=
    Lagrange.eval_interpolate_at_node (fun r => (1 + x*v r)⁻¹) hi (Finset.mem_univ r)
  rw [hp]
  exact mul_inv_cancel₀ (by have := hv r; positivity)

theorem normal_of_moments_and_interpolation {m : ℕ}
    (w u : ι → ℝ) (W v c : Fin m → ℝ) (x : ℝ)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k)
    (hinterp : ∀ r, (1 + x*v r) * evaluate c (v r) = 1) :
    quadraticMoment w u (fun i => evaluate c (u i)) x =
      linearMoment w (fun i => evaluate c (u i)) := by
  rw [moment_matches_quadratic w u W v c x hs hmatch,
    moment_matches_linear w u W v c hs hmatch]
  unfold quadraticMoment linearMoment
  apply tsum_congr
  intro r
  calc
    _ = W r * evaluate c (v r) * ((1 + x*v r)*evaluate c (v r)) := by ring
    _ = _ := by rw [hinterp r, mul_one]

theorem rule_eq_normal_value {m : ℕ} (w u : ι → ℝ) (W v c : Fin m → ℝ)
    (x : ℝ) (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k)
    (hinterp : ∀ r, (1 + x*v r) * evaluate c (v r) = 1) :
    rule W v x = 2*x*linearMoment w (fun i => evaluate c (u i)) := by
  rw [moment_matches_linear w u W v c hs hmatch]
  unfold rule linearMoment
  rw [tsum_fintype, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  have hd : 1 + x*v r ≠ 0 := by
    intro h
    have hi := hinterp r
    rw [h, zero_mul] at hi
    norm_num at hi
  have hk : kernel x (v r) = x*evaluate c (v r) := by
    unfold kernel
    apply (div_eq_iff hd).2
    calc
      x = x*((1 + x*v r)*evaluate c (v r)) := by rw [hinterp r, mul_one]
      _ = _ := by ring
  rw [hk]
  ring

/-- The positive square remainder is derived from `2m` raw moment equations
and interpolation. No sign or error-formula hypothesis occurs here. -/
theorem exact_rule_error {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v c : Fin m → ℝ) {x : ℝ} (hx : 0 ≤ x)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k)
    (hinterp : ∀ r, (1 + x*v r) * evaluate c (v r) = 1) :
    target w u x - rule W v x =
      ∑' i, residual w u (fun i => evaluate c (u i)) x i := by
  rw [rule_eq_normal_value w u W v c x hs hmatch hinterp]
  have hmass : Summable w := by simpa using hs 0 (by omega)
  exact exact_error_of_normal hw hu hmass hx
    (hasSum_evaluate w u c (fun r => hs _ (by omega))).summable
    (hasSum_quadratic w u c x hs).summable
    (normal_of_moments_and_interpolation w u W v c x hs hmatch hinterp)

/-- Certified multi-node lower order, including constructed interpolation. -/
theorem positive_rule_bounds {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v : Fin m → ℝ) (hW : ∀ r, 0 ≤ W r) (hv : ∀ r, 0 ≤ v r)
    (hinj : Function.Injective v) {x : ℝ} (hx : 0 ≤ x)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    0 ≤ rule W v x ∧ rule W v x ≤ target w u x := by
  constructor
  · apply Finset.sum_nonneg
    intro r _
    exact mul_nonneg (by have := hW r; positivity) (kernel_nonneg hx (hv r))
  · obtain ⟨c, hc⟩ := exists_reciprocal_predictor hm v hv hinj hx
    apply sub_nonneg.mp
    rw [exact_rule_error hm hw hu W v c hx hs hmatch hc]
    exact tsum_nonneg (residual_nonneg hw hu hx)

/-- The nodal polynomial evaluated at a real point. -/
def nodalValue {m : ℕ} (v : Fin m → ℝ) (z : ℝ) : ℝ := ∏ r : Fin m, (z - v r)

/-- Polynomial uniqueness determines the residual of reciprocal interpolation
at every real point, including points outside the node interval. -/
theorem polynomial_reciprocal_residual {m : ℕ} (v : Fin m → ℝ)
    (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v) {x : ℝ} (hx : 0 < x)
    (P : Polynomial ℝ) (hP : P.natDegree < m)
    (hinterp : ∀ r, (1 + x*v r) * P.eval (v r) = 1) (z : ℝ) :
    1 - (1 + x*z)*P.eval z = nodalValue v z / nodalValue v (-1/x) := by
  let N : Polynomial ℝ := Lagrange.nodal Finset.univ v
  let F : Polynomial ℝ := 1 - (1 + Polynomial.C x * Polynomial.X) * P
  let d : ℝ := N.eval (-1/x)
  let G : Polynomial ℝ := Polynomial.C d⁻¹ * N
  have haux : (-1:ℝ)/x < 0 := div_neg_of_neg_of_pos (by norm_num) hx
  have hne : ∀ r : Fin m, (-1:ℝ)/x ≠ v r := by
    intro r
    have := hv r
    linarith
  have hd : d ≠ 0 := Lagrange.eval_nodal_not_at_node (fun r _ => hne r)
  have hlin : (1 + Polynomial.C x * Polynomial.X : Polynomial ℝ).natDegree ≤ 1 := by
    rw [Polynomial.natDegree_one_add]
    exact (Polynomial.natDegree_C_mul_le _ _).trans (by simp)
  have hmul : ((1 + Polynomial.C x * Polynomial.X) * P).natDegree ≤ m :=
    Polynomial.natDegree_mul_le.trans (by omega)
  have hF : F.natDegree ≤ m :=
    (Polynomial.natDegree_sub_le _ _).trans (max_le (by simp) hmul)
  have hG : G.natDegree ≤ m := by
    apply (Polynomial.natDegree_C_mul_le _ _).trans
    simp [N]
  have hFdeg : F.degree < ((m+1 : ℕ) : WithBot ℕ) :=
    (Polynomial.degree_le_of_natDegree_le hF).trans_lt (by exact_mod_cast Nat.lt_succ_self m)
  have hGdeg : G.degree < ((m+1 : ℕ) : WithBot ℕ) :=
    (Polynomial.degree_le_of_natDegree_le hG).trans_lt (by exact_mod_cast Nat.lt_succ_self m)
  have hnot : (-1:ℝ)/x ∉ Set.range v := by
    rintro ⟨r, hr⟩
    exact hne r hr.symm
  have hi := Fin.cons_injective_of_injective hnot hinj
  have hzero : 1 + x*((-1:ℝ)/x) = 0 := by field_simp [hx.ne']; ring
  have he : F = G := by
    apply Polynomial.eq_of_degrees_lt_of_eval_index_eq Finset.univ hi.injOn
    · simpa using hFdeg
    · simpa using hGdeg
    · intro r _
      cases r using Fin.cases with
      | zero =>
        simp only [Fin.cons_zero]
        simp [F, G, hzero, d, hd]
      | succ r =>
        simp only [Fin.cons_succ]
        have hn : N.eval (v r) = 0 := Lagrange.eval_nodal_at_node (Finset.mem_univ r)
        simp [F, G, hn, hinterp r]
  have heval := congrArg (fun Q : Polynomial ℝ => Q.eval z) he
  simp only [F, G, Polynomial.eval_sub, Polynomial.eval_one, Polynomial.eval_mul,
    Polynomial.eval_add, Polynomial.eval_C, Polynomial.eval_X] at heval
  have hNz (y : ℝ) : N.eval y = nodalValue v y := by
    simp only [N, Lagrange.eval_nodal, nodalValue]
  change 1 - (1 + x*z)*P.eval z = (N.eval (-1/x))⁻¹ * N.eval z at heval
  rw [hNz, hNz] at heval
  simpa only [div_eq_mul_inv, mul_comm] using heval

/-- Construct both the interpolating coefficient vector and its global
normalized nodal residual. -/
theorem exists_predictor_with_nodal_residual {m : ℕ} (hm : 0 < m)
    (v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x : ℝ} (hx : 0 < x) :
    ∃ c : Fin m → ℝ,
      (∀ r, (1 + x*v r) * evaluate c (v r) = 1) ∧
      ∀ z, 1 - (1 + x*z)*evaluate c z = nodalValue v z / nodalValue v (-1/x) := by
  let P : Polynomial ℝ := Lagrange.interpolate Finset.univ v
    (fun r => (1 + x*v r)⁻¹)
  have hi : Set.InjOn v (Finset.univ : Finset (Fin m)) := hinj.injOn
  have hd : P.degree < (m : WithBot ℕ) := by
    simpa [P] using Lagrange.degree_interpolate_lt (fun r => (1 + x*v r)⁻¹) hi
  have hnd : P.natDegree < m := by
    by_cases hz : P = 0
    · simpa [hz] using hm
    · exact (Polynomial.natDegree_lt_iff_degree_lt hz).2 hd
  have heval (z : ℝ) : evaluate (fun r : Fin m => P.coeff r) z = P.eval z := by
    rw [Polynomial.eval_eq_sum_range' hnd, evaluate]
    exact Fin.sum_univ_eq_sum_range (fun i => P.coeff i * z^i) m
  have hp (r : Fin m) : (1 + x*v r)*P.eval (v r) = 1 := by
    have he : P.eval (v r) = (1 + x*v r)⁻¹ :=
      Lagrange.eval_interpolate_at_node (fun r => (1 + x*v r)⁻¹) hi (Finset.mem_univ r)
    rw [he]
    exact mul_inv_cancel₀ (by have := hv r; positivity)
  refine ⟨fun r => P.coeff r, ?_, ?_⟩
  · intro r
    rw [heval]
    exact hp r
  · intro z
    rw [heval]
    exact polynomial_reciprocal_residual v hv hinj hx P hnd hp z

theorem exact_nodal_error {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x : ℝ} (hx : 0 < x)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    target w u x - rule W v x =
      ∑' i, 2*w i*kernel x (u i) *
        (nodalValue v (u i) / nodalValue v (-1/x))^2 := by
  obtain ⟨c, hc, hr⟩ := exists_predictor_with_nodal_residual hm v hv hinj hx
  rw [exact_rule_error hm hw hu W v c hx.le hs hmatch hc]
  apply tsum_congr
  intro i
  simp only [residual, hr]

theorem normalized_nodal_square {m : ℕ} (v : Fin m → ℝ)
    (hv : ∀ r, 0 ≤ v r) {x : ℝ} (hx : 0 < x) (z : ℝ) :
    (nodalValue v z / nodalValue v (-1/x))^2 =
      (nodalValue v z)^2 * (∏ r : Fin m, kernel x (v r))^2 := by
  have hi (r : Fin m) : (((-1:ℝ)/x) - v r)⁻¹ = -kernel x (v r) := by
    have hneg : ((-1:ℝ)/x) - v r < 0 := by
      have := div_neg_of_neg_of_pos (show (-1:ℝ) < 0 by norm_num) hx
      have := hv r
      linarith
    have hp : 0 < 1 + x*v r := by have := hv r; positivity
    have hne : -1 - x*v r ≠ 0 := by linarith
    unfold kernel
    field_simp [hx.ne', hneg.ne, hp.ne', hne]
    all_goals ring
  have hprod : (nodalValue v (-1/x))⁻¹ = ∏ r : Fin m, -kernel x (v r) := by
    rw [nodalValue, ← Finset.prod_inv_distrib]
    exact Finset.prod_congr rfl fun r _ => hi r
  rw [div_eq_mul_inv, mul_pow, hprod]
  congr 1
  rw [← Finset.prod_pow, ← Finset.prod_pow]
  simp only [even_two.neg_pow]

/-- The frequency dependence is a product of nonnegative increasing kernels. -/
def productResidual {m : ℕ} (w u : ι → ℝ) (v : Fin m → ℝ) (x : ℝ) (i : ι) : ℝ :=
  2 * w i * (nodalValue v (u i))^2 * kernel x (u i) *
    (∏ r : Fin m, kernel x (v r))^2

theorem exact_product_error {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x : ℝ} (hx : 0 ≤ x)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    target w u x - rule W v x = ∑' i, productResidual w u v x i := by
  by_cases hzero : x = 0
  · simp [hzero, target, rule, productResidual, kernel]
  · have hp : 0 < x := lt_of_le_of_ne hx (Ne.symm hzero)
    rw [exact_nodal_error hm hw hu W v hv hinj hp hs hmatch]
    apply tsum_congr
    intro i
    rw [normalized_nodal_square v hv hp]
    unfold productResidual
    ring

theorem summable_productResidual {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x : ℝ} (hx : 0 ≤ x)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k)) :
    Summable (productResidual w u v x) := by
  by_cases hzero : x = 0
  · have he : productResidual w u v 0 = fun _ : ι => 0 := by
      funext i
      simp [productResidual, kernel]
    rw [hzero, he]
    exact summable_zero
  · have hp : 0 < x := lt_of_le_of_ne hx (Ne.symm hzero)
    obtain ⟨c, _, hr⟩ := exists_predictor_with_nodal_residual hm v hv hinj hp
    have hmass : Summable w := by simpa using hs 0 (by omega)
    have hres := (residual_hasSum hw hu hmass hx
      (hasSum_evaluate w u c (fun r => hs _ (by omega))).summable
      (hasSum_quadratic w u c x hs).summable).summable
    apply hres.congr
    intro i
    simp only [residual, hr, normalized_nodal_square v hv hp]
    unfold productResidual
    ring

theorem productResidual_mono {m : ℕ} {w u : ι → ℝ} {v : Fin m → ℝ}
    (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i) (hv : ∀ r, 0 ≤ v r)
    {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) (i : ι) :
    productResidual w u v x i ≤ productResidual w u v y i := by
  have hy := hx.trans hxy
  have hpx : 0 ≤ ∏ r : Fin m, kernel x (v r) :=
    Finset.prod_nonneg fun r _ => kernel_nonneg hx (hv r)
  have hpp : (∏ r : Fin m, kernel x (v r)) ≤ ∏ r : Fin m, kernel y (v r) :=
    Finset.prod_le_prod₀ (fun r _ => kernel_nonneg hx (hv r))
      (fun r _ => kernel_mono hx hxy (hv r))
  unfold productResidual
  have hA : 0 ≤ 2 * w i * (nodalValue v (u i))^2 := by have := hw i; positivity
  exact mul_le_mul
    (mul_le_mul_of_nonneg_left (kernel_mono hx hxy (hu i)) hA)
    (pow_le_pow_left₀ hpx hpp 2) (sq_nonneg _)
    (mul_nonneg hA (kernel_nonneg hy (hu i)))

/-- The actual quadrature defect is increasing in squared frequency. -/
theorem defect_mono {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k) :
    target w u x - rule W v x ≤ target w u y - rule W v y := by
  rw [exact_product_error hm hw hu W v hv hinj hx hs hmatch,
    exact_product_error hm hw hu W v hv hinj (hx.trans hxy) hs hmatch]
  exact (summable_productResidual hm hw hu v hv hinj hx hs).tsum_le_tsum
    (productResidual_mono hw hu hv hx hxy)
    (summable_productResidual hm hw hu v hv hinj (hx.trans hxy) hs)

/-- A certified bound on the normalized nodal polynomial gives relative
Stieltjes error. The only additional numerical premise is the displayed
pointwise polynomial bound on the actual support. -/
theorem error_le_of_nodal_square_bound {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x C : ℝ} (hx : 0 < x)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k)
    (hbound : ∀ i, (nodalValue v (u i) / nodalValue v (-1/x))^2 ≤ C) :
    target w u x - rule W v x ≤ C * target w u x := by
  have hmass : Summable w := by simpa using hs 0 (by omega)
  have ht := summable_target hw hu hmass hx.le
  rw [exact_product_error hm hw hu W v hv hinj hx.le hs hmatch]
  calc
    _ ≤ ∑' i, C * (2*w i*kernel x (u i)) := by
      apply (summable_productResidual hm hw hu v hv hinj hx.le hs).tsum_le_tsum _
        (ht.mul_left C)
      intro i
      have hb := hbound i
      rw [normalized_nodal_square v hv hx] at hb
      have hpos : 0 ≤ 2*w i*kernel x (u i) :=
        mul_nonneg (by have := hw i; positivity) (kernel_nonneg hx.le (hu i))
      calc
        productResidual w u v x i =
            (2*w i*kernel x (u i)) *
              ((nodalValue v (u i))^2 * (∏ r : Fin m, kernel x (v r))^2) := by
          unfold productResidual
          ring
        _ ≤ (2*w i*kernel x (u i))*C := mul_le_mul_of_nonneg_left hb hpos
        _ = _ := by ring
    _ = C * target w u x := (ht.hasSum.mul_left C).tsum_eq

/-- One endpoint certificate controls the entire finite frequency band,
because monotonicity of the actual defect has already been proved. -/
theorem finite_band_error {m : ℕ} (hm : 0 < m)
    {w u : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hu : ∀ i, 0 ≤ u i)
    (W v : Fin m → ℝ) (hv : ∀ r, 0 ≤ v r) (hinj : Function.Injective v)
    {x X C : ℝ} (hx : 0 ≤ x) (hX : 0 < X) (hxX : x ≤ X)
    (hs : ∀ k < 2*m, Summable (fun i => w i * u i ^ k))
    (hmatch : ∀ k < 2*m, moment w u k = moment W v k)
    (hbound : ∀ i, (nodalValue v (u i) / nodalValue v (-1/X))^2 ≤ C) :
    target w u x - rule W v x ≤ C * target w u X :=
  (defect_mono hm hw hu W v hv hinj hx hxX hs hmatch).trans
    (error_le_of_nodal_square_bound hm hw hu W v hv hinj hX hs hmatch hbound)

end

end GRWTSK.WeilStieltjesMultiNode.Gaussian
