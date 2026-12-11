/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.Data.Nat.ModEq
import Mathlib.Tactic.NormNum

/-! Modular powers at Mersenne moduli and the parity of the number of
multiples of three in a binary cube, including zero. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.ModularPowerCoordinates

theorem power_reduction (r x : ℕ) :
    2 ^ x ≡ 2 ^ (x % r) [MOD 2 ^ r - 1] := by
  have h : 2 ^ r ≡ 1 [MOD 2 ^ r - 1] :=
    ((Nat.modEq_iff_dvd' (Nat.one_le_two_pow)).2 (dvd_refl _)).symm
  have hpow := (h.pow (x / r)).mul_left (2 ^ (x % r))
  rw [one_pow, mul_one, ← pow_mul, ← pow_add, Nat.mod_add_div] at hpow
  exact hpow

theorem binary_residue {r : ℕ} (hr : 2 ≤ r) (x : ℕ) :
    2 ^ x % (2 ^ r - 1) = 2 ^ (x % r) := by
  have hj : x % r < r := Nat.mod_lt x (by omega)
  have hsmall : 2 ^ (x % r) < 2 ^ r - 1 := by
    by_cases hz : x % r = 0
    · have hfour : 2 ^ 2 ≤ 2 ^ r := Nat.pow_le_pow_right (by decide) hr
      rw [hz, pow_zero]
      omega
    · have hpos := Nat.one_lt_two_pow hz
      have hdouble : 2 ^ (x % r + 1) ≤ 2 ^ r :=
        Nat.pow_le_pow_right (by decide) hj
      rw [pow_succ] at hdouble
      omega
  exact Eq.trans (power_reduction r x) (Nat.mod_eq_of_lt hsmall)

theorem least_bit {r : ℕ} (hr : 2 ≤ r) (x : ℕ) :
    2 ^ x % (2 ^ r - 1) % 2 = if x % r = 0 then 1 else 0 := by
  rw [binary_residue hr]
  cases h : x % r with
  | zero => decide
  | succ j => simp [pow_succ]

def hits (h : ℕ) : ℕ := (2 ^ h + 2) / 3

theorem hits_step (h : ℕ) : hits (h + 2) = hits h + 2 ^ h := by
  unfold hits
  rw [pow_add]
  norm_num
  omega

theorem hits_parity (h : ℕ) : hits (h + 1) % 2 = (h + 1) % 2 := by
  induction h using Nat.twoStepInduction with
  | zero => decide
  | one => decide
  | more h ih _ =>
    rw [show h + 2 + 1 = (h + 1) + 2 by omega, hits_step]
    have heven : 2 ^ (h + 1) % 2 = 0 := by simp [pow_succ]
    omega

end GRWTSK.QuantumComputation.ModularPowerCoordinates
