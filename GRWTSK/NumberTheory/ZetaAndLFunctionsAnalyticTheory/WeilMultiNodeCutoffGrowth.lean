/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Cutoff and node budgets for multi-node Weil compression

The analytic Gaussian-tail construction has a supported-test defect of the form
`c / (L * J) ^ (4 * m + 2)`. This file proves its consequences for the same
normalized trial energy used by `WeilSchurCutoffGrowth`.

The defect estimate, identification of the two physical energies, and prolate
trial upper estimate remain explicit hypotheses. In particular these declarations
do not prove the sign of a compressed arithmetic form. The finite node-budget
theorems also retain their assumed bound on the logarithm of the defect constant.

Source comparison: issue 1864 and the multi-node continuation of the exact gamma
atoms `alpha = 2 * (J + i) + 1/2`. The exponent is `4 * m + 2`; for `m = 1`
the leading logarithmic-cutoff coefficient is the existing `2 * pi / 3`.
-/

namespace GRWTSK.NumberTheory.WeilMultiNodeCutoffGrowth

/-- The exponent of the supported-test error for `m` Gaussian nodes. -/
def defectExponent (m : ℕ) : ℕ := 4 * m + 2

theorem defectExponent_pos (m : ℕ) : 0 < defectExponent m := by
  unfold defectExponent
  positivity

/-- Logarithmic budget before division by the defect exponent. The trial and
defect bounds concern the same normalized vector and the same energies. -/
theorem log_budget_of_trial {n : ℕ} {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ n ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L)) :
    4 * Real.pi * Real.exp L - 9 * L / 2 - 3 * Real.log L - Real.log K ≤
      (n : ℝ) * Real.log (L * J) - Real.log c := by
  have hcomp : c / (L * J) ^ n ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L) := by
    linarith
  have h := Real.log_le_log (div_pos hc (pow_pos (mul_pos hL hJ) n)) hcomp
  rw [Real.log_div hc.ne' (pow_pos (mul_pos hL hJ) n).ne', Real.log_pow,
      Real.log_mul (mul_pos hK (pow_pos hL 3)).ne'
        (Real.exp_pos (9 * L / 2 - 4 * Real.pi * Real.exp L)).ne',
      Real.log_mul hK.ne' (pow_pos hL 3).ne', Real.log_pow, Real.log_exp] at h
  linarith

/-- General positive-exponent cutoff inequality, with a single denominator to
make the dependence on the exponent explicit. -/
theorem log_cutoff_of_trial {n : ℕ} (hn : 0 < n)
    {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ n ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L)) :
    (4 * Real.pi * Real.exp L - 9 * L / 2 - ((n : ℝ) + 3) * Real.log L +
      Real.log c - Real.log K) / (n : ℝ) ≤ Real.log J := by
  have hnp : (0 : ℝ) < n := by exact_mod_cast hn
  have h := log_budget_of_trial hL hJ hc hK hlower hdefect htrial
  rw [Real.log_mul hL.ne' hJ.ne'] at h
  apply (div_le_iff₀ hnp).2
  nlinarith

/-- The actual `4m+2` specialization. A positive cutoff is required; the
mathematical Gaussian construction uses `m ≥ 1`. -/
theorem multinode_log_cutoff {m : ℕ} {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ defectExponent m ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L)) :
    (4 * Real.pi * Real.exp L - 9 * L / 2 - (4 * (m : ℝ) + 5) * Real.log L +
      Real.log c - Real.log K) / (4 * (m : ℝ) + 2) ≤ Real.log J := by
  have h := log_cutoff_of_trial (defectExponent_pos m) hL hJ hc hK
    hlower hdefect htrial
  simpa [defectExponent, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat,
    add_assoc, show (2 : ℝ) + 3 = 5 by norm_num] using h

/-- The leading coefficient is `2π/(2m+1)`. -/
theorem leading_coefficient (m : ℕ) :
    4 * Real.pi / (defectExponent m : ℝ) = 2 * Real.pi / (2 * (m : ℝ) + 1) := by
  have hp : 0 < 2 * (m : ℝ) + 1 := by positivity
  have hq : 0 < 4 * (m : ℝ) + 2 := by positivity
  simp only [defectExponent, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat]
  field_simp [hp.ne', hq.ne']
  ring

