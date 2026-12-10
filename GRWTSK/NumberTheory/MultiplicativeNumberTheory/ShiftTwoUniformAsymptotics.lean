/-
Copyright (c) 2026 grwtsk contributors. All rights reserved.
Released under the MIT license as described in the file LICENSE.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.Asymptotics.SpecificAsymptotics
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Tactic
import GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.RegularizedGramEnergy
import GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram

/-!
# Uniform asymptotic error calculus for the shift-two reduction

The scale tends to infinity while all block parameters vary under one common
threshold. Explicit logarithmic and power estimates make the collision error
negligible. Transfer statements retain independently supplied finite arithmetic
bounds; they do not prove a positive upper bound for the signed remainder.
-/

set_option autoImplicit false

noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformAsymptotics

open Filter Asymptotics
open Matrix
open GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.RegularizedGramEnergy
open GRWTSK.LinearAndMultilinearAlgebraMatrixTheory.FourthDifferenceGram
open scoped Topology

/-- The three real parameters that vary with the original dyadic block. -/
structure Block where
  M : ℝ
  N : ℝ
  D : ℝ

/-- Explicit dyadic and cutoff constraints. All constants are shared by the family. -/
structure Admissible (C X : ℝ) (p : Block) : Prop where
  m_nonneg : 0 ≤ p.M
  n_nonneg : 0 ≤ p.N
  d_nonneg : 0 ≤ p.D
  m_lower : X ^ (1 / 10 : ℝ) ≤ C * p.M
  n_lower : X ^ (1 / 10 : ℝ) ≤ C * p.N
  m_upper : p.M ≤ C * X ^ (9 / 10 : ℝ)
  n_upper : p.N ≤ C * X ^ (9 / 10 : ℝ)
  product_lower : X ≤ C * (p.M * p.N)
  product_upper : p.M * p.N ≤ C * X
  d_upper : p.D ≤ C * X ^ (3 / 5 : ℝ)

/-- The actual target scale, with an arbitrary fixed natural logarithmic power. -/
def logScale (a : ℕ) (X : ℝ) : ℝ := X ^ 2 / (Real.log X) ^ a

/-- A common Big-O constant and a common threshold, before choosing a block. -/
def UniformBound (C : ℝ) (F : ℝ → Block → ℝ) (w : ℝ → ℝ) : Prop :=
  ∃ K : ℝ, 0 ≤ K ∧ ∀ᶠ X in atTop, ∀ p, Admissible C X p → |F X p| ≤ K * w X

