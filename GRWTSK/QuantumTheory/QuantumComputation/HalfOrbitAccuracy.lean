/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Inverse doubling and pointwise thresholds for the overlap of a half orbit. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.HalfOrbitAccuracy

/-- Canonical inverse of doubling for a residue `t < q` at odd order `q`. -/
def inverseHalf (q t : ℕ) : ℕ := (t + t % 2 * q) / 2

theorem twice_inverseHalf {q : ℕ} (hodd : q % 2 = 1) (t : ℕ) :
    2 * inverseHalf q t = t + t % 2 * q := by
  rcases Nat.mod_two_eq_zero_or_one t with h | h <;> simp [inverseHalf, h] <;> omega

theorem inverseHalf_residue {q t : ℕ} (hodd : q % 2 = 1) (ht : t < q) :
    inverseHalf q t < q ∧ (2 * inverseHalf q t) % q = t := by
  have hz := twice_inverseHalf hodd t
  constructor
  · rcases Nat.mod_two_eq_zero_or_one t with h | h <;> simp [h] at hz <;> omega
  · rw [hz, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt ht]

/-- The two modular halves selected by parity lie respectively just above
zero and just above a half turn. Their displacement is exactly `t / (2*q)`. -/
theorem inverseHalf_endpoint_distance {q t : ℕ} {ρ : ℝ} (hodd : q % 2 = 1)
    (hsmall : (t : ℝ) < ρ * (q : ℝ)) :
    let center : ℝ := if t % 2 = 0 then 0 else 1 / 2
    |(inverseHalf q t : ℝ) / q - center| = (t : ℝ) / (2 * q) ∧
      |(inverseHalf q t : ℝ) / q - center| < ρ / 2 := by
  have hq_nat : 0 < q := by omega
  have hq : (0 : ℝ) < q := by exact_mod_cast hq_nat
  have hz : 2 * (inverseHalf q t : ℝ) = t + (t % 2 : ℕ) * (q : ℝ) := by
    exact_mod_cast twice_inverseHalf hodd t
  have center_eq : (if t % 2 = 0 then 0 else 1 / 2 : ℝ) = (t % 2 : ℕ) / (2 : ℝ) := by
    rcases Nat.mod_two_eq_zero_or_one t with h | h <;> simp [h]
  have displaced : (inverseHalf q t : ℝ) / q - (t % 2 : ℕ) / (2 : ℝ) = t / (2 * (q : ℝ)) := by
    field_simp [hq.ne']
    linarith only [hz]
  dsimp only
  rw [center_eq, displaced, abs_of_nonneg (div_nonneg (Nat.cast_nonneg t) (by positivity))]
  refine ⟨rfl, ?_⟩
  apply (div_lt_iff₀ (by positivity : (0 : ℝ) < 2 * q)).2
  linarith only [hsmall]

/-- At odd order `q = 2K+1`, the exact overlap and its triangular template
are within `1/q` at every circular distance `d` from zero in residue units. -/
theorem triangle_error {K q d : ℝ} (hK : 0 < K) (hq : q = 2 * K + 1)
    (hd : 0 ≤ d) (hdK : d ≤ K) : |(1 - d / K) - (1 - 2 * d / q)| ≤ 1 / q := by
  have hq_pos : 0 < q := by linarith
  have herr : (1 - d / K) - (1 - 2 * d / q) = -(d / K / q) := by
    field_simp [hK.ne', hq_pos.ne']
    rw [hq]
    ring
  rw [herr, abs_neg, abs_of_nonneg (div_nonneg (div_nonneg hd hK.le) hq_pos.le)]
  exact div_le_div_of_nonneg_right ((div_le_one₀ hK).2 hdK) hq_pos.le

/-- An observation with error at most `1/2 - ε` distinguishes overlap within
strict distance `ε` of zero from overlap within strict distance `ε` of one. -/
theorem threshold_from_overlap {R y ε : ℝ} (herror : |y - R| ≤ 1 / 2 - ε) :
    (R < ε → y < 1 / 2) ∧ (1 - ε < R → 1 / 2 < y) := by
  obtain ⟨hl, hu⟩ := abs_le.mp herror
  constructor <;> intro h <;> linarith

/-- At a sufficiently small nonnegative residual, comparison of one noisy
half-orbit overlap against `1/2` reads the parity of that residual. -/
theorem inverseHalf_threshold {q t : ℕ} {ε y : ℝ} (hodd : q % 2 = 1)
    (hq : 1 < q) (ht : t < q) (hsmall : (t : ℝ) < ε * ((q : ℝ) - 1))
    (hobs : |y - (1 - 2 * min (inverseHalf q t : ℝ) ((q : ℝ) - inverseHalf q t) /
        ((q : ℝ) - 1))| ≤ 1 / 2 - ε) :
    (t % 2 = 0 → 1 / 2 < y) ∧ (t % 2 = 1 → y < 1 / 2) := by
  let z : ℝ := inverseHalf q t
  have hz : 2 * z = t + (t % 2 : ℕ) * (q : ℝ) := by
    dsimp [z]
    exact_mod_cast twice_inverseHalf hodd t
  have hq' : (1 : ℝ) < q := by exact_mod_cast hq
  have hpos := sub_pos.mpr hq'
  have ht' : (t : ℝ) < q := by exact_mod_cast ht
  have hcut := threshold_from_overlap hobs
  change (1 - 2 * min z ((q : ℝ) - z) / ((q : ℝ) - 1) < ε → _) ∧ _ at hcut
  constructor
  · intro heven
    simp [heven] at hz
    apply hcut.2
    change 1 - ε < 1 - 2 * min z ((q : ℝ) - z) / ((q : ℝ) - 1)
    rw [min_eq_left (by linarith only [ht', hz] : z ≤ q - z)]
    have h := (div_lt_iff₀ hpos).2 (hz.trans_lt hsmall)
    linarith only [h]
  · intro hodd_t
    simp [hodd_t] at hz
    apply hcut.1
    rw [min_eq_right (by linarith only [hz, Nat.cast_nonneg (α := ℝ) t] : (q : ℝ) - z ≤ z)]
    have h : 1 - ε < 2 * (q - z) / ((q : ℝ) - 1) := by
      apply (lt_div_iff₀ hpos).2
      nlinarith only [hz, hsmall]
    linarith only [h]

end GRWTSK.QuantumComputation.HalfOrbitAccuracy