/-- With a fixed positive defect exponent, every smaller leading coefficient
is eventually forced by the trial upper bound. -/
theorem eventually_log_cutoff {n : ℕ} (hn : 0 < n) {c K κ : ℝ}
    (hc : 0 < c) (hK : 0 < K) (hκ : κ < 4 * Real.pi / (n : ℝ))
    (J : ℕ → ℕ) (exactEnergy lowerEnergy : ℕ → ℝ)
    (hdata : ∀ᶠ t : ℕ in Filter.atTop,
      0 < J t ∧ 0 ≤ lowerEnergy t ∧
      c / ((t : ℝ) * J t) ^ n ≤ exactEnergy t - lowerEnergy t ∧
      exactEnergy t ≤ K * (t : ℝ) ^ 3 *
        Real.exp (9 * t / 2 - 4 * Real.pi * Real.exp t)) :
    ∀ᶠ t : ℕ in Filter.atTop, κ * Real.exp t ≤ Real.log (J t) := by
  have hnp : (0 : ℝ) < n := by exact_mod_cast hn
  let d : ℝ := 4 * Real.pi - (n : ℝ) * κ
  have hd : 0 < d := by
    have hk := (lt_div_iff₀ hnp).mp hκ
    dsimp [d]
    nlinarith
  let b : ℝ := Real.log c - Real.log K
  let a : ℝ := (n : ℝ) + 15 / 2 + |b|
  obtain ⟨N, hN⟩ := exists_nat_gt (2 * a / d)
  filter_upwards [hdata, Filter.eventually_ge_atTop (max N 1)] with t ht htN
  obtain ⟨hJ, hlo, hdefect, htrial⟩ := ht
  have ht1 : 1 ≤ t := le_trans (le_max_right _ _) htN
  have ht1r : (1 : ℝ) ≤ t := by exact_mod_cast ht1
  have htp : 0 < (t : ℝ) := by linarith
  have hJp : 0 < (J t : ℝ) := by exact_mod_cast hJ
  have hNt : (N : ℝ) ≤ t := by
    exact_mod_cast le_trans (le_max_left _ _) htN
  have hlarge : 2 * a ≤ (t : ℝ) * d :=
    (div_le_iff₀ hd).mp (hN.le.trans hNt)
  have hsq : (t : ℝ) ^ 2 / 2 ≤ Real.exp t := by
    simpa using Real.pow_div_factorial_le_exp (t : ℝ) htp.le 2
  have hterm := mul_le_mul_of_nonneg_right hlarge htp.le
  have hexp := mul_le_mul_of_nonneg_left hsq hd.le
  have hmain : a * (t : ℝ) ≤ d * Real.exp t := by
    nlinarith
  have hlog := Real.log_le_self htp.le
  have hlogmul := mul_le_mul_of_nonneg_left hlog
    (show 0 ≤ (n : ℝ) + 3 by positivity)
  have habs := mul_le_mul_of_nonneg_left ht1r (abs_nonneg b)
  have hrem : 9 * (t : ℝ) / 2 + ((n : ℝ) + 3) * Real.log t - b ≤
      d * Real.exp t := by
    dsimp [a] at hmain
    nlinarith [neg_le_abs b]
  have hbudget := log_budget_of_trial htp hJp hc hK hlo hdefect htrial
  rw [Real.log_mul htp.ne' hJp.ne'] at hbudget
  have hcore : (n : ℝ) * (κ * Real.exp t) ≤ (n : ℝ) * Real.log (J t) := by
    dsimp [b, d] at hrem
    nlinarith
  exact le_of_mul_le_mul_left hcore hnp