/-- Uniform little-o: the threshold is independent of every admissible block. -/
def UniformSmall (C : ℝ) (F : ℝ → Block → ℝ) (w : ℝ → ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∀ᶠ X in atTop, ∀ p, Admissible C X p → |F X p| ≤ ε * w X

/-- The exact sum of collision scales from the analytical reduction. -/
def collision (X M D : ℝ) : ℝ :=
  X * (M + D) * (Real.log X) ^ 7 + M * X * (Real.log X) ^ 11

theorem eventually_large_log : ∀ᶠ X : ℝ in atTop, 1 ≤ X ∧ 1 ≤ Real.log X := by
  filter_upwards [eventually_ge_atTop (1 : ℝ),
    Real.tendsto_log_atTop.eventually_ge_atTop 1] with X hX hL
  exact ⟨hX, hL⟩

theorem logScale_pos {X : ℝ} (hX : 1 < X) (a : ℕ) : 0 < logScale a X := by
  unfold logScale
  exact div_pos (sq_pos_of_pos (lt_trans zero_lt_one hX))
    (pow_pos (Real.log_pos hX) a)

/-- Every fixed logarithmic power is smaller than any positive power of X. -/
theorem eventually_log_pow_le {δ ε : ℝ} (hδ : 0 < δ) (hε : 0 < ε) (a : ℕ) :
    ∀ᶠ X : ℝ in atTop, (Real.log X) ^ a ≤ ε * X ^ δ := by
  have h := (isLittleO_log_rpow_rpow_atTop (a : ℝ) hδ).def hε
  filter_upwards [h, Real.tendsto_log_atTop.eventually_ge_atTop 0,
    eventually_ge_atTop (0 : ℝ)] with X hx hL hX
  simpa only [Real.rpow_natCast, Real.norm_eq_abs,
    abs_of_nonneg (pow_nonneg hL a), abs_of_nonneg (Real.rpow_nonneg hX δ)] using hx

theorem collision_nonneg {X M D : ℝ} (hX : 1 ≤ X) (hM : 0 ≤ M) (hD : 0 ≤ D) :
    0 ≤ collision X M D := by
  have hL : 0 ≤ Real.log X := Real.log_nonneg hX
  unfold collision
  positivity

/-- A parameter-free majorant, derived uniformly from the actual M and D bounds. -/
theorem collision_majorant {C X M D : ℝ} (hC : 0 ≤ C) (hX : 1 ≤ X)
    (hL : 1 ≤ Real.log X)
    (hM : M ≤ C * X ^ (9 / 10 : ℝ)) (hD : D ≤ C * X ^ (3 / 5 : ℝ)) :
    collision X M D ≤ 3 * C * X * X ^ (9 / 10 : ℝ) * (Real.log X) ^ 11 := by
  have hD' : D ≤ C * X ^ (9 / 10 : ℝ) := hD.trans <|
    mul_le_mul_of_nonneg_left (Real.rpow_le_rpow_of_exponent_le hX (by norm_num)) hC
  have hL7 : (Real.log X) ^ 7 ≤ (Real.log X) ^ 11 :=
    pow_le_pow_right₀ hL (by norm_num)
  unfold collision
  calc
    X * (M + D) * (Real.log X) ^ 7 + M * X * (Real.log X) ^ 11 ≤
        X * (C * X ^ (9 / 10 : ℝ) + C * X ^ (9 / 10 : ℝ)) * (Real.log X) ^ 11 +
          (C * X ^ (9 / 10 : ℝ)) * X * (Real.log X) ^ 11 := by
      gcongr
    _ = _ := by ring

private theorem complementary_powers {X : ℝ} (hX : 0 < X) :
    X * X ^ (9 / 10 : ℝ) * X ^ (1 / 10 : ℝ) = X ^ 2 := by
  have hp := Real.rpow_add hX (9 / 10 : ℝ) (1 / 10 : ℝ)
  norm_num at hp
  calc
    X * X ^ (9 / 10 : ℝ) * X ^ (1 / 10 : ℝ) =
        X * (X ^ (9 / 10 : ℝ) * X ^ (1 / 10 : ℝ)) := by ring
    _ = X * X := by rw [← hp]
    _ = X ^ 2 := by ring

/-- The collision budget is uniformly negligible at every fixed logarithmic scale. -/
theorem collision_eventually_small {C ε : ℝ} (hC : 0 ≤ C) (hε : 0 < ε) (a : ℕ) :
    ∀ᶠ X : ℝ in atTop, ∀ M D : ℝ,
      M ≤ C * X ^ (9 / 10 : ℝ) →
      D ≤ C * X ^ (3 / 5 : ℝ) →
      collision X M D ≤ ε * logScale a X := by
  have hc : 0 < 3 * C + 1 := by positivity
  have he : 0 < ε / (3 * C + 1) := div_pos hε hc
  filter_upwards [eventually_large_log,
    eventually_log_pow_le (δ := (1 / 10 : ℝ)) (by norm_num) he (a + 11)]
      with X hx hlog
  intro M D hM hD
  have hX : 0 < X := lt_of_lt_of_le zero_lt_one hx.1
  have hL : 0 < Real.log X := lt_of_lt_of_le zero_lt_one hx.2
  have hmajor := collision_majorant hC hx.1 hx.2 hM hD
  have hcoef : 3 * C * (ε / (3 * C + 1)) ≤ ε := by
    calc
      _ ≤ (3 * C + 1) * (ε / (3 * C + 1)) :=
        mul_le_mul_of_nonneg_right (by linarith) he.le
      _ = ε := by field_simp
  unfold logScale
  rw [← mul_div_assoc]
  apply (le_div_iff₀ (pow_pos hL a)).mpr
  calc
    collision X M D * (Real.log X) ^ a ≤
        (3 * C * X * X ^ (9 / 10 : ℝ) * (Real.log X) ^ 11) * (Real.log X) ^ a :=
      mul_le_mul_of_nonneg_right hmajor (pow_nonneg hL.le a)
    _ = 3 * C * X * X ^ (9 / 10 : ℝ) * (Real.log X) ^ (a + 11) := by
      rw [pow_add]
      ring
    _ ≤ 3 * C * X * X ^ (9 / 10 : ℝ) * (ε / (3 * C + 1) * X ^ (1 / 10 : ℝ)) :=
      mul_le_mul_of_nonneg_left hlog (by positivity)
    _ = (3 * C * (ε / (3 * C + 1))) * X ^ 2 := by
      rw [← complementary_powers hX]
      ring
    _ ≤ ε * X ^ 2 := mul_le_mul_of_nonneg_right hcoef (sq_nonneg X)

/-- Uniformity includes arbitrarily varying N and all other admissible block data. -/
theorem collision_uniformSmall {C : ℝ} (hC : 0 ≤ C) (a : ℕ) :
    UniformSmall C (fun X p => collision X p.M p.D) (logScale a) := by
  intro ε hε
  filter_upwards [collision_eventually_small hC hε a, eventually_ge_atTop (1 : ℝ)]
    with X hx hX
  intro p hp
  rw [abs_of_nonneg (collision_nonneg hX hp.m_nonneg hp.d_nonneg)]
  exact hx p.M p.D hp.m_upper hp.d_upper

theorem UniformSmall.uniformBound {C : ℝ} {F : ℝ → Block → ℝ} {w : ℝ → ℝ}
    (h : UniformSmall C F w) : UniformBound C F w :=
  ⟨1, zero_le_one, h 1 zero_lt_one⟩

/-- Pointwise domination transfers genuine uniform little-o estimates. -/
theorem uniformSmall_of_domination {C K : ℝ} {F G : ℝ → Block → ℝ} {w : ℝ → ℝ}
    (hK : 0 ≤ K) (hw : ∀ᶠ X in atTop, 0 ≤ w X)
    (hG : UniformSmall C G w)
    (hFG : ∀ᶠ X in atTop, ∀ p, Admissible C X p → |F X p| ≤ K * |G X p|) :
    UniformSmall C F w := by
  intro ε hε
  have hK1 : 0 < K + 1 := by positivity
  have he : 0 < ε / (K + 1) := div_pos hε hK1
  filter_upwards [hG (ε / (K + 1)) he, hFG, hw] with X hGX hFGX hwX
  intro p hp
  have hcoef : K * (ε / (K + 1)) ≤ ε := by
    calc
      _ ≤ (K + 1) * (ε / (K + 1)) :=
        mul_le_mul_of_nonneg_right (by linarith) he.le
      _ = ε := by field_simp
  calc
    |F X p| ≤ K * |G X p| := hFGX p hp
    _ ≤ K * (ε / (K + 1) * w X) := mul_le_mul_of_nonneg_left (hGX p hp) hK
    _ = (K * (ε / (K + 1))) * w X := by ring
    _ ≤ ε * w X := mul_le_mul_of_nonneg_right hcoef hwX

/-- Common thresholds, rather than a separate threshold for each block, are preserved. -/
theorem uniformBound_iff_of_uniformSmall_sub {C : ℝ}
    {F G : ℝ → Block → ℝ} {w : ℝ → ℝ}
    (h : UniformSmall C (fun X p => F X p - G X p) w) :
    UniformBound C F w ↔ UniformBound C G w := by
  constructor
  · rintro ⟨K, hK, hF⟩
    refine ⟨K + 1, by positivity, ?_⟩
    filter_upwards [hF, h 1 zero_lt_one] with X hFX hdiff
    intro p hp
    have ht := abs_sub_le (G X p) (F X p) 0
    rw [sub_zero, sub_zero, abs_sub_comm (G X p) (F X p)] at ht
    have hf := hFX p hp
    have he := hdiff p hp
    nlinarith
  · rintro ⟨K, hK, hG⟩
    refine ⟨K + 1, by positivity, ?_⟩
    filter_upwards [hG, h 1 zero_lt_one] with X hGX hdiff
    intro p hp
    have ht := abs_sub_le (F X p) (G X p) 0
    rw [sub_zero, sub_zero] at ht
    have hg := hGX p hp
    have he := hdiff p hp
    nlinarith

theorem uniformBound_congr {C : ℝ} {F G : ℝ → Block → ℝ} {w : ℝ → ℝ}
    (h : ∀ᶠ X in atTop, ∀ p, Admissible C X p → F X p = G X p) :
    UniformBound C F w ↔ UniformBound C G w := by
  constructor <;> rintro ⟨K, hK, hf⟩ <;> refine ⟨K, hK, ?_⟩
  · filter_upwards [hf, h] with X hX hEq
    intro p hp
    rw [← hEq p hp]
    exact hX p hp
  · filter_upwards [hf, h] with X hX hEq
    intro p hp
    rw [hEq p hp]
    exact hX p hp

/-- Multiplying both an actual family and its scale by an eventually positive factor
does not change the common asymptotic bound. The factor may grow or tend to zero. -/
theorem uniformBound_mul_iff {C : ℝ} {F : ℝ → Block → ℝ} {w s : ℝ → ℝ}
    (hs : ∀ᶠ X in atTop, 0 < s X) :
    UniformBound C (fun X p => s X * F X p) (fun X => s X * w X) ↔
      UniformBound C F w := by
  constructor <;> rintro ⟨K, hK, hf⟩ <;> refine ⟨K, hK, ?_⟩
  · filter_upwards [hf, hs] with X hX hsX
    intro p hp
    have ht := hX p hp
    rw [abs_mul, abs_of_pos hsX] at ht
    exact (mul_le_mul_iff_right₀ hsX).mp (by nlinarith [ht])
  · filter_upwards [hf, hs] with X hX hsX
    intro p hp
    rw [abs_mul, abs_of_pos hsX]
    have ht := mul_le_mul_of_nonneg_left (hX p hp) hsX.le
    nlinarith

theorem uniformBound_div_iff {C : ℝ} {F : ℝ → Block → ℝ} {w s : ℝ → ℝ}
    (hs : ∀ᶠ X in atTop, 0 < s X) :
    UniformBound C (fun X p => F X p / s X) w ↔
      UniformBound C F (fun X => s X * w X) := by
  have heq : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      s X * (F X p / s X) = F X p := by
    filter_upwards [hs] with X hX
    intro p _
    field_simp
  exact (uniformBound_mul_iff hs).symm.trans (uniformBound_congr heq)

/-- A strictly stronger logarithmic denominator is little-o of a weaker one. -/
theorem logScale_eventually_small {a b : ℕ} (hab : b < a) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ X : ℝ in atTop, logScale a X ≤ ε * logScale b X := by
  have ht := (tendsto_pow_div_pow_atTop_zero (𝕜 := ℝ) hab).comp Real.tendsto_log_atTop
  filter_upwards [ht.eventually_lt_const hε, eventually_gt_atTop (1 : ℝ)] with X hX hXp
  have hL : Real.log X ≠ 0 := (Real.log_pos hXp).ne'
  calc
    logScale a X = logScale b X * ((Real.log X) ^ b / (Real.log X) ^ a) := by
      unfold logScale
      field_simp
    _ ≤ logScale b X * ε :=
      mul_le_mul_of_nonneg_left hX.le (logScale_pos hXp b).le
    _ = ε * logScale b X := by ring

theorem logScale_uniformSmall (C : ℝ) {a b : ℕ} (hab : b < a) :
    UniformSmall C (fun X _ => logScale a X) (logScale b) := by
  intro ε hε
  filter_upwards [logScale_eventually_small hab hε, eventually_gt_atTop (1 : ℝ)]
    with X hx hX
  intro _ _
  rwa [abs_of_pos (logScale_pos hX a)]

/-- A finite error budget at a stronger logarithmic scale supplies the required
uniform little-o statement at the target scale. -/
theorem uniformSmall_of_logScale_bound {C K : ℝ} {F : ℝ → Block → ℝ}
    {a b : ℕ} (hK : 0 ≤ K) (hab : b < a)
    (hF : ∀ᶠ X in atTop, ∀ p, Admissible C X p → |F X p| ≤ K * logScale a X) :
    UniformSmall C F (logScale b) := by
  refine uniformSmall_of_domination hK ?_ (logScale_uniformSmall C hab) ?_
  · filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
    exact (logScale_pos hX b).le
  · filter_upwards [hF, eventually_gt_atTop (1 : ℝ)] with X hFX hX
    intro p hp
    simpa only [abs_of_pos (logScale_pos hX a)] using hFX p hp

/-- The independently supplied finite collision inequality becomes uniform little-o
at every logarithmic scale, without assuming any estimate on either arithmetic sum. -/
theorem collision_difference_uniformSmall {C K : ℝ} {F G : ℝ → Block → ℝ}
    (hC : 0 ≤ C) (hK : 0 ≤ K) (a : ℕ)
    (hFG : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      |F X p - G X p| ≤ K * collision X p.M p.D) :
    UniformSmall C (fun X p => F X p - G X p) (logScale a) := by
  refine uniformSmall_of_domination hK ?_ (collision_uniformSmall hC a) ?_
  · filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
    exact (logScale_pos hX a).le
  · filter_upwards [hFG, eventually_ge_atTop (1 : ℝ)] with X hX hXp
    intro p hp
    simpa only [abs_of_nonneg (collision_nonneg hXp hp.m_nonneg hp.d_nonneg)] using hX p hp

/-- Positivity of the actual energy controls only the negative part of the remainder. -/
theorem remainder_eventually_lower {C K : ℝ} {H R : ℝ → Block → ℝ}
    (hC : 0 ≤ C) (hK : 0 ≤ K) (a : ℕ)
    (hH : ∀ᶠ X in atTop, ∀ p, Admissible C X p → 0 ≤ H X p)
    (hcollision : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      |H X p - R X p| ≤ K * collision X p.M p.D) :
    ∀ ε : ℝ, 0 < ε →
      ∀ᶠ X in atTop, ∀ p, Admissible C X p → -(ε * logScale a X) ≤ R X p := by
  intro ε hε
  filter_upwards [collision_difference_uniformSmall hC hK a hcollision ε hε, hH]
    with X hx hHX
  intro p hp
  have he := hx p hp
  have hn := hHX p hp
  have ha := le_abs_self (H X p - R X p)
  linarith

/-- The source mesh L^(-32), represented without a signed exponent convention. -/
def radialMesh (X : ℝ) : ℝ := 1 / (Real.log X) ^ 32

/-- The expression inside the source's natural ceiling. -/
def radiusBase (X : ℝ) : ℝ :=
  Real.sqrt X * Real.exp ((Real.log (Real.log X)) ^ 2)

/-- The actual natural radius; its rounding error is retained. -/
def sourceRadius (X : ℝ) : ℕ := ⌈radiusBase X⌉₊

/-- The actual real cutoff before taking the positive-divisor floor. -/
def sourceCutoff (X : ℝ) : ℝ := (sourceRadius X : ℝ) * Real.exp (2 * radialMesh X)

theorem radiusBase_nonneg (X : ℝ) : 0 ≤ radiusBase X := by
  unfold radiusBase
  positivity

theorem sourceCutoff_nonneg (X : ℝ) : 0 ≤ sourceCutoff X := by
  unfold sourceCutoff
  positivity

theorem radialMesh_pos {X : ℝ} (hX : 1 < X) : 0 < radialMesh X := by
  unfold radialMesh
  exact div_pos zero_lt_one (pow_pos (Real.log_pos hX) 32)

theorem radialMesh_le_one {X : ℝ} (hL : 1 ≤ Real.log X) : radialMesh X ≤ 1 := by
  have hLp : 0 < Real.log X := lt_of_lt_of_le zero_lt_one hL
  unfold radialMesh
  exact (div_le_one (pow_pos hLp 32)).mpr (one_le_pow₀ hL)

/-- The log-log exponential is controlled by an actual proved little-o limit. -/
theorem radiusBase_eventually_le :
    ∀ᶠ X : ℝ in atTop, radiusBase X ≤ X ^ (11 / 20 : ℝ) := by
  have hl := (Real.isLittleO_pow_log_id_atTop (n := 2)).def
    (by norm_num : 0 < (1 / 20 : ℝ))
  filter_upwards [Real.tendsto_log_atTop.eventually hl, eventually_large_log]
    with X hsmall hx
  have hX : 0 < X := lt_of_lt_of_le zero_lt_one hx.1
  have hL : 0 ≤ Real.log X := le_trans zero_le_one hx.2
  have hsmall' : (Real.log (Real.log X)) ^ 2 ≤ (1 / 20 : ℝ) * Real.log X := by
    simpa only [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg (Real.log (Real.log X))), abs_of_nonneg hL,
      id_eq] using hsmall
  have hexp : Real.exp ((Real.log (Real.log X)) ^ 2) ≤ X ^ (1 / 20 : ℝ) := by
    calc
      _ ≤ Real.exp ((1 / 20 : ℝ) * Real.log X) := Real.exp_le_exp.mpr hsmall'
      _ = X ^ (1 / 20 : ℝ) := by
        rw [Real.rpow_def_of_pos hX]
        congr 1
        ring
  unfold radiusBase
  calc
    Real.sqrt X * Real.exp ((Real.log (Real.log X)) ^ 2) ≤
        Real.sqrt X * X ^ (1 / 20 : ℝ) :=
      mul_le_mul_of_nonneg_left hexp (Real.sqrt_nonneg X)
    _ = X ^ (11 / 20 : ℝ) := by
      rw [Real.sqrt_eq_rpow, ← Real.rpow_add hX]
      norm_num

