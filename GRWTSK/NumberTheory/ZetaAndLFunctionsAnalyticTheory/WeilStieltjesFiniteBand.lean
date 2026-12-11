/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilStieltjesCompressionOrder
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Basic

/-!
# Uniform finite-band convergence of the actual gamma compression

A geometric polynomial predictor has an explicit residual. Variational
optimality compares it with the actual countable moment-matrix inverse.
Consequently the constructed compressions converge uniformly to the complete
gamma tail on every bounded interval of squared angular frequencies.

No Gaussian-node existence, moment-matching, spectral convergence or arithmetic
positivity premise is used. The estimate is deliberately elementary; sharper
Gaussian or discrete-atom estimates can improve its rate.
-/

namespace GRWTSK.WeilStieltjesFiniteBand

open GRWTSK.WeilStieltjesWindowDefect
open GRWTSK.WeilStieltjesMultiNode
open GRWTSK.WeilStieltjesMomentMatrix
open GRWTSK.WeilStieltjesCompressionOrder
open scoped BigOperators Topology

noncomputable section

/-- Shift coefficients one degree upward. -/
def shift {m : ℕ} (c : Fin m → ℝ) : Fin (m+1) → ℝ := Fin.cons 0 c

@[simp] theorem evaluate_shift {m : ℕ} (c : Fin m → ℝ) (u : ℝ) :
    evaluate (shift c) u = u * evaluate c u := by
  simp only [evaluate, shift, Fin.sum_univ_succ, Fin.cons_zero, Fin.cons_succ,
    Fin.val_zero, pow_zero, zero_mul, zero_add, Fin.val_succ, pow_succ,
    Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r _
  ring

@[simp] theorem evaluate_add {m : ℕ} (c d : Fin m → ℝ) (u : ℝ) :
    evaluate (c+d) u = evaluate c u + evaluate d u := by
  simp [evaluate, add_mul, Finset.sum_add_distrib]

@[simp] theorem evaluate_sub {m : ℕ} (c d : Fin m → ℝ) (u : ℝ) :
    evaluate (c-d) u = evaluate c u - evaluate d u := by
  simp [evaluate, sub_mul, Finset.sum_sub_distrib]

@[simp] theorem evaluate_smul {m : ℕ} (a : ℝ) (c : Fin m → ℝ) (u : ℝ) :
    evaluate (a • c) u = a * evaluate c u := by
  simp [evaluate, Finset.mul_sum, mul_assoc]

@[simp] theorem evaluate_cons_constant (m : ℕ) (a u : ℝ) :
    evaluate (Fin.cons a (0 : Fin m → ℝ)) u = a := by
  simp [evaluate, Fin.sum_univ_succ]

/-- A degree-bounded geometric predictor, directly represented by `m`
coefficients. The recurrence appends only one additional coefficient. -/
def geometricCoefficients (a x : ℝ) : (m : ℕ) → Fin m → ℝ
  | 0 => 0
  | m+1 => (1-a) • extend (geometricCoefficients a x m) -
      (a*x) • shift (geometricCoefficients a x m) + Fin.cons a 0

@[simp] theorem evaluate_geometric_zero (a x u : ℝ) :
    evaluate (geometricCoefficients a x 0) u = 0 := by
  simp [geometricCoefficients, evaluate]

/-- The represented polynomial is `a + (1-a(1+xu)) p_m(u)`. -/
theorem evaluate_geometric_succ (a x u : ℝ) (m : ℕ) :
    evaluate (geometricCoefficients a x (m+1)) u =
      a + (1-a*(1+x*u))*evaluate (geometricCoefficients a x m) u := by
  simp only [geometricCoefficients, evaluate_add, evaluate_sub, evaluate_smul,
    evaluate_extend, evaluate_shift, evaluate_cons_constant]
  ring

/-- Exact residual of the geometric predictor, including the zero-dimensional
case. This supplies a concrete trial polynomial for every coefficient budget. -/
theorem geometric_residual (a x u : ℝ) (m : ℕ) :
    1-(1+x*u)*evaluate (geometricCoefficients a x m) u = (1-a*(1+x*u))^m := by
  induction m with
  | zero => simp
  | succ m ih =>
      rw [evaluate_geometric_succ]
      calc
        _ = (1-a*(1+x*u)) *
            (1-(1+x*u)*evaluate (geometricCoefficients a x m) u) := by ring
        _ = (1-a*(1+x*u)) * (1-a*(1+x*u))^m := by rw [ih]
        _ = _ := by rw [pow_succ]; ring

/-- Scaling valid for the actual gamma node bound `u ≤ 4/25`. -/
def bandScale (B : ℝ) : ℝ := (1+B*(4/25))⁻¹

/-- Uniform contraction ratio on the squared-frequency band `[0,B]`. -/
def bandRatio (B : ℝ) : ℝ := 1-bandScale B

theorem bandScale_pos {B : ℝ} (hB : 0 ≤ B) : 0 < bandScale B := by
  unfold bandScale
  positivity

theorem bandScale_le_one {B : ℝ} (hB : 0 ≤ B) : bandScale B ≤ 1 := by
  unfold bandScale
  rw [inv_eq_one_div]
  apply (div_le_one (by positivity : 0 < 1+B*(4/25))).2
  nlinarith

theorem bandRatio_nonneg {B : ℝ} (hB : 0 ≤ B) : 0 ≤ bandRatio B := by
  exact sub_nonneg.mpr (bandScale_le_one hB)

theorem bandRatio_lt_one {B : ℝ} (hB : 0 ≤ B) : bandRatio B < 1 := by
  unfold bandRatio
  linarith [bandScale_pos hB]

/-- Uniform scalar bounds for the residual base on the actual node range. -/
theorem residual_base_bounds {B x u : ℝ} (hB : 0 ≤ B)
    (hx : 0 ≤ x) (hxB : x ≤ B) (hu : 0 ≤ u) (huU : u ≤ 4/25) :
    0 ≤ 1-bandScale B*(1+x*u) ∧
      1-bandScale B*(1+x*u) ≤ bandRatio B := by
  have ha := bandScale_pos hB
  have heq : bandScale B*(1+B*(4/25)) = 1 := by
    unfold bandScale
    exact inv_mul_cancel₀ (by positivity : 1+B*(4/25) ≠ 0)
  have hp : x*u ≤ B*(4/25) := mul_le_mul hxB huU hu hB
  have hm := mul_le_mul_of_nonneg_left
    (show 1+x*u ≤ 1+B*(4/25) by linarith) ha.le
  have hn := mul_nonneg ha.le (mul_nonneg hx hu)
  unfold bandRatio
  constructor <;> nlinarith

/-- Every residual atom is bounded by the same geometric factor. -/
theorem geometric_residual_le {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {B x : ℝ} (hB : 0 ≤ B) (hx : 0 ≤ x) (hxB : x ≤ B) (i : ℕ) :
    residual (weight J) (node J)
        (fun i => evaluate (geometricCoefficients (bandScale B) x m) (node J i)) x i ≤
      2*weight J i*x*(bandRatio B)^(2*m) := by
  have hw := (weight_pos J i).le
  have hu := (node_pos J i).le
  obtain ⟨hbase, hbase'⟩ := residual_base_bounds hB hx hxB hu (node_le hJ i)
  have hpow := pow_le_pow_left₀ hbase hbase' (2*m)
  have hk := kernel_nonneg hx hu
  unfold GRWTSK.WeilStieltjesMultiNode.residual
  rw [geometric_residual, ← pow_mul, Nat.mul_comm m 2]
  calc
    _ ≤ (2*weight J i*kernel x (node J i))*(bandRatio B)^(2*m) :=
      mul_le_mul_of_nonneg_left hpow (by positivity)
    _ ≤ _ := mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left (kernel_le_frequency hx hu) (by positivity))
      (pow_nonneg (bandRatio_nonneg hB) _)

/-- Explicit finite-band error for the actual inverse-moment compression.
Neither Gaussian nodes nor a remainder identity is an input. -/
theorem compression_error_le {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {B x : ℝ} (hB : 0 ≤ B) (hx : 0 ≤ x) (hxB : x ≤ B) :
    gammaTail J x-compression J m x ≤ 2*mass J*B*(bandRatio B)^(2*m) := by
  let c := geometricCoefficients (bandScale B) x m
  have hlin := (hasSum_evaluate (weight J) (node J) c
    (fun r => summable_moment hJ r)).summable
  have hquad := (hasSum_quadratic (weight J) (node J) c x
    (fun k _ => summable_moment hJ k)).summable
  have hres := residual_hasSum (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) (summable_weight hJ) hx hlin hquad
  have hsum := hres.summable.tsum_le_tsum
    (fun i => geometric_residual_le hJ m hB hx hxB i)
    (((summable_weight hJ).mul_left 2).mul_right x |>.mul_right ((bandRatio B)^(2*m)))
  have hexact := exact_variational_error (fun i => (weight_pos J i).le)
    (fun i => (node_pos J i).le) (summable_weight hJ) hx hlin hquad
  change gammaTail J x-trial (weight J) (node J)
    (fun i => evaluate c (node J i)) x = _ at hexact
  have htrial := trial_le_compression hJ c hx
  have hmass := (mass_pos hJ).le
  calc
    gammaTail J x-compression J m x ≤ gammaTail J x-
        trial (weight J) (node J) (fun i => evaluate c (node J i)) x :=
      sub_le_sub_left htrial _
    _ = _ := hexact
    _ ≤ ∑' i, 2*weight J i*x*(bandRatio B)^(2*m) := hsum
    _ = 2*mass J*x*(bandRatio B)^(2*m) := by
      rw [tsum_mul_right, tsum_mul_right, tsum_mul_left]
      rfl
    _ ≤ _ := mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left hxB (by positivity))
      (pow_nonneg (bandRatio_nonneg hB) _)

/-- Both signs of the finite-band estimate, for use in norm and integral bounds. -/
theorem compression_error_bounds {J : ℕ} (hJ : 1 ≤ J) (m : ℕ)
    {B x : ℝ} (hB : 0 ≤ B) (hx : 0 ≤ x) (hxB : x ≤ B) :
    0 ≤ gammaTail J x-compression J m x ∧
      gammaTail J x-compression J m x ≤ 2*mass J*B*(bandRatio B)^(2*m) :=
  ⟨sub_nonneg.mpr (compression_le_gammaTail hJ m hx),
    compression_error_le hJ m hB hx hxB⟩

/-- The explicit geometric error budget tends to zero. -/
theorem band_error_tendsto_zero (J : ℕ) {B : ℝ} (hB : 0 ≤ B) :
    Filter.Tendsto (fun m : ℕ => 2*mass J*B*(bandRatio B)^(2*m))
      Filter.atTop (𝓝 0) := by
  have h := tendsto_pow_atTop_nhds_zero_of_lt_one
    (bandRatio_nonneg hB) (bandRatio_lt_one hB)
  have hs := (h.pow 2).const_mul (2*mass J*B)
  simpa only [← pow_mul, Nat.mul_comm, show (0 : ℝ)^2 = 0 by norm_num,
    mul_zero] using hs

/-- A single coefficient threshold controls every squared frequency in `[0,B]`. -/
theorem eventually_uniform_error {J : ℕ} (hJ : 1 ≤ J) {B ε : ℝ}
    (hB : 0 ≤ B) (hε : 0 < ε) :
    ∀ᶠ m : ℕ in Filter.atTop, ∀ x ∈ Set.Icc (0 : ℝ) B,
      0 ≤ gammaTail J x-compression J m x ∧ gammaTail J x-compression J m x < ε := by
  have h := (tendsto_order.1 (band_error_tendsto_zero J hB)).2 ε hε
  filter_upwards [h] with m hm
  intro x hx
  obtain ⟨hlo, hhi⟩ := compression_error_bounds hJ m hB hx.1 hx.2
  exact ⟨hlo, hhi.trans_lt hm⟩

/-- The actual countable-gamma compressions converge uniformly on every bounded
band of squared angular frequencies. This is a statement about the multipliers. -/
theorem compression_tendstoUniformlyOn {J : ℕ} (hJ : 1 ≤ J) {B : ℝ} (hB : 0 ≤ B) :
    TendstoUniformlyOn (fun m : ℕ => compression J m) (gammaTail J)
      Filter.atTop (Set.Icc (0 : ℝ) B) := by
  apply Metric.tendstoUniformlyOn_iff.2
  intro ε hε
  filter_upwards [eventually_uniform_error hJ hB hε] with m hm
  intro x hx
  obtain ⟨hlo, hhi⟩ := hm x hx
  simpa only [Real.dist_eq, abs_of_nonneg hlo] using hhi

/-- Pointwise convergence at every nonnegative squared frequency. -/
theorem compression_tendsto {J : ℕ} (hJ : 1 ≤ J) {x : ℝ} (hx : 0 ≤ x) :
    Filter.Tendsto (fun m : ℕ => compression J m x) Filter.atTop (𝓝 (gammaTail J x)) :=
  (compression_tendstoUniformlyOn hJ hx).tendsto_at ⟨hx, le_rfl⟩

end

end GRWTSK.WeilStieltjesFiniteBand