/-- Fixed-node eventual cutoff growth with the normalized coefficient
`2π/(2m+1)`. This is the eventual formulation of the fixed-node lower liminf. -/
theorem eventually_multinode_log_cutoff {m : ℕ} {c K κ : ℝ}
    (hc : 0 < c) (hK : 0 < K) (hκ : κ < 2 * Real.pi / (2 * (m : ℝ) + 1))
    (J : ℕ → ℕ) (exactEnergy lowerEnergy : ℕ → ℝ)
    (hdata : ∀ᶠ t : ℕ in Filter.atTop,
      0 < J t ∧ 0 ≤ lowerEnergy t ∧
      c / ((t : ℝ) * J t) ^ defectExponent m ≤ exactEnergy t - lowerEnergy t ∧
      exactEnergy t ≤ K * (t : ℝ) ^ 3 *
        Real.exp (9 * t / 2 - 4 * Real.pi * Real.exp t)) :
    ∀ᶠ t : ℕ in Filter.atTop, κ * Real.exp t ≤ Real.log (J t) := by
  apply eventually_log_cutoff (defectExponent_pos m) hc hK _ J exactEnergy lowerEnergy hdata
  simpa only [leading_coefficient] using hκ

/-- Joint finite budget. The minus sign on `log c` is essential when the
number of nodes and therefore the defect constant vary with the window. -/
theorem multinode_log_budget {m : ℕ} {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ defectExponent m ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L)) :
    4 * Real.pi * Real.exp L - 9 * L / 2 - 3 * Real.log L - Real.log K ≤
      (4 * (m : ℝ) + 2) * Real.log (L * J) - Real.log c := by
  have h := log_budget_of_trial hL hJ hc hK hlower hdefect htrial
  simpa [defectExponent, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat] using h

/-- Charge an explicit bound for the node-dependent defect constant. The
separated-block construction supplies `-log c_m ≤ 4m log(m+1) + 20m`; that
analytic constant estimate is retained here as `hconstant`. -/
theorem node_cost_budget {m : ℕ} {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ defectExponent m ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L))
    (hconstant : -Real.log c ≤
      4 * (m : ℝ) * Real.log ((m : ℝ) + 1) + 20 * (m : ℝ)) :
    4 * Real.pi * Real.exp L - 9 * L / 2 - 3 * Real.log L - Real.log K ≤
      (4 * (m : ℝ) + 2) * Real.log (L * J) +
        4 * (m : ℝ) * Real.log ((m : ℝ) + 1) + 20 * (m : ℝ) := by
  have h := multinode_log_budget hL hJ hc hK hlower hdefect htrial
  linarith

/-- A convenient coarse product budget, valid on windows and cutoffs at least
one. It preserves the constant estimate as a hypothesis. -/
theorem node_cost_budget_coarse {m : ℕ} (hm : 1 ≤ m)
    {L J c K exactEnergy lowerEnergy : ℝ}
    (hL : 1 ≤ L) (hJ : 1 ≤ J) (hc : 0 < c) (hK : 0 < K)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ defectExponent m ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L))
    (hconstant : -Real.log c ≤
      4 * (m : ℝ) * Real.log ((m : ℝ) + 1) + 20 * (m : ℝ)) :
    4 * Real.pi * Real.exp L - 9 * L / 2 - 3 * Real.log L - Real.log K ≤
      (m : ℝ) * (6 * Real.log (((m : ℝ) + 1) * L * J) + 20) := by
  have hLp : 0 < L := by linarith
  have hJp : 0 < J := by linarith
  have hmr : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have hmpos : 0 < (m : ℝ) + 1 := by positivity
  have hLJ : 1 ≤ L * J := by
    simpa using mul_le_mul hL hJ (by norm_num : (0 : ℝ) ≤ 1) hLp.le
  have hlogLJ : 0 ≤ Real.log (L * J) := Real.log_nonneg hLJ
  have hlogm : 0 ≤ Real.log ((m : ℝ) + 1) := Real.log_nonneg (by
    have hm0 : (0 : ℝ) ≤ m := by positivity
    linarith)
  have h1 := mul_le_mul_of_nonneg_right
    (show 4 * (m : ℝ) + 2 ≤ 6 * (m : ℝ) by linarith) hlogLJ
  have h2 := mul_le_mul_of_nonneg_right
    (show 4 * (m : ℝ) ≤ 6 * (m : ℝ) by linarith) hlogm
  have h := node_cost_budget hLp hJp hc hK hlower hdefect htrial hconstant
  have hlogs : Real.log (((m : ℝ) + 1) * L * J) =
      Real.log ((m : ℝ) + 1) + Real.log (L * J) := by
    rw [mul_assoc, Real.log_mul hmpos.ne' (mul_pos hLp hJp).ne']
  rw [hlogs]
  nlinarith