/-- The specified rounded radius and radial widening are eventually at most X^(3/5).
No threshold for this fact is supplied as an assumption. -/
theorem sourceCutoff_eventually_le :
    ∀ᶠ X : ℝ in atTop, sourceCutoff X ≤ X ^ (3 / 5 : ℝ) := by
  have hpower := (tendsto_rpow_atTop (by norm_num : 0 < (1 / 20 : ℝ))).eventually_ge_atTop
    (2 * Real.exp 2)
  filter_upwards [radiusBase_eventually_le, eventually_large_log, hpower]
    with X hbase hx hconstant
  have hX : 0 < X := lt_of_lt_of_le zero_lt_one hx.1
  have hone : 1 ≤ X ^ (11 / 20 : ℝ) := Real.one_le_rpow hx.1 (by norm_num)
  have hceil : (sourceRadius X : ℝ) ≤ 2 * X ^ (11 / 20 : ℝ) := by
    have hc := (Nat.ceil_lt_add_one (radiusBase_nonneg X)).le
    change (sourceRadius X : ℝ) ≤ radiusBase X + 1 at hc
    linarith
  have hexp : Real.exp (2 * radialMesh X) ≤ Real.exp 2 :=
    Real.exp_le_exp.mpr (by linarith [radialMesh_le_one hx.2])
  unfold sourceCutoff
  calc
    (sourceRadius X : ℝ) * Real.exp (2 * radialMesh X) ≤
        (2 * X ^ (11 / 20 : ℝ)) * Real.exp 2 := by gcongr
    _ = (2 * Real.exp 2) * X ^ (11 / 20 : ℝ) := by ring
    _ ≤ X ^ (1 / 20 : ℝ) * X ^ (11 / 20 : ℝ) :=
      mul_le_mul_of_nonneg_right hconstant (Real.rpow_nonneg hX.le _)
    _ = X ^ (3 / 5 : ℝ) := by
      rw [← Real.rpow_add hX]
      norm_num

