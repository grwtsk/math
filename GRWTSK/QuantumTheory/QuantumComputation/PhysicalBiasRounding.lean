/- Copyright (c) 2026 grwtsk contributors. Released under the MIT license. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Logic.Function.Iterate
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Restoring approximate Boolean gates on the real unit interval

The cubic restoration polynomial amplifies comparisons near one half and contracts
errors quadratically near the endpoints. Composing it with multiplication implements
an AND gate with a fixed input and output tolerance, including when wires are reused.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.PhysicalBiasRounding

/-- The probability that at least two of three independent bits of bias `u` are one. -/
noncomputable def restore (u : ℝ) : ℝ := 3 * u ^ 2 - 2 * u ^ 3

/-- Real embedding of a Boolean bit. -/
def bit (b : Bool) : ℝ := if b then 1 else 0

theorem restore_complement (u : ℝ) : restore (1 - u) = 1 - restore u := by
  unfold restore
  ring

private theorem restore_nonneg {u : ℝ} (hu : u ∈ Set.Icc 0 1) : 0 ≤ restore u := by
  rw [show restore u = u ^ 2 * (3 - 2 * u) by unfold restore; ring]
  exact mul_nonneg (sq_nonneg _) (by linarith [hu.2])

theorem restore_mem_unit {u : ℝ} (hu : u ∈ Set.Icc 0 1) : restore u ∈ Set.Icc 0 1 := by
  have hc : 1 - u ∈ Set.Icc 0 1 := ⟨sub_nonneg.mpr hu.2, sub_le_self _ hu.1⟩
  have h := restore_nonneg hc
  rw [restore_complement] at h
  exact ⟨restore_nonneg hu, by linarith⟩