/-- A finite estimate retaining the sharp coefficient four. Together with
sublinear `log (L*J)` and the alternative of already-large node counts, this
is the budget used by the analytic sharp node-scale argument. No asymptotic
limit or operator convergence is asserted by this declaration. -/
theorem node_budget_of_log_controls {m : ℕ} (hm : 1 ≤ m)
    {L J c K ε exactEnergy lowerEnergy : ℝ}
    (hL : 0 < L) (hJ : 0 < J) (hc : 0 < c) (hK : 0 < K) (hε : 0 ≤ ε)
    (hlower : 0 ≤ lowerEnergy)
    (hdefect : c / (L * J) ^ defectExponent m ≤ exactEnergy - lowerEnergy)
    (htrial : exactEnergy ≤
      K * L ^ 3 * Real.exp (9 * L / 2 - 4 * Real.pi * Real.exp L))
    (hconstant : -Real.log c ≤
      4 * (m : ℝ) * Real.log ((m : ℝ) + 1) + 20 * (m : ℝ))
    (hhead : Real.log (L * J) ≤ ε * L)
    (hnodes : Real.log ((m : ℝ) + 1) ≤ L) :
    4 * Real.pi * Real.exp L - 9 * L / 2 - 3 * Real.log L - Real.log K ≤
      (m : ℝ) * ((4 + 6 * ε) * L + 20) := by
  have hmr : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have h1 := mul_le_mul_of_nonneg_left hhead
    (show 0 ≤ 4 * (m : ℝ) + 2 by positivity)
  have h2 := mul_le_mul_of_nonneg_left hnodes
    (show 0 ≤ 4 * (m : ℝ) by positivity)
  have h3 := mul_le_mul_of_nonneg_right
    (show 4 * (m : ℝ) + 2 ≤ 6 * (m : ℝ) by linarith) (mul_nonneg hε hL.le)
  have h := node_cost_budget hL hJ hc hK hlower hdefect htrial hconstant
  nlinarith