/-- The collision estimate with the exact ceiling/log-log source cutoff substituted. -/
theorem source_collision_eventually_small {C ε : ℝ} (hC : 0 ≤ C) (hε : 0 < ε) (a : ℕ) :
    ∀ᶠ X : ℝ in atTop, ∀ M : ℝ, M ≤ C * X ^ (9 / 10 : ℝ) →
      collision X M (sourceCutoff X) ≤ ε * logScale a X := by
  filter_upwards [collision_eventually_small (C := C + 1) (by positivity) hε a,
    sourceCutoff_eventually_le, eventually_ge_atTop (0 : ℝ)] with X hx hD hX
  intro M hM
  apply hx M (sourceCutoff X)
  · exact hM.trans <| mul_le_mul_of_nonneg_right (by linarith) (Real.rpow_nonneg hX _)
  · calc
      sourceCutoff X ≤ X ^ (3 / 5 : ℝ) := hD
      _ ≤ (C + 1) * X ^ (3 / 5 : ℝ) := by
        nlinarith [Real.rpow_nonneg hX (3 / 5 : ℝ)]

/-- The logarithmic power after the exact eighth power of the radial mesh. -/
theorem mesh_scaled_target {X : ℝ} (hL : Real.log X ≠ 0) :
    radialMesh X ^ 8 * logScale 10 X = logScale 266 X := by
  unfold radialMesh logScale
  field_simp