theorem restore_iterate_mem_unit {u : ℝ} (hu : u ∈ Set.Icc 0 1) (n : ℕ) :
    restore^[n] u ∈ Set.Icc 0 1 := by
  induction n with
  | zero => exact hu
  | succ n ih => rw [Function.iterate_succ_apply']; exact restore_mem_unit ih

/-- Restoration moves an input outward on its original side of one half. -/
theorem restore_side {u : ℝ} (hu : u ∈ Set.Icc 0 1) :
    (u ≤ 1 / 2 → restore u ≤ u) ∧ (1 / 2 ≤ u → u ≤ restore u) := by
  have hf : restore u - u = u * (1 - u) * (2 * u - 1) := by unfold restore; ring
  have hprod := mul_nonneg hu.1 (sub_nonneg.mpr hu.2)
  constructor <;> intro h
  · linarith [mul_nonpos_of_nonneg_of_nonpos hprod (show 2 * u - 1 ≤ 0 by linarith)]
  · linarith [mul_nonneg hprod (show 0 ≤ 2 * u - 1 by linarith)]

/-- The distance to one half grows by at least `11/8` throughout the central interval. -/
theorem restore_central_gap {u : ℝ} (h : |u - 1 / 2| ≤ 1 / 4) :
    (11 / 8) * |u - 1 / 2| ≤ |restore u - 1 / 2| := by
  have hs := mul_self_le_mul_self (abs_nonneg _) h
  rw [abs_mul_abs_self] at hs
  have hf : 11 / 8 ≤ 3 / 2 - 2 * (u - 1 / 2) ^ 2 := by nlinarith
  have hnon : 0 ≤ 3 / 2 - 2 * (u - 1 / 2) ^ 2 := by linarith
  have hid : restore u - 1 / 2 = (3 / 2 - 2 * (u - 1 / 2) ^ 2) * (u - 1 / 2) := by
    unfold restore
    ring
  rw [hid, abs_mul, abs_of_nonneg hnon]
  exact mul_le_mul_of_nonneg_right hf (abs_nonneg _)

/-- Iteration amplifies the central gap until it reaches one quarter, after which
the gap remains at least one quarter. -/
theorem restore_iterate_gap {u : ℝ} (hu : u ∈ Set.Icc 0 1) (n : ℕ) :
    min (1 / 4) ((11 / 8) ^ n * |u - 1 / 2|) ≤ |restore^[n] u - 1 / 2| := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Function.iterate_succ_apply']
    let v := restore^[n] u
    change min (1 / 4) ((11 / 8) ^ (n + 1) * |u - 1 / 2|) ≤ |restore v - 1 / 2|
    change min (1 / 4) ((11 / 8) ^ n * |u - 1 / 2|) ≤ |v - 1 / 2| at ih
    by_cases hlarge : 1 / 4 ≤ |v - 1 / 2|
    · apply (min_le_left _ _).trans (hlarge.trans ?_)
      have hs := restore_side (restore_iterate_mem_unit hu n : v ∈ Set.Icc 0 1)
      rcases le_total v (1 / 2) with h | h
      · rw [abs_of_nonpos (sub_nonpos.mpr h), abs_of_nonpos (sub_nonpos.mpr ((hs.1 h).trans h))]
        linarith [hs.1 h]
      · rw [abs_of_nonneg (sub_nonneg.mpr h), abs_of_nonneg (sub_nonneg.mpr (h.trans (hs.2 h)))]
        linarith [hs.2 h]
    · have hprev : (11 / 8) ^ n * |u - 1 / 2| ≤ |v - 1 / 2| := by
        by_contra! h
        exact (lt_min (lt_of_not_ge hlarge) h).not_ge ih
      apply (min_le_right _ _).trans
      calc
        _ = (11 / 8) * ((11 / 8) ^ n * |u - 1 / 2|) := by rw [pow_succ]; ring
        _ ≤ (11 / 8) * |v - 1 / 2| := mul_le_mul_of_nonneg_left hprev (by norm_num)
        _ ≤ _ := restore_central_gap (le_of_not_ge hlarge)

private theorem restore_zero_error {u : ℝ} (hu : u ∈ Set.Icc 0 1) :
    restore u ≤ 3 * u ^ 2 := by
  unfold restore
  linarith [pow_nonneg hu.1 3]

/-- Error from either exact endpoint contracts quadratically. -/
theorem restore_endpoint_error {u : ℝ} (hu : u ∈ Set.Icc 0 1) (b : Bool) :
    |restore u - bit b| ≤ 3 * |u - bit b| ^ 2 := by
  cases b
  · simpa [bit, abs_of_nonneg (restore_nonneg hu), abs_of_nonneg hu.1] using restore_zero_error hu
  · have hc : 1 - u ∈ Set.Icc 0 1 := ⟨sub_nonneg.mpr hu.2, sub_le_self _ hu.1⟩
    simp only [bit, ↓reduceIte, abs_of_nonpos (sub_nonpos.mpr (restore_mem_unit hu).2),
      abs_of_nonpos (sub_nonpos.mpr hu.2)]
    have h := restore_zero_error hc
    rw [restore_complement] at h
    nlinarith

/-- Once inside a quarter of a bit, the scaled error after `n` iterations is bounded
by `(3/4)^(2^n)`, by substituting the starting error on the right. -/
theorem restore_iterate_error {u : ℝ} (hu : u ∈ Set.Icc 0 1) (b : Bool) (n : ℕ) :
    3 * |restore^[n] u - bit b| ≤ (3 * |u - bit b|) ^ (2 ^ n) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Function.iterate_succ_apply', pow_succ (2 : ℕ), pow_mul]
    have h := restore_endpoint_error (restore_iterate_mem_unit hu n) b
    have hh := mul_self_le_mul_self (mul_nonneg (by norm_num : (0 : ℝ) ≤ 3) (abs_nonneg _)) ih
    nlinarith

/-- Addition propagates the sum of the operand errors. -/
theorem addition_error (x y x' y' : ℝ) :
    |(x' + y') - (x + y)| ≤ |x' - x| + |y' - y| := by
  rw [show (x' + y') - (x + y) = (x' - x) + (y' - y) by ring]
  exact abs_add_le _ _

/-- Product error using one bound on a reference operand and one on a perturbed operand. -/
theorem product_error {x y x' y' M ε : ℝ} (hx : |x| ≤ M) (hy' : |y'| ≤ M)
    (hex : |x' - x| ≤ ε) (hey : |y' - y| ≤ ε) : |x' * y' - x * y| ≤ 2 * M * ε := by
  have hM := (abs_nonneg _).trans hx
  have hε := (abs_nonneg _).trans hex
  calc
    _ = |x * (y' - y) + (x' - x) * y'| := by congr 1; ring
    _ ≤ |x * (y' - y)| + |(x' - x) * y'| := abs_add_le _ _
    _ ≤ M * ε + ε * M := by
      rw [abs_mul, abs_mul]
      exact add_le_add (mul_le_mul hx hey (abs_nonneg _) hM) (mul_le_mul hex hy' (abs_nonneg _) hε)
    _ = _ := by ring

/-- Restoring the raw AND gives the same tolerance at the output as at both inputs. -/
theorem restored_and {u v η : ℝ} (hu : u ∈ Set.Icc 0 1) (hv : v ∈ Set.Icc 0 1)
    (hη : η ∈ Set.Icc 0 (1 / 12)) (b c : Bool)
    (hub : |u - bit b| ≤ η) (hvc : |v - bit c| ≤ η) :
    |restore (u * v) - bit (b && c)| ≤ η := by
  have hbit : |bit b| ≤ 1 := by cases b <;> norm_num [bit]
  have hid : bit (b && c) = bit b * bit c := by cases b <;> cases c <;> norm_num [bit]
  have huv : u * v ∈ Set.Icc 0 1 :=
    ⟨mul_nonneg hu.1 hv.1, (mul_le_of_le_one_right hu.1 hv.2).trans hu.2⟩
  have hp : |u * v - bit (b && c)| ≤ 2 * η := by
    rw [hid]
    simpa using product_error hbit (by simpa [abs_of_nonneg hv.1] using hv.2) hub hvc
  have hs := mul_self_le_mul_self (abs_nonneg _) hp
  have hf := mul_nonneg hη.1 (show 0 ≤ 1 - 12 * η by linarith [hη.2])
  nlinarith [restore_endpoint_error huv (b && c)]

end GRWTSK.QuantumComputation.PhysicalBiasRounding