/-- The logarithm of the integer window length is sublinear. -/
theorem eventually_log_nat_le {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ t : ℕ in Filter.atTop, Real.log (t : ℝ) ≤ ε * (t : ℝ) := by
  have h := (Real.isLittleO_log_id_atTop.comp_tendsto
    (tendsto_natCast_atTop_atTop : Filter.Tendsto (fun t : ℕ => (t : ℝ))
      Filter.atTop Filter.atTop)).bound hε
  filter_upwards [h] with t ht
  have ht0 : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  simp only [Function.comp_apply, id_eq, Real.norm_eq_abs,
    abs_of_nonneg ht0] at ht
  exact (le_abs_self _).trans ht

/-- Add the logarithm of the window to a sublinear logarithmic head budget. -/
theorem sublinear_window_head (J : ℕ → ℕ)
    (hJ : ∀ᶠ t : ℕ in Filter.atTop, 0 < J t)
    (hhead : ∀ ε : ℝ, 0 < ε →
      ∀ᶠ t : ℕ in Filter.atTop, Real.log (J t : ℝ) ≤ ε * (t : ℝ)) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ t : ℕ in Filter.atTop,
      Real.log ((t : ℝ) * J t) ≤ ε * (t : ℝ) := by
  intro ε hε
  have hh : 0 < ε / 2 := by positivity
  filter_upwards [hJ, hhead (ε / 2) hh, eventually_log_nat_le hh,
    Filter.eventually_ge_atTop 1] with t htJ htH htlog ht1
  have htp : 0 < (t : ℝ) := by exact_mod_cast (show 0 < t from ht1)
  have hJp : 0 < (J t : ℝ) := by exact_mod_cast htJ
  rw [Real.log_mul htp.ne' hJp.ne']
  linarith

set_option maxHeartbeats 1000000 in
/-- Sharp variable-node scale, in eventual form: under a sublinear logarithmic
exact head, every coefficient below `π` is eventually required in
`t * m(t) ≥ κ * exp(t)`. The node-dependent defect and its logarithmic constant
bound are explicit assumptions; no arithmetic positivity is manufactured.

The quantified hypothesis `hhead` is the upper-bound formulation of
`log (J(t)) = o(t)`, appropriate since positive integer cutoffs have nonnegative
logarithm. The conclusion gives the sharp lower-liminf statement without
introducing extended-real liminf conventions.
-/
theorem eventually_node_scale {K κ : ℝ} (hK : 0 < K) (hκ : κ < Real.pi)
    (J m : ℕ → ℕ) (c exactEnergy lowerEnergy : ℕ → ℝ)
    (hhead : ∀ ε : ℝ, 0 < ε →
      ∀ᶠ t : ℕ in Filter.atTop, Real.log (J t : ℝ) ≤ ε * (t : ℝ))
    (hdata : ∀ᶠ t : ℕ in Filter.atTop,
      0 < J t ∧ 1 ≤ m t ∧ 0 < c t ∧ 0 ≤ lowerEnergy t ∧
      c t / ((t : ℝ) * J t) ^ defectExponent (m t) ≤
        exactEnergy t - lowerEnergy t ∧
      exactEnergy t ≤ K * (t : ℝ) ^ 3 *
        Real.exp (9 * t / 2 - 4 * Real.pi * Real.exp t) ∧
      -Real.log (c t) ≤ 4 * (m t : ℝ) * Real.log ((m t : ℝ) + 1) +
        20 * (m t : ℝ)) :
    ∀ᶠ t : ℕ in Filter.atTop, κ * Real.exp t ≤ (t : ℝ) * (m t : ℝ) := by
  by_cases hκ0 : κ ≤ 0
  · filter_upwards [] with t
    exact (mul_nonpos_of_nonpos_of_nonneg hκ0 (Real.exp_pos _).le).trans
      (by positivity)
  have hκp : 0 < κ := lt_of_not_ge hκ0
  let ε : ℝ := (Real.pi - κ) / (3 * κ)
  have hε : 0 < ε := by dsimp [ε]; positivity
  let a : ℝ := 4 + 6 * ε
  have ha : 0 < a := by dsimp [a]; positivity
  let d : ℝ := 4 * Real.pi - a * κ
  have hd : 0 < d := by
    have heq : a * κ = 2 * Real.pi + 2 * κ := by
      dsimp [a, ε]
      field_simp [hκp.ne']
      ring
    dsimp [d]
    linarith only [heq, hκ]
  let C : ℝ := 15 / 2 + |Real.log K|
  have hJevent : ∀ᶠ t : ℕ in Filter.atTop, 0 < J t := hdata.mono fun _ ht => ht.1
  have hwindow := sublinear_window_head J hJevent hhead ε hε
  obtain ⟨N₁, hN₁⟩ := exists_nat_gt (2 * κ)
  obtain ⟨N₂, hN₂⟩ := exists_nat_gt (40 * κ / d)
  obtain ⟨N₃, hN₃⟩ := exists_nat_gt (8 * C / d)
  filter_upwards [hdata, hwindow, Filter.eventually_ge_atTop (max N₁ 1),
    Filter.eventually_ge_atTop N₂, Filter.eventually_ge_atTop N₃]
    with t ht hw htN₁ htN₂ htN₃
  obtain ⟨htJ, htm, htc, htlo, htdef, httrial, htconst⟩ := ht
  have ht1 : 1 ≤ t := le_trans (le_max_right _ _) htN₁
  have ht1r : (1 : ℝ) ≤ t := by exact_mod_cast ht1
  have htp : 0 < (t : ℝ) := by linarith
  have hJp : 0 < (J t : ℝ) := by exact_mod_cast htJ
  have hmr : (1 : ℝ) ≤ m t := by exact_mod_cast htm
  have hmnonneg : 0 ≤ (m t : ℝ) := by positivity
  have htκ : 2 * κ ≤ (t : ℝ) := hN₁.le.trans (by
    exact_mod_cast le_trans (le_max_left _ _) htN₁)
  have ht₂ : 40 * κ ≤ (t : ℝ) * d :=
    (div_le_iff₀ hd).mp (hN₂.le.trans (by exact_mod_cast htN₂))
  have ht₃ : 8 * C ≤ (t : ℝ) * d :=
    (div_le_iff₀ hd).mp (hN₃.le.trans (by exact_mod_cast htN₃))
  by_contra hnot
  have hmupper : (t : ℝ) * (m t : ℝ) < κ * Real.exp t := lt_of_not_ge hnot
  have htwom : 2 * (m t : ℝ) ≤ Real.exp t := by
    have hmul := mul_le_mul_of_nonneg_right htκ hmnonneg
    have hk : κ * (2 * (m t : ℝ)) < κ * Real.exp t := by
      nlinarith only [hmul, hmupper]
    exact (lt_of_mul_lt_mul_left hk hκp.le).le
  have hnodes : Real.log ((m t : ℝ) + 1) ≤ (t : ℝ) :=
    (Real.log_le_iff_le_exp (by positivity)).2 (by nlinarith only [htwom, hmr])
  have hb := node_budget_of_log_controls htm htp hJp htc hK hε.le htlo
    htdef httrial htconst hw hnodes
  change 4 * Real.pi * Real.exp t - 9 * (t : ℝ) / 2 - 3 * Real.log t - Real.log K ≤
    (m t : ℝ) * (a * (t : ℝ) + 20) at hb
  have htwenty : 20 * (m t : ℝ) ≤ (d / 2) * Real.exp t := by
    have hmul := mul_le_mul_of_nonneg_right ht₂ hmnonneg
    have hu := mul_lt_mul_of_pos_left hmupper hd
    have hk : κ * (40 * (m t : ℝ)) < κ * (d * Real.exp t) := by
      nlinarith only [hmul, hu]
    have hforty := lt_of_mul_lt_mul_left hk hκp.le
    linarith only [hforty]
  have hcompression : (m t : ℝ) * (a * (t : ℝ) + 20) ≤
      (4 * Real.pi - d / 2) * Real.exp t := by
    have haterm := mul_lt_mul_of_pos_left hmupper ha
    have heq : a * κ * Real.exp t = (4 * Real.pi - d) * Real.exp t := by
      dsimp [d]
      ring
    nlinarith only [haterm, heq, htwenty]
  have hsq : (t : ℝ) ^ 2 / 2 ≤ Real.exp t := by
    simpa using Real.pow_div_factorial_le_exp (t : ℝ) htp.le 2
  have hCsmall : C * (t : ℝ) ≤ (d / 4) * Real.exp t := by
    have hmul := mul_le_mul_of_nonneg_right ht₃ htp.le
    have he := mul_le_mul_of_nonneg_left hsq (show 0 ≤ d / 4 by positivity)
    nlinarith only [hmul, he]
  have hlog := Real.log_le_self htp.le
  have habs := mul_le_mul_of_nonneg_left ht1r (abs_nonneg (Real.log K))
  have hpolysmall : 9 * (t : ℝ) / 2 + 3 * Real.log t + Real.log K ≤
      (d / 4) * Real.exp t := by
    dsimp [C] at hCsmall
    nlinarith only [hCsmall, hlog, habs, le_abs_self (Real.log K)]
  have hpos := mul_pos hd (Real.exp_pos (t : ℝ))
  nlinarith only [hb, hcompression, hpolysmall, hpos]

end GRWTSK.NumberTheory.WeilMultiNodeCutoffGrowth