/-- The exact regularizer used for the original five-state matrix. -/
def regularizer (X : ℝ) : ℝ := X ^ 2 * (Real.log X) ^ 60

/-- The actual normalized determinant, with P4 retaining the last state. -/
def normalizedDet (X : ℝ) (H : Matrix (Fin 5) (Fin 5) ℝ) : ℝ :=
  (H + regularizer X • P4).det / regularizer X ^ 4

theorem regularizer_pos {X : ℝ} (hX : 1 < X) : 0 < regularizer X := by
  have hx : 0 < X := lt_trans zero_lt_one hX
  have hl : 0 < Real.log X := Real.log_pos hX
  unfold regularizer
  positivity

/-- A fixed trace constant is eventually dominated by the actual log power. -/
theorem trace_threshold_eventually (C₂ : ℝ) :
    ∀ᶠ X : ℝ in atTop, C₂ ≤ (Real.log X) ^ 39 := by
  have ht := (tendsto_pow_atTop (α := ℝ) (by norm_num : (39 : ℕ) ≠ 0)).comp
    Real.tendsto_log_atTop
  exact ht.eventually_ge_atTop C₂

/-- The numerical determinant error becomes genuinely uniform little-o at the
target scale. Its coarse matrix estimates remain independent hypotheses. -/
theorem matrix_regularization_uniformSmall {C C₁ C₂ : ℝ}
    (hC₁ : 0 ≤ C₁) (hC₂ : 0 ≤ C₂)
    (H : ℝ → Block → Matrix (Fin 5) (Fin 5) ℝ)
    (hpsd : ∀ᶠ X in atTop, ∀ p, Admissible C X p → (H X p).PosSemidef)
    (hcoarse : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      H X p 4 4 ≤ C₁ * X ^ 2 * (Real.log X) ^ 11 ∧
      (leadingBlock (H X p)).trace ≤ C₂ * X ^ 2 * (Real.log X) ^ 21) :
    UniformSmall C (fun X p => normalizedDet X (H X p) - H X p 4 4) (logScale 10) := by
  apply uniformSmall_of_logScale_bound (a := 28) (K := 15 * C₁ * C₂)
    (by positivity) (by norm_num)
  filter_upwards [hpsd, hcoarse, eventually_large_log, trace_threshold_eventually C₂]
    with X hp hc hx htrace
  intro p hparam
  have hX : 0 < X := lt_of_lt_of_le zero_lt_one hx.1
  have hb := logarithmic_error_budget (hp p hparam) hC₁ hX hx.2 htrace
    (hc p hparam).1 (hc p hparam).2
  dsimp only [normalizedDet, regularizer, logScale]
  rw [abs_of_nonneg hb.1]
  simpa only [mul_div_assoc] using hb.2

theorem normalizedDet_uniformBound_iff {C : ℝ}
    (H : ℝ → Block → Matrix (Fin 5) (Fin 5) ℝ) :
    UniformBound C (fun X p => normalizedDet X (H X p)) (logScale 10) ↔
      UniformBound C (fun X p => (H X p + regularizer X • P4).det)
        (fun X => regularizer X ^ 4 * logScale 10 X) := by
  have hp : ∀ᶠ X : ℝ in atTop, 0 < regularizer X ^ 4 := by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
    exact pow_pos (regularizer_pos hX) 4
  exact uniformBound_div_iff hp

/-- The raw determinant scale, with both the X and logarithmic exponents retained. -/
theorem determinant_scaled_target {X : ℝ} (hL : Real.log X ≠ 0) :
    regularizer X ^ 4 * logScale 10 X = X ^ 10 * (Real.log X) ^ 230 := by
  unfold regularizer logScale
  field_simp

/-- An equality of eventual scale functions preserves the same uniform constants. -/
theorem uniformBound_scale_congr {C : ℝ} {F : ℝ → Block → ℝ} {w v : ℝ → ℝ}
    (h : ∀ᶠ X in atTop, w X = v X) :
    UniformBound C F w ↔ UniformBound C F v := by
  constructor <;> rintro ⟨K, hK, hf⟩ <;> refine ⟨K, hK, ?_⟩
  · filter_upwards [hf, h] with X hX heq
    intro p hp
    simpa only [heq] using hX p hp
  · filter_upwards [hf, h] with X hX heq
    intro p hp
    simpa only [heq] using hX p hp

/-- The actual normalized five-state Gram energy and complete quadratic form
have equivalent uniform bounds, with the original h^8 scale. -/
theorem gram_quadratic_uniformBound_iff
    {ι : ℝ → Block → Type*} [∀ X p, Fintype (ι X p)] {C : ℝ}
    (Y : (X : ℝ) → (p : Block) → Matrix (ι X p) (Fin 5) ℝ) :
    UniformBound C
      (fun X p => gram p.M (normalizedSamples (radialMesh X) (Y X p)) 4 4)
      (logScale 10) ↔
    UniformBound C
      (fun X p => coefficients ⬝ᵥ (gram p.M (Y X p) *ᵥ coefficients))
      (fun X => radialMesh X ^ 8 * logScale 10 X) := by
  have heq : ∀ᶠ X : ℝ in atTop, ∀ p, Admissible C X p →
      coefficients ⬝ᵥ (gram p.M (Y X p) *ᵥ coefficients) =
        radialMesh X ^ 8 * gram p.M (normalizedSamples (radialMesh X) (Y X p)) 4 4 := by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
    intro p _
    exact fourth_energy_identity_mul p.M (radialMesh X) (radialMesh_pos hX).ne' (Y X p)
  have hpos : ∀ᶠ X : ℝ in atTop, 0 < radialMesh X ^ 8 := by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
    exact pow_pos (radialMesh_pos hX) 8
  exact ((uniformBound_congr heq).trans (uniformBound_mul_iff hpos)).symm

theorem gram_quadratic_logarithmic_iff
    {ι : ℝ → Block → Type*} [∀ X p, Fintype (ι X p)] {C : ℝ}
    (Y : (X : ℝ) → (p : Block) → Matrix (ι X p) (Fin 5) ℝ) :
    UniformBound C
      (fun X p => gram p.M (normalizedSamples (radialMesh X) (Y X p)) 4 4)
      (logScale 10) ↔
    UniformBound C
      (fun X p => coefficients ⬝ᵥ (gram p.M (Y X p) *ᵥ coefficients))
      (logScale 266) := by
  refine (gram_quadratic_uniformBound_iff Y).trans (uniformBound_scale_congr ?_)
  filter_upwards [eventually_gt_atTop (1 : ℝ)] with X hX
  exact mesh_scaled_target (Real.log_pos hX).ne'

/-- Complete uniform transfer for the actual PSD matrix and its determinant.
Only independently supplied finite collision, coarse-energy, and radius errors
are used. No positive bound on R is a hypothesis or a conclusion by itself. -/
theorem arithmetic_uniform_bound_equivalences {C Kcoll Krad C₁ C₂ : ℝ}
    (hC : 0 ≤ C) (hKcoll : 0 ≤ Kcoll) (hKrad : 0 ≤ Krad)
    (hC₁ : 0 ≤ C₁) (hC₂ : 0 ≤ C₂)
    (H : ℝ → Block → Matrix (Fin 5) (Fin 5) ℝ)
    (R E : ℝ → Block → ℝ)
    (hpsd : ∀ᶠ X in atTop, ∀ p, Admissible C X p → (H X p).PosSemidef)
    (hcoarse : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      H X p 4 4 ≤ C₁ * X ^ 2 * (Real.log X) ^ 11 ∧
      (leadingBlock (H X p)).trace ≤ C₂ * X ^ 2 * (Real.log X) ^ 21)
    (hcollision : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      |H X p 4 4 - R X p| ≤ Kcoll * collision X p.M p.D)
    (hradial : ∀ᶠ X in atTop, ∀ p, Admissible C X p →
      |E X p - H X p 4 4| ≤ Krad * logScale 22 X) :
    (UniformBound C R (logScale 10) ↔
      UniformBound C (fun X p => H X p 4 4) (logScale 10)) ∧
    (UniformBound C R (logScale 10) ↔
      UniformBound C (fun X p => normalizedDet X (H X p)) (logScale 10)) ∧
    (UniformBound C R (logScale 10) ↔
      UniformBound C (fun X p => (H X p + regularizer X • P4).det)
        (fun X => regularizer X ^ 4 * logScale 10 X)) ∧
    (UniformBound C R (logScale 10) ↔ UniformBound C E (logScale 10)) := by
  have hRH := (uniformBound_iff_of_uniformSmall_sub
    (collision_difference_uniformSmall hC hKcoll 10 hcollision)).symm
  have hDH := uniformBound_iff_of_uniformSmall_sub
    (matrix_regularization_uniformSmall hC₁ hC₂ H hpsd hcoarse)
  have hEH := uniformBound_iff_of_uniformSmall_sub
    (uniformSmall_of_logScale_bound hKrad (by norm_num : (10 : ℕ) < 22) hradial)
  exact ⟨hRH, hRH.trans hDH.symm,
    (hRH.trans hDH.symm).trans (normalizedDet_uniformBound_iff H), hRH.trans hEH.symm⟩

/-- The collision estimate also holds for every fixed real logarithmic exponent. -/
theorem collision_eventually_small_real {C ε : ℝ} (hC : 0 ≤ C) (hε : 0 < ε) (a : ℝ) :
    ∀ᶠ X : ℝ in atTop, ∀ M D : ℝ,
      M ≤ C * X ^ (9 / 10 : ℝ) → D ≤ C * X ^ (3 / 5 : ℝ) →
      collision X M D ≤ ε * (X ^ 2 / (Real.log X) ^ a) := by
  filter_upwards [collision_eventually_small hC hε ⌈a⌉₊, eventually_large_log]
    with X hx hlarge
  intro M D hM hD
  have hL : 0 < Real.log X := lt_of_lt_of_le zero_lt_one hlarge.2
  have hp : (Real.log X) ^ a ≤ (Real.log X) ^ ⌈a⌉₊ := by
    simpa only [Real.rpow_natCast] using
      Real.rpow_le_rpow_of_exponent_le hlarge.2 (Nat.le_ceil a)
  have hs : logScale ⌈a⌉₊ X ≤ X ^ 2 / (Real.log X) ^ a :=
    div_le_div_of_nonneg_left (sq_nonneg X) (Real.rpow_pos_of_pos hL a) hp
  exact (hx M D hM hD).trans (mul_le_mul_of_nonneg_left hs hε.le)

theorem collision_uniformSmall_real {C : ℝ} (hC : 0 ≤ C) (a : ℝ) :
    UniformSmall C (fun X p => collision X p.M p.D)
      (fun X => X ^ 2 / (Real.log X) ^ a) := by
  intro ε hε
  filter_upwards [collision_eventually_small_real hC hε a, eventually_ge_atTop (1 : ℝ)]
    with X hx hX
  intro p hp
  rw [abs_of_nonneg (collision_nonneg hX hp.m_nonneg hp.d_nonneg)]
  exact hx p.M p.D hp.m_upper hp.d_upper

/-- The natural divisor cutoff supplied to the finite port construction. -/
def sourceNatCutoff (X : ℝ) : ℕ := ⌊sourceCutoff X⌋₊

theorem sourceNatCutoff_eventually_le :
    ∀ᶠ X : ℝ in atTop, (sourceNatCutoff X : ℝ) ≤ X ^ (3 / 5 : ℝ) := by
  filter_upwards [sourceCutoff_eventually_le] with X hx
  exact (Nat.floor_le (sourceCutoff_nonneg X)).trans hx

/-- A concrete growing block, used to verify that the asymptotic parameter domain is nonempty. -/
def balancedBlock (X : ℝ) : Block := ⟨Real.sqrt X, Real.sqrt X, sourceCutoff X⟩

theorem balancedBlock_eventually_admissible :
    ∀ᶠ X : ℝ in atTop, Admissible 1 X (balancedBlock X) := by
  filter_upwards [sourceCutoff_eventually_le, eventually_ge_atTop (1 : ℝ)] with X hD hX
  have hlo : X ^ (1 / 10 : ℝ) ≤ Real.sqrt X := by
    rw [Real.sqrt_eq_rpow]
    exact Real.rpow_le_rpow_of_exponent_le hX (by norm_num)
  have hup : Real.sqrt X ≤ X ^ (9 / 10 : ℝ) := by
    rw [Real.sqrt_eq_rpow]
    exact Real.rpow_le_rpow_of_exponent_le hX (by norm_num)
  have heq : Real.sqrt X * Real.sqrt X = X := Real.mul_self_sqrt (zero_le_one.trans hX)
  refine ⟨Real.sqrt_nonneg X, Real.sqrt_nonneg X, sourceCutoff_nonneg X,
    ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simpa only [balancedBlock, one_mul] using hlo
  · simpa only [balancedBlock, one_mul] using hlo
  · simpa only [balancedBlock, one_mul] using hup
  · simpa only [balancedBlock, one_mul] using hup
  · simp only [balancedBlock, one_mul, heq, le_refl]
  · simp only [balancedBlock, one_mul, heq, le_refl]
  · simpa only [balancedBlock, one_mul] using hD

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoUniformAsymptotics
